---
title: HDFS：块、副本与读写流程
published: 2026-12-02
description: ''
image: ''
tags: []
category: '18-大数据'
order: 2
draft: false 
lang: ''
---

HDFS（Hadoop Distributed File System）是运行在普通机器集群上的分布式文件系统。它不是 POSIX 文件系统的替代品，而是为“超大文件、顺序读、一次写入多次读取”的批处理场景设计的存储底座。

## 设计前提与适用边界

HDFS 的假设直接决定了它的能力与局限：

- **硬件故障是常态**：节点多、磁盘普通，系统必须自动检测故障并恢复副本。
- **文件大、数量相对少**：适合 GB 到 TB 级的大文件，不适合海量小文件。
- **流式读取**：一次扫描大段数据，追求吞吐量，而不是毫秒级随机访问。
- **一次写入、多次读取**：文件写入后主要被顺序读取；随机修改不是它的强项。
- **计算向数据靠拢**：把计算任务调度到数据所在节点，减少网络传输。

因此 HDFS 不适合低延迟查询、大量随机写、频繁修改文件，也不适合直接当数据库使用。需要按行键随机读写时，通常在其上再建 HBase 之类的系统。

## 体系结构

| 角色 | 职责 |
| --- | --- |
| Client | 切分文件、发起读写、与 NameNode 和 DataNode 通信 |
| NameNode | 管理命名空间与元数据：目录树、文件到块的映射、块到 DataNode 的映射 |
| DataNode | 存储实际的数据块，响应读写请求，定期上报块列表 |
| SecondaryNameNode | 定期合并 FsImage 与 EditLog，**不是**热备 NameNode |

NameNode 的元数据由磁盘上的 FsImage（某一时刻的命名空间快照）和 EditLog（之后的修改日志）组成，启动时合并；内存中保存文件、块与副本位置的映射。SecondaryNameNode 只做检查点合并，不能接管失效的 NameNode。

Hadoop 2.0 用两项机制补上单点与扩展性问题：

- **HA（High Availability）**：部署 Active/Standby 两个 NameNode，通过 JournalNode 共享 EditLog，配合 ZooKeeper 做故障切换；Standby 可以快速接管。
- **Federation**：多个相互独立的 NameNode 分别管理不同的命名空间（块池），把命名空间水平拆分；它解决扩展性，但不解决单个 NameNode 的故障，仍需与 HA 配合。

## 块与副本

HDFS 把文件切成固定大小的**块（block）**，Hadoop 2.x 默认 $128\,\mathrm{MB}$，可配置。块带来两个好处：

- 文件大小不再受单块磁盘容量限制；
- 块是容错与调度的单位，副本按块复制，任务按块就近读取。

每个块默认保存 $r=3$ 个副本。机架感知的放置策略通常是：第一个副本放在客户端所在节点（客户端在集群外时随机选），第二个放在不同机架的节点，第三个放在与第二个同机架的另一节点；更多副本再分散。这样既能容忍节点故障，也能容忍整个机架故障。

原始容量为 $C_{\text{raw}}$ 时，三副本的可用容量约为

$$
C_{\text{usable}}\approx\frac{C_{\text{raw}}}{r}.
$$

若单个副本独立损坏的概率为 $p$，一个块的全部 $r$ 个副本都损坏的概率是 $p^r$，随 $r$ 指数下降；但真实故障可能相关（同一机架断电、同一批磁盘缺陷），独立假设只能作为数量级直觉。

DataNode 失效后，NameNode 会发现某些块副本数不足，并在其他节点重新复制，恢复到目标副本数；副本因子也可以按文件调整。

## 读流程

1. Client 调用 `open`，向 NameNode 请求文件开头若干块的位置；
2. NameNode 返回每个块所在的 DataNode 列表，并按网络距离排序；
3. Client 选择最近的副本，建立输入流顺序读取；
4. 读取时校验数据块与校验和；若发现损坏，向 NameNode 报告坏块并改用其他副本；
5. 当前块读完，再请求下一批块的位置。

读操作不经过 NameNode 传输数据，NameNode 只提供“块在哪里”的元数据，实际数据由 Client 与 DataNode 直接传输，因此 NameNode 不会成为数据带宽瓶颈。

## 写流程

1. Client 向 NameNode 请求创建文件；NameNode 检查权限与文件是否已存在，返回第一个块的副本放置位置；
2. Client 把数据切成 packet，写入第一个 DataNode；
3. 第一个 DataNode 把 packet 转发给第二个，第二个再转发给第三个，形成**写管道**；
4. 管道逐级返回 ACK，Client 收到确认后继续写下一个 packet；
5. 一个块写完，NameNode 分配下一个块的放置位置，重复上述过程；
6. 全部写完，Client 关闭文件，NameNode 提交元数据。

管道中某个 DataNode 失败时，Client 会重建管道，绕过故障节点继续写，并由 NameNode 后续补足副本。HDFS 的写入是“一次写入、追加为主”，不支持在文件中间任意位置随机修改；需要随机读写时，应在 HDFS 之上使用 HBase 等系统。

## 容错与一致性

- **心跳**：DataNode 定期向 NameNode 发送心跳；多次超时未收到，NameNode 将其标记为失效，并触发副本补充。
- **块报告**：DataNode 定期上报自己持有的块列表，NameNode 据此维护块位置映射。
- **校验和**：数据块与校验和一起存储；读取时校验，损坏副本会被标记并从其他副本恢复。
- **NameNode HA**：Active/Standby 切换避免元数据单点；Federation 拆分命名空间，二者解决不同问题。

HDFS 不提供 POSIX 那样的强一致随机访问语义：文件在关闭（或显式 `hflush`/`hsync`）后才对读者可见，写入期间其他客户端看到的内容可能不完整；同一文件通常只有一个写者。它保证的是副本最终恢复到目标数量，而不是任意时刻所有副本字节完全一致。

## 常用命令

| 目的 | 命令 |
| --- | --- |
| 上传本地文件 | `hdfs dfs -put local.txt /data/` |
| 下载文件 | `hdfs dfs -get /data/file.txt .` |
| 查看目录 | `hdfs dfs -ls /data` |
| 查看内容 | `hdfs dfs -cat /data/file.txt` |
| 创建目录 | `hdfs dfs -mkdir -p /data/input` |
| 调整副本数 | `hdfs dfs -setrep -w 3 /data/file.txt` |
| 查看容量 | `hdfs dfs -df -h` |

这些命令只是客户端接口，实际读写仍走上面的 NameNode/DataNode 流程。

## 局限

- **海量小文件**：每个文件、每个块、每个目录都占用 NameNode 内存；小文件还会让 MapReduce 产生大量小分片与任务。常见对策是合并成大文件（如 SequenceFile、Parquet）或使用专门的存储格式。
- **随机写与低延迟**：不支持任意位置修改，读写延迟高于本地磁盘或内存数据库。
- **不适合事务与复杂查询**：HDFS 只是文件系统，没有表、索引、事务；这些能力由 HBase、Hive 等上层系统提供。
- **元数据仍是瓶颈**：Federation 能拆分命名空间，但单个 NameNode 管理的对象数量仍有上限。

HDFS 是批处理栈的地基：MapReduce 的输入分片直接对应 HDFS 块，HBase 的 HFile 与 WAL 也存放在 HDFS 上。理解块、副本与读写路径，是理解上层系统性能与容错的前提。

后续阅读：[MapReduce](/posts/big-data/mapreduce/) 看计算如何靠近数据，[YARN](/posts/big-data/hadoop-yarn/) 看集群资源如何分配，[HBase](/posts/big-data/hbase/) 看如何在 HDFS 上实现随机读写。

:::tip

HDFS 的副本不是“备份到另一套系统”，而是同一文件在集群内的多个在线副本；副本因子提高会线性增加存储开销。设计文件格式时优先考虑大文件与顺序读，避免把大量小文件直接堆进 HDFS。

:::
