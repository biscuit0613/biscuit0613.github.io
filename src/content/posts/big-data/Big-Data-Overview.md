---
title: 大数据技术：从数据特征到 Hadoop 生态
published: 2026-12-02
description: ''
image: ''
tags: []
category: '18-大数据'
order: 1
draft: false 
lang: ''
---
## 数据特征：5V

| 维度 | 含义 | 对系统的要求 |
| --- | --- | --- |
| Volume 数据量大 | 数据规模超过单机存储与内存 | 横向扩展、分块存储 |
| Velocity 速度 | 数据持续高速到达，要求低延迟处理 | 流式管道、增量计算 |
| Variety 多样性 | 结构化表格、半结构化日志、非结构化文本与图像 | 弱模式存储、多种计算模型 |
| Veracity 真实性 | 噪声、缺失、重复与不一致普遍存在 | 清洗、抽样、质量校验 |
| Value 价值 | 单位数据价值密度低，需要聚合与建模提炼 | 分析、降维、可视化 |

“大”是相对于单机能力而言的，不是固定的 TB 数。一个算法复杂度高、特征维度大的中等数据集，同样可能需要分布式计算；反之，抽样后的小数据集在单机上就能分析。判断是否需要大数据栈，要看数据规模、增长速度和时延要求，而不是只看口号。

## 从纵向扩展到横向扩展

传统数据库靠**纵向扩展（scale-up）**：换更强的 CPU、更大的内存和磁盘。成本增长快，且有物理上限。大数据系统转向**横向扩展（scale-out）**：用大量普通机器组成集群，通过软件把数据与计算分散开。

这带来三个设计前提：

- **共享 nothing 架构**：每个节点有自己的 CPU、内存与磁盘，节点间只通过网络通信；没有共享磁盘或共享内存这个瓶颈。
- **故障是常态**：节点多、硬件普通，磁盘损坏、进程崩溃、网络抖动都会发生。系统必须默认故障会发生，靠副本、心跳与任务重试维持可用。
- **计算向数据靠拢**：把程序送到数据所在的节点执行，而不是把海量数据搬到计算节点；跨网络搬运数据是主要开销之一。

## 处理流程与计算模式

一条完整的大数据链路通常分为：

| 层次 | 任务 | 典型组件 |
| --- | --- | --- |
| 数据采集 | 从数据库、日志、传感器接入数据 | Flume、Sqoop、Kafka |
| 数据存储 | 可靠地存放海量文件与表 | HDFS、HBase |
| 资源管理 | 在集群上分配 CPU 与内存 | YARN |
| 计算 | 批处理、流处理、图计算 | MapReduce、Spark、Flink |
| 分析 | 统计、机器学习、SQL 查询 | Hive、Spark MLlib |
| 可视化 | 把结果映射成图形 | ECharts、D3、Tableau |

计算模式按数据到达方式区分：

- **批处理**：先存后算，一次处理一批历史数据，吞吐高、延迟通常在分钟到小时级；MapReduce、Spark 是代表。
- **流处理**：数据持续到达，按窗口增量计算，延迟可到毫秒或秒级；Kafka、Flink 是代表。
- **图计算**：把数据看成顶点与边，反复做消息传递或迭代；适合社交网络、路径与连通性分析。

本文系列聚焦批处理栈（HDFS、MapReduce、YARN、Spark、HBase），流处理与图计算只建立边界概念。

## Hadoop 生态

Hadoop 2.0 的核心是 HDFS、YARN 与 MapReduce，外围组件各自补一块能力：

| 组件 | 作用 | 本系列 |
| --- | --- | --- |
| HDFS | 分布式文件系统，存海量文件与块副本 | [HDFS](/posts/big-data/hdfs/) |
| MapReduce | 批处理编程模型与执行框架 | [MapReduce](/posts/big-data/mapreduce/) |
| YARN | 集群资源管理与调度 | [YARN](/posts/big-data/hadoop-yarn/) |
| HBase | 建立在 HDFS 上的列族数据库，支持随机读写 | [HBase](/posts/big-data/hbase/) |
| NoSQL | 非关系型数据库家族与 CAP/BASE | [NoSQL](/posts/big-data/nosql/) |
| Hive | 把 SQL 翻译成分布式作业 | 不单独展开 |
| Pig | 用脚本描述数据流，自动转成 MapReduce | 不单独展开 |
| Spark | 基于内存与 DAG 的分布式计算框架 | [Spark](/posts/big-data/spark/) |
| ZooKeeper | 分布式协调、选主与元数据通知 | 不单独展开 |
| Kafka | 分布式发布订阅消息系统 | 不单独展开 |

HDFS 负责“文件怎么放”，MapReduce 负责“批任务怎么算”，YARN 负责“集群资源怎么分”，Spark 负责“多步依赖如何组织成 DAG 并复用中间结果”，HBase 负责“记录怎么随机查”。它们不是互相替代的关系：同一份数据可以以文件形式放在 HDFS，也可以由 HBase 提供按行键的随机访问，还可以被 MapReduce 或 Spark 批量处理。

## 数据并行、Shuffle 与容错

大数据计算的基本单位是**分片**：把输入切成许多块，每块交给一个任务，多个任务在不同节点上并行执行同一个函数。这叫数据并行。

并行计算里最贵的边界是 **Shuffle**：把中间结果按 key 重新分发到不同节点，保证同一个 key 的所有值落到同一个 reducer。它涉及磁盘溢写、排序、网络传输与归并，往往是作业耗时的主体。优化大数据作业，很多时候是在减少 Shuffle 的数据量或避免不必要的 Shuffle。

容错靠两层机制：

- **存储层**：HDFS 用多副本保证块不丢；一个副本损坏，可以从其他副本恢复。
- **计算层**：任务失败后重新执行；MapReduce 与 YARN 通过心跳检测失效任务，并在其他节点重跑。

节点很多时还会出现**慢节点（straggler）**：大部分任务完成，少数节点因磁盘、网络或负载问题拖慢整个作业。系统会用推测执行（speculative execution）在别的节点上并行跑一份副本，先完成的采用。

## 分析层：算法没有变，执行方式变了

大数据分析用到的分类、聚类、降维、抽样与清洗，数学定义与单机机器学习相同，区别在分布式执行：

- 线性代数运算要拆成块矩阵运算，减少跨节点通信；
- 迭代算法（如 K-Means、梯度提升）需要多轮作业，调度与中间结果缓存的开销变大；
- 数据太大时先用抽样、草图或近似算法降低规模，再精确计算。

各主题的规范文章：

- 任务与数据划分：[机器学习概述](/posts/machine-learning/ml-overview/)
- 抽样：[数据抽样](/posts/machine-learning/data-sampling/)
- 清洗：[数据清洗：缺失、重复与异常](/posts/machine-learning/data-cleaning/)
- 缩放：[特征缩放：标准化、归一化与稳健缩放](/posts/machine-learning/feature-scaling/)
- 分类、聚类与降维：[聚类基础](/posts/machine-learning/cluster/)、[降维总览](/posts/machine-learning/dimreduction/)


## 文章地图

| 文章 | 回答的问题 |
| --- | --- |
| [HDFS](/posts/big-data/hdfs/) | 海量文件如何分块、复制与读写？ |
| [MapReduce](/posts/big-data/mapreduce/) | 批处理如何拆分、Shuffle 与容错？ |
| [YARN](/posts/big-data/hadoop-yarn/) | 集群资源如何分配给不同应用？ |
| [Spark](/posts/big-data/spark/) | RDD、DAG 与 Stage 如何组织内存计算与容错？ |
| [HBase](/posts/big-data/hbase/) | 如何在 HDFS 上做按行键的随机读写？ |
| [NoSQL](/posts/big-data/nosql/) | 非关系型数据库如何分类，CAP/BASE 怎么取舍？ |


:::tip

大数据系统把故障当作常态：副本、心跳、重试与推测执行不是可选项。分析大数据时先判断“是否真的需要分布式”，抽样与单机算法往往能解决大部分中等规模问题；需要分布式时，优先减少 Shuffle 与跨节点数据搬运。

:::
