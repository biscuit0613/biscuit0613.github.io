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

MapReduce 的处理单位是**分片（split）**，不是 HDFS 块。分片通常与块对齐，但可以由用户指定；一个分片对应一个 Map 任务。分片数决定 Map 任务数，Reduce 任务数由用户设置。

### WordCount 例子

输入两行文本：

```plaintext
a b a
b c
```

执行过程可以拆成：

| 阶段 | 内容 |
| --- | --- |
| Map | `(a,1), (b,1), (a,1)`；`(b,1), (c,1)` |
| Combine（可选） | 每个分片内先合并：`(a,2), (b,1)`；`(b,1), (c,1)` |
| Shuffle | 按 key 分组：`a:[2]`，`b:[1,1]`，`c:[1]` |
| Reduce | 对每个 key 求和：`(a,2), (b,2), (c,1)` |

Combine 只是把同一节点上的部分求和提前做掉，减少网络传输；它不能改变最终结果。

## 执行架构

Hadoop 1.0 的组件是 Client、JobTracker、TaskTracker 与 Task：

- Client 提交作业并切分输入；
- JobTracker 负责资源分配、任务调度与监控；
- TaskTracker 在节点上启动 Map/Reduce Task，定期心跳汇报；
- Task 是实际执行 Map 或 Reduce 函数的进程。

Hadoop 2.0 把资源管理交给 [YARN](/posts/big-data/hadoop-yarn/)：每个作业有一个 MRAppMaster 负责作业调度与容错，任务跑在 YARN 的 Container 中。JobTracker 的职责被拆成 ResourceManager（资源）与 ApplicationMaster（作业）两部分，解决了单点与扩展性问题。

## Shuffle：最贵的阶段

Shuffle 把 Map 的中间结果按 key 重新分发到 Reduce，是 MapReduce 性能的主体。

### Map 端

1. Map 输出先写入内存缓冲区；
2. 缓冲区达到阈值后**溢写**到磁盘：先按分区（partition）划分，再在分区内按 key 排序；
3. 若指定了 Combiner，在溢写前对同一 key 的 value 做局部合并；
4. 多个溢写文件最终归并成一个按 key 排序的文件。

分区函数通常为

$$
\mathrm{partition}(k)=\mathrm{hash}(k)\bmod R,
$$

$R$ 是 Reduce 任务数。同一个 key 必然进入同一个分区，从而进入同一个 Reduce。

### Reduce 端

1. Reduce 从各个 Map 节点拉取属于自己的分区数据（copy）；
2. 对多个来源的文件做归并排序（merge）；
3. 把相同 key 的 value 聚成一组，交给 Reduce 函数；
4. Reduce 输出写入 HDFS。

### Combiner 的正确性条件

Combiner 相当于在 Map 端做一次小型 Reduce，只能用于满足**结合律与交换律**、且不改变最终结果的聚合：

- 求和、求最大值可以；
- 求平均值不行，因为部分平均的平均不等于总体平均。若要合并平均值，必须让 Map 输出 `(sum, count)` 再在 Reduce 端相除。

Combiner 是可选的优化，不保证一定执行；即使不执行，结果也必须正确。

### 数据倾斜

如果某个 key 的记录远多于其他 key，它所在的分区会成为长尾，其他 Reduce 早就完成，只剩一个 Reduce 任务拖慢整个作业。常见处理：

- 给热 key 加随机前缀（salting），先打散聚合，再做第二轮汇总；
- 自定义 Partitioner，把热 key 拆到多个分区；
- 小表广播，改用 Map 端 join，避免按 join key Shuffle。

## 容错与调度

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

MapReduce 适合一次扫描海量历史数据的批处理，不适合低延迟查询、频繁迭代的优化算法与流式处理。迭代算法每一轮都要落盘与重新调度，开销大；Spark 用 DAG 与内存缓存减少中间落盘，是对这类场景的改进，但编程模型与调优方式不同。

## 与其他组件的关系

- 与 [HDFS](/posts/big-data/hdfs/)：输入分片通常对应 HDFS 块，计算向数据靠拢；输出也写回 HDFS。
- 与 [YARN](/posts/big-data/hadoop-yarn/)：YARN 负责容器与资源，MapReduce 只是运行在 YARN 上的一种应用框架。
- 与 [HBase](/posts/big-data/hbase/)：HBase 可以用 MapReduce 做批量导入、导出与全表扫描；随机读写则直接走 HBase 的 RegionServer，不经过 MapReduce。

:::tip

MapReduce 的“慢”大多慢在 Shuffle，而不是 Map 函数本身。写作业时先问：能不能在 Map 端过滤或合并？能不能避免按 key 重分布？Reduce 数是否与数据量和输出文件大小匹配？这些问题比微调单个函数的常数更重要。

:::
