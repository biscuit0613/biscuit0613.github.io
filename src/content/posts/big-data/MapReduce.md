---
title: MapReduce：分而治之的批处理模型
published: 2026-12-02
description: ''
image: ''
tags: []
category: '18-大数据'
order: 3
draft: false 
lang: ''
---

MapReduce 把大规模批处理抽象成两个函数：Map 对每条记录做转换，Reduce 对相同 key 的记录做聚合。框架负责切分数据、调度任务、Shuffle 与容错，用户只写业务逻辑。它是 Hadoop 批处理栈的计算核心。

## 编程模型

输入是一组键值对。Map 逐条处理输入记录，输出中间键值对；框架按 key 分组后，Reduce 处理同一 key 的所有 value：

$$
\mathrm{map}:(k_1,v_1)\mapsto\{(k_2,v_2)\},
\qquad
\mathrm{reduce}:(k_2,[v_2^{(1)},\dots,v_2^{(m)}])\mapsto\{(k_3,v_3)\}.
$$

框架保证同一个中间 key 的所有 value 会送到同一个 Reduce 调用。用户不需要关心数据在哪个节点、任务如何重试，只需要保证 Map 与 Reduce 函数本身正确。

### 输入分片

MapReduce 的处理单位是**分片（split）**，不是 HDFS 块。split 是逻辑切分，只记录元数据：起始偏移、长度以及数据所在节点列表，划分方式由 `InputFormat` 决定。默认情况下 split 大小与 HDFS 块对齐（Hadoop 2 默认 128 MB），也可以由用户指定。

一个分片对应一个 Map 任务，因此**分片数决定 Map 任务数**；Reduce 任务数由用户单独设置（`setNumReduceTasks`），与输入大小无关。

Map 任务用 `RecordReader` 把 split 里的字节流解析成 `<k1,v1>` 记录。

- 默认的 `TextInputFormat` 把每一行作为一条记录：key 是行首在文件中的字节偏移，value 是这一行的文本。
- 后面会根据用户自定义的映射规则，输出一系列的 `<key,value>` 作为中间结果。

### WordCount 例子

假设输入被切成两个分片，各含一行：

```plaintext
split 0:  a b a
split 1:  b c
```

设 Reduce 任务数 $R=2$，分区按 `hash(key) mod 2`，并假设 `a` 落在分区 0，`b`、`c` 落在分区 1。两个 Map 任务各自执行：

| 阶段 | Map 0（分片 0） | Map 1（分片 1） |
| --- | --- | --- |
| Map 输出 | `(a,1), (b,1), (a,1)` | `(b,1), (c,1)` |
| 分区 | 分区 0：`(a,1), (a,1)`；分区 1：`(b,1)` | 分区 1：`(b,1), (c,1)` |
| 排序 + Combine（可选） | 分区 0：`(a,2)`；分区 1：`(b,1)` | 分区 1：`(b,1), (c,1)` |

Shuffle 把不同 Map 的同一分区送到同一个 Reduce：

| Reduce | 收到的分组 | 输出文件 |
| --- | --- | --- |
| Reduce 0（分区 0） | `a: [2]` | `part-r-00000`: `(a,2)` |
| Reduce 1（分区 1） | `b: [1,1]`，`c: [1]` | `part-r-00001`: `(b,2)`，`(c,1)` |

最终 HDFS 上得到两个输出文件。如果 $R=1$，所有 key 都进入同一个分区，输出只有一个文件，且整体按 key 有序。

Combine 只是把同一节点上的部分求和提前做掉，减少溢写与网络传输；它不能改变最终结果。另外，Map 输出在交给 Reduce 前必然经过分区与排序，所以 Reduce 拿到的同一个 key 的 value 是连续的一组。

## 执行架构

Hadoop 1.0 的组件是 Client、JobTracker、TaskTracker 与 Task：

- Client 提交作业并切分输入；
- JobTracker 负责资源分配、任务调度与监控；
- TaskTracker 在节点上启动 Map/Reduce Task，定期心跳汇报；
- Task 是实际执行 Map 或 Reduce 函数的进程。

Hadoop 2.0 把资源管理交给 [YARN](/posts/big-data/hadoop-yarn/)：每个作业有一个 MRAppMaster 负责作业调度与容错，任务跑在 YARN 的 Container 中。JobTracker 的职责被拆成 ResourceManager（资源）与 ApplicationMaster（作业）两部分，解决了单点与扩展性问题。

## 一次作业的完整流程

把从提交到产出的动作按时间顺序串起来：

| 阶段 | 主要动作 | 数据位置 |
| --- | --- | --- |
| ① 提交与分片 | 检查输入输出路径，计算 split，上传作业资源 | HDFS 作业目录 |
| ② 调度 Map | 按数据本地性为每个 split 分配 Map 任务 | — |
| ③ Map | `RecordReader` 读 split，逐条调用 `map()` | 内存缓冲区 |
| ④ Map 端 Shuffle | 分区、排序、可选 Combine、溢写、归并 | 本地磁盘 |
| ⑤ Reduce 端 Shuffle | 拉取对应分区、归并、按 key 分组 | 内存 + 本地磁盘 |
| ⑥ Reduce 与提交 | 调用 `reduce()`，输出写临时目录后统一提交 | HDFS |

### 提交与初始化

Client 调用 `waitForCompletion()` 提交作业时，先做两类准备：

- **检查**：输入路径必须存在，输出路径必须不存在（框架不覆盖已有结果）；
- **分片**：读取输入文件的块位置，按分片规则计算 split，记录起始偏移、长度与所在节点；split 数就是 Map 任务数。

随后把程序 jar、作业配置与 split 元数据写入 HDFS 的作业目录，并向 ResourceManager 提交应用（Hadoop 1.0 中直接提交给 JobTracker）。

### 任务调度

ApplicationMaster 为每个 split 申请容器并启动 Map 任务，调度时尽量满足数据本地性：节点本地优先，其次同机架，最后跨机架。Reduce 任务通常不会一开始全部启动；当 Map 完成进度达到一定比例（默认约 5%）后才开始调度，避免 Reduce 占着容器却无数据可拉。

### Map 与 Reduce 的执行

MapTask 用 `RecordReader` 把 split 解析成 `<k1,v1>`，每读一条记录调用一次 `map()`，输出写入内存缓冲区，而不是直接写 HDFS。Map 的中间结果经 Shuffle 落到本地磁盘，再由 Reduce 拉取。

ReduceTask 拿到自己分区的全部数据后做归并，把相同 key 的 value 聚成一组`[list]`，对每个 key 调用一次 `reduce()`。输出由 `OutputFormat` 写到 HDFS：每个 Reduce 任务一个文件，后缀是分区编号，如 `part-r-00000`、`part-r-00001`。如果 Reduce 数为 0，作业退化为纯 Map 作业，跳过 Shuffle，直接输出 `part-m-*`。

### 输出提交

Reduce 的输出先写入输出目录下的临时目录 `_temporary`，任务成功后由 OutputCommitter 提交到最终位置。失败重试或推测执行的副本可能同时存在，但只有成功提交的那一份成为最终结果，其余被终止并清理。作业成功时还会在输出目录写入 `_SUCCESS` 空文件，下游常以它作为完成标记。

## Shuffle：最贵的阶段

Shuffle 把 Map 的中间结果按 key 重新分发到 Reduce，是 MapReduce 性能的主体。Map 与 Reduce 之间没有用户可直接调用的数据发送接口，所有数据交换都由框架完成：Map 端把输出分区、排序后写到本地磁盘，Reduce 端按分区拉取再归并。

Shuffle 贵在每条中间记录都要经过序列化、排序、写盘、跨节点传输、归并几个环节，中间数据体积通常与输入相当甚至更大。减少 Shuffle 数据量是 MapReduce 调优的第一优先级。

### Map 端

1. Map 输出`<k1,v1>`先写入环形内存缓冲区（默认 100 MB）。每条记录写入时记下自己的分区号和偏移量，缓冲区中维护“排序索引 + 序列化数据”。
2. 缓冲区使用率达到阈值（默认 80%）时触发**溢写（spill）**：
   - 先按分区编号排序，同一分区内再按 key 排序；排序只对索引进行，不需要搬运数据本身；
   - 若指定了 Combiner，在写盘前对同一 key 的 value 做局部合并；
   - 把排序后的数据按分区连续写到本地磁盘，可选压缩。
3. 清空缓冲区后继续写入，Map 结束前会产生多个溢写文件。
4. Map 任务结束时，对多个溢写文件做多路归并（merge），得到一个按分区、分区内按 key 有序的大文件，同时生成分区偏移索引，Reduce 拉取时可以按分区读取。

先按分区排序让同一 Reduce 的数据在文件中连续存放，拉取时只需读一段连续区间；分区内按 key 排序则让 Reduce 端的多路归并成为可能。

若溢写文件数量达到阈值（默认 3），归并过程中还会再执行一次 Combiner；溢写文件较少时通常不再执行。无论执行几次，Combiner 都不能改变最终结果。

分区函数通常为

$$
\mathrm{partition}(k)=\mathrm{hash}(k)\bmod R,
$$

$R$ 是 Reduce 任务数。同一个 key 必然进入同一个分区，从而进入同一个 Reduce。

### Reduce 端

1. Reduce 任务从 ApplicationMaster/JobTracker 得知哪些 Map 已完成，并获知每个 Map 输出文件的位置；
2. 启动若干 fetcher 线程（默认 5 个）通过 HTTP 并行拉取每个 Map 输出中属于自己分区的数据段；
3. 拉取的数据先进入内存缓冲区（默认可占 Reduce 内存的 70%），达到阈值后归并写盘；数据量很小时可以不溢写，直接在内存中归并后交给 Reduce；
4. 所有 Map 输出拉取完成后，对内存与磁盘上的多个有序段做多路归并，形成一个按 key 全局有序的序列；
5. 把相同 key 的 value 聚成一组，依次调用 `reduce()`。

Reduce 端必须再次归并，是因为每个 Map 的输出只保证“分区内有序”，同一分区来自不同 Map 的段要合并后，才能按 key 连续分组。

### Combiner 的正确性条件

Combiner 相当于在 Map 端做一次小型 Reduce：

- 只能用于满足**结合律与交换律**、且不改变最终结果的聚合：求和、求最大值可以；求平均值不行，因为部分平均的平均不等于总体平均。若要合并平均值，必须让 Map 输出 `(sum, count)` 再在 Reduce 端相除。
- 框架不保证它执行多少次：可能 0 次、1 次或多次（Map 端溢写与归并时、Reduce 端归并时都可能调用），所以即使一次也不执行，结果也必须正确。

还要区分**合并（Combine）**与**归并（Merge）**：`<a,1>` 与 `<a,1>` 合并得到 `<a,2>`，归并得到 `<a,[1,1]>`。归并只是把多个有序段按 key 合成一个有序序列，不改变 value。

### 数据倾斜

如果某个 key 的记录远多于其他 key，它所在的分区会成为长尾，其他 Reduce 早就完成，只剩一个 Reduce 任务拖慢整个作业。常见处理：

- 给热 key 加随机前缀（salting），先打散聚合，再做第二轮汇总；
- 自定义 Partitioner，把热 key 拆到多个分区；
- 小表广播，改用 Map 端 join，避免按 join key Shuffle。

## 容错与调度

- 节点心跳超时被视为失效，其上正在跑的任务失败并重新调度。
- Map 任务的中间输出写在本地磁盘，不写入 HDFS；节点失效后中间结果丢失，框架重新执行对应的 Map。
- Reduce 输出写入 HDFS，失败后重新执行；已完成的任务结果不会重复提交。
- 任务失败会按配置重试；多次失败可能触发节点黑名单，避免继续调度到问题节点。
- **推测执行**：当某个任务明显慢于同批任务时，在另一个节点启动副本，先完成的采用，缓解 straggler。
- Hadoop 1.0 的 JobTracker 是单点；Hadoop 2.0 由 YARN 的 ResourceManager HA 与每个作业独立的 ApplicationMaster 分担，ApplicationMaster 失败会重启应用。

Map 与 Reduce 函数应当是确定性的：相同输入产生相同输出。这样重试与推测执行才不会改变结果；依赖外部状态或随机性的逻辑要特别小心。

## 性能与复杂度

MapReduce 作业的耗时主要由三部分组成：输入读取、Shuffle、Reduce 计算与输出。优化顺序通常是：

1. **减少 Shuffle 数据量**：尽早过滤、使用 Combiner、避免不必要的按 key 聚合；
2. **提高数据本地性**：让 Map 在数据所在节点运行，减少跨机架传输；
3. **合理设置 Reduce 数**：太少导致单个 Reduce 处理过多数据，太多产生大量小文件和调度开销；
4. **处理倾斜**：热 key 单独打散，避免长尾。

MapReduce 适合一次扫描海量历史数据的批处理，不适合低延迟查询、频繁迭代的优化算法与流式处理。迭代算法每一轮都要落盘与重新调度，开销大；[Spark](/posts/big-data/spark/) 用 DAG 与内存缓存减少中间落盘，是对这类场景的改进，但编程模型与调优方式不同。

## 与其他组件的关系

- 与 [HDFS](/posts/big-data/hdfs/)：输入分片通常对应 HDFS 块，计算向数据靠拢；输出也写回 HDFS。
- 与 [YARN](/posts/big-data/hadoop-yarn/)：YARN 负责容器与资源，MapReduce 只是运行在 YARN 上的一种应用框架。
- 与 [HBase](/posts/big-data/hbase/)：HBase 可以用 MapReduce 做批量导入、导出与全表扫描；随机读写则直接走 HBase 的 RegionServer，不经过 MapReduce。

:::tip

MapReduce 的“慢”大多慢在 Shuffle，而不是 Map 函数本身。写作业时先问：能不能在 Map 端过滤或合并？能不能避免按 key 重分布？Reduce 数是否与数据量和输出文件大小匹配？这些问题比微调单个函数的常数更重要。

:::
