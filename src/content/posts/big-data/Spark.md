---
title: Spark：RDD、DAG 与内存计算
published: 2026-12-21
description: ''
image: ''
tags: []
category: '18-大数据'
order: 5
draft: false 
lang: ''
---

Spark 把分布式批处理从 MapReduce 的两阶段模型推广为一组可组合的 RDD 算子：转换算子只记录血缘，行动算子才触发计算；DAGScheduler 按宽依赖把血缘切成 Stage，中间结果尽量留在内存，失败靠血缘重算。它可以读 HDFS、跑在 YARN 上，并把批处理、SQL、流处理、机器学习与图计算统一到同一套执行栈中。

## 与 MapReduce 的对比

MapReduce 的计算模型只有 map 与 reduce 两种操作，一轮作业的中间结果必须经过 Shuffle 写到本地磁盘，作业之间的结果写回 HDFS。迭代算法（如 PageRank、K-Means）每一轮都要重新读盘、落盘、启动作业，开销主要不在计算本身。

| 维度 | MapReduce | Spark |
| --- | --- | --- |
| 编程模型 | 单轮 map + reduce 两个函数 | RDD 上的转换与行动算子，可任意组合多步 |
| 中间结果 | 作业之间写 HDFS，Shuffle 写本地磁盘 | 窄依赖链在内存中流水线传递，可显式缓存复用 |
| 执行引擎 | 每个作业按 Map → Shuffle → Reduce 固定两阶段 | DAG 引擎，按依赖把算子融合成 Stage |
| 迭代与交互 | 每轮落盘、重新调度，延迟高 | 中间结果常驻内存，适合迭代与交互查询 |
| 容错 | 任务失败重跑 | 血缘重算丢失分区 + 任务重试 |
| 资源与存储 | 自带 HDFS 与 YARN/MRv1 | 复用 HDFS、YARN 等外部组件 |

Spark 替代的是 MapReduce 的**计算模型**，不替代 HDFS 的存储与 YARN 的资源管理。所谓“内存计算”也是相对中间结果落盘而言：

- 窄依赖的链式算子可以在一个 Stage 内流水线执行，不把每一步物化到磁盘；
- 被多次使用的 RDD 可以显式缓存到 Executor 内存；
- 但宽依赖仍然要 Shuffle，仍会写本地磁盘并跨节点传输；缓存放不下时会驱逐或溢写磁盘。

Spark 快的三个来源是窄依赖流水线、显式缓存与 DAG 调度，而不是“所有数据都在内存里”。

## 核心概念速查

| 概念 | 含义 |
| --- | --- |
| Application | 用户提交的 Spark 应用，包含 1 个 Driver 与若干 Executor |
| RDD | 只读、分区的分布式数据集，是 Spark 的核心数据抽象 |
| DAG | 由 RDD 之间的依赖关系形成的有向无环图，描述一个 Job 的执行计划 |
| Job | 由一次行动操作触发的一组计算 |
| Stage | Job 内按宽依赖切开的阶段，一组可流水线执行的 Task |
| Task | 最小执行单元，一个分区的计算对应一个 Task |
| Driver / Executor | 控制节点（创建 SparkContext、生成 DAG、调度任务）/ 工作节点上的执行进程（多线程运行 Task、管理缓存与 Shuffle 数据） |

概念之间的关系：1 个 Application 有 1 个 Driver 和若干 Executor；一次行动操作触发一个 Job；1 个 Job 按宽依赖切成多个 Stage；1 个 Stage 包含多个 Task（一个分区一个 Task）。

## RDD：编程模型与底层构成

### 定义与特性

RDD（Resilient Distributed Dataset）是只读、分区的记录集合。每个 RDD 被切成若干**分区（partition）**，分布在不同节点上并行计算；一个分区对应一个 Task，分区数决定该 RDD 的并行度。

它的几个性质都围绕“粗粒度转换 + 血缘”展开：

| 性质 | 含义 |
| --- | --- |
| 只读 | 只能由父 RDD 转换或外部存储创建，不能原地修改单个元素 |
| 分区 | 数据按分区水平切分，分区是并行与任务划分单位 |
| 依赖（血缘） | 每个 RDD 记录自己由哪些父 RDD 经什么算子得到 |
| 惰性 | 转换不计算，行动算子才触发 Job |
| 可缓存 | 可把被复用的分区持久化在内存/磁盘 |
| 位置感知 | 记录分区的偏好节点（如 HDFS 块所在节点），用于本地性调度 |

“弹性（Resilient）”指系统在内存不足、节点失效、任务失败时仍能完成计算：缓存不足时溢写或驱逐并按血缘重算，分区丢失沿血缘恢复，任务失败自动重试。

### RDD 的底层构成

从实现来看，一个 RDD 不是“存好的数据”，而是一份计算描述，主要由五部分组成：

| 属性 | 作用 |
| --- | --- |
| `partitions` | 分区列表；分区数量决定并行度 |
| `compute` | 给定父分区，计算当前分区的函数（算子逻辑） |
| `dependencies` | 对父 RDD 的依赖列表：窄依赖或宽依赖 |
| `partitioner` | 可选；键值对 RDD 的分区函数（如 HashPartitioner），决定 key 落到哪个分区 |
| `preferredLocations` | 可选；分区偏好的节点列表，调度时尽量就近执行 |

没有缓存时，RDD 里保存的只是“怎么算”的元信息和血缘；只有在行动算子触发或显式缓存时，分区数据才会被真正算出与存下。

### 创建方式

- 从稳定来源创建：`sc.textFile("hdfs:///data/input")` 按行读成 RDD，分区通常按 HDFS 块/输入分片切分；`sc.parallelize(seq, n)` 把 Driver 端的集合并行化成 RDD。
- 从已有 RDD 转换：`rdd.map(...)`、`rdd.filter(...)`、`rdd.reduceByKey(...)` 等。

外部存储或 Driver 端原始集合是血缘的起点：如果某个分区丢了，沿着血缘一路往回重算，总能在源头重新读到原始数据。

## 算子：转换与行动

### 转换（Transformation）

转换算子接收 RDD、返回新的 RDD，只记录血缘，不立即计算：

| 算子 | 语义 | 依赖 |
| --- | --- | --- |
| `map(f)` | 对每个元素应用 $f$，一一映射 | 窄 |
| `flatMap(f)` | 每个元素映射为 0 个或多个元素 | 窄 |
| `filter(f)` | 保留满足条件的元素 | 窄 |
| `mapPartitions(f)` | 以整个分区为输入处理，适合批量初始化/数据库连接 | 窄 |
| `union(other)` | 合并两个 RDD 的分区 | 窄 |
| `coalesce(n)` | 减少分区数；不开启 Shuffle 时是窄依赖 | 窄 |
| `groupByKey()` | 按 key 聚合成 `(k, Iterable[v])` | 宽 |
| `reduceByKey(f)` | 按 key 规约；map 端先做局部合并 | 宽 |
| `sortByKey()` | 按 key 排序 | 宽 |
| `distinct()` | 去重（内部需要按 key 重分布） | 宽 |
| `repartition(n)` | 重新划分为 $n$ 个分区 | 宽 |
| `join(other)` | 按 key 连接；两 RDD 已协同分区时为窄依赖 | 通常宽 |

### 行动（Action）

行动算子触发实际计算，把结果返回 Driver 或写入外部存储：

| 算子 | 作用 |
| --- | --- |
| `count()` | 返回元素个数 |
| `collect()` | 把所有分区的元素拉回 Driver（结果必须放得进 Driver 内存） |
| `first()` / `take(n)` | 取第一个 / 前 $n$ 个元素 |
| `reduce(f)` | 把所有元素归约成一个值 |
| `foreach(f)` | 对每个元素执行副作用（通常写外部系统） |
| `saveAsTextFile(path)` | 把每个分区写成文件 |

一个行动操作通常对应一个 Job。因为转换是惰性的，写一堆 `map`/`filter` 并不触发计算，直到调用 `count()`/`collect()`/`saveAsTextFile()` 才把整条血缘提交执行。

### WordCount 例子

```scala
val lines = sc.textFile("hdfs:///data/input")   // 假设 2 个分区
val counts = lines
  .flatMap(_.split(" "))          // 每行拆成单词
  .map(word => (word, 1))         // 变成 (word, 1)
  .reduceByKey(_ + _)             // 按 word 聚合
counts.collect()                  // 行动算子 1：触发 Job
counts.saveAsTextFile("hdfs:///data/output")  // 行动算子 2：再触发一个 Job
```

`flatMap` 与 `map` 是窄依赖，可融合在同一个 Stage 中流水线执行；`reduceByKey` 是宽依赖，需要按 word 重新分布，因此成为 Stage 边界。后文继续用这个例子追踪分区与 Stage。

## 依赖、DAG 与 Stage

### 窄依赖与宽依赖

设父 RDD 的分区为 $P_1,\dots,P_m$，子 RDD 的分区为 $C_1,\dots,C_n$，每个子分区 $C_i$ 依赖父 RDD 的一个分区集合 $S_i$：

- **窄依赖（narrow）**：每个 $S_i$ 很小（通常恰好 1 个分区），且每个父分区最多被一个子分区使用。子分区只靠父 RDD 的对应分区就能算出，不需要看其他节点的数据。
- **宽依赖（wide）**：子分区依赖父 RDD 的多个甚至全部分区，父分区被多个子分区使用。必须按 key 重新分发数据，这就是 Shuffle。

| 对比 | 窄依赖 | 宽依赖 |
| --- | --- | --- |
| 分区对应 | 子分区依赖父 RDD 的少数固定分区（典型一对一） | 子分区依赖父 RDD 的多个/全部分区 |
| 典型算子 | `map`、`filter`、`flatMap`、`union`、协同分区的 `join` | `groupByKey`、`reduceByKey`、`sortByKey`、`distinct`、`repartition` |
| 是否 Shuffle | 否 | 是 |
| 执行 | 同一 Stage 内可流水线（pipeline）执行 | Stage 边界，必须等上游 Shuffle 完成 |
| 容错 | 丢失分区只需重算父 RDD 的对应分区，可并行 | 丢失分区或 Shuffle 数据可能重算多个父分区，代价大 |

判断标准是**是否需要在节点间按 key 重新分布数据**，而不是算子名字。例如同样两个 RDD 做 `join`：若它们已经按相同分区函数、相同分区数协同划分（co-partitioned），每个子分区只需读两边的对应父分区，是窄依赖；否则就是宽依赖。

### Stage 如何划分

DAGScheduler 从触发行动操作的最终 RDD 反向遍历依赖：

- 遇到窄依赖，把算子并入当前 Stage；
- 遇到宽依赖，在两侧切开，生成新的 Stage。

每个 Stage 是一组没有 Shuffle 依赖的 Task 集合。Stage 分两类：

| 类型 | 位置 | 输出 |
| --- | --- | --- |
| ShuffleMapStage | 非最终 Stage | 把本阶段结果按下游分区写成 Shuffle 数据 |
| ResultStage | 最终 Stage | 执行行动操作，把结果返回 Driver 或写入外部存储 |

Stage 内的 Task 数等于该 Stage 最后一个 RDD 的分区数。Stage 之间按依赖顺序调度：上游 ShuffleMapStage 的 Shuffle 数据就绪后，下游 Stage 才能开始。

### 例子：Stage 划分

给 WordCount 再追加两步（过滤低频词，再合并成全局结果），形成两个宽依赖：

```text
Stage 0（ShuffleMapStage）: lines → flatMap → map → [写第一个 reduceByKey 的 Shuffle 数据]
Stage 1（ShuffleMapStage）: [读 Shuffle] reduce 端聚合 → filter → mapValues → [写第二个 Shuffle 数据]
Stage 2（ResultStage）:     [读 Shuffle] reduce 端聚合 → saveAsTextFile
```

| Stage | 计算内容 | Task 数 |
| --- | --- | --- |
| Stage 0 | 读文件、拆词、计数，写 `reduceByKey` 的 Shuffle 数据 | 2（按输入分区数） |
| Stage 1 | 聚合第一个 `reduceByKey`，过滤，再写第二个 Shuffle | 第一个 `reduceByKey` 的分区数 |
| Stage 2 | 聚合第二个 `reduceByKey` 并写出 | 最终 RDD 的分区数 |

Stage 0 里 `flatMap` 和 `map` 不会各自落一次盘：它们被融合成一个 Stage，每条记录拆词后直接交给 `map` 计数，只写一次 Shuffle。

## 一次作业的执行流程

### 角色与职责

| 组件 | 职责 |
| --- | --- |
| Driver | 运行用户程序的 `main`，创建 `SparkContext`；DAGScheduler 把血缘切成 Stage，TaskScheduler 把 Task 分发给 Executor |
| Cluster Manager | 集群资源管理：Standalone Master、YARN ResourceManager、Mesos、Kubernetes 等 |
| Worker Node | 节点上运行 Executor |
| Executor | 工作节点上的常驻进程：线程池执行 Task，BlockManager 管理缓存与 Shuffle 数据，向 Driver 心跳汇报 |
| Task | 最小执行单元，对应一个分区上的一次计算，在 Executor 中以线程运行 |

与 MapReduce 的执行方式相比：

| 维度 | MapReduce | Spark |
| --- | --- | --- |
| 任务单位 | 每个 Map/Reduce Task 一个 JVM 进程 | Task 是 Executor 内的线程 |
| 进程生命周期 | 任务结束即销毁 | Executor 在应用期间常驻、反复复用 |
| 中间结果 | 作业间写 HDFS，Shuffle 写本地磁盘 | 窄依赖在内存中流水线，Shuffle 写本地磁盘 |
| 调度方式 | 每作业独立调度任务 | 一个 Job 按 DAG 生成多个 Stage，提交 TaskSet |
| 资源申请 | 任务级 | 应用启动时申请 Executor，之后在 Executor 内复用 |

Executor 常驻 + 多线程执行，省掉了每任务启动 JVM 的开销，也让它能顺带持有缓存与 Shuffle 数据。

### 运行流程

1. **启动**：Driver 创建 `SparkContext`（或 `SparkSession`），向 Cluster Manager 注册应用并申请 Executor。
2. **分配资源**：Cluster Manager 在各 Worker Node 上启动 Executor，Executor 向 Driver 注册并周期心跳。
3. **提交 Job**：用户调用行动算子，`SparkContext` 把 RDD 血缘交给 DAGScheduler；DAGScheduler 构建 DAG、按宽依赖切分 Stage，并按依赖顺序把 TaskSet 交给 TaskScheduler。
4. **执行 Task**：TaskScheduler 按数据本地性把 Task 分配到 Executor；Executor 读取输入/Shuffle 数据、执行计算、写出缓存或 Shuffle 数据，把状态与结果汇报给 Driver。
5. **完成**：最后一个 ResultStage 把结果交给 Driver 或写入外部存储；应用结束后释放 Executor。

TaskScheduler 会尽量按**数据本地性**分配任务（Process local > Node local > Rack local > Any），并在节点繁忙时用延迟调度等待本地资源；同一 Stage 内的 Task 相互独立，可以并行执行。

### Spark on YARN

Spark 可以独立运行，也可以借助外部资源管理器：

| 部署模式 | 说明 |
| --- | --- |
| Local | 单机进程内用多线程模拟并行，用于开发调试 |
| Standalone | Spark 自带 Master 与 Worker 的资源管理 |
| Spark on YARN | 由 YARN 的 ResourceManager 分配容器，Driver 与 Executor 运行在 Container 中，数据存 HDFS |
| Spark on Kubernetes | 以容器方式部署，由 K8s 调度 Driver/Executor |
| Spark on Mesos | 由 Mesos 分配资源 |

Spark on YARN 有两种提交模式：

- `yarn-client`：Driver 运行在提交作业的客户端机器上，适合交互调试；客户端断开则应用中断。
- `yarn-cluster`：Driver 运行在 ApplicationMaster 容器中，适合生产；提交后客户端可以退出。

在 YARN 上，Spark 与 MapReduce 可以共享同一个集群和同一份 HDFS 数据：YARN 负责分配容器，Spark 自己的 DAGScheduler/TaskScheduler 负责容器内的作业调度。

## 缓存与检查点

### persist 与 cache

被多次使用的 RDD 可以显式缓存，避免每次行动都从头重算血缘：

```scala
val errors = sc.textFile("hdfs:///logs").filter(_.contains("ERROR")).cache()
errors.count()                                  // 第一次行动：计算并缓存
errors.saveAsTextFile("hdfs:///out/errors")     // 第二次行动：直接读缓存
```

- `cache()` 对 RDD 等价于 `persist(MEMORY_ONLY)`；`persist(level)` 可选择存储级别。
- 缓存是惰性的：调用 `persist`/`cache` 时不读数据，第一次行动操作把分区算出来后才落在 Executor 的 BlockManager 中。
- 不同存储级别：

| 存储级别 | 位置与形式 | 内存不足时 |
| --- | --- | --- |
| `MEMORY_ONLY`（默认） | 内存，反序列化对象 | 未缓存的分区按血缘重算 |
| `MEMORY_ONLY_SER` | 内存，序列化字节 | 省空间但反序列化耗 CPU |
| `MEMORY_AND_DISK` / `_SER` | 内存优先，多出的写磁盘 | 溢写到磁盘，不重算 |
| `DISK_ONLY` | 只写磁盘 | — |
| 带 `_2` 后缀 | 每个分区存两份 | 占双倍资源，节点故障不丢 |

- 缓存只对“会被复用”的 RDD 有意义：迭代算法每一轮都读同一份数据，或同一个 RDD 被多个行动操作使用。用完后 `unpersist()` 释放内存。
- 缓存不是免费的：占用 Executor 内存，挤占 Task 执行内存；缓存过大引起溢写、GC 压力甚至 OOM。

### checkpoint

`checkpoint()` 把 RDD 写到可靠存储（通常 HDFS，需先 `sc.setCheckpointDir(...)`），并**切断血缘**：之后的计算从检查点数据开始，不再沿原来的长血缘回溯。

| 对比 | cache / persist | checkpoint |
| --- | --- | --- |
| 存储位置 | 内存 / 本地磁盘 | 可靠存储（HDFS 等） |
| 血缘 | 保留，丢失可重算 | 切断，成为新的起点 |
| 触发 | 惰性，第一次行动时落数据 | 惰性，第一次行动时计算并写出 |
| 主要用途 | 加速复用 | 截断长血缘、降低容错重算代价 |
| 代价 | 占内存，节点失效会丢 | 写可靠存储的额外 I/O |

血缘链很长（很多轮转换或迭代）或宽依赖重算代价很高时，checkpoint 比缓存更合适：缓存解决“快”，checkpoint 解决“重算太贵”。

## Shuffle 机制

宽依赖对应的 Shuffle 仍然要把中间数据按 key 重新分区、跨节点传输，是 Spark 作业最贵的部分。与 MapReduce 不同，Spark 的 Shuffle 没有固定的 map/reduce 函数：宽依赖算子之前的部分是 Shuffle Map 端，之后的部分是 Shuffle Reduce 端。

### Map 端（Shuffle Write）

每个 map 端 Task（对应上游 Stage 的一个分区）把输出按下游分区函数分桶：

$$
\mathrm{partition}(k) = \mathrm{hash}(k) \bmod R,
$$

$R$ 为下游 RDD 的分区数（由 `numPartitions` 参数或默认并行度决定；Spark SQL 的 Shuffle 分区数由 `spark.sql.shuffle.partitions` 控制）。概念上每个 map Task 为每个下游分区准备一个桶，$m$ 个 map Task 产生 $m\times R$ 个桶。

- `reduceByKey` 这类聚合算子可以在 map 端先对同一 key 的 value 做局部合并（Aggregator），再写 Shuffle，显著减少数据量。
- 实现上默认采用排序 Shuffle：每个 map Task 写一个数据文件加一个索引文件，数据按目标分区排好，下游凭索引找到自己分区的段，避免产生海量小文件。

### Reduce 端（Shuffle Read / Fetch）

每个下游 Task（对应下游分区 $p$）从所有 map Task 拉取分区 $p$ 的数据段。Spark 在 Reduce 端不强制全局归并排序（只有 `sortByKey` 等算子需要）：它用哈希表/聚合器逐条插入、累加同一个 key 的 value，内存不足时溢写磁盘再合并。

Shuffle 数据写在 Executor 的本地磁盘，不写 HDFS。Executor 失效时其上缓存的 RDD 数据和 Shuffle 数据一起丢失，需要由上游 Stage 重算。

### WordCount 的 Shuffle 追踪

沿用前面的例子：输入两个分区，`a` 落到分区 0，`b`、`c` 落到分区 1（$R=2$）：

```plaintext
分区 P0: a b a
分区 P1: b c
```

Stage 0 的两个 Task 在 map 端先局部合并，再写入各自桶：

| map Task（源分区） | map 端局部结果 | 写入分区 0 | 写入分区 1 |
| --- | --- | --- | --- |
| Task 0（P0） | `(a,2), (b,1)` | `(a,2)` | `(b,1)` |
| Task 1（P1） | `(b,1), (c,1)` | — | `(b,1), (c,1)` |

Stage 1 的两个 Task 各自拉取一个分区并累加：

| Reduce Task | 收到的数据 | 输出分区 |
| --- | --- | --- |
| Task 0（分区 0） | `(a,2)` | `(a,2)` |
| Task 1（分区 1） | `(b,1), (b,1), (c,1)` | `(b,2), (c,1)` |

最终 `collect()` 得到 `(a,2), (b,2), (c,1)`（跨分区的顺序不保证）。这与 MapReduce WordCount 的结果一致，但区别在于：

- map 端局部合并是 `reduceByKey` 自动完成的，不需要额外写 Combiner；
- `flatMap`/`map` 不产生落盘文件，在 Stage 0 内流水线执行；
- Reduce 端不需要全局排序，用哈希聚合即可。

### reduceByKey 与 groupByKey

| 算子 | map 端行为 | Shuffle 数据量 | 适用 |
| --- | --- | --- | --- |
| `reduceByKey(f)` | 先在每个 map Task 内按 key 局部合并 | 小（每个 key 每个 map 至多一条局部结果） | 求和、求最大值等满足结合律的聚合 |
| `groupByKey()` | 不合并，原样发送所有 value | 大（每个 key 的所有 value 都要跨网络） | 确实需要拿到同一 key 的完整 value 列表 |
| `aggregateByKey(zero)(seq, comb)` | 用初始值与两个聚合函数在两端聚合 | 小 | 求平均等需要自定义聚合状态的场景 |

求平均值不能直接用 `reduceByKey`：平均值不满足结合律，需要让 map 端先输出 `(sum, count)`，再在 Reduce 端合并后相除（与 MapReduce 中 Combiner 的条件相同）。

## 容错

- **血缘重算**：某个分区丢失（Executor 失效、缓存被驱逐）时，沿血缘重算。窄依赖只重算对应的父分区，可并行；宽依赖的 Shuffle 数据丢失则要重跑上游 map 端 Task，代价更大。
- **任务重试**：单个 Task 失败由 TaskScheduler 自动重试（`spark.task.maxFailures`，默认 4 次）；多次失败的节点会被列入黑名单（可配置）。
- **推测执行**：某个 Task 明显慢于同批 Task 时，可在另一个 Executor 上启动副本，先完成者采用（`spark.speculation`）。
- **Executor 失效**：Driver 通过心跳发现，其上 Task 失败并重新调度，缓存与 Shuffle 数据丢失后由血缘重建。
- **Driver 失效**：应用本身失败，由集群管理器（如 YARN）决定是否重试应用；RDD 的血缘容错不覆盖 Driver。
- **检查点**：血缘很长或重算代价太大时，用 checkpoint 把中间结果固化到可靠存储并截断血缘。

和 MapReduce 一样，重算要求函数是确定性的：相同输入应当产生相同输出。`foreach` 写外部系统这类有副作用的操作，重试或推测执行可能重复执行，必须保证幂等。

## 性能与调优要点

1. **先看 DAG 与 Shuffle**：宽依赖越少越好。能提前 `filter` 就提前；能 `mapPartitions` 批量处理就不要逐条处理；小表 `join` 大表可用广播（Broadcast Join）把大表的 Shuffle 省掉；两个大表分区方式一致时可做协同分区避免 Shuffle。
2. **用对算子**：聚合优先 `reduceByKey`/`aggregateByKey` 而不是 `groupByKey`，减少同一个 key 的 Shuffle 数据量。
3. **合理设置分区/并行度**：分区太少，Executor 核数用不满；分区太多，Task 调度、小文件和 Shuffle 桶的元数据开销变大。分区数决定每个 Stage 的 Task 数，可用 `repartition`/`coalesce` 调整（`coalesce` 不 Shuffle，用于减少分区；`repartition` 会 Shuffle，用于增加或打散分区）。
4. **缓存要克制**：只缓存被多行动/多轮迭代复用的 RDD；内存紧张选 `MEMORY_AND_DISK` 或序列化级别；用完 `unpersist`。
5. **数据倾斜**：某个 key 数据量远大于其他 key 时，对应 Task 成为长尾。常见处理：给热 key 加随机前缀先局部聚合再二次汇总、把热 key 拆开单独处理、广播小表避免按 key 分布（本质与 MapReduce 的倾斜处理相同）。
6. **避免把大数据拉回 Driver**：`collect()` 会把所有分区的数据汇聚到 Driver 内存，容易 OOM；大结果应 `saveAsTextFile` 写回存储，或先用 `take(n)` 采样查看。
7. **配置速查**：

| 配置项 | 默认/典型值 | 作用 |
| --- | --- | --- |
| `spark.default.parallelism` | 集群总核数（local 为 `local[N]` 的 N） | RDD 算子未指定分区数时的默认并行度 |
| `spark.sql.shuffle.partitions` | 200 | Spark SQL/DataFrame 的 Shuffle 分区数 |
| `spark.task.maxFailures` | 4 | 单个 Task 最大失败重试次数 |
| `spark.speculation` | false | 是否开启推测执行 |
| `spark.sql.autoBroadcastJoinThreshold` | 10 MB | 自动把小表广播做 Broadcast Hash Join 的阈值 |

## 生态系统与组件关系

Spark 核心之上是一套共享同一执行引擎的组件：

| 组件 | 作用 |
| --- | --- |
| Spark Core | RDD、依赖与 DAG 调度、内存管理、Shuffle、部署；其他组件的基础 |
| Spark SQL | 结构化数据与 SQL 查询；DataFrame/Dataset，Catalyst 优化器生成执行计划 |
| Spark Streaming | 微批流处理：把数据流切成小时间片，每片对应一个 DStream 批次作业 |
| Structured Streaming | 基于 Spark SQL 引擎的流处理，流批统一 API，把流看成持续追加的表 |
| MLlib | 分布式机器学习库：分类、回归、聚类、协同过滤等 |
| GraphX | 图计算 API，提供类似 Pregel 的图并行抽象 |

DataFrame/Dataset 是 RDD 之上的高层抽象：带 schema，可被 Catalyst 优化器重排与裁剪，但最终仍编译成 RDD 上的 DAG 执行。Spark Streaming 是微批而非逐事件处理，毫秒级延迟上限不如 Flink/Storm 这类原生流处理引擎。

与其他组件的关系：

- 与 [HDFS](/posts/big-data/hdfs/)：Spark 从 HDFS 读输入、把结果写回 HDFS；Shuffle 数据只写 Executor 本地磁盘，不写 HDFS。
- 与 [YARN](/posts/big-data/hadoop-yarn/)：YARN 负责集群资源分配，Driver 与 Executor 作为容器运行；Spark 自己的 DAGScheduler/TaskScheduler 负责应用内调度。
- 与 [MapReduce](/posts/big-data/mapreduce/)：替代其计算模型，不替代 HDFS/YARN；两者可在同一集群共存，Shuffle 机制可以对照阅读。
- 与 [HBase](/posts/big-data/hbase/)：HBase 数据存于 HDFS，可作为 Spark 的输入/输出数据源，用 Spark 做批量读写或分析。

:::tip

判断一个 Spark 作业是否高效，先看三件事：DAG 中有几个宽依赖（要 Shuffle 几次）、每个 Stage 有多少分区（Task 并行度）、哪些 RDD 被缓存并复用了。Spark 的“快”来自窄依赖流水线与缓存复用中间结果，而不是取消了落盘：宽依赖照样写本地磁盘，缓存不足也会溢写或重算。

:::
