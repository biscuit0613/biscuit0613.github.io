---
title: YARN：Hadoop 2.0 的资源管理与调度
published: 2026-12-02
description: ''
image: ''
tags: []
category: '18-大数据'
order: 4
draft: false 
lang: ''
---

YARN（Yet Another Resource Negotiator）把 Hadoop 1.0 中 JobTracker 的职责拆成“集群资源管理”和“单个作业管理”两部分。它让 MapReduce 不再是集群上唯一的计算框架，[Spark](/posts/big-data/spark/)、Tez、Flink 等都可以共享同一个集群。

## Hadoop 1.0 的问题

Hadoop 1.0 的 JobTracker 同时负责：

- 管理集群资源（哪些节点有空闲 slot）；
- 调度作业与任务；
- 监控任务进度与容错。

这带来几个结构性限制：

- **单点瓶颈**：JobTracker 是全局单点，集群规模与并发作业数受限于它；
- **资源划分僵硬**：TaskTracker 的 slot 固定划分为 Map slot 与 Reduce slot，Map 任务空闲时不能使用 Reduce slot；
- **只支持 MapReduce**：其他计算框架无法直接复用这套资源管理；
- **故障恢复差**：JobTracker 崩溃会影响整个集群。

YARN 把资源管理抽象成通用层，作业自己的调度逻辑交给每个应用独立的 ApplicationMaster。

## 体系结构

| 组件 | 职责 |
| --- | --- |
| ResourceManager（RM） | 全局资源管理：调度器分配容器，ApplicationsManager 管理应用生命周期 |
| NodeManager（NM） | 每个节点上的代理：管理本节点容器、监控资源与健康状态、向 RM 心跳 |
| ApplicationMaster（AM） | 每个应用一个：向 RM 申请资源，与 NM 协作启动任务，监控与容错 |
| Container | 资源分配单位：一组 CPU 核数与内存，任务运行在其中 |
| Client | 提交应用、查询状态、获取结果 |

一个应用从提交到结束：

1. Client 向 ResourceManager 提交应用，包含 ApplicationMaster 程序、启动命令与配置；
2. RM 的 ApplicationsManager 分配一个容器，在某个 NodeManager 上启动 AM；
3. AM 向 RM 注册，并根据作业需要申请容器；
4. 调度器按队列策略在满足条件的节点上分配容器，AM 通知对应 NodeManager 启动任务；
5. AM 监控任务进度，失败时重试或重新申请资源；
6. 应用完成，AM 向 RM 注销，RM 清理容器与状态。

资源申请可以带有**本地性偏好**：优先节点本地，其次同机架，最后跨机架。调度器可能为了等待本地资源而延迟分配（delay scheduling），因为跨网络搬运数据的代价通常高于多等一会。

## 调度器

YARN 的调度器是可插拔组件，常见三种：

| 调度器 | 分配原则 | 优点 | 局限 |
| --- | --- | --- | --- |
| FIFO | 按提交顺序，先到先得 | 实现最简单 | 大作业阻塞后面的小作业（队头阻塞） |
| Capacity | 预先划分多个队列，每队列有保证容量，空闲资源可弹性借用 | 多租户、可预测 | 配置复杂，队列内仍可能排队 |
| Fair | 按权重动态平分资源，运行中的作业公平分享 | 小作业响应快、多用户友好 | 需要权重与抢占策略调优 |

Capacity Scheduler 的“容量保证”指每个队列至少能拿到配置比例的资源；当其他队列空闲时，它可以借用超出比例的资源，但资源紧张时要归还。Fair Scheduler 追求运行中作业的资源份额接近权重比例，必要时通过抢占回收容器。

## 资源模型

YARN 用容器描述资源：内存与虚拟核数（vcore）是基本维度，可扩展 GPU、磁盘等。相比 1.0 的固定 slot：

- 资源是动态申请的，Map 与 Reduce 不再绑定固定槽位；
- 不同框架可以声明不同的资源需求；
- 一个节点可以同时运行多个应用、多个大小的容器。

调度器只负责“给哪个应用、在哪个节点、分配多少资源”，不关心容器里跑的是 Map、Spark stage 还是其他进程。任务内部的并行度、数据分区与执行计划由各框架自己的 AM 管理。

## 容错

- **NodeManager 失效**：RM 通过心跳超时发现，标记节点失效，其上的容器被视为丢失；AM 会重新申请资源并重跑任务。
- **ApplicationMaster 失效**：RM 重新启动 AM（新的应用尝试）；已经完成的任务结果若已提交可复用，未提交的需要重跑。
- **ResourceManager 失效**：通过 Active/Standby HA 与 ZooKeeper 切换；配合状态存储恢复应用与队列状态。
- **任务失败**：由 AM 负责重试与黑名单；多次失败的节点会被避开。

YARN 的容错边界是“至少让应用最终完成”，不保证任务状态不重复执行。因此任务逻辑要能承受重试，输出提交要具备幂等性或由框架保证原子提交。

## 与 Hadoop 1.0 的对比

| 维度 | Hadoop 1.0 | Hadoop 2.0（YARN） |
| --- | --- | --- |
| 资源管理 | JobTracker 统一负责 | ResourceManager + NodeManager |
| 作业管理 | JobTracker 调度所有任务 | 每个应用一个 ApplicationMaster |
| 资源单位 | 固定 Map/Reduce slot | 动态容器（内存 + vCPU） |
| 支持框架 | 仅 MapReduce | MapReduce、Spark、Tez、Flink 等 |
| 单点问题 | JobTracker 单点 | RM HA + AM 独立 |

Hadoop 2.0 同时引入 [HDFS HA 与 Federation](/posts/big-data/hdfs/)，分别解决 NameNode 单点与命名空间扩展问题；YARN 解决的是计算资源层的扩展与多框架共享。两者配合，才构成完整的 Hadoop 2.0 架构。

## 局限

- YARN 面向批处理与离线作业设计，调度延迟通常在秒级，不适合毫秒级服务调用；
- 它不是通用的容器编排平台，服务发现、滚动升级、网络模型等能力不如 Kubernetes；
- 多队列、抢占、标签调度等配置复杂，需要结合业务优先级设计；
- 资源碎片化与长尾任务仍会影响集群利用率，需要监控与调优。

对使用者的直接含义是：提交 MapReduce 或 Spark 作业时，真正决定“能不能跑、跑多快”的往往是队列容量、容器大小与本地性，而不只是代码本身。

:::tip

YARN 把“资源”和“应用逻辑”解耦：ResourceManager 只管资源，ApplicationMaster 管自己的作业。排查作业卡住时，先看队列资源与容器分配，再看 AM 日志与任务本地性；不要把所有问题都归因于计算框架。

:::
