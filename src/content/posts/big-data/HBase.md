---
title: HBase：面向列的分布式数据库
published: 2026-12-02
description: ''
image: ''
tags: []
category: '18-大数据'
order: 5
draft: false 
lang: ''
---

HBase 是受 Google BigTable 启发的分布式列族数据库，建立在 HDFS 之上，目标是同时提供海量存储与按行键的随机实时读写。HDFS 擅长一次写入、顺序读取的批处理，HBase 补上它缺少的随机访问能力。

## 为什么需要 HBase

HDFS 的问题不是容量，而是访问模式：

- 面向流式读取，随机点查需要扫描或定位大量数据；
- 不支持低延迟的随机写与行级更新；
- 没有表、行、列的概念，只有文件与块。

HBase 在 HDFS 上增加表模型、行键索引、Region 分区、内存缓存与 WAL，使单行读写达到毫秒到数十毫秒级，同时把数据可靠地落到 HDFS。

## 数据模型

HBase 的表是稀疏、多维、按行键排序的映射：

$$
\text{Table}:\quad
(\text{row key},\ \text{column family},\ \text{qualifier},\ \text{timestamp})
\longmapsto \text{value}.
$$

| 概念 | 含义 |
| --- | --- |
| 表 | 行的集合，按行键字典序排列 |
| 行键（row key） | 行的唯一标识，也是唯一的索引 |
| 列族（column family） | 创建表时定义，一组列的物理存储单元 |
| 列限定符（qualifier） | 列族内的具体列，可动态增加 |
| 单元格（cell） | 行键、列族、限定符、时间戳共同定位的值 |
| 时间戳 | 同一单元格的多个版本按时间排序 |

例如：

| RowKey | info:name | info:age | score:math |
| --- | --- | --- | --- |
| user001 | Alice | 20 | 90 |
| user002 | Bob | 21 | — |

空单元格不占存储，这就是“稀疏”。列可以随时增加，不需要提前定义完整表结构；但列族必须在建表时声明，因为列族决定物理存储文件的分组。

“面向列”指的是按列族存储，不等同于分析型数据库的列式存储（如 Parquet）。HBase 是**宽表**模型：一行可以有大量列，查询通常按行键取整行或连续范围，而不是对单列做全表聚合。

### 行键设计

行键按字典序排序，相邻行键的数据会落在同一个 Region，因此行键设计直接决定读写是否均匀：

- 单调递增的行键（如时间戳）会让写入集中到最后一个 Region，形成**热点**；
- 常见对策是加盐（前缀哈希）、反转时间戳、预分区（pre-splitting）；
- 需要按时间范围扫描时，可以用 `盐值 + 时间戳` 或 `时间戳反转` 在分布与范围查询之间折中。

行键是 HBase 里最重要的“模式设计”，因为它同时是索引、分区键和排序键。

## 体系结构

| 组件 | 职责 |
| --- | --- |
| HMaster | 管理表与 Region 的元数据、分配 Region、负载均衡；不在常规读写数据路径上 |
| RegionServer | 管理一个或多个 Region，处理客户端读写，维护 MemStore、BlockCache 与 WAL |
| ZooKeeper | 协调与选主，保存集群状态与 `hbase:meta` 的位置 |
| HDFS | 存储 WAL 与 HFile，提供副本与容错 |

一张表按行键范围水平切分成多个 **Region**，每个 Region 由一个 RegionServer 负责。Region 增大到阈值后分裂成两个，分裂很快，因为子 Region 仍引用原文件，真正的数据整理在后续合并（compaction）中完成。客户端先通过 ZooKeeper 找到 `hbase:meta` 表，再从中查到目标 Region 的位置，之后直接与 RegionServer 通信并缓存位置。

HMaster 不参与每次读写，所以 Master 短暂不可用通常不影响已有数据的读写，但会影响建表、改表、Region 分配等管理操作。

## 写路径

1. 客户端定位目标 RegionServer，发送 `Put`；
2. RegionServer 先追加 **WAL（Write-Ahead Log）**，保证崩溃后可恢复；
3. 数据写入内存中的 **MemStore**，按行键排序；
4. 返回写入成功；
5. MemStore 达到阈值后刷写成 **HFile**（StoreFile），存到 HDFS；
6. 多个 HFile 通过**合并（compaction）**整理，减少文件数并清理已删除数据。

WAL 是持久性保障：RegionServer 崩溃后，新的服务实例可以重放 WAL 恢复尚未刷盘的数据。MemStore 提供写入缓冲与排序，使落盘文件本身有序，便于后续范围扫描。

## 读路径

1. 客户端定位 RegionServer，发送 `Get` 或 `Scan`；
2. RegionServer 先查 MemStore（最新写入），再查 BlockCache 与 HFile；
3. 多个来源的数据按时间戳合并，返回所需版本；
4. Bloom Filter 可以跳过肯定不包含目标行键的 HFile，减少磁盘读取；
5. 结果返回客户端。

读操作可能同时访问内存与多个 HFile，因此读性能受缓存命中率、HFile 数量与合并策略影响。频繁的小写入会产生大量小 HFile，读放大与合并开销都会上升。

## 与关系数据库的对比

| 维度 | 关系数据库 | HBase |
| --- | --- | --- |
| 模式 | 建表时定义完整表结构 | 只定义列族，列可动态增加 |
| 索引 | 可建多个二级索引 | 只有行键索引 |
| 事务 | 支持跨行 ACID 事务 | 单行原子，无跨行事务 |
| 查询 | SQL，支持 join、聚合 | Get/Put/Scan/Filter，无 join |
| 扩展 | 纵向扩展为主，分库分表复杂 | 按 Region 水平扩展 |
| 数据类型 | 强类型 | 字节数组，由客户端解释 |
| 适用负载 | 事务型、复杂查询 | 海量稀疏数据、按行键随机读写 |

HBase 不是“更快的 MySQL”。它牺牲了二级索引、join 与跨行事务，换来水平扩展与稀疏宽表的随机访问能力。需要 SQL 与复杂分析时，通常用 Hive、Spark 或 Phoenix 之类的上层工具，而不是直接在 HBase 上做多表关联。

## CAP 与一致性

HBase 通常被归为 **CP** 系统：单行读写具有强一致性，Region 在故障切换期间可能短暂不可用，优先保证一致而不是始终可写。CAP 的三个维度、CP/AP 取舍与 BASE 的关系见 [一致性模型与复制](/posts/computer-systems/repilcation-consistency/#cap-与-base)，这里不重复。

## 使用场景与局限

适合：

- 海量稀疏数据，按行键或行键范围随机读写；
- 用户画像、消息、日志、时序数据等需要水平扩展的在线表；
- 需要与 HDFS、MapReduce 集成的场景：HFile 存在 HDFS 上，可用 MapReduce 做批量导入导出与全表扫描。

不适合：

- 复杂 SQL、join、多表聚合；
- 跨行强事务与二级索引密集的查询；
- 小规模数据：单机关系数据库更简单、更便宜；
- 需要频繁修改表结构与列族的场景。

HBase 的性能高度依赖行键设计与集群调优：热点、Region 过大或过小、HFile 过多、 compaction 策略不当，都会让“随机读写很快”变成“随机读写很慢”。

:::tip

HBase 的索引只有行键，所以查询模式必须在设计行键时就想清楚：按什么维度查、范围扫描是否均匀、写入是否会热点。不要先建表再问“怎么按另一个字段查”——那通常意味着要换行键设计或引入二级索引组件。

:::
