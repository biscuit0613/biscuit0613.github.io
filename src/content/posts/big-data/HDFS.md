---
title: HDFS：Block、副本与读写流程
published: 2026-12-02
description: ''
image: ''
tags: []
category: '18-大数据'
order: 2
draft: false 
lang: ''
---

HDFS（Hadoop Distributed File System）是运行在普通机器集群上的分布式文件系统。它开源实现了 GFS 的设计思想，不是 POSIX 文件系统的替代品，而是为“超大文件、顺序读、一次写入多次读取”的批处理场景构建的存储底座。

## 设计前提与目标

### 核心假设：硬件故障是常态

- 集群由大量廉价机器组成，节点宕机、磁盘损坏、网络中断都被视为**常态**，而不是异常。
- HDFS 用软件机制抵消硬件不可靠：多副本、心跳、校验和、自动补齐副本。
- 因此它优先保证数据完整性与吞吐量，而不是单次访问的低延迟。

### 五个设计目标

| 目标 | 含义 |
| --- | --- |
| 兼容廉价硬件 | 能快速检测硬件故障并自动恢复：持续监视、错误检查、容错处理、自动恢复 |
| 流数据读写 | 面向批量处理，追求高吞吐率；放松 POSIX 约束，以流式方式访问文件 |
| 大数据集 | 支持 GB 到 TB 级文件，以及千万级文件规模 |
| 简单文件模型 | “一次写入、多次读取”，文件写完关闭后只能读取 |
| 跨平台可移植 | Java 实现，任何支持 JVM 的机器都可以部署运行 |

### 主要局限

- **不适合低延迟随机访问**：高吞吐换来了较高延迟；毫秒级随机读写的场景更适合 HBase。
- **无法高效存储海量小文件**：NameNode 元数据常驻内存，小文件还会导致大量小 Map 任务与跨节点跳转。
- **不支持多用户写入及任意修改**：同一时刻只允许一个写者；只允许追加（append），不能在文件中间随机覆盖。
- **NameNode 的规模与单点约束**：命名空间对象数量受内存限制(Hadoop 2用 Federation 缓解)；单 NameNode 有单点故障风险（Hadoop 2 用 HA 缓解）。
- **不是数据库**：没有表、索引、事务等概念，这些能力由 HBase、Hive 等上层系统提供。
- 其他：安全性较弱；不支持硬连接/软链接。

为什么小文件是问题

- **元数据内存开销**：每个文件、目录、Block在 NameNode 元数据中约占用 150 B；1000 万个各占 1 个Block的文件对应约 $2\times10^7$ 个元数据对象，至少消耗约 3 GB 内存。
- **计算任务开销**：MapReduce 通常按Block/分片启动 Map 任务；大量小文件会产生海量小任务，进程管理开销大。
- **访问开销**：读取大量小文件需要不断在不同 DataNode 之间跳转，速度远低于顺序读取几个大文件。
- **常见对策**：合并为大文件或容器格式（SequenceFile、Parquet、HAR 等）；需要按对象随机存取时使用 HBase；不要把海量小文件直接堆进 HDFS。

### 适用场景速查

| 场景 | 适合度 | 原因 |
| --- | --- | --- |
| 离线批处理、日志归档、ETL | 适合 | 顺序读取、高吞吐、多副本容错 |
| GB~TB 级大文件 | 适合 | 大Block切分，元数据条目少 |
| 毫秒级随机点查 | 不适合 | 延迟高，交由 HBase 等系统 |
| 海量小文件 | 不适合 | NameNode 内存与任务数双重放大 |
| 多写者并发写、文件中间修改 | 不支持 | 单写者、追加写模型 |
| 事务与复杂 SQL 查询 | 不适合 | HDFS 只是存储层，计算与表语义在上层 |

## 体系结构

### 角色分工

HDFS 采用 Master/Slave 结构：一个 NameNode 加多个 DataNode，整个集群只有一个命名空间。

Client（客户端）  

1. 切分文件、发起读写请求;  
2. 先向 NameNode 询问“Block在哪里”，再 **直接** 与 DataNode 传输数据；
3. 严格来说不属于 HDFS 本身，通过 Shell 或 Java API 使用 HDFS

NameNode（主节点）

1. 管理命名空间与元数据：目录树、权限、文件到Block的映射、Block到 DataNode 的映射；
2. 协调副本放置与恢复；
3. **不参与实际数据流**：NameNode 只返回“Block → DataNode 列表”，数据字节由 Client 与 DataNode 直接传输。

DataNode（从节点）

1. 存储实际的数据Block；
2. 响应客户端读写请求；
3. 周期向 NameNode 发送心跳和Block列表，未按时发送心跳的节点会被标记为失效，不再分配 I/O。；
4. 执行Block的创建、删除、复制

SecondaryNameNode

1. 定期合并 FsImage 与 EditLog 的检查点助手；
2. **不是**热备 NameNode，不能自动接管故障

### 单 NameNode 的收益与代价

只设一个 NameNode 是有意为之的取舍：

- **收益**：大幅简化系统结构；数据不会脱离 NameNode 的控制；用户数据永远不经过 NameNode，减轻中心服务器负担、方便管理；多个 DataNode 可并发传输数据。
- **局限**：
  1. 命名空间受 NameNode 内存限制，文件与Block的对象数量有上限；
  2. 整体吞吐受单个 NameNode 的元数据请求处理能力限制；
  3. 只有一个命名空间，不同应用/租户之间隔离性差；
  4. 单点故障：这个唯一的 NameNode 失效会导致整个集群不可用。

### Hadoop 2 的演进：HA 与 Federation

| 机制 | 解决的问题 | 核心做法 |
| --- | --- | --- |
| HDFS HA | 单 NameNode 单点故障 | 部署 Active/Standby 两个 NameNode；二者通过共享编辑日志（QJM/JournalNode，或 NFS）同步元数据；DataNode 同时向两个 NameNode 发心跳与Block汇报；ZooKeeper/ZKFC 负责故障检测与自动切换，防止“脑裂” |
| HDFS Federation | 单命名空间无法水平扩展、隔离性差 | 多个相互独立的 NameNode 分别管理各自的命名空间与Block池（Block Pool），共享底层 DataNode；DataNode 向所有 NameNode 注册并汇报；客户端通过挂载表访问多个命名空间 |

- HA 解决的是**可用性**问题，不解决单命名空间的内存上限与隔离问题。
- Federation 解决的是**命名空间扩展性与隔离**问题，但每个 NameNode 自己仍需 HA 保护。
- SecondaryNameNode 与 HA 中的 Standby NameNode 不是一回事：前者只做检查点合并，后者保存同步的元数据并可热切换。

## HDFS Block 与副本

### 默认值与切分示例

- HDFS 把文件切分成固定大小的**逻辑Block**：Hadoop 1.x 默认 $64\,\mathrm{MB}$，Hadoop 2.x/3.x 默认 $128\,\mathrm{MB}$，可通过 `dfs.blocksize` 按文件/集群配置。
- Block数由文件大小与Block大小决定：

$$
n_{\text{block}}=\left\lceil\frac{\text{file size}}{\text{block size}}\right\rceil .
$$

:::tip
若文件只有 $1\,\mathrm{KB}$：它只占 1 个Block，每个副本在磁盘上实际只占 $1\,\mathrm{KB}$，**不会占满** $128\,\mathrm{MB}$；但 NameNode 仍要为这个文件、这个Block分别维护一条元数据，所以小文件的真正代价在元数据与计算任务数，而不是磁盘空间被撑满。
:::

### 为什么Block要这么大

- **减少寻址与建连开销**：Block足够大时，一次传输的时间远大于寻址/握手时间，吞吐率由磁盘带宽和网络带宽决定，适合大文件的顺序读。
- **减少 NameNode 元数据量**：同样大小的文件，Block越大，Block数越少，元数据条目越少。
- **简化存储管理**：Block大小固定，便于计算位置、校验与备份。
- **贴合 MapReduce**：输入分片通常与Block对齐，一个Block/分片对应一个 Map 任务，便于调度与数据本地性。
- **Block过大的代价**：Block数变少 → Map 任务数变少，并行度下降；单个任务失败时需要重算的数据量也更大。

### HDFS Block与普通文件系统Block

| 对比项 | 普通文件系统Block | HDFS Block |
| --- | --- | --- |
| 典型大小 | 约 4 KB | 教材 64 MB / 新版本默认 128 MB |
| 所属层次 | 单机磁盘文件系统的物理/逻辑Block | 分布式文件系统的逻辑存储单位 |
| 分布范围 | 位于单Block磁盘内 | 存放在多个 DataNode 上，每Block有多个副本 |
| 小于Block的文件 | 按Block分配，通常有内部碎片 | 每个副本也只占实际大小，但元数据仍按文件与Block记录 |

HDFS Block是**逻辑**存储单位：它不要求物理磁盘空间连续，也不要求每个Block占满所在磁盘的物理Block；在 DataNode 本地，它表现为本地文件系统中的一个普通文件。

### Block在 DataNode 上如何存放

每个 DataNode 有自己的数据目录（`dfs.datanode.data.dir`）。一个副本在本地由 **数据文件(blk_{id}_{gen stamp}) + 元数据文件(.meta)** 组成：

| 本地文件 | 内容 |
| --- | --- |
| `blk_1001` | Block的数据部分；对应上面 300 MB 文件的第一Block，数据量 128 MB（最后一Block只有 44 MB）；由本地文件系统再切成磁盘Block存放 |
| `blk_1001_7.meta` | Block的校验和与元数据：通常每 512 B 数据生成一个 CRC32 校验值，另含Block长度、生成戳（Generation Stamp，示例为 7）等 |

- **生成戳(gen stamp)** 用来区分同一Block的不同版本：节点失效又恢复后，DataNode 上的旧副本可能已经过期，NameNode 通过Block报告和生成戳识别并清理过期副本，避免误当作当前副本。
- DataNode 启动后和运行期间向 NameNode 发送**Block报告**（Block Report），上报自己持有的Block ID、长度与生成戳；NameNode 据此建立/更新内存中的“Block → DataNode”映射。
- DataNode 后台还会周期性运行Block扫描器（Block Scanner）校验本地Block的校验和，以便在客户端读取之前发现坏盘。

### 副本放置与机架感知

一个机架通常放置 8~64 个节点；同机架内节点通过同一级交换机互连，带宽更大；跨机架通信需要经过上级交换机/路由器。

默认 $r=3$ 个副本的**机架感知放置策略**：

1. 第 1 个副本放在客户端所在节点；若客户端在集群外，则选择一个磁盘较空闲、CPU 不太忙的 DataNode；
2. 第 2 个副本放在与第 1 个副本不同机架的节点上；
3. 第 3 个副本放在与第 2 个副本同机架的另一节点上（Hadoop 默认实现；部分教材写作与第 1 个副本同机架，二者的共同目标是副本跨越至少两个机架）；
4. 更多副本随机分散放置；读取时优先选择同机架、距离客户端最近的副本。

机架感知的收益：

- **容忍机架级故障**：一个机架断电/交换机故障时，其他机架仍保有副本；
- **提高读并行度**：多个机架可同时提供同一Block的副本读取；
- **便于负载均衡与错误处理**：放置位置可按机架元数据调整，读请求就近选择副本。

副本因子默认来自 `dfs.replication`（3），也可按文件修改（如 `hdfs dfs -setrep`）

整个Block或部分副本损坏时，NameNode 会定期检查每个Block的副本数，低于目标值就从健康副本复制到新节点补齐。

## NameNode 的元数据

### 逻辑结构：命名空间树 + 若干映射

NameNode 维护的元数据逻辑上可以分为下面几部分：

| 结构 | 内容 | 是否持久化 |
| --- | --- | --- |
| 命名空间树 | 目录/文件组成的树；每个 INode 记录路径、类型、权限、所有者、修改时间等；文件 INode 还记录副本数、Block大小、Block列表 | FsImage + EditLog |
| 文件 → Block列表 | 文件的 INode 中保存**有序**的Block列表，例如 `[blk_1001, blk_1002, blk_1003]` | FsImage + EditLog（属于文件 INode） |
| Block → DataNode 列表 | 每个Block当前副本位于哪些 DataNode，以及副本状态 | **仅内存** |
| DataNode → Block集合 | 每个 DataNode 持有Block的反向索引，节点失效时快速找出受影响的Block | **仅内存** |

实现视角：Hadoop 源码里 `FSDirectory` 管理内存中的目录树，节点对象为 `INodeDirectory` / `INodeFile`；`BlocksMap` 维护Block到 DataNode 存储位置的映射。一个实际的Block对象除了Block ID，还带长度与生成戳。

### 一个具体例子

假设文件 `/data/input/words.txt` 为 300 MB、Block大小 128 MB、副本数 3，写入时客户端运行在机架 A 的 DN3 上。NameNode 中的命名空间可以理解为：

```plaintext
/                       (INodeDirectory)
└── data                (INodeDirectory)
    └── input           (INodeDirectory)
        └── words.txt   (INodeFile)
              size      = 300 MB
              blockSize = 128 MB
              repl      = 3
              blocks    = [blk_1001, blk_1002, blk_1003]
```

Block位置表（内存，启动后由 DataNode 的Block报告重建）：

| Block | 大小 | 副本所在 DataNode（机架） |
| --- | --- | --- |
| `blk_1001` | 128 MB | DN3（A）、DN4（B）、DN5（B） |
| `blk_1002` | 128 MB | DN3（A）、DN6（B）、DN4（B） |
| `blk_1003` | 44 MB | DN3（A）、DN5（B）、DN6（B） |

:::tip

- 一个文件的Block数越多，INode 中的Block列表越长；副本因子提高不会增加文件 INode 的数量，但会增加“Block → DataNode”位置条目。

- NameNode 从不保存Block的数据本身，也不负责搬运数据。

:::

### FsImage、EditLog 与启动

**FsImage**：命名空间在某个时刻的持久化快照，包含目录树、文件属性、文件到Block的映射等。

**EditLog**：记录快照之后的每一次命名空间修改（创建/删除/重命名文件、添加Block、关闭文件、修改副本数等）的追加日志。

- NameNode 启动时：加载 FsImage → 顺序重放 EditLog 中的操作 → 生成新的 FsImage 与空的 EditLog → 在内存中构建命名空间。
- 启动期间进入**安全模式**：NameNode 等待 DataNode 注册并上报Block报告，只有收集到足够比例的Block（默认要求 99.9% 的Block达到最小副本数）才退出安全模式，之后才正常提供读写服务。

### SecondaryNameNode 与检查点

- 作用：定期合并 FsImage 和 EditLog，避免 EditLog 无限增长、缩短 NameNode 重启时的恢复时间。
- 典型流程：
  1. SecondaryNameNode 从 NameNode 拉取 FsImage 与 EditLog（拉取的同时NN会生成新的 EditLog，用于记录合并过程中的操作）；
  2. 在SN自身内存中合并（merge,一条条应用log），生成新的 `FsImage.ckpt`；
  3. 把新镜像传回 NameNode；NameNode 用它替换旧 FsImage，并切换到新的 EditLog。

## 系统运行时序

集群启动 → 写文件 → 读文件 → 异常恢复。

### 阶段 0：集群启动与就位

1. 配置：`core-site.xml` 指定 `fs.defaultFS`（NameNode 地址），`hdfs-site.xml` 指定 `dfs.namenode.name.dir`、`dfs.datanode.data.dir`、`dfs.replication`、`dfs.blocksize` 等。
2. 首次启动前执行 `hdfs namenode -format`，在 NameNode 元数据目录下初始化命名空间与 FsImage/EditLog。
3. 启动 NameNode：加载 FsImage、重放 EditLog，构建内存目录树；启动 RPC 服务；进入安全模式。
4. 各 DataNode 启动：向 NameNode 注册，发送自己持有的Block报告；开始周期性发送心跳（默认约 3 秒）。
5. NameNode 收到Block报告后重建“Block → DataNode”映射；Block报告覆盖率达到阈值（默认 99.9%）后退出安全模式，开始正常服务。
6. 稳态运行：DataNode 持续心跳与Block报告；Block扫描器校验本地Block；SecondaryNameNode 周期性做检查点；NameNode 定期检查副本数并安排补齐。

注意整个启动过程中，NameNode 不主动连接 DataNode，所有注册、心跳、Block报告都是 DataNode 主动上报。

### 阶段 1：写入文件（写入 `/data/input/words.txt`）

假设文件 300 MB、Block大小 128 MB、副本数 3，客户端运行在 DN3（机架 A）。

1. **创建文件（`create()`）**
    - **Client**：调用 `create()`，由 `DistributedFileSystem` 向 NameNode 发起 RPC。
    - **NameNode**：- 检查父目录是否存在。
      - 检查用户是否具有写入权限。
      - 检查目标文件是否已经存在。
      - 在命名空间树中创建文件 INode，记录文件权限、副本数、Block 大小等属性。
      - 此时文件尚未关联实际的数据 Block，Block列表为空，处于 Under Construction（正在构建）状态。
      - 将文件创建操作记录到 EditLog。
    - **返回**：向客户端返回输出流 `FSDataOutputStream`（内部封装 `DFSOutputStream`）；客户端获得写租约（同一文件同一时刻只有一个写者）。
2. **申请第 1 个Block（`addBlock()`）**
    - **Client**：向 NameNode 申请新Block。
    - **NameNode**：
      - 根据副本数、DataNode 状态、负载和机架感知（Rack Awareness）策略选择目标 DataNode,用于组成该 Block 的写入 Pipeline
      - 分配 Block ID（例如 blk_1001）和 Generation Stamp。
      - 将待写入的 Block 追加到文件 INode 的有序Block列表中，形成文件→blocks 映射。
      - 在内存中记录该 Block 预期使用的目标 DataNode，形成block→DataNode 位置映射。
    - **返回**：向客户端返回 Block ID、Generation Stamp 和目标 DataNode 列表。
3. **建立写管道pipeline**
    - Client 根据返回的目标 DataNode 列表，依次连接各个 DataNode，形成 `Client → DN1 → DN2 → DN3` 的链式管道。
    - 数据正向，ACK反向
4. **发送数据**
    - **切包与校验**：Client 把数据切成 packet（默认约 64 KB，可配置）放入发送队列，并为数据计算校验和CheckSum。
    - **正向传输**：packet 依次流经 `DN1 → DN2 → DN3`；每个 DataNode 写入本地，把数据与CheckSum分别存入数据文件和 `.meta` 文件。
    - **反向确认**：ACK 沿 `DN3 → DN2 → DN1 → Client` 返回；Client 收到确认后继续发送后续 packet。
5. **Block写完，切换下一Block**
    - 一个Block的数据全部确认后，关闭当前Block的管道。
    - Client 为下一个Block再次调用 `addBlock()`；NameNode 重新选择一组 DataNode 组成新管道。
    - 重复第 2~4 步，直到 3 个Block（128 MB、128 MB、44 MB）全部写完。
6. **关闭并提交（`close()` / `complete()`）**
    - **Client**：调用 `close()`，发送完剩余 packet 并等待 ACK；随后向 NameNode 发送 `complete()` RPC。
    - **NameNode**：确认文件达到最小副本数（默认至少 1 份）后，把文件标记为关闭并写入 EditLog；文件此时才对新的读者可见。
    - **后台补齐**：若实际副本数不足 3，NameNode 异步补齐。
7. **失败分支**
    - 管道中某个 DataNode 写入失败 → ACK 无法正常返回。
    - Client 关闭旧管道，向 NameNode 报告并获取新的流水线，重发未确认的 packet。
    - 故障节点上的不完整副本被标记，NameNode 后续重新复制以恢复 3 副本。

![alt text](assets/hdfs-write.png)

### 阶段 2：读取文件

1. **打开文件（`open()`）**
    - Client 调用 `open()`。
    - `DistributedFileSystem` 返回输入流 `FSDataInputStream`（内部封装 `DFSInputStream`,负责后续 Block 位置查询、DataNode 连接和数据读取）。
2. **请求Block位置（`getBlockLocations()`）**
    - `DFSInputStream` 通过 RPC 向 NameNode 请求从当前偏移量开始的一批Blocks及其所在 DataNode。
    - NameNode
      - 根据文件路径查找对应的 INode并获取文件→ Blocks 列表。
      - 查询每个 Block 对应的 DataNode 副本位置(内存中查询)。
      - 根据客户端网络拓扑，对 DataNode 列表进行距离排序：同节点 < 同机架 < 跨机架。
    - NameNode 将 Block 信息及其副本所在的 DataNode 列表返回给 Client
3. **选择最近副本并读取**
    - Client 选择距离最近的一个 DataNode（例如同机架的 DN3）建立连接。
    - 按顺序读取数据包；客户端用 `.meta` 中的校验和验证每段数据。
4. **坏Block处理**
    - 校验失败或连接失败 → Client 向 NameNode 报告坏副本，改用该Block的其他副本继续读取。
    - NameNode 标记坏副本并安排重新复制。
5. **切换下一Block**
    - 当前Block读完后关闭与该 DataNode 的连接，继续读下一个Block。
    - 后续Block位置通常已缓存；缓存用尽时再向 NameNode 请求下一批。
6. **结束**
    - 读到文件末尾后关闭输入流。
    - 整个过程中 NameNode 只返回Block位置，不传输任何数据。
    - 不同客户端可以同时从不同 DataNode 读取同一文件的不同副本。

![alt text](assets/hdfs-read.png)

### 阶段 3：异常时序

#### DataNode 失联

1. DataNode 宕机或网络断开，停止发送心跳；
2. NameNode 在超时后（约 10 分钟）将其标记为“死机”，不再向它分配 I/O；
3. NameNode 从Block位置映射中找出副本数低于目标值的Block；
4. NameNode 选择健康副本作为源，按机架感知策略在其他 DataNode 上生成新副本；
5. 副本数恢复到目标值 3；若该 DataNode 后来恢复，它上报的过期Block会通过生成戳识别并清理。

#### 数据Block损坏

1. Client 读取Block时校验和失败；
2. Client 改从该Block的其他副本读取，并向 NameNode 报告损坏的Block及所在 DataNode；
3. NameNode 标记该副本为损坏，安排从健康副本重新复制；
4. 同时 DataNode 的Block扫描器也可能在后台主动发现并报告坏Block。

#### 写管道中的故障

1. 下游 DataNode 写失败时，ACK 不会正常返回；
2. Client 关闭当前管道，向 NameNode 申请包含健康 DataNode 的新管道；
3. 未确认的 packet 在新管道上重发；NameNode 将故障节点从该Block副本列表中移除，并保证最终补齐副本数。

#### NameNode 故障

- **无 HA 时**：依赖把 FsImage/EditLog 备份到 NFS 等远程存储，以及 SecondaryNameNode 中的检查点做人工恢复；可能丢失最近一段元数据，且切换不能全自动。
- **有 HA 时**：Active 失效后，ZKFC 检测到并从 ZooKeeper 选举 Standby 接管为 Active；共享编辑日志保证元数据不丢失；DataNode 同时向两者汇报，缩短切换时间。

### 读与写路径对照

| 阶段 | 读 | 写 |
| --- | --- | --- |
| 元数据交互 | `open` / `getBlockLocations` | `create` / `addBlock` / `complete` |
| 数据通道 | Client ↔ 最近的 DataNode | Client → DN1 → DN2 → DN3 写管道 |
| 数据单位 | 按Block顺序读取，逐段校验 | 按 packet 发送，逐级转发 |
| 确认方式 | 客户端校验和验证 | ACK 沿管道逆向返回 |
| 故障处理 | 换另一个副本重读 | 重建管道、重发未确认 packet、后台补副本 |

- **单写者**：一个文件同一时刻只允许一个客户端写入（租约机制）；写入后主要支持追加，不支持任意位置覆盖修改。
- **文件可见性**：文件默认在关闭（`close()` 并完成 `complete()`）后才对新的读者可见；`hflush`/`hsync` 可以让已经刷出的数据对后续读取者可见，其中 `hsync` 进一步保证数据落盘。

## 常用命令与配置速查

| 目的 | 命令 |
| --- | --- |
| 首次格式化 NameNode | `hdfs namenode -format` |
| 查看集群/DataNode 状态 | `hdfs dfsadmin -report` |
| 查看安全模式状态 | `hdfs dfsadmin -safemode get` |
| 检查文件与Block健康 | `hdfs fsck / -files -blocks` |
| 上传/下载/查看/建目录 | `hdfs dfs -put/-get/-cat/-ls/-mkdir -p` |
| 调整副本数并等待完成 | `hdfs dfs -setrep -w 3 /data/file.txt` |
| NameNode Web UI | `http://<NameNodeIP>:9870`（旧版本为 50070） |

| 配置项 | 典型位置 | 作用 |
| --- | --- | --- |
| `fs.defaultFS` | `core-site.xml` | NameNode 地址，例如 `hdfs://localhost:8020` |
| `dfs.blocksize` | `hdfs-site.xml` | 默认Block大小（128 MB） |
| `dfs.replication` | `hdfs-site.xml` | 默认副本因子（3） |
| `dfs.namenode.name.dir` | `hdfs-site.xml` | NameNode 存放 FsImage、EditLog 的目录 |
| `dfs.datanode.data.dir` | `hdfs-site.xml` | DataNode 存放Block文件与 `.meta` 的目录 |

这些命令与配置只是客户端/管理员接口，真正执行读写时仍然走上面 NameNode 与 DataNode 的时序流程。

HDFS 是批处理栈的地基：MapReduce 的输入分片直接对应 HDFS Block，HBase 的 HFile 与 WAL 也存放在 HDFS 上。后续阅读：[MapReduce](/posts/big-data/mapreduce/) 看计算如何靠近数据，[YARN](/posts/big-data/hadoop-yarn/) 看集群资源如何分配，[Spark](/posts/big-data/spark/) 看 DAG 与内存计算如何组织多步批处理，[HBase](/posts/big-data/hbase/) 看如何在 HDFS 上实现随机读写。
