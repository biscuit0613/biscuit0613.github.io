---
title: HBase：面向列的分布式数据库
published: 2026-12-02
description: ''
image: ''
tags: []
category: '18-大数据'
order: 6
draft: false 
lang: ''
---

HBase 是受 Google BigTable 启发的分布式列族数据库，建立在 HDFS 之上，目标是同时提供海量存储与按行键的随机实时读写。HDFS 擅长一次写入、顺序读取的批处理，HBase 补上它缺少的随机访问能力。

HBase 的特点：

1. 易拓展，在运算能力上，增加 RegionServer 就能水平扩展；在存储能力上，增加 DataNode 就能水平扩展；
2. 海量存储：支持PB级数据，单表可有数十亿行、数百万列的实时存储与随机访问；
3. 面向列族：按列族存储，支持稀疏表
4. 高可靠：写入上WAL（Write-Ahead Log）保证崩溃后数据可恢复，Replication机制提供副本，底层若用 HDFS 也能提供副本与容错；
5. 稀疏性：空单元格不占存储，列可以随时增加，不需要提前定义完整表结构；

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
| 列族（column family） | **基本的访问控制单元**。**创建表时定义**，一组列的**物理存储单元** |
| 列限定符（column qualifier） | 列族内的具体列，可动态增加。命名参照：`{column_family}:{column_qualifier}` |
| 单元格（cell） | 行键、列族、限定符、时间戳共同定位的值。**没有特定数据类型** |
| 时间戳 | 同一单元格的多个版本，可以按时间排序 |

RowKey是唯一的索引，按字典排序，通过rowkey访问hbase中数据有三种方式：

1. 基于rowkey的Get操作，获取单行数据；
2. 基于rowkey的Scan操作，获取rowkey范围内的多行数据；
3. （全表扫描）基于rowkey的Filter操作，获取rowkey范围内符合条件的多行数据。

### 两个视图与列式存储

从概念视图来看，表里面有很多空的单元格，所以是 **稀疏** 的。

从物理视图来看，属于同一个列族的数据（value,rowkey,timeStamp）在磁盘上保存成一个HFile。

所以说列族是物理存储单元

:::tip[行存储vs列存储]

对于关系型数据库而言，因为存储的数据结构是tuple且按行，所以即使是空单元格也会存null值，占用存储空间。而HBase是面向列（以列族组织存储）的数据库，空单元格不占存储空间

- 行存储如果要提取某一列的数据，本质上还是遍历一堆行取其tuple中的某个字段，需要多次io操作；

- 列存储则可以直接定位到某一列的数据，不考虑分布式的话，一个盘只用扫一次。减少了IO和CPU开销

列式数据库优点：

1. 可以 **降低 I/O 开销**：只读取需要的列，减少磁盘访问量，而不是分类整理与特定查询无关的数据行
2. 具有较高的 **数据压缩比**

缺点：

执行连接操作时需要昂贵的 **元组重构** 代价。一个元组的不同属性被分散到不同磁盘页中存储，当需要一个完整的元组时，就要从多个磁盘页中读取相应字段的值来重新组合得到原来的一个元组

:::

<div class="hbase3d-embed" id="hbase3d-embed">

<style>
  .hbase3d-embed { margin: 2rem 0; }
  .hbase3d-embed .hbase3d-stage {
    position: relative;
    width: 100%;
    aspect-ratio: 16 / 10;
    max-height: 620px;
    border-radius: 0.75rem;
    overflow: hidden;
    background: #070b14;
    border: 1px solid rgba(56, 189, 248, 0.2);
    box-shadow: 0 14px 34px -16px rgba(2, 6, 23, 0.6);
  }
  @media (max-width: 640px) {
    .hbase3d-embed .hbase3d-stage { aspect-ratio: auto; height: 440px; }
  }
  .hbase3d-embed .hbase3d-poster {
    position: absolute;
    inset: 0;
    display: block;
    cursor: pointer;
    -webkit-tap-highlight-color: transparent;
  }
  .hbase3d-embed .hbase3d-poster__img {
    display: block;
    width: 100%;
    height: 100%;
    max-height: none;
    margin: 0;
    object-fit: cover;
    object-position: center;
    border-radius: 0;
    transition: transform 0.35s ease;
  }
  .hbase3d-embed .hbase3d-poster:hover .hbase3d-poster__img {
    transform: scale(1.015);
  }
  .hbase3d-embed .hbase3d-poster__shade {
    position: absolute;
    inset: 0;
    display: block;
    pointer-events: none;
    background:
      radial-gradient(62% 92% at 50% 100%, rgba(4, 8, 18, 0.9) 0%, rgba(4, 8, 18, 0.1) 64%),
      linear-gradient(to top, rgba(4, 8, 18, 0.74) 0%, rgba(4, 8, 18, 0) 56%);
  }
  .hbase3d-embed .hbase3d-poster__content {
    position: absolute;
    left: 0;
    right: 0;
    bottom: 0;
    display: flex;
    flex-direction: column;
    align-items: flex-start;
    gap: 6px;
    padding: 20px 22px;
  }
  .hbase3d-embed .hbase3d-kicker {
    display: inline-block;
    font-size: 11px;
    font-weight: 600;
    letter-spacing: 0.08em;
    text-transform: uppercase;
    color: #67e8f9;
  }
  .hbase3d-embed .hbase3d-title {
    display: block;
    font-size: clamp(18px, 2.4vw, 23px);
    font-weight: 700;
    line-height: 1.25;
    color: #fff;
    text-shadow: 0 2px 14px rgba(0, 0, 0, 0.65);
  }
  .hbase3d-embed .hbase3d-desc {
    display: block;
    font-size: 12.5px;
    line-height: 1.55;
    color: #cbd5e1;
    text-shadow: 0 1px 8px rgba(0, 0, 0, 0.7);
  }
  .hbase3d-embed .hbase3d-actions {
    display: flex;
    flex-wrap: wrap;
    align-items: center;
    gap: 12px;
    margin-top: 8px;
  }
  .hbase3d-embed .hbase3d-play {
    display: inline-flex;
    align-items: center;
    gap: 7px;
    padding: 8px 16px;
    border: 0;
    border-radius: 999px;
    background: linear-gradient(120deg, #06b6d4, #2563eb);
    color: #fff;
    font: inherit;
    font-size: 13px;
    font-weight: 600;
    line-height: 1.4;
    cursor: pointer;
    box-shadow: 0 6px 20px -4px rgba(34, 211, 238, 0.55);
    transition: transform 0.15s ease, filter 0.15s ease;
  }
  .hbase3d-embed .hbase3d-play:hover { filter: brightness(1.08); }
  .hbase3d-embed .hbase3d-play:active { transform: scale(0.97); }
  .hbase3d-embed .hbase3d-play:focus-visible { outline: 2px solid #67e8f9; outline-offset: 2px; }
  .hbase3d-embed .hbase3d-play:disabled { cursor: progress; filter: saturate(0.85) brightness(0.95); }
  .hbase3d-embed .hbase3d-play svg { width: 14px; height: 14px; fill: currentColor; }
  .hbase3d-embed .hbase3d-fullscreen {
    font-size: 12px;
    color: #94a3b8;
    text-decoration: none;
    border-bottom: 1px dashed rgba(148, 163, 184, 0.45);
    padding-bottom: 1px;
    transition: color 0.15s ease, border-color 0.15s ease;
  }
  .hbase3d-embed .hbase3d-fullscreen:hover {
    color: #22d3ee;
    border-color: rgba(34, 211, 238, 0.6);
  }
  .hbase3d-embed .hbase3d-note {
    display: block;
    margin-top: 2px;
    font-size: 11px;
    color: #7c8aa5;
  }
  .hbase3d-embed .hbase3d-frame {
    position: absolute;
    inset: 0;
    display: block;
    width: 100%;
    height: 100%;
    border: 0;
    background: #070b14;
    opacity: 0;
    transition: opacity 0.35s ease;
  }
  .hbase3d-embed .hbase3d-frame.is-ready { opacity: 1; }
</style>

<div class="hbase3d-stage">
  <div class="hbase3d-poster">
    <img class="hbase3d-poster__img" src="/embeds/3d-hbase-poster.webp" alt="HBase 三维数据模型：X 轴列族与列名，Y 轴 RowKey 字典序，Z 轴 Timestamp 多版本" width="1100" height="688" loading="lazy" decoding="async" />
    <span class="hbase3d-poster__shade" aria-hidden="true"></span>
    <div class="hbase3d-poster__content">
      <span class="hbase3d-kicker">交互式 3D 可视化</span>
      <span class="hbase3d-title">HBase 三维稀疏数据模型</span>
      <span class="hbase3d-desc">X 轴 列族:列名 · Y 轴 RowKey 字典序 · Z 轴 Timestamp 多版本，可旋转、切片并模拟 Put 写入</span>
      <div class="hbase3d-actions">
        <button type="button" class="hbase3d-play">
          <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M8 5v14l11-7z"/></svg>
          点击加载 3D 交互预览
        </button>
        <a class="hbase3d-fullscreen" href="/embeds/3d-hbase.html" target="_blank" rel="noopener noreferrer">新标签页全屏打开 ↗</a>
      </div>
      <span class="hbase3d-note">按需加载：不点击不会加载 Three.js 与 WebGL，不占用页面性能</span>
    </div>
  </div>
</div>

<script>
(function () {
  var card = document.getElementById('hbase3d-embed');
  if (!card || card.dataset.bound === '1') return;
  card.dataset.bound = '1';

  var stage = card.querySelector('.hbase3d-stage');
  var poster = card.querySelector('.hbase3d-poster');
  var play = card.querySelector('.hbase3d-play');

  function loadFrame() {
    if (stage.querySelector('.hbase3d-frame')) return;
    if (play) {
      play.disabled = true;
      play.textContent = '正在加载 3D 场景…';
    }
    var frame = document.createElement('iframe');
    frame.className = 'hbase3d-frame';
    frame.src = '/embeds/3d-hbase.html';
    frame.title = 'HBase 三维稀疏数据模型交互预览';
    frame.setAttribute('allowfullscreen', '');
    frame.addEventListener('load', function () {
      frame.classList.add('is-ready');
      if (poster) poster.style.display = 'none';
    });
    stage.appendChild(frame);
  }

  poster.addEventListener('click', function (e) {
    if (e.target && e.target.closest && e.target.closest('a')) return;
    loadFrame();
  });
})();
</script>

</div>

## 体系结构

HBase 采用 Master/RegionServer 主从架构：客户端库函数负责发起请求，HMaster 负责管理，多个 RegionServer 负责实际数据读写，ZooKeeper 做协调，HDFS 做底层持久化。

### 组件与职责

- **Client（客户端库函数）**：访问入口
  - 定位目标 Region 所在 RegionServer，并在本地缓存 Region 位置；
  - 通过 RPC 通信：管理操作走 HMaster，数据读写直接走 RegionServer。
- **HMaster（主服务器 / 总管）**：管理节点，**不在常规读写数据路径上**
  - 管理表与列族的创建、修改、删除；
  - 维护 Region → RegionServer 分配关系与 RegionServer 列表；
  - 负责负载均衡:
    - Region  分裂/合并后重新分配；
    - 用户请求均衡分配到RS上
  - 迁移故障 RegionServer 上的 Region。
- **RegionServer（工作节点）**
  - 管理分配给自己的多个 Region（通常 10~1000 个）；
  - 处理客户端读写请求；
  - 维护 WAL、MemStore、BlockCache 与 StoreFile；
  - 触发刷盘、合并与分裂。
- **ZooKeeper（协调服务集群）**
  - 监控 RegionServer 存活状态并通知 HMaster；
  - 从多个 Master 候选人中选举唯一 Active Master 并公布其地址；
  - 保存 `hbase:meta`（老版本为 `-ROOT-`）的位置，供客户端定位。
- **HDFS（底层存储）**
  - 持久化 WAL 与 HFile；
  - 提供多副本与容错（HBase 主要依赖 HDFS 的副本机制，而不是自己维护集群内副本）。

- **数据读写路径**：Client → ZooKeeper/`hbase:meta` 获取 Region 位置 → 直接向 RegionServer 发 RPC；完全不经过 HMaster。
- **管理路径**：建表、改表、删除、Region 分配与迁移等 → Client 与 HMaster 通信。
- 因此 HMaster 负载很小；HMaster 短暂不可用通常不影响已有 Region 的读写，但会阻塞建表/改表与故障 Region 迁移。多 Master 部署时由 ZooKeeper 选主避免单点。

### 表、Region 与内部层级

- **表按行键范围水平切分**：表中所有行按行键字典序排列，连续行键区间构成一个 **Region**（左闭右开 `[startKey, endKey)`）。
- **Region 是负载均衡和数据分发的基本单位**：一个 Region 不能拆分到多个 RegionServer；一个 RegionServer 管理多个 Region。
- **初始与分裂**：每张表初始只有 1 个 Region；写入增长到阈值后自动等分为两个子 Region，父 Region 下线，子 Region 由 HMaster 分配到其他 RegionServer。
- **Region 标识符**：`表名 + 起始主键 + RegionID`，例如 `user_table,u_3000,1588230740`。

:::tip[region影响下的行键设计]

行键按字典序排序，相邻行键的数据会落在同一个 Region，因此行键设计直接决定读写是否均匀：

- 单调递增的行键（如时间戳）会让写入集中到最后一个 Region，形成**热点**；
- 常见对策是加盐（前缀哈希）、反转时间戳、预分区（pre-splitting）；

:::

以 `user_table` 为例，按行键可分成：

| Region标识符 | 行键范围 | 所在 RegionServer |
| --- | --- | --- |
| `user_table,u_3000,rid1` | `['', 'u_3000')` | RS1 |
| `user_table,u_7000,rid2` | `['u_3000', 'u_7000')` | RS2 |
| `user_table,u_...,rid3` | `['u_7000', '')` | RS3 |

### Region 定位：客户端如何找到 RegionServer

元数据表(`hbase:meta`/ `.META.`表)：Region 的元数据是一张映射表：每行记录

Region 标识符 $\to$ 所在 RegionServer 标识

元数据表本身也可能很大，也可以按照切分的思路分成多个 Region，形成多层映射：

1. **第一层：ZooKeeper** 文件：记录 `-ROOT-` 表的位置。
2. **第二层：`-ROOT-` 表**：只有一个 Region，永不分裂；记录 `.META.` 表中各个 Region 的位置。
3. **第三层：`.META.` 表**：可以分成多个 Region，全部装进内存；记录所有用户表的 Region 位于哪个 RegionServer。

客户端访问过程：

`ZooKeeper → -ROOT- → .META. → 目标 RegionServer → 用户数据`

称为“三级寻址”。第一次寻址后，客户端会把 `Region → RegionServer` 缓存到本地；同一行键再次访问时直接查缓存。

:::tip[寻址能力估计]

设 `.META.` 表每行约 1 KB、每个 Region 上限 128 MB，则一层可寻址 $128\,\mathrm{MB}/1\,\mathrm{KB}=2^{17}$ 个 Region；两级映射可覆盖 $2^{17}\times 2^{17}=2^{34}$ 个用户 Region。

:::

现代 HBase（0.96 以后）移除了 `-ROOT-`，简化为**两层**，定位逻辑和客户端缓存机制不变，只是少了一跳。

1. ZooKeeper 记录 `hbase:meta` 表的位置
2. `hbase:meta` 记录所有用户 Region 的位置。

`hbase:meta` 的逻辑行内容可以理解为：

| 字段 | 示例 |
| --- | --- |
| region标识符作rowkey | `user_table,u_3000,1588230740` |
| `info:regioninfo` | `STARTKEY => 'u_3000', ENDKEY => 'u_7000'` 等 Region 描述 |
| `info:server` | `rs2.example.com:16020` |
| `info:state` | `OPEN` |

- 客户端缓存并不会主动监控 Region 是否迁移；当请求失败或发现目标 Region 不在返回的 RegionServer 上时，才清空并重新寻址、更新缓存。
- 客户端不依赖 HMaster 获取 Region 位置；HMaster 只维护“Region 与 RegionServer 的分配关系”，并负责变更分配。依赖的是zooKeeper和`hbase:meta`表。

### RegionServer 内部：WAL、MemStore 与 HFile

Region 内部再按列族组织：

```plaintext
RegionServer RS2
├── WAL / HLog                 # 整个 RegionServer 共享，所有 Region 追加到同一逻辑日志
├── Region user_table, ['u_3000', 'u_7000')
│   ├── Store info             # 列族 info
│   │   ├── MemStore           # 内存排序缓冲（最新写入）
│   │   └── StoreFile / HFile × N   # 已落盘到 HDFS 的不可变文件
│   └── Store log              # 列族 log
│       ├── MemStore
│       └── StoreFile / HFile × M
└── Region orders, ['', 'o_5000')
    └── ...
```

- **Region** hbase表按行键范围切分的逻辑单元，RegionServer 管理多个 Region；Region 内部按列族组织数据。
- **Store** 每个 Region 内每个列族对应一个 Store，是读写的基本存储单元。= 一个 MemStore + 若干 StoreFile；

  - **StoreFile** ： 底层实现是 HDFS 上的 **HFile**，不可变；存储 cell（key-value）；通常包含数据块与块索引、Bloom Filter、文件尾部元数据等；数据块常压缩以减少 I/O。

  - **MemStore**：内存中的排序缓冲区，按 `(rowkey, 列族, 限定符, 时间戳)` 排序保存最新写入；达到阈值后刷写成新的 StoreFile。
- **BlockCache**：RegionServer 级的 **读缓存**，缓存从 HDFS 读取过的 HFile 数据块；热点读命中 BlockCache 时不访问磁盘。
- **WAL / HLog（预写日志）**：
  - 每次更新 **先追加 WAL，再写 MemStore**，写完才向客户端返回成功；
  - RegionServer 崩溃时可用 WAL 重放恢复尚未刷盘的数据。
  - 每个 RegionServer 共享一个 WAL（逻辑文件，会滚动）；好处是顺序追加、减少打开多个日志文件的寻址开销，代价是故障恢复时要按所属 Region 拆分日志。

#### RegionServer 内部维护的后台任务

- **刷盘（flush）**：MemStore 达到大小阈值（如 `hbase.hregion.memstore.flush.size` 默认约 128 MB）或 RegionServer 内存压力触发；每次 flush 生成新的 HFile，清空 MemStore，并在 WAL 中记录已持久化的位置，之后旧 WAL 段可回收。
- **合并（compaction）**：每次 flush 都会新增 HFile，文件过多会让读取需要查多个文件；达到阈值时触发合并，把多个 HFile 合成更大文件，major compaction 会彻底清理删除标记（tombstone）与过期版本，降低读放大。
- **分裂（split）**：Region 因为storeFile增大而增大到阈值后按行键中间点等分为两个子 Region；父 Region 下线，子 Region 由 HMaster 分配并更新 `hbase:meta`。

### 故障处理

1. **RegionServer 故障**：
   - ZooKeeper 感知会话超时并通知 HMaster
   - HMaster（或由新的 Master 接管）将其 Region 标记为待分配
   - 故障节点 Hlog 按 Region **拆分**，和待分配 Region 一起分配给健康 RegionServer
   - 新 RegionServer 重放 WAL 到 MemStore 再 flush
2. **HMaster 故障**：ZooKeeper 从多个 Master 候选人中选举新 Active Master；期间已分配 Region 的读写通常可继续，但建表/改表及新 Region 分配等管理操作会暂停。

## 写路径

以 `Put user_table, u_1543, info:name = Alice` 为例（`u_1543` 落在 Region `['u_3000', 'u_7000')`，由 RS2 服务）：

1. **定位目标 Region**
    - Client 用 rowkey 查询本地缓存的 Region 区间表，找到目标 Region 与 RegionServer RS2。
    - 缓存未命中或已失效：向 ZooKeeper / `hbase:meta` 查询并缓存结果。

2. **发送 Put 请求**
    - Client 通过 RPC 把 `Put` 发给 RS2。
    - RS2 确认目标 Region 在本机且处于可服务状态。
3. **写 WAL（HLog）**
    - 更新先追加到 RegionServer 共享的 WAL（预写日志）。
    - 目的：RegionServer 崩溃后，未刷盘的更新可以靠 WAL 重放恢复。
4. **写 MemStore**
    - 数据写入目标 Region 中列族 `info` 对应 Store 的 MemStore；MemStore 内部按 key 排序。
    - WAL 与 MemStore 写入完成后，RS2 向客户端返回成功
5. **后台异步 flush**
    - MemStore 达到阈值（如 `hbase.hregion.memstore.flush.size` 默认约 128 MB）或 RegionServer 内存压力触发。
    - flush 把 MemStore 写成新的 StoreFile（HFile）存到 HDFS，清空 MemStore，并在 WAL 中记录对应位置；旧 WAL 段之后可回收。
    - 写入成功并不等待 flush：数据在返回时已在 WAL 中，flush 只是把内存中的版本整理成不可变 HFile。
6. **后台整理：compaction 与 split**
    - HFile 数量达到阈值 → compaction 合并多个 HFile，清理删除标记（tombstone）与过期版本。
    - Region 增长超过阈值 → split 成两个子 Region；HMaster 分配子 Region 并更新 `hbase:meta`，客户端缓存失效后重新定位。
7. **失败分支**
    - RegionServer 崩溃：MemStore 中未刷盘的数据丢失，但可通过 WAL 恢复（按 Region 拆分 WAL → 重放到 MemStore → flush）。
    - Region 已迁移或分裂：RS 返回错误（如 NotServingRegion），Client 清空缓存、重新查 meta 后重试。
    - HMaster 不参与常规写入数据路径；HMaster 宕机不影响已分配 Region 的写入（但无法处理建表、Region 迁移等管理操作）。

## 读路径

以 `Get user_table, u_1543` 为例（`Scan` 同理，只是范围可能跨多个 Region）：

1. **定位目标 Region**
    - Client 根据 rowkey 查缓存或 `hbase:meta`，得到目标 Region 与 RegionServer RS2。
    - `Scan` 的行键区间可能跨多个 Region：Client 按行键顺序依次向对应 RegionServer 请求。
2. **RegionServer 内部查找**
    - 先查 MemStore（保存最新的、尚未刷盘的写入）。
    - 若还需要更早版本或数据不在 MemStore：查 BlockCache 中缓存的 HFile 数据块；未命中则从 HDFS 读取对应 HFile 数据块。
    - 借助 HFile 的块索引与 Bloom Filter，跳过肯定不包含目标 rowkey 的文件或数据块。
3. **多版本合并与过滤**
    - 同一个 cell 可能在 MemStore 和多个 HFile 中存在多个版本（时间戳不同）。
    - 按 `(rowkey, 列族, 限定符, 时间戳)` 归并各来源，返回最新版本，或按查询指定的时间戳/版本数返回。
    - 删除标记（tombstone）在这一步遮蔽旧值，并在 compaction 中最终清理。
4. **返回结果**
    - RS2 把匹配的 cell 返回客户端。
    - `Scan` 按行键顺序返回；若范围跨 Region，会继续向后续 Region 所在的 RegionServer 请求。
5. **异常与性能**
    - Region 已分裂或迁移：RS 返回错误 → Client 清缓存、重新查 `hbase:meta` 定位并重试。
    - HFile 不可变，底层 HDFS 块损坏由 HDFS 副本机制处理。
    - 读性能受 BlockCache 命中率、HFile 数量、Bloom Filter 效果与 compaction 策略影响；频繁小写入会产生大量小 HFile，导致读放大。

### 读写路径对照

| 阶段 | 写（Put） | 读（Get / Scan） |
| --- | --- | --- |
| 定位 | 缓存或 `hbase:meta` → RegionServer | 同左；Scan 可能依次跨多个 Region |
| 内存结构 | 先写 WAL，再写 MemStore | 先查 MemStore，再查 BlockCache 与 HFile |
| 落盘 | MemStore flush 生成 HFile；compaction 合并 | HFile 只读不可变；compaction 减少文件数 |
| 返回时机 | WAL 与 MemStore 写入后返回 | 多个来源合并、过滤后返回 |
| 故障处理 | WAL 重放恢复未刷盘数据 | 清缓存重新定位、重试 |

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

HBase 通常被归为 **CP** 系统：单行读写具有强一致性，Region 在故障切换期间可能短暂不可用，优先保证一致而不是始终可写。CAP 的三个维度、CP/AP 取舍与 BASE 的关系见 [NoSQL：数据模型、CAP 与 BASE](/posts/big-data/nosql/#cap-定理)，这里不重复。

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

HBase 的索引只有行键，所以查询模式必须在设计行键时就想清楚：按什么维度查、范围扫描是否均匀、写入是否会热点。

:::
