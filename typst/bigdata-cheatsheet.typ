// ==================================================================
//  大数据计算系统 · 期末复习速查
//  范围：教材第 1/2/3/4/5/7/8/10/14 章 + 课程补充（抽样/预处理/降维/分析/可视化）
//  说明：不写代码实现，保留算法流程、关键类名/命令/路径与课后习题要点
// ==================================================================

#let c-head = rgb("#1a3a5c")
#let c-sub = rgb("#2c5f8a")
#let c-key = rgb("#7d3c98")
#let f-eq = rgb("#eef4fa")
#let s-eq = rgb("#a9cce3")
#let f-tip = rgb("#eafaf1")
#let s-tip = rgb("#a9dfbf")
#let f-warn = rgb("#fef5e7")
#let s-warn = rgb("#e5b567")
#let f-ex = rgb("#fef9e7")
#let s-ex = rgb("#f1c40f")

#set document(title: "大数据计算系统 · 期末复习速查")
#set page(paper: "a4", margin: (x: 6.5mm, y: 5.8mm, top: 6.8mm, bottom: 6mm), header: none, footer: none)
#set text(font: ("Noto Sans CJK SC", "DejaVu Sans"), size: 7.5pt, lang: "zh", region: "cn")
#set par(justify: false, leading: 0.44em, spacing: 0.42em)
#set list(indent: 1.05em, spacing: 0.36em)
#set enum(indent: 1.05em, spacing: 0.36em)
#set list(marker: text(fill: c-sub, weight: "bold", "•"))
#set table(stroke: 0.35pt + rgb("#c8d6e5"), inset: (x: 2.4pt, y: 1.75pt), fill: (x, y) => if y == 0 { rgb("#d6eaf8") } else { white })
#set heading(numbering: none)
#show raw: set text(font: ("DejaVu Sans Mono",), size: 6.8pt)
#show strong: set text(fill: rgb("#14527f"))

#let eq(body) = block(width: 100%, fill: f-eq, inset: (x: 3.2pt, y: 2.3pt), radius: 2pt, stroke: 0.3pt + s-eq, body)
#let tip(body) = block(width: 100%, fill: f-tip, inset: (x: 3.2pt, y: 2.3pt), radius: 2pt, stroke: 0.4pt + s-tip, body)
#let warn(body) = block(width: 100%, fill: f-warn, inset: (x: 3.2pt, y: 2.3pt), radius: 2pt, stroke: 0.4pt + s-warn, body)
#let ex(head, body) = block(width: 100%, fill: f-ex, inset: (x: 3.2pt, y: 2.3pt), radius: 2pt, stroke: 0.4pt + s-ex, [
  #text(weight: "bold", fill: rgb("#9a7d0a"))[例｜#head] #v(-0.1em)
  #body
])
#let chip(body) = box(fill: c-head, radius: 2pt, inset: (x: 2.5pt, y: 0.8pt), text(6.8pt, white, weight: "bold", body))
#let k(body) = text(weight: "bold", fill: c-key, body)
#let t(body) = text(fill: c-sub, body)

#show heading.where(level: 1): it => {
  v(1.8pt)
  block(width: 100%, fill: c-head, inset: (x: 4.5pt, y: 2.3pt), radius: 2pt,
        text(8.8pt, white, weight: "bold", it.body))
  v(1.6pt)
}
#show heading.where(level: 2): it => {
  v(1.0pt)
  block(width: 100%, fill: rgb("#e9f1f8"), inset: (x: 3.2pt, y: 1.1pt), radius: 1.5pt,
        text(8.0pt, weight: "bold", fill: c-head, "▎ " + it.body))
  v(0.8pt)
}
#show heading.where(level: 3): it => {
  v(0.7pt)
  text(7.6pt, weight: "bold", fill: c-sub, it.body)
  v(0.5pt)
}

#align(center)[
  #text(14pt, weight: "bold", fill: c-head)[大数据计算系统 · 期末复习速查]
  #v(0.8pt)
  #text(7.2pt, fill: luma(100))[教材第 1、2、3、4、5、7、8、10、14 章 + 补充：抽样 / 预处理 / 降维 / 分析 / 可视化]
]
#v(2.5pt)

#columns(2, gutter: 4.5mm)[

= 0　考前速览与易错点

#chip[范围] 教材第 *1、2、3、4、5、7、8、10、14* 章；补充模块：抽样、预处理、降维、分析、可视化。

- *题型判断*：概念 / 简答 / 对比 / 流程 / 少量设计题；*不考代码编写*，但算法流程可用伪代码描述，关键类名、命令、路径要记。
- *答题模板*：定义一句 → 机制/步骤分点 → 对比或例子 → 局限/适用场景。
- *知识主线*：概述 → 预处理/降维/分析/可视化 → 存储（HDFS/HBase/NoSQL）→ 计算（MapReduce/YARN/Spark）。

#warn[
*高频易错点*：
- HDFS 块大小：教材 64MB；Hadoop 2.x/3.x 默认 128MB；副本默认 3。
- NameNode 不持久化“块→DataNode”映射，启动时靠 DataNode 汇报重建；FsImage + EditLog 是元数据核心。
- SecondaryNameNode *不是*热备，只做 checkpoint 合并；HA 的 Standby 才是热备。
- HBase 教材按三层寻址（ZK → -ROOT- → .META.）；0.96+ 简化为两层（ZK → hbase:meta）。
- HBase 更新生成新版本、不覆盖旧值；一个 Region 不会跨 RegionServer。
- MapReduce 中间结果写*本地磁盘*；Reduce 要等所有 Map 结束；只有 Map 考虑数据局部性。
- Spark 转换操作*惰性*，行动操作才触发计算；宽依赖是 Stage 边界。
- CAP 三者不可兼得；HBase 通常 CP；BASE 是最终一致性；quorum 强一致条件 $W+R>N$，最小 $W+R=N+1$。
- t-SNE 只适合可视化；簇间距离/簇大小无意义；PCA 前要中心化/标准化。
- 异常值不盲目删除；先查成因，再决定保留/修正/删除/稳健建模。
]

= 1　大数据概述（教材第 1 章）

== 1.1 时代背景与数据产生
*三次信息化浪潮*（约每 15 年一次）：
#table(columns: (auto, auto, auto, 1fr), table.header([*浪潮*], [*时间*], [*标志*], [*解决/代表企业*]),
  [第一次], [1980 前后], [个人计算机], [信息处理；Intel、IBM、苹果、微软等],
  [第二次], [1995 前后], [互联网], [信息传输；谷歌、阿里、百度、腾讯等],
  [第三次], [2010 前后], [大数据/云计算/物联网], [信息爆炸；Hadoop、Cloudera、阿里云等],
)

*信息科技三大技术支撑*：
- 存储：容量增大、价格下降；闪存非易失、体积小、低功耗、抗振；SSD 的 IOPS 高、延迟低。
- CPU：摩尔定律约 18 个月性能翻倍；2005/2013 后逐渐失效，转向分布式并行。
- 网络：带宽快速提升（光纤、4G/5G），信息传输不再是瓶颈。

*数据产生方式 3 阶段*：
+ *运营式系统*：数据库记录业务，被动产生，结构化，业务驱动（银行/零售）。
+ *用户原创内容（UGC，Web 2.0）*：用户主动生成（微博/微信/视频），数据量井喷。
+ *感知式系统（物联网）*：传感器、摄像头自动、持续、密集产生数据，推动大数据时代。

*大数据发展 3 阶段*：萌芽期（90s–21 世纪初，数据仓库/BI/专家系统）→ 成熟期（21 世纪前 10 年，并行计算 + 分布式系统，GFS/MapReduce/Hadoop）→ 大规模应用期（2010 后，数据驱动决策）。

== 1.2 大数据“4V”
#table(columns: (auto, 1fr), table.header([*特征*], [*含义与要点*]),
  [*Volume 数据量大*], [从 TB 到 PB/EB；数据爆炸；“大数据摩尔定律”：每年约增长 50%，约每两年翻倍；$1 "KB"=1024 "B"$，…，$1 "ZB"=1024 "EB"$],
  [*Variety 类型繁多*], [结构化约 10%，非结构化约 90%；来源多、异构（日志/音视频/位置/传感器/文档…）],
  [*Velocity 处理速度快*], [产生快，要求实时/秒级响应；流数据价值随时间衰减],
  [*Value 价值密度低*], [海量数据中有价值信息比例低（如监控视频只有异常片段有用）；需挖掘提纯],
)

#tip[记忆：Volume / Variety / Velocity / Value。教材口径为 4V，答题按四层展开并各举一例。]

== 1.3 大数据的影响
*科学研究 4 范式*：
+ 实验科学（伽利略比萨斜塔实验：观察 + 实验）。
+ 理论科学（牛顿力学：数学建模 + 推导）。
+ 计算科学（ENIAC 后：计算机模拟/数值计算验证理论）。
+ 数据密集型科学（第 4 范式：先有大量数据，再从数据中发现未知规律/理论）。

*思维方式 3 转变*（舍恩伯格《大数据时代》）：
- *全样而非抽样*：分布式存储/计算可处理全量，避免抽样误差。
- *效率而非精确*：全量分析无抽样误差放大问题，秒级响应优先，允许近似/快速。
- *相关而非因果*：先发现“是什么/相关关系”，不必执着“为什么”；如购物推荐。

*社会发展*：大数据决策成为新方式；促进信息技术与各行业深度融合；推动新技术/新应用；数据科学家成为热门人才；人才培养需复合型、跨学科。

#table(columns: (0.28fr, 1fr, 1fr), table.header([*对比*], [*数据仓库决策*], [*大数据决策*]),
  [*数据基础*], [以关系数据库为基础，主要是结构化数据], [面向多类型、非结构化海量数据],
  [*规模/方式*], [批量、周期性加载，历史 + 实时探测；规模和类型受限], [全量、实时/近实时；规模巨大、类型异构],
  [*决策特点*], [面向战略/战术决策，依托 BI/OLAP], [数据驱动、相关性/预测性决策，如舆情分析、精准营销],
)

== 1.4 关键技术与计算模式
*大数据技术 4 层面*：
+ *数据采集与预处理*：ETL（抽取/清洗/转换/集成/加载）、日志采集（Flume/Kafka）。
+ *数据存储和管理*：HDFS/GFS、关系数据库、数据仓库、NoSQL、云数据库。
+ *数据处理与分析*：MapReduce/Spark 等分布式计算 + 机器学习/数据挖掘；结果可视化。
+ *数据安全与隐私保护*：保护数据安全和个人隐私。

*大数据计算模式*：
#table(columns: (auto, 1fr, 1fr), table.header([*模式*], [*解决问题*], [*代表产品*]),
  [批处理], [大规模数据批量处理], [MapReduce、Spark],
  [流计算], [流数据实时计算（秒级）], [Storm、S4、Flume、Spark Streaming、Flink],
  [图计算], [大规模图结构数据处理], [Pregel、GraphX、Giraph],
  [查询分析], [大规模数据存储管理与查询分析], [Dremel、Hive、Impala、Cassandra],
)

*大数据产业 6 层*：IT 基础设施层 → 数据源层 → 数据管理层 → 数据分析层 → 数据平台层 → 数据应用层。

== 1.5 云计算、物联网与大数据
*云计算*：通过网络提供可伸缩、廉价的分布式计算能力；用户随时随地获得 IT 资源；以虚拟化技术为核心。
- 服务模式：*IaaS*（基础设施：计算/存储）、*PaaS*（平台：开发/运行环境）、*SaaS*（软件应用）。
- 部署类型：*公有云*（所有注册付费用户）、*私有云*（特定组织内部）、*混合云*（安全数据放私有云 + 弹性资源用公有云）。
- 关键技术：*虚拟化*（基石；Docker 为轻量级容器虚拟化）、*分布式存储*（GFS/HDFS/BigTable/HBase）、*分布式计算*（MapReduce）、*多租户*（共享资源、隔离/可定制）。
- 开源云平台：OpenStack；数据中心是云计算的重要载体。

*物联网*：物物相连的互联网（互联网的延伸），通过传感器、控制器、网络实现人与物、物与物相连和远程管控。
- 技术架构 4 层（人体比喻）：*感知层*（神经末梢：传感器/RFID/二维码/摄像头/GPS 采集）→ *网络层*（神经中枢：互联网/移动网络/卫星传输）→ *处理层*（大脑：存储/管理/分析平台）→ *应用层*（面向用户：智能交通/医疗/家居）。
- 关键技术：*识别与感知*（二维码、RFID 标签 + 读写器、传感器）、*网络与通信*（Zigbee/NFC/蓝牙/Wi-Fi/4G/5G/卫星）、*数据挖掘与融合*。
- 产业链：核心感应器件 → 感知层末端设备 → 网络运营 → 软件与方案 → 系统集成 → 运营服务。

*三者区别与联系*：
- *区别*：大数据侧重海量数据的存储、处理与分析，发现价值；云计算整合优化 IT 资源并以服务廉价提供；物联网目标是“物物相连”，应用创新是核心。
- *联系*：云计算为大数据提供存储/计算支撑（HDFS/MapReduce 等）；大数据为云计算提供“用武之地”；物联网是大数据的重要数据源；物联网需要云计算/大数据完成存储、分析、处理。三者相辅相成。

= 2　大数据预处理（抽样 / 标准化 / 清洗）

== 2.1 数据抽样
*基本概念*：总体 $N$、样本 $n$、抽样误差、代表性；抽样原因：降低成本、实时性、数据冗余大、算法复杂度高、探索/验证。
#table(columns: (auto, 1fr), table.header([*方法*], [*原理 / 特点 / 局限*]),
  [简单随机], [放回/不放回；每个个体等概率 $P(i)=n/N$；无偏；需完整抽样框；可能漏掉小群体],
  [系统], [排序后按间隔 $k=N/n$ 抽取，起点在 $1..k$ 随机；简单；总体有周期且 $k$ 与周期重合会产生周期偏差],
  [分层], [总体划分为互不重叠的层，层内抽样；按比例 $n_h=n N_h/N$；保证小群体代表性；需层内相似、层间差异],
  [整群], [随机抽取若干群，调查群内全部个体；成本低、操作方便；群内同质时误差较大],
  [重要性], [非均匀抽样密度 $q(x)$，权重 $w(x)=p(x)/q(x)$；$bb(E)_p [f(x)] approx 1/n sum_i f(x_i) w(x_i)$；适合稀有事件、降低方差；权重/方差难估计],
  [事件触发], [仅当 $|x(t)-x_k| > epsilon$ 时采样；非均匀、省数据；可能丢失基线/低频信息],
  [联合自适应], [低速基线采样 + 事件触发高速采样结合；兼顾常态与异常],
  [蓄水池], [未知总量流数据中保持 $k$ 个等概率样本；读到第 $i$ 个以概率 $k/i$ 替换；内存 $O(k)$],
)
#tip[分类：概率抽样（简单随机/系统/分层/整群等，可计算抽样误差）与非概率抽样（重要性/事件触发等，依赖假设）。分层常用来保证子群代表性，整群用于降低成本。]

== 2.2 标准化与归一化
*为什么缩放*：消除量纲/尺度差异；避免大尺度特征主导距离、梯度、正则化；加速收敛、提升数值稳定性。
#table(columns: (auto, 1fr, 1fr), table.header([*方法*], [*公式*], [*特点*]),
  [Z-score 标准化], [$z=(x-mu)/sigma$], [均值 0、方差 1；对异常值敏感；需保存训练集 $mu,sigma$],
  [Min-Max 归一化], [$x'=(x-min)/(max-min)$], [缩放至 $[0,1]$；对异常值极敏感；需保存 min/max],
  [MaxAbs], [$x'=x/max(|x|)$], [缩放至 $[-1,1]$；保持稀疏数据中的 0；不适合有离群值],
  [Robust], [$(x-"median")/"IQR"$], [中位数/IQR；对异常值稳健；计算稍复杂],
)
#warn[术语：*标准化*通常指 Z-score（零均值、单位方差）；*归一化*常指缩放到固定区间（如 [0,1]）。文献偶有混用，答题写公式最稳。]
*算法敏感性*：
- 敏感：KNN、K-means、SVM、PCA、神经网络、逻辑/线性回归（梯度下降）、DBSCAN、层次聚类等基于距离/方差/梯度的方法。
- 不敏感：决策树、随机森林、朴素贝叶斯、基于计数的树模型（特征单调变换不改变分裂）。

== 2.3 数据清洗
*原则*：GIGO（Garbage In, Garbage Out）；缺失、重复、异常、逻辑不一致、格式/单位不统一都要处理；特征工程/填充必须只在训练集拟合，避免数据泄漏。

*缺失值处理*：
#table(columns: (auto, 1fr), table.header([*方法*], [*适用 / 优缺点*]),
  [删除行/列], [缺失比例低且随机（行）、缺失多且不重要（列）；简单但丢信息、可能造成样本偏差],
  [均值/中位数/众数填充], [快速；均值受异常值影响，中位数/众数稳健；会低估方差、扭曲相关],
  [回归/插值], [利用其他变量或时间趋势预测；需模型假设；时间序列常用线性/样条插值],
  [KNN 填充], [利用相似样本；需标准化、高维较慢],
  [多重插补], [生成多个插补数据集并合并结果，反映不确定性；更严谨但计算复杂],
)
*重复值与逻辑错误*：去重（精确/近邻/实体解析）、统一格式/单位/编码、逻辑校验、修正矛盾记录。

*异常值/离群点*：
- 成因：录入错误、测量误差、设备故障、自然变异、不同生成机制/新现象（可能是真信号）。
- *检测方法*：
  - *3σ 规则*：假设近似正态，$|x-mu| > 3sigma$ 判异常；简单，但对非正态/小样本不可靠，且受异常值影响。
  - *IQR 箱线图*：$Q_1, Q_3, "IQR"=Q_3-Q_1$；小于 $Q_1-1.5 "IQR"$ 或大于 $Q_3+1.5 "IQR"$；非参数、稳健。
  - *KNN 距离*：远离最近邻的点；需距离度量/缩放。
  - *LOF*：局部离群因子，比较局部密度，能发现不同密度区域中的局部异常。
  - *Isolation Forest*：随机切分特征空间，异常点更早被孤立（路径更短）；高效、适合高维。
  - *Autoencoder*：重构误差大判异常；需用正常数据训练。
  - *One-class SVM*：学习正常样本边界；适合单类分类。
- *处理策略*：先调查原因；真实异常可保留/单独建模；错误值修正/删除/截尾/变换；用稳健统计量/模型；记录剔除依据。
#warn[考试要点：*不要盲目删除异常值*。异常可能是噪声，也可能是重要新现象/欺诈/故障信号；删除会丢信息、造成偏差，需结合领域判断。]

= 3　大数据降维

== 3.1 维度灾难与降维原理
*维度灾难（Curse of Dimensionality）*：维度升高导致
- *数据稀疏*：点间平均距离剧增、样本彼此孤立，依赖相似度的模型失效、易过拟合；
- *计算爆炸*：时空复杂度随维度指数上升；
- *特征冗余与噪声*：高相关特征、无意义噪声增多；
- *可视化困难*：人眼视觉仅限 3 维及以下，难以直观理解结构。

*降维定义*：寻找映射 $f: RR^D -> RR^d$（$d << D$），$y = f(x)$，在压缩维数时保留关键信息/结构。
*改善*：提升计算效率与内存效率；去噪去冗余、缓解过拟合；降维可视化；特征提取与理解（潜在结构）。
*一般流程*：①数据预处理（缺失值处理；PCA/距离类方法必须 Z-score 标准化）→ ②选择方法（数据线性/非线性、可视化或下游任务、资源）→ ③模型训练/拟合 → ④执行降维转换 → ⑤评估与可视化。
*按目标分*：最大方差（PCA）、最小重构误差（Autoencoder）、保持邻域关系（t-SNE/UMAP）。
*按方法分*：
- *线性*：PCA、LDA、MDS、ICA、NMF；*非线性*：t-SNE、UMAP、Isomap、LLE；*神经网络*：Autoencoder、VAE。
- *特征选择*（从原特征中挑子集）vs *特征提取*（构造新的低维特征）。
*评估*：
- *定量*：可解释方差比 $R_k = (sum_(i=1)^k lambda_i) / (sum_(i=1)^D lambda_i)$（$lambda_i$ 为协方差矩阵特征值；常取累计 80%–90% 或碎石图肘部）；MDS 的 Stress（越小越好，< 0.05 佳）；下游任务性能（分类/聚类指标）。
- *定性*：簇分离度、局部邻域保持、全局结构保持、异常点显著。

== 3.2 线性降维
*PCA（主成分分析）*：无监督、线性、全局方差最大；把 $D$ 维投影到 $k$ 个正交主成分方向（$k << D$）。
+ 中心化：$X_c = X - mu$；有量纲差异时先 Z-score 标准化。
+ 协方差矩阵：$Sigma = 1/(n-1) X_c^T X_c$。
+ 特征值分解：$Sigma = V Lambda V^T$，特征值降序排列，特征向量为正交主成分方向。
+ 选前 $k$ 个最大特征值对应特征向量组成投影矩阵 $W$；按累计方差贡献率（≥ 80%/90%）或碎石图肘部选 $k$。
+ 投影：$Y = X_c W$。
- 方差贡献率 $lambda_i / sum_j lambda_j$；累计贡献率决定保留的主成分数。
- *SVD 实现*：$X_c = U Sigma_s V^T$，$V$ 的列即主成分方向，$Y = X_c V_k$；不用显式算协方差，高维（$p >> n$）/稀疏更快更稳（sklearn/R 底层多用）。
- 应用：可视化、去多重共线性、特征工程、图像压缩、去噪（舍弃小方差主成分）。
- 局限：仅线性结构；对异常值敏感；方差大≠对任务有用；需标准化。
*LDA（线性判别分析）*：有监督；最大化类间散度/类内散度（Fisher 准则）；投影类别可分，最多输出 $C-1$ 维。
*MDS（多维缩放）*：由距离/相异度矩阵求低维坐标，保持成对距离；用 Stress 衡量拟合误差。
*NMF（非负矩阵分解）*：$V approx W H$，元素全部非负；$W$ 为基模板、$H$ 为组合权重；基于“部分构成整体”，可解释性优于 PCA；用于文本主题、人脸/图像基。求解用交替更新或梯度法。

== 3.3 非线性流形与神经网络降维
*流形假设*：高维数据近似分布在低维非线性流形上。
*t-SNE（t-分布随机邻域嵌入）*：无监督、非线性、重点保持局部邻域。
+ 高维空间：高斯核定义条件概率 $p_("j|i")$，对称联合概率 $p_("ij") = (p_("j|i") + p_("i|j")) / (2n)$。
+ 低维空间：自由度为 1 的 t 分布（重尾）定义 $q_("ij") prop (1 + norm(y_i - y_j)^2)^(-1)$。
+ 优化：最小化 KL 散度 $sum_(i != j) p_("ij") log(p_("ij") / q_("ij"))$，梯度下降更新低维坐标 $y_i$。
- *高维用高斯、低维用 t 分布*：高维空间稀疏，轻尾高斯只聚焦真正近邻；低维平面拥挤，重尾 t 分布让远点保留弱相似度，缓解“拥挤问题”，把簇拉开。
- *Perplexity（困惑度）*：每点的有效邻居数；常用 5–50，初始可取 $min(30, n/10)$；小→局部细碎，大→偏全局；PCA 初始化 + 固定随机种子更稳定可复现。
- 局限：约 $O(n^2)$ 计算；只保留局部结构，簇间距离/簇大小无意义；只适合可视化，不宜直接作下游模型特征；参数与初始化敏感。
*UMAP（均匀流形近似与投影）*：高维构建模糊拓扑近邻图 → 低维构造对应图 → 最小化图交叉熵；保持局部邻域 + 部分全局拓扑；比 t-SNE 快、可复现性较好；可用于可视化与任意维特征嵌入。
- 参数：`n_neighbors`（15–30，小偏局部/大偏全局）、`min_dist`（0.1–0.3，小更紧凑/大更均匀）、`metric`（高维距离；文本稀疏常用 cosine）。
*Isomap*：构建 k 近邻图 → 用图中最短路径近似测地距离 → 对测地距离矩阵做 MDS；擅长展开卷曲流形；对近邻图/短路/噪声敏感。
*LLE（局部线性嵌入）*：每个点用近邻线性重构并求重构权重，在低维保持相同局部重构关系；保持局部结构、无需迭代；对噪声和近邻数敏感。
*Autoencoder（自编码器，AE）*：无监督神经网络；编码器 $z = f_("enc")(x)$ 压缩为低维隐向量，解码器 $x' = f_("dec")(z)$ 重构原输入；损失常为 MSE；迫使网络学习紧凑、抗噪的表示。
- 变体：DAE 降噪自编码器（带噪输入重构干净数据）、Sparse AE（隐层稀疏惩罚）、Stacked/深层 AE（逐层抽象）、VAE（隐空间概率化 + 标准正态先验，可生成/插值）。
- 浅层单隐层 + 线性激活近似 PCA；隐藏层常用 ReLU，输出层按输入范围选 Sigmoid $[0,1]$ 或 Tanh $[-1,1]$；需大量数据、训练耗时、黑箱可解释差。
- 应用：复杂非线性特征压缩；异常检测（重构误差大）；下游分类/聚类输入。
*选型*：快速特征提取/去共线性→PCA；可视化/探索簇→t-SNE 或 UMAP；复杂非线性或端到端→Autoencoder；展开卷曲流形→Isomap/LLE。

#table(columns: (auto, 1fr, 1fr, auto), table.header([*方法*], [*类型/监督*], [*保持结构*], [*局限*]),
  [PCA], [线性 / 无监督], [全局方差、去相关], [仅线性、异常值敏感],
  [t-SNE], [非线性 / 无监督], [局部邻域、簇结构], [$O(n^2)$、全局距离失真、只宜可视化],
  [UMAP], [非线性 / 无监督], [局部 + 全局拓扑], [参数敏感、小样本稳定性一般],
  [Isomap], [非线性 / 无监督], [全局测地距离], [近邻图敏感],
  [LLE], [非线性 / 无监督], [局部线性重构], [噪声/近邻数敏感],
  [AE], [神经网络 / 无监督], [重构误差、隐层特征], [数据量大、训练成本高、黑箱],
)

== 3.4 特征选择（特征工程）
#table(columns: (auto, auto, auto), table.header([*类型*], [*思想 / 评判*], [*代表方法*]),
  [Filter 过滤式], [按统计指标独立打分、不碰模型；快、不易过拟合，忽略特征组合], [方差、Pearson 相关、卡方、互信息、ANOVA、t 检验],
  [Wrapper 包裹式], [用模型在特征子集上的验证效果评估；效果好、考虑组合，但慢且易过拟合], [RFE/RFECV、SFS 前向、SBS 后向],
  [Embedded 嵌入式], [训练过程中自动选特征；速度与效果平衡，工业最常用], [L1 Lasso、树重要性、置换重要性],
)
- *Lasso*：损失 + $alpha sum abs(w_j)$（L1 把无用特征系数压到 0）；Ridge（L2）只缩小不置 0，不用于选特征。
- *树特征重要性*：所有分裂该特征带来的不纯度下降累加；*置换重要性* $"PI"_j = s_"base" - s_"perm"$（验证集打乱第 $j$ 列后掉分越多越重要；不能泄露特征、须在验证集做）。
- 高相关特征时 L1 不稳定，可用 ElasticNet。

= 4　大数据分析算法

== 4.1 基本概念与距离
*分类*：监督学习；由带标签训练数据学习特征→离散类别的映射，预测新样本所属类别（预先定义类别）。
*聚类*：无监督学习；无预定义标签，按样本相似度划成若干簇，使簇内相似度高、簇间相似度低。
*距离/相似度*：
- 欧氏距离 $sqrt(sum_i (x_i - y_i)^2)$（L2）；曼哈顿距离 $sum_i abs(x_i - y_i)$（L1）；切比雪夫距离 $max_i abs(x_i - y_i)$（L∞）。
- 余弦相似度 $cos(x,y) = (sum_k x_k y_k) / (norm(x) norm(y))$（看方向，文本常用）；杰卡德相似度（集合交并比）。
- 距离选择依赖专业知识与目标；有量纲差异时需标准化（如 K-Means、KNN）。
*分类评估*：混淆矩阵 TP、FP、FN、TN；
- 准确率 $(T P + T N)/(T P + T N + F P + F N)$；精确率 $P = T P/(T P + F P)$；召回率 $R = T P/(T P + F N)$；$F_1 = 2 P R/(P + R)$；ROC 曲线与 AUC；类别不平衡时重点看 P-R、召回、AUC。
*聚类评估*：内部指标（SSE/WCSS 越小越好；轮廓系数 $s = (b-a)/max(a,b)$，取值 $[-1,1]$，越接近 1 越好；CH/DB 指数）；外部指标（有真标签时 ARI、NMI）。

== 4.2 决策树
*结构*：根节点（全部样本）→内部节点（特征条件判断）→叶节点（类别/值）；根到叶路径即一条 if-else 规则。
*递归建树*：每个节点遍历特征与候选切分点，选使不纯度下降最多的特征/阈值分裂成子集，递归直到停止条件：节点纯、样本数低于阈值、达 `max_depth`、不再有有效分裂。
*分裂准则*：
- *信息熵* $H(D) = - sum_k p_k log_2 p_k$（越纯越小）；信息增益 $g(D,A) = H(D) - H(D|A)$ → ID3（偏好取值多的特征）。
- *信息增益率* $g_R(D,A) = g(D,A)/H_A(D)$ → C4.5（支持连续值、缺失值）。
- *基尼指数* $"Gini"(D) = 1 - sum_k p_k^2$；按特征 $A$ 分裂加权为 $"Gini"_A (D) = sum_v (abs(D_v)/abs(D)) "Gini"(D_v)$ → CART（二叉划分）。
*剪枝*：预剪枝（`max_depth`、`min_samples_split`、`min_samples_leaf`，快但可能欠拟合）；后剪枝（先长满再剪，泛化好但计算多）。
*优缺点*：可解释性强、无需特征缩放、支持混合类型、对缺失值宽容；单棵树易过拟合、对数据扰动不稳定、决策边界轴平行、外推差、类别不平衡时偏多数类。

== 4.3 随机森林与集成学习
*集成学习*：训练多个弱学习器并组合，降低误差、方差，提高泛化；同质（同种算法）/异质（不同算法）。
- *Bagging*：并行、Bootstrap 自助采样、投票/平均 → 主要降方差。
- *Boosting*：串行，后轮关注前轮错误（重加权或拟合负梯度）→ 主要降偏差。
- *Stacking/Blending*：用元学习器组合多个基学习器输出。
*随机森林*：Bagging + 随机特征选择（双层随机性）。
+ Bootstrap：有放回抽 $n$ 个样本训练每棵树，约 63.2% 样本被抽中；未被抽中的为袋外数据（OOB）。
+ 特征随机：每次节点分裂从 $m$ 个特征中随机选 $sqrt(m)$ 个（分类）/$m/3$ 个（回归）候选，选最优分裂。
+ 每棵树长到最大不剪枝，重复 $N$ 棵（如 100–500）。
+ 预测：分类多数投票（hard）或概率平均（soft），回归取平均值；OOB 可做内部误差估计。
- 优点：精度高、降方差抗过拟合、对噪声/异常值鲁棒、无需缩放、可给特征重要性（MeanDecreaseGini）、支持混合类型、OOB 验证。
- 缺点：黑盒难解释、预测和模型开销大、外推差、稀疏高维数据（文本词袋）一般、不平衡需采样处理。
- 超参：`n_estimators/ntree`、`max_features/mtry`、`max_depth`、`min_samples_leaf/nodesize`。
*AdaBoost*：串行；初始样本等权；每轮弱分类器训练后错分样本权重↑、正确样本权重↓；分类器权重 $alpha_m = 1/2 ln((1-e_m)/e_m)$（$e_m$ 为加权错误率），加权投票；最终 $F(x) = sum_m alpha_m h_m(x)$。对噪声/异常值敏感（不断放大难分样本）。
*GBDT（梯度提升决策树）*：加法模型 $F_t(x) = F_(t-1)(x) + eta f_t(x)$；每轮用回归树拟合当前损失函数的负梯度（平方损失下即残差）；可推广到任意可微损失；学习率 $eta$ 收缩每棵树贡献；树串行生成；对异常值较敏感。
*XGBoost*：GBDT 的正则化 + 二阶优化 + 工程优化实现（陈天奇，2016）。
- 加法模型 $hat(y)_i = sum_(k=1)^K f_k (x_i)$，每棵树把样本映射到叶子并输出叶子权重 $w$。
- 目标函数：$L = sum_i l(y_i, hat(y)_i) + sum_k Omega(f_k)$，$Omega(f) = gamma T + 1/2 lambda norm(w)^2$（$T$ 叶子数；$gamma$ 罚叶子多，$lambda$ 罚权重过大）。
- 二阶泰勒展开：$g_i = partial l / partial hat(y)$，$h_i = partial^2 l / partial hat(y)^2$；同叶样本求和得 $G, H$。
- 最优叶权 $w^* = -G/(H + lambda)$；记节点得分 $"score" = G^2/(H + lambda)$，分裂增益 $"Gain" = 1/2 ("score"_L + "score"_R - "score"_P) - gamma$；$"Gain" <= 0$ 不分裂（预剪枝）；二分类 logistic 中 $g = p - y$，$h = p(1-p)$。
- 优点：精度高；正则、学习率收缩、行列采样抗过拟合；稀疏感知自动学习缺失值默认分裂方向；特征级并行、缓存/直方图优化训练快；支持自定义损失（给出 $g,h$ 即可）。
- 缺点：超参多调参贵；树间串行（仅树内并行）；噪声/异常值敏感；非结构化数据不如深度学习；可解释性有限（SHAP）。
- 关键超参：`eta`（0.01–0.3）、`nrounds`（100–1000+，配合 CV + 早停）、`max_depth`（3–10）、`min_child_weight`（1–10）、`gamma`（0–5）、`lambda`/`alpha`、`subsample`、`colsample_bytree`。
- 调参顺序：固定 $eta=0.1$ 用 CV 定 `nrounds` → `max_depth`/`min_child_weight` → `gamma` → 行/列采样 → 正则 → 最后减小 `eta` 增大轮数（早停：验证损失连续若干轮不降就停）。
- GBDT 三实现：XGBoost（二阶 + 正则 + 稀疏感知 + 列块并行）、LightGBM（直方图、Leaf-wise 生长、GOSS、EFB，快省内存）、CatBoost（有序目标编码、原生类别特征、Ordered Boosting）。

== 4.4 聚类算法
*K-Means*：无监督划分聚类，最小化簇内平方误差和（WCSS/SSE）：
$ J = sum_(i=1)^K sum_(x in C_i) norm(x - mu_i)^2 $
+ 随机/启发式选 $K$ 个初始质心（K-Means++ 使初始质心相互远离，降低局部最优概率）。
+ 分配：计算样本到各质心距离，分到最近质心的簇。
+ 更新：新质心 $mu_i = (1/abs(C_i)) sum_(x in C_i) x$（簇内样本均值）。
+ 迭代重复“分配—更新”，直到质心不变/变化很小/达到最大迭代次数。
- 优：简单易实现、原理直观、收敛快、复杂度约 $O(n K t)$，大规模可用 Mini-Batch。
- 缺：K 需人工指定（无先验时难定）；对初始化敏感易陷局部最优；对噪声/异常值敏感（会拉偏质心）；只适合凸球形簇；需标准化。
- K 选择：肘部法（WCSS 随 K 增大持续下降，选下降明显变缓的“肘部”；也可结合业务）；轮廓系数（最大化平均轮廓系数，兼顾簇内紧密度与簇间分离度）。
*层次聚类*：
- 凝聚式（自底向上，主流）：初始每个样本一簇，重复合并“最相似/距离最近”的两簇直到一簇或停止条件；分裂式（自顶向下）从全部样本逐层拆分，复杂度高。
- 簇间距离：单链接（最近样本对；擅长非椭圆、易链式效应、对噪声敏感）；全链接（最远样本对；簇紧凑、对异常值敏感）；平均链接（平均距离；稳健）；Ward（最小化簇内平方和增量；簇较紧凑大小均匀，常用）。
- 树状图 dendrogram：横轴样本、纵轴合并距离；不同高度切割得到不同簇数；无需预设 K、展示完整层级，可解释；复杂度高 $O(n^3)$、合并不可逆、早期错误传播、大数据难。
*DBSCAN（基于密度的聚类）*：簇 = 高密度区域；噪声 = 低密度孤立点；参数 `eps`（$epsilon$ 邻域半径）、`MinPts`（邻域最小点数）。
- 三类点：核心点（$epsilon$ 邻域内点数 ≥ `MinPts`）；边界点（非核心但落在某核心点 $epsilon$ 邻域内）；噪声点（既非核心也不是任何核心点邻居，输出标签 -1）。
- 流程：
  1. 任取未访问点 $p$，统计 $epsilon$ 邻域点数；
  2. 若 ≥ `MinPts`，则 $p$ 为核心点，新建簇，将邻域点加入候选队列；
  3. 从队列继续取点：若是核心点，将其 $epsilon$ 邻域并入该簇（密度可达链式扩张）；
  4. 若 < `MinPts` 且未归簇，暂标噪声（后续仍可能成为边界点）；
  5. 重复直到所有点访问完。
- 优：无需指定 K；能发现任意形状簇（环形/流形）；显式识别噪声、对离群点稳健；无需迭代优化目标。
- 缺：对 `eps`/`MinPts` 高度敏感；簇密度差异大时效果差（全局单一 eps 难兼顾）；高维空间密度难定义；边界点归属依赖访问顺序；变体 HDBSCAN、OPTICS。
- 参数：`MinPts` 通常 ≥ 维度+1（常 4–5 或 $2 times$ 维度）；`eps` 可用 k-距离图拐点选取；复杂度朴素 $O(n^2)$，空间索引（KD-Tree/Ball-Tree）近 $O(n log n)$。

#table(columns: (auto, 1fr, 1fr), table.header([*维度*], [*K-Means*], [*DBSCAN*]),
  [聚类依据], [到簇中心的距离], [点的局部密度],
  [簇形状], [仅凸球形簇], [任意形状簇],
  [簇数], [必须预先指定 K], [自动确定],
  [噪声处理], [无显式噪声，离群点会拉偏中心], [显式识别噪声（标签 -1）],
  [主要软肋], [非球形簇、离群点、初始化], [密度不均、高维、参数敏感],
)

= 5　大数据可视化

== 5.1 概念、作用与发展
*定义*：面向海量、高速、异构数据，利用计算机图形学和视觉编码技术，把高维复杂数据映射为图表、地图、体绘制图像等视觉形式，让人快速感知趋势、聚类与异常。
*两大分支*：*科学可视化 SciVis*（带物理结构/空间连续场：气象场、医学影像、流体仿真、体数据）；*信息可视化 InfoVis*（抽象无结构数据：文本、社交网络、多维表格、交易日志）。
*重要作用*：
+ *观测/跟踪数据*：实时变化图表（如实时路况、监控看板）；
+ *分析数据*：用户交互参与，结合领域知识探索；
+ *辅助理解*：用颜色区分、动画、图结构展示关系（如人立方关系搜索）；
+ *增强数据吸引力*：数据新闻、信息图表。
*发展*：1854 John Snow 霍乱地图（伦敦患者与水井分布→锁定污染水泵）；1857 南丁格尔玫瑰图/鸡冠花图（克里米亚战争死亡原因→推动医疗改善）；20 世纪 50 年代随计算机图形学发展；大数据时代可视化是数据分析最后、对用户最重要的环节。
*感知 vs 认知*：
- *视觉感知 Perception*：传感器采集光信号→提取目标物理信息，回答“在哪里、是什么、有多大”（看见、测量、检出）；
- *视觉认知 Cognition*：在感知结果上结合先验知识与领域机理推理，回答“为什么、会怎样、怎么办”（看懂、理解、推理、决策）；
- 可视化同时服务“看得见”（合理编码降低搜索成本）和“想得通”（交互下钻与联动追溯根因）。

== 5.2 格式塔原则与视觉编码
*格式塔（Gestalt）*：整体先于部分被感知，大脑自动按规律组织视觉元素。
#table(columns: (auto, 1fr, auto, 1fr), table.header([*原则*], [*含义*], [*原则*], [*含义*]),
  [涌现性 Emergence], [整体形象从零散元素中浮现], [闭合性 Closure], [倾向补全缺口、感知完整图形],
  [共同区域 Common Region], [同一封闭区域内的元素视为一组], [连续性 Continuity], [倾向感知连续流畅的线条/路径],
  [接近性 Proximity], [空间靠近的元素自动归组], [多稳定性 Multistability], [模糊图像存在多种交替解释],
  [图形/背景 Figure/Ground], [自动区分主体与衬托背景], [恒常性 Invariance], [变形后仍能识别同一形状],
  [简洁律 Prägnanz], [用最少认知资源感知最简单形状], [相似性 Similarity], [外观相似的元素归为一组],
  [对称与秩序 Symmetry], [对称结构更易被视为整体], [共同命运 Common Fate], [同方向/同步运动的物体归为一组],
)
*视觉编码与设计*：
- *通道精度排序*（Cleveland–McGill）：位置 > 长度 > 角度/斜率 > 面积 > 体积；重要数值优先用位置/长度编码。
- *颜色通道*：色相（类别，建议 ≤ 7–10 类）、亮度（有序、强度）、饱和度；*色彩方案*：顺序 sequential（单向有序）、发散 diverging（围绕中点有正负/高低）、定性 qualitative（类别）。
- *前注意加工*：< 200–250 ms 自动捕捉颜色、大小、方向、位置等突出特征；用冗余编码照顾色盲、避免彩虹色编码连续量。
- *数据墨水比（data-ink ratio）*：最大化有效数据墨水，去除无意义装饰（chart junk）；*lie factor* = 图形尺寸效应/数据尺寸效应，诚实图表应接近 1。
- *图表选择*：比较→条形图；趋势→折线图；分布→直方图/箱线/小提琴；相关→散点图；组成→堆叠条形/树图（饼图慎用）；地图→choropleth；网络→node-link；层次→treemap/sunburst。
- *常见误导/错误*：截断坐标轴；面积/圆形按半径缩放（应 $r prop sqrt("v")$）；双 Y 轴；选择性时间窗；MAUP 可塑性面积单元问题；过度绘制；3D 饼图；脱离基准的差异图。
- *Shneiderman 交互准则*：总览先（Overview first）→ 缩放与过滤（Zoom and filter）→ 按需看细节（Details on demand）。

== 5.3 空间与地理信息可视化
- 数据类型与表达：点/POI（点图、点密度）；线/路径（轨迹线）；区域统计→*专题地图 choropleth*（颜色深浅编码指标）；连续场→*等值线/等值面 isoline/isosurface*；离散点→*热力图*（核密度估计）；地形→*3D 地形 DEM*；时空变化→时间轴动画地图。
- 注意：区域指标要归一化（按面积/人口，避免大区域主导）；颜色分级与图例清晰；等值线密集=变化剧烈、稀疏=平缓；注意投影与地理数据质量。
- 工具：专业 GIS（ArcGIS、QGIS、SuperMap、MapGIS）；Python（GeoPandas、Folium、Matplotlib+Basemap、Cartopy、Plotly Express）；Web 地图（Leaflet、Mapbox、高德/百度地图 JS API、Google My Maps）。

== 5.4 时变数据可视化
- 方法：折线图、小多图 small multiples、堆叠面积图、日历热力图、时间线/Gantt 图、动画时间轴。
- 要点：固定时间窗与合理聚合粒度；标注缺失值；累计/堆叠图注意基线变化；避免选择性时间窗误导。

== 5.5 文本数据可视化
- 方法：*词云*（字号≈词频，直观但精确性差、顺序无序）；*词频条形图*（精确可比较）；*LDAvis 主题气泡图*（主题分布/词语关联，交互）；*情感分析堆叠条形图*；*共现网络/知识图谱*；*时间线趋势*；*t-SNE/UMAP 文档嵌入投影*。
- 工具：WordCloud、jieba、spaCy、Gensim+pyLDAvis、Tableau、Cytoscape/Gephi、Plotly。
- 选择：快速看关键词→词云/词频条形；找隐含主题→LDAvis/BERTopic；看情感→情感堆叠图；验证聚类→t-SNE/UMAP。

== 5.6 图结构可视化
- 形式：*node-link*（直观，稠密易成“毛线球 hairball”）；*邻接矩阵*（无重叠、适合稠密/小图、看分块模式）；*边捆绑 edge bundling*；*力导向布局*（Fruchterman–Reingold，簇状结构直观）；弧图 arc diagram。
- 编码：节点大小/颜色（中心性、类别、权重）、边宽/颜色（关系强度）。
- 工具：Gephi、Cytoscape、Graphviz、NetworkX、ECharts。

== 5.7 树结构可视化
#table(columns: (auto, 1fr, auto), table.header([*方法*], [*特点/读图*], [*工具*]),
  [节点连线树], [父节点在上、子节点在下；看路径/层级；可折叠展开], [D3 tree、Graphviz dot、ECharts tree],
  [径向树 radial], [从根向外辐射；看整体结构与分支分布], [D3 linkRadial、ECharts tree],
  [树状图 dendrogram], [层次聚类结果、纵轴距离/合并高度], [D3 cluster、SciPy dendrogram],
  [矩形树图 treemap], [嵌套矩形面积编码占比；找容量大户], [D3 treemap、ECharts、Plotly],
  [旭日图 sunburst], [同心环层级，适合下钻、看层级+组成], [D3 partition、ECharts、Plotly],
  [冰柱图 icicle], [层级条带，保留祖先上下文], [D3 partition、Plotly icicle],
  [圆形打包 circle packing], [嵌套圆，观察分组边界与从属关系], [D3 pack、Observable],
)

== 5.8 高维数据可视化
#table(columns: (auto, 1fr), table.header([*方法*], [*核心思想 / 读图与局限*]),
  [散点图矩阵], [两两特征散点；(高维)子图拥挤、耗时],
  [平行坐标], [每个样本一条折线跨多个归一化坐标轴；轴顺序影响模式；可刷选子集],
  [热力图], [矩阵数值/相关矩阵；色标与排序影响读图；相关≠因果],
  [雷达图], [每个样本多边形；适合少对象少变量；面积/轴序易失真],
  [PCA], [无监督线性，保留全局方差；看载荷与得分；仅线性],
  [MDS], [距离/相异度矩阵→低维保距；Stress 衡量拟合],
  [Isomap], [近邻图测地距离 + MDS；展开非线性流形],
  [t-SNE], [无监督非线性，保局部邻域；簇间距离/大小易失真；perplexity 敏感],
  [UMAP], [模糊近邻图，保局部+部分全局；快、可复现性较好；n_neighbors/min_dist 敏感],
  [LDA], [有监督，寻找类别判别方向；最多 $C-1$ 维；需标签],
)
- 选型：快速看相关性→散点矩阵/热力图；少变量对比→雷达图；线性降维→PCA；距离保持→MDS；非线性可视化→t-SNE/UMAP；有标签→LDA。
- 工具：Python scikit-learn/seaborn/matplotlib/plotly/bokeh/dash/openTSNE/umap-learn；R prcomp/MASS/Rtsne/uwot/ggplot2/GGally/ComplexHeatmap/Shiny；Orange；TensorBoard Embedding Projector。
- 可复现流程：缺失/异常处理→缩放→PCA 基线→非线性降维→固定种子调参→回到原始特征验证；记录参数、样本与随机种子。

== 5.9 可视化交互与工具
*5 种交互模式*：
- *悬停（Hover/Tooltip）*：即时查看数值、单位、属性详情；
- *刷选（Brushing）*：选择/框选数据并高亮、过滤或灰显其余（图形-背景）；
- *下钻（Drill-down）*：从汇总层级深入到省市/门店/明细；
- *联动（Linking）*：多视图的选中/刷选/悬停同步，揭示跨维度关联；
- *重构/切换（Reconfiguration）*：重排、换图表类型、换维度/缩放视角。
*作用*：补全细节、降低认知负荷、支持试错式探索、从展示结果走向支持推理；前沿方向：智能生成（自然语言生成图表）、智能分析/归因、语义交互与 VR/AR 沉浸式可视分析。
*可视化工具类型与代表*：
#table(columns: (auto, 1fr), table.header([*类型*], [*代表产品/库*]),
  [入门/BI 表格], [Excel（简单易用，样式有限）、Tableau（拖拽式桌面 BI）、大数据魔镜（国产 BI/分析）],
  [信息图表/编程], [Google Chart API（URL 参数生成图表）、D3.js（复杂图表/布局/交互）、Visual.ly、Processing、NodeBox],
  [统计分析], [R（ggplot2 等）、Weka（数据挖掘）、Gephi（社交网络图谱）],
  [地图], [Google Fusion Tables、Modest Maps（最小地图库）、Leaflet（轻量移动）、Polymaps、OpenLayers、QGIS],
  [时间线], [Timetoast、Xtimeline、Timeslide、Dipity],
)
*经典案例*：全球黑客攻击活动地图（蜜罐，线=攻击）；互联网地图（网站流量映射为星球大小、链接频率为距离）；编程语言影响力关系图（节点=语言、边=影响）；世界国家健康与财富关系（1810–2010 多国 3D 动画）；3D 可视化互联网地图 App（Peer 1，网络服务商/交换中心，可旋转缩放）。

= 6　Hadoop（教材第 2 章）

== 6.1 概述、特性与版本
*Hadoop*：Apache 开源的分布式计算平台（Java 开发），核心是 HDFS + MapReduce；HDFS 是 GFS 的开源实现，MapReduce 是 Google MapReduce 的开源实现。
*特性*：高可靠性、高效性、高可扩展性、高容错性、成本低、运行在 Linux、支持多种编程语言。
*发展简史*：2002 Apache Nutch/Lucene（Doug Cutting 等）→ 2003 Google GFS 论文 → 2004 NDFS + MapReduce 论文 → 2005 Nutch 实现 MapReduce → 2006 独立项目 Hadoop → 2008 成为 Apache 顶级项目；2008/2009 排序 1TB 数据先 209s 后 62s（体现批处理能力）。
*主要版本*：
- Hadoop 1.x：HDFS + MapReduce 1.0（JobTracker/TaskTracker）。
- Hadoop 2.x：HDFS Federation + YARN（资源管理与调度分离）+ HDFS HA。
- Hadoop 3.x：JDK 1.8+；HDFS 纠删码 erasure coding（降冗余开销）；多 NameNode 支持；Map 级本地优化；cgroup 限制内存/磁盘 IO 隔离。

== 6.2 Hadoop 生态系统
#table(columns: (auto, 1fr, auto), table.header([*组件*], [*功能 / 定位*], [*来源/说明*]),
  [HDFS], [分布式文件系统：流式访问、超大数据集、廉价服务器、一次写多读], [GFS 开源实现],
  [HBase], [高可靠、高性能、面向列、可伸缩分布式数据库，基于 HDFS], [BigTable 开源实现],
  [MapReduce], [并行编程模型：“分而治之”，Map + Reduce，处理 >1TB 数据], [Google MapReduce 开源],
  [Hive], [数据仓库；HiveQL → MapReduce，适合 SQL 离线分析], [类 SQL],
  [Pig], [数据流语言（Pig Latin）与运行环境；半结构化处理/ETL；自动转 MapReduce], [高层抽象],
  [Mahout], [机器学习算法库：聚类、分类、推荐、频繁项挖掘], [算法库],
  [ZooKeeper], [分布式协调：锁、命名、状态同步、配置管理；类似文件树], [Chubby 开源],
  [Flume], [日志采集、聚合、传输；高可用、高可靠分布式], [Cloudera],
  [Sqoop], [SQL-to-Hadoop：关系数据库 ↔ HDFS/HBase/Hive；基于 JDBC，支持增量导入], [数据同步],
  [其他], [Ambari（Web 集群部署管理）、Oozie（工作流调度）、Tez（DAG 优化）、Kafka（发布订阅）、Spark/Flink], [生态扩展],
)

== 6.3 安装与配置（重点命令/路径）
*单机/伪分布式安装步骤*（Linux）：
+ 创建 hadoop 用户：`sudo useradd -m hadoop -s /bin/bash`；`sudo passwd hadoop`；`sudo adduser hadoop sudo`；`su - hadoop`。
+ 安装基础工具：`sudo apt-get update`；`sudo apt-get install vim openssh-server`。
+ SSH 免密登录：`ssh localhost` → `cd ~/.ssh/` → `ssh-keygen -t rsa` → `cat ./id_rsa.pub >> ./authorized_keys`。
+ 安装 JDK 1.8：解压到 `/usr/lib/jvm`；编辑 `~/.bashrc` 设置 `JAVA_HOME`、`JRE_HOME`、`CLASSPATH`、`PATH`；`source ~/.bashrc`；`java -version` 验证。
+ 安装 Hadoop（如 3.1.3）：解压到 `/usr/local`，重命名为 `hadoop`；`chown -R hadoop ./hadoop`；`./bin/hadoop version`。
+ 单机模式 grep 示例：`./bin/hadoop jar /usr/local/hadoop/share/hadoop/mapreduce/hadoop-mapreduce-examples-3.1.3.jar grep ./input ./output 'dfs[a-z.]+'`；`cat ./output/*`。
*伪分布式配置*：
- `core-site.xml`：`hadoop.tmp.dir` = `file:/usr/local/hadoop/tmp`；`fs.defaultFS` = `hdfs://localhost:9000`（旧版 `fs.default.name` 同义）。
- `hdfs-site.xml`：`dfs.replication` = `1`；`dfs.namenode.name.dir` = `file:/usr/local/hadoop/tmp/dfs/name`；`dfs.datanode.data.dir` = `file:/usr/local/hadoop/tmp/dfs/data`。
- 格式化：`./bin/hdfs namenode -format`；启动：`./sbin/start-dfs.sh`；`jps` 应看到 NameNode、DataNode、SecondaryNameNode（启动 YARN 时还有 ResourceManager、NodeManager）；Web UI `http://localhost:9870`。
- HDFS 操作：`./bin/hdfs dfs -mkdir -p /user/hadoop`；`-mkdir input`；`-put ./etc/hadoop/*.xml input`；运行示例 jar；`-cat output/*`。
- 重跑作业先删输出目录：`./bin/hdfs dfs -rm -r output`；停止：`./sbin/stop-dfs.sh`。
= 7　HDFS（教材第 3 章）

== 7.1 分布式文件系统与 HDFS 目标
*分布式文件系统*：Client/Server 架构，多节点组成集群（机架内 8–64 个节点），以块为单位存数据，Master 管理元数据/命名空间，Slave 存数据。
*设计需求*（教材）：透明性（访问/位置/性能伸缩；HDFS 部分访问透明、完全位置透明/性能伸缩透明）；并发控制（HDFS 同一时刻只允许一个程序写文件）；文件复制（多副本）；异构性（Java 跨平台）；可伸缩性；容错（多副本 + 自动检测恢复）；安全（较弱）。
*设计前提*：普通服务器集群中“硬件出错是常态，而非异常”，故内置持续监视、错误检查、容错与自动恢复机制。
*设计目标（简答常考，也即优点/特点）*：
+ 兼容廉价硬件：自动检测故障并恢复，保证数据完整性；
+ 流数据读写：面向批量处理，高吞吐、放松 POSIX 要求；
+ 大数据集：GB~TB 级文件、千万级文件；
+ 简单文件模型：“一次写入、多次读取”，关闭后只能读；
+ 跨平台可移植：Java 实现，有 JVM 即可运行。
*主要局限（简答常考）*：
- 不适合低延迟/实时访问：高吞吐换来高延迟；低延迟场景选 HBase；
- 无法高效存储大量小文件：①NameNode 元数据常驻内存（文件/目录/块约 150B，1000 万文件 ≈ 3GB）；②MapReduce 产生过多 Map 任务，进程管理开销大；③读取需频繁在 DataNode 间跳转；
- 不支持多用户写入和任意位置修改：同时只允许一个写者，且仅支持追加（append）；
- 其他：安全性较弱；不支持硬连接/软连接。

== 7.2 块（Block）
- HDFS 默认块大小：教材 64MB；Hadoop 2.x/3.x 默认 128MB；副本数默认 3。
- 大块优点：支持大规模文件存储；简化存储管理（块大小固定、寻址简单）；适合数据备份/传输；减少 NameNode 元数据量（块数少）。
- 块过大缺点：Map 任务数减少、降低 Map 并行度；单任务失败重算代价大；小文件仍会占一个块/大量元数据。
- 块是逻辑存储单位，不要求每个块占满磁盘物理块。

== 7.3 NameNode 与元数据
*NameNode（主节点/Master）*：管理文件系统命名空间、目录树、文件→块映射、块→DataNode 映射、权限等元数据；接收客户端请求；调度副本放置/心跳监控。
- *元数据组织*：*FsImage*（命名空间/文件块映射的持久化快照）+ *EditLog*（记录增删改等操作日志）。
- 启动流程：加载 FsImage → 应用 EditLog 中的操作 → 生成新的 FsImage 和空 EditLog；启动期间处于*安全模式*（只读，等待 DataNode 块汇报）。
- *块位置不持久化*：NameNode 不保存“块→DataNode”位置映射，启动后由 DataNode 通过块汇报重建；NameNode 从不主动向 DataNode 发起 RPC，靠 DataNode 定期心跳 + 块列表汇报。
*DataNode（从节点/Slave）*：实际存储数据块；周期性向 NameNode 发送心跳和块列表；执行客户端读写请求、流水线复制。
*SecondaryNameNode*：*不是热备 NameNode*！只是 checkpoint 助手：定期从 NameNode 拉取 FsImage/EditLog，合并生成 `FsImage.ckpt`，再传回替换；可降低 NameNode 重启恢复时间。局限：两次 checkpoint 之间新写入可能丢失；不能自动切换；HA 中才有真正的 Standby 热备。

== 7.4 HDFS 体系结构与存储原理
*体系结构*：单 NameNode + 多 DataNode 的主从架构；单一命名空间；NameNode 管理元数据、DataNode 存数据；客户端不属于 HDFS；提供 Shell 和 Java API。
*通信协议*：全部基于 TCP/IP；客户端主动连 NN 用“客户端协议”，NN↔DN 用“数据节点协议”，客户端↔DN 用 RPC；NN 从不主动发起 RPC。
*只设一个 NameNode 的好处*：简化系统结构；数据不脱离 NN 控制；用户数据不经过 NN（减轻中心负担、方便管理）；多 DN 可并发传数据、提高访问速度。
*单 NameNode 局限*：命名空间受内存限制（文件/块数上限）；单点性能瓶颈；租户/程序隔离性差；单点故障（可用性差）。
*冗余副本（rack-aware）*：默认 3 副本，*3 个优点*：加快数据传输（多客户端并发读不同副本）、容易检查数据错误、保证可靠性（节点故障不丢数）。
- 放置策略：①第 1 副本写本地/客户端所在机架（客户端在集群外则选较空闲节点）；②第 2 副本写不同机架的节点；③第 3 副本写与第 1 副本同机架的不同节点；④更多副本随机放。
- 跨机架放置理由：机架故障时其他机架副本仍可用；多机架并行读提高速度；便于负载均衡与错误处理；同机架内带宽更大，故读优先同机架/最近副本。
*流水线复制（pipelining）*：客户端把数据切成 4KB packet，先写 DataNode1 → DataNode2 → DataNode3 链式转发，ACK 沿流水线逆向返回；兼顾带宽与容错。
*容错机制*：
- NameNode 故障：元数据备份到 NFS 等共享存储 + 利用 SecondaryNameNode 的 FsImage 恢复（人工/HA）。
- DataNode 故障：心跳丢失判定宕机 → 查找该节点上的块 → 从其他副本复制补足副本。
- 数据损坏：块校验和（MD5/SHA-1 等）存隐藏文件；读取时校验失败报告 NameNode 坏块，改读其他副本。

== 7.5 读/写流程
*读数据过程*：
+ 客户端调用 `FileSystem.open()`，DistributedFileSystem 返回输入流 `FSDataInputStream`（内部封装 `DFSInputStream`）。
+ `getBlockLocations()` RPC 调用 NameNode，获得文件开头数据块的位置及保存该块的所有 DataNode 地址（按距离客户端排序）。
+ 输入流按排序选择最近 DataNode 建立连接。
+ 调用 `read()` 读取数据；块读取完毕关闭与该 DataNode 连接。
+ 通过 `getBlockLocations()` 查找下一个数据块位置（元数据可缓存/局部缓存）。
+ 选择下一个块的最优 DataNode 继续读取。
+ 全部读取完后 `close()` 关闭输入流和文件系统连接。
*写数据过程*：
+ 客户端调用 `create()`，DistributedFileSystem 创建输出流 `FSDataOutputStream`（封装 `DFSOutputStream`）。
+ RPC 调用 NameNode 创建文件条目（检查文件是否存在、权限等）；
+ 客户端 `write()`：数据拆分成 packet 写入内部数据队列。
+ 向 NameNode 请求分配 DataNode 流水线列表（满足副本数与机架策略）。
+ packet 沿 DataNode 流水线依次写入并缓存，ACK 沿流水线返回；队列确认后继续发送。
+ 写完调用 `close()`，通过 `complete()` RPC 通知 NameNode 提交文件；等待副本确认。

== 7.6 HDFS Shell 与 Java API（关键类/命令）
*Shell 命令*（`hadoop fs ...` 或 `hdfs dfs ...`）：
- 查看：`-ls`、`-ls -R`、`-cat`、`-tail [-f]`、`-stat`、`-du`；目录：`-mkdir [-p]`；文件：`-touchz`。
- 上传/下载/复制/移动：`-put`、`-moveFromLocal`、`-copyFromLocal`、`-get`、`-getmerge [-nl]`、`-copyToLocal`、`-cp`、`-mv`、`-rm`、`-rm -r`。
- 其他：`-chmod`、`-chown`、`-chgrp`、`-setrep [-R]`、`-test -[ezd]`、`-text`、`-expunge`。
- Web UI：`http://[NameNodeIP]:9870`（旧版本 50070）。
*Java API 关键类*：
- 配置与入口：`Configuration`（自动加载 `core-default.xml`、`core-site.xml`、`hdfs-site.xml`；`conf.set` 优先级更高）、`FileSystem`（HDFS 实现为 `DistributedFileSystem`）、`Path`；
- 输入输出流：`FSDataInputStream`、`FSDataOutputStream`；
- 状态与过滤：`FileStatus`、`PathFilter`。
*读文件关键流程*：
+ `new Configuration()` → 设置 `fs.defaultFS`（如 `hdfs://localhost:9000`）与 `fs.hdfs.impl`；
+ `FileSystem.get(conf)` → `fs.open(new Path("test"))` 得 `FSDataInputStream`；
+ 字节流 `InputStreamReader` → 字符缓冲 `BufferedReader` → `readLine()` → 关闭流与文件系统。

= 8　HBase（教材第 4 章）

== 8.1 概述与 BigTable
*BigTable*：Google 分布式存储系统，用于互联网搜索索引；基于 GFS + MapReduce + Chubby；可处理 PB 级数据、上千台机器；特点：广泛应用性、可扩展性、高性能、高可用性；数据模型为稀疏、分布、持续多维排序映射；早期 read-friendly、write-unfriendly。
*HBase 与 BigTable 对应*：GFS → HDFS；MapReduce → Hadoop MapReduce；Chubby → ZooKeeper。
*HBase 定位*：高可靠、高性能、面向列、可伸缩的分布式数据库；目标处理数十亿行、数百万列的大表；运行在廉价集群上水平扩展；底层数据存 HDFS，MapReduce/Spark 可离线分析同一份数据，ZooKeeper 提供协调，Sqoop 导入关系数据库，Pig/Hive 提供高层访问。
#table(columns: (auto, 1fr, 1fr), table.header([*对比项*], [*HBase*], [*传统关系数据库 RDBMS*]),
  [数据类型], [未经解释的字符串 / byte[]], [丰富的数据类型（int/date 等）],
  [数据操作], [插入、查询、删除、清空；无复杂多表 JOIN], [丰富 SQL，支持多表 JOIN、连接、视图等],
  [存储方式], [按列族存储（面向列）], [按行存储],
  [索引], [仅支持基于行键的索引], [可建多个索引、复合索引],
  [数据维护], [更新生成新版本、保留旧版本], [更新直接覆盖旧值],
  [可伸缩性], [水平扩展（增加 RegionServer）], [垂直扩展（纵向升级硬件）为主],
  [事务/一致性], [单行原子；无跨行/多表事务（No JOIN 是设计取舍）], [支持 ACID 强事务],
)
*访问接口*：
- 编程接口：Native Java API（最常用高效，配合 MapReduce）；Thrift / REST Gateway（异构语言、HTTP）；
- 交互工具：HBase Shell（命令行，最简单）；
- 生态集成：Pig（Pig Latin 统计）、Hive（类 SQL 查询）。

== 8.2 数据模型
*数据模型*：稀疏、多维、持久化、排序映射；可看作 4 维坐标 `[行键, 列族, 列限定符, 时间戳]` → 值（字节数组，无数据类型）。
- *表*：由行和列组成，列划分为若干列族。
- *行键 Row Key*：任意字符串，最大 64KB（通常 10–100B），唯一，按字典序排序存储；支持 3 种访问：单行键查找、行键区间扫描、全表扫描。
- *列族 Column Family*：建表时必须预先定义；基本访问控制单元；数量较少（一般几十个），不宜频繁修改；同列族数据物理上存储在一起；权限、压缩、版本、统计以列族为单位。
- *列限定符 Column Qualifier*：不需要预先定义，可随时动态添加；不同行的限定符可以不一致；列名以列族为前缀 `family:qualifier`。
- *单元格 Cell*：由行键 + 列族 + 列限定符确定；同一单元格保存多个版本，按时间戳索引。
- *时间戳 Timestamp*：64 位整数，由 RegionServer 自动生成或用户指定；版本按时间戳降序排列；不指定时间戳时返回最新版本；版本回收可保留最近 $n$ 个版本或一段时间范围。
- *概念视图*：稀疏表；空单元格不存储、读取返回 null；例：行键 `com.baidu.www`，列族 `contents`/`anchor`，`anchor` 下列限定符 `xmu.edu.cn`、`pku.edu.cn` 等，多个时间戳版本。
- *物理视图*：按列族分开存储；同一列族的行键、限定符、时间戳、值存在一起；空单元格不存。
*行存储 vs 列存储*：行式（NSM）适合 OLTP 整行读写；列式（DSM）按列分解，查询某几列 IO 少、压缩率高、适合 OLAP 分析；缺点是连接/元组重建代价高；HBase 面向列族存储（不是严格每列一个文件）。

== 8.3 体系结构与 Region
*三个功能组件*：库函数（链接到每个客户端）、一个 Master 主服务器、多个 RegionServer。
- *Master*：管理和维护 HBase 表的分区信息、维护 RegionServer 列表、分配 Region、负载均衡；负责建表/修改列族等 DDL；RegionServer 故障时重新分配 Region。
- *RegionServer*：存储和维护分配给自己的 Region，处理来自客户端的读写请求；底层数据写入 HDFS；每个 RS 包含一个 HLog（共享）和多个 Region。
- *客户端 Client*：获得 Region 位置信息后直接从 RegionServer 读写；不依赖 Master；缓存 Region 位置，大多数时候不与 Master 通信（Master 负载很小）。
- *ZooKeeper*：协调服务；Master 选举与监控、RegionServer 上下线监控、记录 Master 地址/元数据表位置等；客户端通过 ZK 获取 Region 位置线索。
*表与 Region*：表按行键范围水平切分成 Region；初始表只有一个 Region，超过阈值后自动分裂成两个；教材默认 Region 大小 100–200MB（2006 年硬件口径），较新版本建议 1GB–2GB；每个 RegionServer 可存 10–1000 个 Region；一个 Region 不会跨多个 RegionServer；Region 标识 = 表名 + 开始主键 + RegionID。
*分裂过程*：Region 数据超阈值 → 触发 split，父 Region 下线 → 分裂成两个子 Region → Master 将子 Region 分配给其他 RegionServer；分裂本身很快，子 Region 先读原文件，compaction 异步写新文件。

== 8.4 Region 定位
*教材三层寻址*：
+ ZooKeeper 文件记录 `-ROOT-` 表的位置；
+ `-ROOT-` 表（只有一个 Region，表名写死）记录 `.META.` 表各 Region 的位置；
+ `.META.` 表（可由多个 Region 组成）记录用户表各 Region 的位置及 RegionServer。
- `.META.` 所有 Region 信息存内存；每行约 1KB，128MB / 1KB = $2^17$ 个 Region；三层容量约 $(2^17)^2 = 2^34$ 个 Region。
*现代实现（0.96+）两层寻址*：去掉 `-ROOT-`，`.META.` 改名为 `hbase:meta`；客户端先通过 ZK 定位 `hbase:meta` 所在 RegionServer → 查 `hbase:meta` 找包含目标行键的 Region 及其 RegionServer；客户端缓存位置，缓存失效后重新查询。

*简化原因*：`-ROOT-` 实际只有一行，层数多增加寻址时间与故障点；精简为两层减少复杂度/bug。

== 8.5 运行机制：Store、HLog、Flush、Compact、Split
*Store 结构*：RegionServer 有一个 HLog（WAL）供所有 Region 共享；一个 Region 包含多个 Store（每个列族一个 Store）；每个 Store = MemStore（内存写缓存）+ 多个 StoreFile（磁盘 HFile，块/B+ 树结构，可压缩）。

*写流程*：客户端写请求 → 数据同时写入 MemStore 和 HLog；HLog 写成功（或同步到副本）后才 commit 返回客户端；MemStore 满时异步 flush 为 StoreFile。

*读流程*：先查 MemStore（内存）→ 再查 StoreFile（可用 BlockCache 缓存热点块）→ 合并版本返回最新/指定版本。

*Flush*：MemStore 达阈值 → `Region.flushcache()` 把数据写成新 StoreFile 到 HDFS，清空 MemStore，在 HLog 中记录回放点/标记；RegionServer 重启时检查 HLog，重放上次 flush 之后的写入，再 flush 并删除旧 HLog。

*Compact*：StoreFile 数量达阈值触发合并（小合并/大合并），合并时清理旧版本和删除标记，减少小文件数量、提升查询效率；major compaction 消耗大量 IO、影响在线性能。

*Split*：Region/StoreFile 超阈值自动分裂实现负载均衡；父 Region 下线，两个子 Region 由 Master 分配到不同 RS。

*HLog 原理与恢复*：
- HLog 是 Write-Ahead Log；单个 RegionServer 一个共享，追加写单文件减少寻道、提高写吞吐；缺点是 RS 故障后需按 Region 拆分日志、分发恢复。
- 恢复流程：ZK 心跳超时/会话失效通知 Master → Master 将宕机 RS 的 HLog 按 Region 拆分 → 重新分配 Region 和日志给其他 RS → RS 重放 HLog 到 MemStore → flush 成 StoreFile → 客户端重试。
- Master 故障：ZooKeeper 选举新 Master；期间客户端读写（不依赖 Master）仍可进行，DDL/负载均衡等受影响。

*课堂思考要点*：
- 为什么按列族存储：稀疏表节省空间；只查某几列时减少 IO；同族数据可一起压缩/编码。
- 为什么同时写 MemStore 和 HLog：内存写快 + 日志保证持久化；只写 MemStore 宕机会丢数据，只写 HLog 读取慢；HLog 成功才返回客户端。
- 列族预定义 vs 限定符动态：列族是访问控制/存储压缩单位；qualifier 动态支持宽表、动态字段。
- Region 分裂原因：单 Region 过大/写入热点/负载均衡；不分裂会导致单点压力大、不可扩展。
- HBase vs HDFS：HDFS 一次写多读、顺序批处理、随机读写差；HBase 基于 HDFS 提供实时随机读写（毫秒级）与带索引的表抽象。
- 时间戳多版本：支持历史版本查询、审计、时序业务、数据回溯。
- 无多表 JOIN：设计取舍；海量数据 JOIN 代价高；业务上采用反范式/宽表设计。

== 8.6 HBase Shell 与 Java API（关键命令/类）
*Shell 命令*：
- 交互：`hbase shell`；`help`；`version`；`status 'detailed'`；`list`；`exists 't1'`；`describe 't1'`。
- 建表/改表：`create 't1', {NAME=>'f1', VERSIONS=>5}`；`create 't1','f1','f2'`；预分区 `create 't1','f1',{NUMREGIONS=>15,SPLITALGO=>'HexStringSplit'}` 或 `{SPLITS=>['10','20','30','40']}`；`alter 't1', {NAME=>'f2', VERSIONS=>3}`。
- 删表：先 `disable 't1'`，再 `drop 't1'`（也可 `enable`、`truncate`）。
- 读写：`put 't1','row1','f1:c1','value1',ts`；`get 't1','r1',{COLUMN=>'c1', TIMERANGE=>[ts1,ts2], VERSIONS=>4}`；`scan 't1',{COLUMNS=>..., LIMIT=>..., STARTROW=>..., STOPROW=>..., TIMERANGE=>..., VERSIONS=>..., FILTER=>...}`；`delete 't1','r1','c1',ts`；`count 't1'`。
*Java API 关键类*：
- 连接与管理：`HBaseConfiguration`、`Connection`、`Admin`（建表/删表/启停/列表）；
- 表读写：`Table`（`put`/`get`/`delete`/`getScanner`）、`Put`、`Get`、`Scan`；
- 结果与描述符：`Result`、`ResultScanner`、`TableDescriptor`、`ColumnFamilyDescriptor`。

= 9　NoSQL、CAP/BASE 与大数据计算关键技术

== 9.1 NoSQL 概述
*NoSQL = Not Only SQL*：非关系型数据库的统称；数据模型为键值、列族、文档、图；无固定表结构，通常不支持连接、不严格遵守 ACID；支持灵活水平扩展和海量数据；支持 MapReduce 风格编程。

*三个特点*：
+ *灵活可扩展性*：横向扩展（scale-out）用廉价服务器，而非纵向升级（scale-up）；
+ *灵活数据模型*：摒弃二维关系模式，一个数据元素可存不同类型的值；
+ *与云计算紧密融合*：生于 Web 2.0 海量数据与集群环境。
*兴起原因（关系数据库为何无法满足 Web 2.0）*：
- 海量数据管理：10 亿行表上 SQL 查询效率低；
- 高并发：秒级上万次读写，动态页面静态化等手段失效；
- 高可扩展/高可用：关系库难横向扩展、成本高。
- 关系数据库原有特性成为“鸡肋”：不需要严格事务（微博可丢粉/回滚开销大）；不要求严格读写实时性（粉丝数延迟可见）；通常没有大量复杂多表 SQL 连接（多为单表按主键查询）。

== 9.2 ACID、CAP 与 BASE
*ACID*：Atomicity 原子性（事务内操作全做或全不做）；Consistency 一致性（事务完成数据处于一致状态）；Isolation 隔离性（并发事务互不影响）；Durability 持久性（提交后永久生效）。

*CAP 定理*：分布式系统最多同时满足 C、A、P 中的两个。
- C（Consistency 一致性）：所有节点同一时刻看到相同数据（线性一致性）；
- A（Availability 可用性）：每个请求在有限时间内收到非错误响应；
- P（Partition tolerance 分区容忍性）：网络分区时系统仍能继续运行。
- 网络分区不可避免 → 实际选择 *CP*（分区时拒绝/等待以保一致；如 HBase、BigTable，MongoDB 也常归 CP）或 *AP*（分区时返回可能旧数据以保可用；如 Cassandra、Dynamo、Riak）；*CA* 只在单机成立（MySQL、SQL Server、PostgreSQL，难扩展）。
- 例子：库存 10，Node1/Node2 有副本，网络断开：CP 要求两侧一致才操作，牺牲可用性保一致性；AP 允许各节点直接处理，牺牲一致性保可用性。
*Quorum 机制*：$N$ 个副本，写需写入 $W$ 个节点确认，读需读取 $R$ 个节点。
- $W + R > N$ 为强一致（最小 $W + R = N + 1$）；$W + R <= N$ 为弱一致。
- 例：一主一备同步 $N=2, W=2, R=1$ 强一致；异步 $N=2, W=1, R=1$ 弱一致；HBase 借 HDFS，$W=N, R=1$ 强一致。
*BASE*：Basically Available 基本可用（允许降级/延迟/部分功能损失但服务可用）；Soft state 软状态（状态可无输入而自行变化，相对硬状态）；Eventual consistency 最终一致性（停止写入后一段时间，所有副本最终达到一致）。

*一致性分类*：强一致（更新后后续读立即可见）；弱一致（不保证）；最终一致（弱一致特例：允许暂时旧值，最终读到最新；DNS 是典型）。

- *不一致性窗口*：从更新完成到后续访问能读到最新值之间的时间间隔，依赖网络延迟、系统负载、副本数。
- *最终一致性的 5 种类型*：因果一致性（有因果关系的进程 A 通知 B 后，B 后续读得到新值；无因果进程 C 按一般规则）；读己之所写 read-your-writes（因果特例，自己总看到自己的更新）；会话一致性（同一会话内保证读己之所写，会话结束后不延续）；单调读（已看到某值后，后续不会读到更旧的值）；单调写（同一进程的写操作按顺序执行）。

== 9.3 NoSQL 四大类型
#table(columns: (auto, 1fr, 1fr), table.header([*类型*], [*数据模型 / 代表*], [*适用与优缺点*]),
  [键值 KV], [哈希表 key → value；value 对 DB 不透明、不可按值查询；内存版 Memcached/Redis，持久化 BerkeleyDB/Riak/Voldmort], [缓存、会话、配置、购物车；扩展好、灵活、大量写快；无法存结构化信息、条件查询效率低、常无事务/回滚],
  [列族 Column-Family], [行、列族，同族数据存一起，可按行键定位；BigTable/HBase/Cassandra/GreenPlum], [分布式海量数据存储；查找快、易扩展；功能相对少、多数不支持强事务],
  [文档 Document], [最小单位是文档（JSON/XML/BSON/PDF 等），按 key 定位，可对文档内容建索引；MongoDB/CouchDB], [半结构化数据、内容管理；性能好、结构灵活；缺乏统一查询语法],
  [图 Graph], [顶点 + 边；Neo4j/OrientDB], [社交网络、推荐、路径、依赖分析；灵活、支持图算法；复杂性高、数据规模受限、部分兼容 ACID],
)

== 9.4 NewSQL
*NewSQL*：可扩展、高性能的新一代数据库；兼具 NoSQL 的海量存储管理能力与 SQL/ACID 事务特性；两大共同特点：支持关系数据模型、使用 SQL 作为主要接口。
- 代表：*Spanner*（Google，全球分布式，同步复制，TrueTime 基于 GPS + 原子钟、误差约 10ms，实现外部一致性，支持无锁读事务、原子模式修改、读历史数据不阻塞）；*VoltDB*（内存数据库，号称比传统数据库快约 45 倍）；Clustrix、GenieDB 等。
- 格局：OldSQL（传统关系库）/ NoSQL / NewSQL 三大阵营长期共存。

== 9.5 大数据计算关键技术（课程补充）
*复制（Replication）*：
- 多副本存储提高可靠性、可用性和读扩展能力；HDFS 采用机架感知 3 副本；副本可分散到不同机架/节点。
- 同步复制（强一致、延迟高）vs 异步复制（延迟低、可能丢/旧数据）；主备模型、仲裁（quorum）模型；权衡一致性与可用性（CAP）。
*分片/分区（Sharding/Partitioning）*：
- 水平拆分：把数据按规则分布到多个节点，突破单机存储/吞吐瓶颈；分片键要避免热点、尽量均匀。
- 哈希分片：按 `hash(key) mod N`，分布均匀、范围查询困难；范围分片：按 key 区间，支持范围扫描但易产生热点（HBase Region 按行键范围划分）。
- 一致性哈希：哈希环 + 虚拟节点，节点增删只迁移相邻部分数据；Dynamo/Cassandra 使用，HBase 使用范围分区。
*分布式事务*：
- 跨分片/跨节点 ACID 需求；*2PC 两阶段提交*：协调者先 Prepare（参与者准备并锁资源），全部同意后再 Commit（否则 Abort）；问题：阻塞、协调者单点、资源占用。
- 改进：3PC、Paxos、Raft 共识；柔性事务：BASE、TCC（Try-Confirm-Cancel）、Saga（长事务拆分为可补偿子事务）；在一致性与可用性/性能间权衡。
*资源管理与调度*：
- 管理 CPU、内存、磁盘、网络等资源；YARN 组件：ResourceManager（全局资源管理/调度）、ApplicationMaster（单应用任务调度/监控）、NodeManager（单节点资源/容器管理）、Container（动态资源分配单位）。
- 调度策略：FIFO、Capacity Scheduler（容量保证 + 弹性借用）、Fair Scheduler（公平份额）；考虑数据本地性、推测执行（speculative execution，为慢任务启动备份任务）；Container 相比固定 slot 更灵活高效。

= 10　MapReduce（教材第 7 章）

== 10.1 模型、设计理念与适用场景
*背景*：摩尔定律 2005 年后逐渐失效，转而用集群廉价服务器并行；Google 提出 MapReduce，Hadoop MapReduce 是其开源实现（运行在 HDFS 上对应 GFS）。
*编程模型*：
- Map：`<k1, v1> -> list(<k2, v2>)`；Reduce：`<k2, list(v2)> -> <k3, v3>`。
- Map 输入来自分布式文件系统的文件块；键不要求唯一；中间结果按 `hash(key) mod R` 分区到 R 个 Reduce，形成 `<key, value-list>`。
*设计理念*：
- *计算向数据靠拢*（移动计算比移动数据更经济）：输入/输出存分布式文件系统，Map 中间结果存*本地磁盘*；
- Map 之间、Reduce 之间不通信，用户不能显式发送消息；Map 全部结束后 Reduce 才能开始；只有 Map 考虑数据局部性（Reduce 难以保证）。
- 适用任务/数据集：数据集可分解为许多小数据集，且各子集可完全并行处理（数据独立）；适合离线批处理、数据密集型任务；不适合实时/交互、迭代计算、复杂依赖、细粒度状态更新。
*与传统并行框架对比*：共享内存/存储、刀片/高速网络/SAN 昂贵、扩展差、容错差、需写 how；MapReduce 非共享、普通 PC 便宜易扩展、容错好、只需写 what、面向非实时批处理与数据密集。

== 10.2 MapReduce 1.0 体系结构与执行流程
*四部分*：
- *Client*：提交作业、查看作业状态。
- *JobTracker*（Master）：资源监控 + 作业调度；监控 TaskTracker 与 Job、失败转移；跟踪任务进度与资源；通知 TaskScheduler 分配空闲 slot。
- *TaskTracker*（Slave）：周期性心跳汇报本节点资源/任务进度，接收并执行命令；把资源等量划分为 Map slot / Reduce slot。
- *Task*（Map Task / Reduce Task）：由 TaskTracker 启动，真正执行用户逻辑。
*执行流程*：
+ *InputFormat* 预处理/校验输入，划分 *InputSplit*（逻辑切分，记录位置/长度，非物理切分；通常一个 HDFS 块对应一个 split）。
+ *RecordReader* 将 split 解析为记录，转成 `<k, v>` 供 Map。
+ *Map* 处理并输出中间键值对。
+ *Shuffle*：分区 Partition、排序 Sort、可选 Combine、归并 Merge，生成 `<key, value-list>`。
+ *Reduce* 对相同 key 的 value 列表聚合/计算并输出。
+ *OutputFormat* 校验输出目录/类型并写入分布式文件系统。
*任务数*：Map 任务数 = InputSplit 数（通常与 HDFS 块数/块大小相关）；Reduce 任务数由用户设定（通常略小于 reduce slot 数）。

== 10.3 Shuffle 详解
*作用*：把 Map 输出按 key 分区、排序、合并后交给 Reduce，保证相同 key 的所有 value 进入同一 Reduce，并按 key 分组聚合；是 Map 与 Reduce 的桥梁。

*Map 端 4 步*：
+ 输入数据执行 Map 函数，输出键值对。
+ 写入内存缓存（非立即写盘；键值序列化；默认缓存约 100MB，溢写比例 0.8）。
+ *溢写 spill*：缓存满时按 `hash(key) mod R` 分区、在内存中按 key 排序、可选 Combiner 局部合并，写入磁盘溢写文件并清空缓存。
+ *归并 merge*：把多个溢写文件归并成一个大的本地磁盘文件（分区 + 排序）；溢写文件数大于 `min.num.spills.for.combine`（默认 3）时可再次运行 Combiner。
*Reduce 端 3 步*：
+ *领取/Fetch*：通过 RPC 询问 JobTracker Map 是否完成；完成后从各 Map 机器拉取属于自己分区的数据到本地缓存。
+ *归并*：对拉取到的多个溢写文件归并，相同 key 的 value 合并为列表，可选 Combiner；多轮归并（每轮取 `io.sort.factor` 个文件，默认 10），最终形成若干有序大文件。
+ 把多轮归并得到的若干大文件直接输入 Reduce 任务（不再合并成一个文件），Reduce 按 key 处理 value 列表。
*Combiner vs Merge*：
- Combiner：在 Map 端对相同 key 的 value 做局部聚合，减少写入磁盘和网络传输的数据量；语义上不能改变 Reduce 最终结果（适合求和/求最大值；求平均值需要同时传 sum 和 count）。
- Merge：Shuffle 中把相同 key 的多个 `<k, vi>` 归并为 `<k, <v1,...,vn>>`，不改变值。
- 不是所有 MapReduce 程序都能用 Combiner（聚合需满足结合律/可交换条件；如求平均不能直接用单个平均值做 Combiner）。

== 10.4 WordCount、排序/最大值与矩阵乘法设计
*WordCount*：输入 `<行偏移, 行文本>` → Map 输出 `<单词, 1>` → Shuffle 得到 `<单词, <1,1,...>>` → Reduce 累加 → `<单词, 总次数>`。
- 例：句子 “Whatever is worth doing is worth doing well” → Whatever 1，is 2，worth 2，doing 2，well 1；Map/Reduce 均可配合 Combiner 减少传输。
*常见设计题*：
- *相同单词进入同一 Reducer*：默认 Hash Partitioner 按 `hash(key) mod R` 分区，相同 key 必然同一分区/Reducer；也可自定义 Partitioner。
- *用 4 个 Reducer 排序 [1,100]*：Map 输出 `(x, "")`；自定义范围 Partitioner：Reducer 0 处理 1–25、1 处理 26–50、2 处理 51–75、3 处理 76–100（可写 `partition = min(3, (x-1) div 25)`）；各分区 Shuffle 内部按 key 排序；Reduce 恒等输出；最后按 Reducer 编号拼接得到全局有序。若用 Hash 分区会打乱全局顺序，需要范围分区/二次排序。
- *求最大值（Reducer > 1）*：Map 对每条记录输出 `("max", x)` 或当前 split 局部最大值；若只用单个 key，所有数据进一个 Reducer，其他 Reducer 空闲。并行做法：Map 输出分桶 key（如 `x mod R` 或随机/分片编号），每个 Reducer 求局部最大，再由第二轮作业/客户端汇总全局最大。
- *输入多个整数求最大整数*：本质同上：Map 输出局部最大值或 `(bucket, x)`，Reduce 对同桶取 max，再汇总全局 max。
- *稀疏矩阵乘法（与正文不同的策略）*：只存非零元三元组 `<i, j, v>`；Map 按公共下标 $j$ 连接 M 与 N：M 输出 `(j, ("M", i, v))`，N 输出 `(j, ("N", k, w))`；Reduce 对同一 j 输出所有 `((i, k), v*w)`；第二阶段按 `(i, k)` 求和。仅处理非零元避免全量零元；若某 j 行列非零元多，中间结果仍可能很大（需过滤零值/分块/广播小矩阵优化）。
- *矩阵-向量乘法 vs 矩阵乘法不同策略原因*：矩阵-向量中每个 $M_(i j)$ 只需对应向量分量 $v_j$，可把向量广播到各 Map 一次完成（一个 MapReduce 作业）；矩阵乘法中每个 $P_(i k)$ 需要对所有 $j$ 求 $M_(i j) N_(j k)$ 之和，必须按 $j$ 连接/分组，中间结果规模为各 $j$ 的行列组合，Shuffle 数据量大得多，通常需两阶段或优化。
- *非方阵矩阵乘法一般化*：M 为 $m times n$、N 为 $n times p$；M 三元组输出 `<j, ("M", i, m_(i j))>`（$i <= m$），N 输出 `<j, ("N", k, n_(j k))>`（$k <= p$）；阶段 1 Reduce 输出 `((i, k), m_(i j) n_(j k))`，阶段 2 按 `(i, k)` 求和；不要求方阵假设。
- *中间结果存本地磁盘 vs HDFS*：本地磁盘快、无副本与网络开销、中间结果只消费一次；缺点节点故障中间结果丢失需重算、受本地磁盘容量限制、作业间不共享。HDFS 持久化、容错、可复用，但 IO 延迟高、占存储、网络开销大。
- *HDFS 块 64MB → 128MB 的影响*：块变大 → 块数/Map 任务数减少，NameNode 元数据压力变小、调度开销减少；但 Map 并行度降低、单任务处理更多数据、失败重算代价更大；块过大降低 Map 并行性（教材提及）。

== 10.5 MapReduce 典型应用（关系代数与矩阵运算）
- *选择（Selection）*：Map 过滤满足条件的记录并输出 `<t, t>`，Reduce 恒等输出（也可省略 Reduce）。
- *投影（Projection）*：Map 去掉不需要字段输出 `<t', t'>`，Reduce 去重。
- *并（Union）*：两关系 Map 输出 `<t, t>`，Reduce 去重。
- *交（Intersection）*：Map 以记录为 key 并标记来源，Reduce 仅当两关系都含该 key 才输出。
- *差（Difference）*：Map 标记来源 R/S，Reduce 仅输出只属于 R 的 key/记录。
- *自然连接* $R(A,B) bowtie.big S(B,C)$：Map 将 R 的 `<a,b>` 输出 `<b, ("R", a)>`，S 的 `<b,c>` 输出 `<b, ("S", c)>`；Reduce 对同一 $b$ 做 R×S 配对，输出 `<a, b, c>`。
- *分组聚合*：分组字段作 key，Reduce 对 value 列表做 SUM/COUNT/AVG/MIN/MAX。
- *矩阵-向量乘法*：Map 对每个非零/矩阵元素 $m_(i j)$ 输出 `<i, m_(i j) v_j>`（向量 $v$ 广播到各 Map）；Reduce 对相同 $i$ 求和输出 `<i, x_i>`；向量过大可把矩阵按列/行分块。
- *矩阵乘法*：两阶段串联：阶段 1 自然连接——M 的 $m_(i j)$ 输出 `<j, ("M", i, m_(i j))>`，N 的 $n_(j k)$ 输出 `<j, ("N", k, n_(j k))>`，Reduce 对同一 $j$ 输出所有 `< (i,k), m_(i j) n_(j k) >`；阶段 2 按 `(i,k)` 分组求和得到 $P_(i k)$。
- *Map 任务数为 0?* 若只有 Map 无 Reduce（如过滤、转换）也可以；不是所有程序都需要 Reduce（`setNumReduceTasks(0)`）。

= 11　Hadoop 再探讨与 YARN（教材第 8 章）

== 11.1 Hadoop 1.0 的局限与演进
*Hadoop 1.0 核心（HDFS + MapReduce）的局限*：
+ 抽象层次低：需手写大量 Map/Reduce 代码；
+ 表达能力有限：只有 Map 和 Reduce 两种操作；
+ 开发者需自己管理作业依赖/执行顺序；
+ 难以看到程序整体逻辑；
+ 迭代操作效率低：每轮迭代都要读写 HDFS；
+ 资源浪费：Reduce 必须等所有 Map 完成；
+ 实时性差：只适合离线批处理。
*改进方向*：
- HDFS 单 NameNode 单点故障 → *HDFS HA*（Active/Standby 热备）；
- HDFS 单命名空间、隔离性差 → *HDFS Federation*（联邦）；
- MapReduce 资源管理效率低/JobTracker 负担重 → *YARN*；
- 生态补充：Pig（提高抽象层次）、Oozie（工作流/依赖管理）、Tez（DAG 优化重复操作）、Kafka（统一高效数据交换枢纽）。

== 11.2 HDFS HA（High Availability）
*架构*：Active NameNode + Standby NameNode（两个 NameNode，一主一备）；Active 处理客户端请求，Standby 作为热备份并同步保存足够元数据。
- 元数据同步：通过共享存储/日志（NFS、QJM/JournalNode、ZooKeeper 等）同步 EditLog/状态。
- *DataNode 通信*：DataNode 配置两个 NameNode 地址，同时向两者发送心跳和块位置汇报。
- *ZooKeeper 作用*：保证任一时刻只有一个 Active NameNode（防止“脑裂”/两个管家），负责监控并自动故障切换（ZKFC）。
*HA 解决的问题与局限*：解决单 NameNode 单点故障；但不解决命名空间可扩展性、性能瓶颈与多租户隔离问题。
*HDFS 1.0 单 NameNode 问题*：单点故障；命名空间受 NameNode 内存限制（文件/块数量上限），纵向扩展困难（启动慢、内存清理可能死机）；整体性能受单 NN 吞吐限制；隔离性差（不同程序互相影响）。

== 11.3 HDFS 联邦（Federation）
- 多个相互独立的 NameNode 横向扩展命名空间，每个 NN 管理自己的命名空间和块；共享底层 DataNode 存储。
- 每个 DataNode 向所有 NameNode 注册/心跳/块汇报；每个命名空间对应一个 *块池 Block Pool*（逻辑概念，物理块仍分布在共享 DN 上）。
- 一个 NN 失效不影响相关 DN 继续为其他 NN 服务；客户端通过挂载表 Mount-table 访问多个命名空间。
- 优点：命名空间可扩展性、整体性能更高、隔离性更好；注意：联邦不解决每个 NN 的单点故障，每个 NN 仍需备用节点。

== 11.4 MapReduce 1.0 缺陷与 YARN 架构
*MapReduce 1.0 缺陷*：
+ JobTracker 单点故障；
+ JobTracker “大包大揽”任务过重（资源管理 + 作业调度 + 失败恢复，内存开销大，集群规模上限约 4000 主机）；
+ 资源按任务个数划分，不考虑实际 CPU/内存，两个大内存任务在同一 TaskTracker 易 OOM；
+ 资源划分不合理：CPU/内存等量切分为固定槽，Map slot/Reduce slot 不能通用，资源浪费。
*YARN 设计思路*：“放权”——把 JobTracker 功能拆分：
- 资源管理 → ResourceManager；
- 任务调度/监控 → ApplicationMaster；
- 任务执行 → NodeManager；
- Hadoop 2.0 后 MapReduce 2.0 是纯计算框架，运行在 YARN 上；YARN 是纯资源管理与调度框架。
*YARN 组件功能*：
- *ResourceManager（RM）*：处理客户端请求；启动/监控 ApplicationMaster；监控 NodeManager；资源分配与调度。内部含可插拔 Scheduler（调度器）和 Applications Manager。
- *ApplicationMaster（AM）*：每个作业/应用一个；向 RM 申请资源并分配给内部任务；负责任务调度、监控、容错；向 RM 注册、定期心跳、结束后注销；AM 失败由 RM（Applications Manager）重启。
- *NodeManager（NM）*：单节点资源管理；容器生命周期与 CPU/内存监控；节点健康检查；处理来自 RM 和 AM 的命令；周期性心跳。
- *Container*：动态资源分配单位，封装 CPU、内存、磁盘等资源；替代固定 slot；调度器考虑数据位置就近选择节点。
*YARN 工作流程 8 步*：
+ 客户端提交应用（包含 AM 程序、启动命令、用户程序）到 RM。
+ RM 接收，调度器分配容器；Applications Manager 与该容器所在 NM 通信，启动 AM。
+ AM 向 RM 注册，客户端可查看应用状态。
+ AM 通过 RPC 轮询向 RM 申请资源。
+ RM 以容器形式分配资源；AM 与容器所在 NM 通信要求启动任务。
+ AM 设置运行环境/JAR/二进制，将启动命令写入脚本，在容器中运行脚本启动任务。
+ 各任务向 AM 汇报状态/进度；AM 监控并在任务失败时重启任务。
+ 应用完成后 AM 向 RM 注销并关闭；AM 失败由 RM 重启。
*YARN vs MapReduce 1.0 优势*：
- 客户端 API 兼容；RM 只负责资源管理，任务调度/监控下放 AM；监控分布化（每作业一个 AM）；系统资源消耗大减；
- YARN 可支持多种计算框架（默认 MapReduce，也可运行 Spark、Storm 等，用户可编写对应 AM）；MR 1.0 只能 MapReduce；
- 容器动态分配资源比固定 slot 高效，避免闲置浪费；资源管理更高效。
*YARN 目标*：“一个集群多个框架”：统一资源调度；多框架共享集群，按负载调整资源，提高利用率；共享底层存储避免数据跨集群移动；降低运维成本；可运行 MapReduce、Spark、Storm、Tez、HBase、Giraph 等；类似 Mesos、Torca、Corona、Borg。

== 11.5 Pig、Tez 与 Kafka
- *Pig*：Hadoop 生态组件；类 SQL 的数据流语言 Pig Latin（Filter/GroupBy/Join/OrderBy/用户自定义函数）；简单脚本自动转成 MapReduce 作业并自动优化；适合 ETL（提取/转换/加载）到 Hive；面向批处理，只查大数据集中一小部分仍需全扫描、性能较差；语句序列 `LOAD` → 转换 → `STORE`/`DUMP`；group by/join 涉及 Shuffle 跨 Map/Reduce。
- *Tez*：Apache 开源支持 DAG 作业的计算框架；把 Map 拆成 Input/Processor/Sort/Merge/Output，Reduce 拆成 Input/Shuffle/Sort/Merge/Processor/Output；元操作任意组合成 DAG；去除多余 Map 阶段、减少不必要操作、避免中间结果写 HDFS；Hive 优化后性能可提升约 100 倍；与 Impala/Dremel/Drill 思路不同（后者抛弃 MapReduce 用分布式查询引擎直接执行 SQL；Tez 仍用 MapReduce 但裁剪 DAG、合并作业、减少 HDFS 读写）；可运行在 YARN 上优化 MapReduce/Hive/Pig。
- *Kafka*：LinkedIn 开发的高吞吐分布式发布/订阅消息系统；发布大量消息并实时订阅消费；设计初衷为海量日志/用户行为/运营统计；同时满足在线实时低延迟与批量离线高吞吐；通常作为企业大数据平台数据交换枢纽，统一接入关系库/NoSQL/流处理/批处理，解决数据交换工具重复开发和速率不匹配问题（线上突发数据先写 Kafka 再导入 HDFS）。

= 12　Spark（教材第 10 章）

== 12.1 概述、特点与 Hadoop 对比
*Spark*：UC Berkeley AMP 实验室 2009 年开发、基于内存计算的大数据并行计算框架，面向低延迟数据分析；2013 年成为 Apache 项目；Apache 三大分布式计算开源项目之一（Hadoop、Spark、Storm）；2014 年排序基准 206 节点 23 分钟处理 100TB，而 Hadoop 用 2000 节点需 72 分钟。
*Spark 四大特点*：
+ *运行速度快*：DAG 执行引擎 + 内存计算，内存中比 MapReduce 快约百倍、磁盘快约十倍；
+ *容易使用*：支持 Scala/Java/Python/R，提供 `spark-shell` 交互式编程；
+ *通用性*：SQL 查询、流计算、机器学习、图算法组件无缝整合；
+ *运行模式多样*：Local、集群（Standalone/YARN/Mesos/K8s）、Hadoop/云（EC2）；可读 HDFS/Cassandra/HBase/Hive 等数据源。
*Scala*：多范式（面向对象 + 函数式），运行在 JVM、兼容 Java，并发强、语法简洁、API 优雅；Spark 主语言，支持 REPL；也支持 Java/Python/R。
#table(columns: (1fr, 1fr), table.header([*Hadoop MapReduce 的缺陷*], [*Spark 的改进*]),
  [表达能力有限：只有 Map/Reduce 两种操作], [算子丰富：不局限于 Map/Reduce，支持 map/filter/join/groupByKey 等转换与行动操作],
  [磁盘 IO 开销大：每轮从磁盘读、中间结果写磁盘], [内存计算：中间结果/缓存驻留内存（BlockManager 内存+磁盘），减少 HDFS 读写],
  [延迟高：多阶段作业顺序衔接，前后 IO 大], [DAG 执行引擎：优化任务依赖、流水线执行，适合迭代式数据挖掘/机器学习],
  [只适合离线批处理], [统一支持批处理、交互式 SQL、流处理、ML、图计算],
)
*注意*：Spark 不能完全替代 Hadoop，主要替代 MapReduce 计算模型；可借 YARN 调度、HDFS 存储；对内存/CPU 硬件要求更高。
*BDAS 大数据处理 3 种类型*：
#table(columns: (1fr, auto, 1fr), table.header([*处理类型*], [*时间跨度*], [*代表框架 → Spark 组件*]),
  [复杂批量数据处理], [数十分钟–数小时], [MapReduce、Hive → Spark Core],
  [基于历史数据的交互式查询], [数十秒–数分钟], [Impala、Dremel、Drill → Spark SQL],
  [基于实时数据流的数据处理], [数百毫秒–数秒], [Storm、S4 → Spark Streaming / Structured Streaming],
)
- 另外：机器学习/数据挖掘 Mahout → MLlib；图计算 Pregel/Hama → GraphX。
*Spark 生态系统*（“一个软件栈满足不同应用场景”，BDAS 重要组成；存储仍用 HDFS/S3 等）：
#table(columns: (auto, 1fr), table.header([*组件*], [*功能 / 定位*]),
  [Spark Core], [内存计算、任务调度、部署、故障恢复、存储管理；批处理核心，统一 RDD 抽象],
  [Spark SQL], [处理结构化数据，查询 Hive/HBase 等，统一关系表与 RDD，支持 SQL],
  [Spark Streaming], [高吞吐、容错实时流处理；把流切成小批量作业；输入 Kafka/Flume/TCP；微批非真正毫秒级流],
  [Structured Streaming], [基于 Spark SQL 引擎的可扩展、容错流处理；流批统一 API],
  [MLlib], [机器学习库：聚类、分类、回归、协同过滤等],
  [GraphX], [图计算 API，Pregel 在 Spark 上的重写与优化],
)

== 12.2 架构、核心概念与运行流程
*7 个基本概念*：
#table(columns: (auto, 1fr), table.header([*概念*], [*含义*]),
  [RDD], [分布式内存抽象，只读、分区记录集合，高度受限的共享内存模型],
  [DAG], [有向无环图，反映 RDD 之间的依赖关系],
  [Executor], [工作节点上的执行进程，运行任务并存储数据],
  [Application], [用户编写的 Spark 应用程序],
  [Task], [Executor 上的工作单元（最小执行单位）],
  [Job], [包含多个 RDD 及其操作的作业],
  [Stage], [作业调度单位，一组无 Shuffle 依赖的 Task 集合（TaskSet）],
)
*集群架构*：Cluster Manager（Spark 自带 Standalone / YARN / Mesos）、Worker Node、Driver（每个应用一个控制节点）、Executor（每个工作节点上的进程）。
- Executor 优点：多线程执行任务（比 MapReduce 进程模型启动开销小）；内置 BlockManager 存储模块，可用内存+磁盘保存中间结果/缓存表，减少 HDFS IO。
- 概念关系：1 个 Application = 1 个 Driver + 多个 Job；1 个 Job = 多个 Stage；1 个 Stage = 多个 Task。
*Spark 运行流程 4 步*：
+ Driver 创建 `SparkContext`，与 Cluster Manager 通信、注册并申请 Executor；
+ 资源管理器分配并启动 Executor，Executor 定期发送心跳；
+ `SparkContext` 根据 RDD 依赖构建 DAG，提交 `DAGScheduler` 解析为 Stage，计算依赖后将 TaskSet 提交 `TaskScheduler`；Executor 向 `SparkContext` 申请任务，调度器分发任务并发送应用代码；
+ 任务在 Executor 上运行，结果反馈 `TaskScheduler` → `DAGScheduler`，完成后写数据并释放资源。
- 特点：每个应用专属 Executor 驻留并多线程运行；运行过程与资源管理器无关；支持数据本地性、推测执行、延迟调度等优化。
*部署模式 5 种*：
- Local（单机）；Standalone（Spark 自带 Master+Slave，以统一槽为资源单位）；
- Spark on Mesos（官方推荐，集成自然）；
- Spark on YARN（YARN 调度资源 + HDFS 存储，与 Hadoop 统一部署）；
- Spark on Kubernetes（2.3+ 原生，`spark-submit` 提交）。
*“Spark on YARN”*：Spark 应用运行在 YARN 上，Driver/Executor 以容器形式运行；资源由 YARN ResourceManager 调度，数据存 HDFS；一个集群可同时跑 MapReduce、Spark 等框架。
*从 Hadoop+Storm（Lambda 架构）转向 Spark 的好处*：批处理+流处理统一（但 Spark Streaming 是微批，非毫秒级；毫秒级仍可用 Storm/Flink）；安装配置简单、线程级监控告警；降低硬件/软件维护、任务监控与开发难度；统一硬件计算平台资源池。Hadoop+Spark 统一部署：计算资源按需伸缩；不同负载混搭提高集群利用率；共享底层存储避免数据跨集群迁移。

== 12.3 RDD、依赖与 Stage
*RDD（Resilient Distributed Dataset）*：只读、分区记录的集合；每个 RDD 分多个分区分布在不同节点并行计算；只能由稳定物理存储数据创建，或由其他 RDD 转换创建；粗粒度转换（map/filter/join 等），不适合异步细粒度状态应用；*惰性调用*：转换只记录依赖轨迹，真正计算由行动操作触发。
*典型执行*：创建 RDD → 一系列转换 → 行动操作输出；*血缘 Lineage* 构成 DAG，按拓扑排序执行；支持管道化避免中间数据落盘。
*RDD 的 3 大特性*：
+ *高效容错*：通过血缘重算丢失分区，不需数据复制/日志/回滚；粗粒度操作日志开销小；
+ *中间结果持久化内存*：避免重复计算与频繁磁盘 IO；
+ *存储 Java 对象*：避免序列化/反序列化开销。
*操作类型*：
#table(columns: (auto, 1fr, 1fr), table.header([*类型*], [*含义*], [*典型算子*]),
  [转换 Transformation], [返回新 RDD，惰性记录依赖、不立即计算], [`map`、`filter`、`flatMap`、`groupByKey`、`reduceByKey`、`union`],
  [行动 Action], [触发计算，返回非 RDD 结果（值/数组/写入）], [`count`、`collect`、`first`、`take(n)`、`reduce(func)`、`foreach(func)`],
)
*RDD 依赖*：
#table(columns: (auto, 1fr, 1fr), table.header([*依赖*], [*定义*], [*典型操作与特点*]),
  [窄依赖 Narrow], [父 RDD 的一个分区只被一个子 RDD 的一个分区使用，或多个父分区对应一个子分区], [map/filter/union；无 Shuffle；失败只需重算丢失分区，可并行],
  [宽依赖 Wide], [父 RDD 的一个分区对应子 RDD 的多个分区], [groupByKey/sortByKey；通常伴随 Shuffle；单节点失败可能重算多个父分区，开销大],
)
- 连接操作：协同划分 Co-partitioned 时为窄依赖，非协同划分为宽依赖；判断依据：是否包含 Shuffle。
*Shuffle 机制*：
- 目的：`reduceByKey` 等需要把相同 key 的 value 发到同一机器；
- Map 端 Shuffle Write：每个 Map 任务按 Reduce 分区数创建桶（$m times r$），按分区算法（默认 key hash）写入；最新版可多桶写一个数据文件 + Index 索引文件；
- Reduce 端 Shuffle Fetch：Spark 不强制 Reduce 端归并排序，使用 Aggregator（`HashMap`）逐条插入/累加；内存不足会落磁盘，因此 Spark 虽称内存计算，Shuffle 仍会写磁盘；分区数多减少内存压力但桶/缓冲区内存增加。
*Stage 划分*：
- 依据 DAG 中 RDD 的依赖关系；窄依赖可流水线融合（fusion）合并 fork/join，减少全局同步与中间结果；宽依赖伴随 Shuffle，需等待所有父分区完成，不能流水线；
- 划分方法：从最终 DAG 反向解析，遇到宽依赖断开，遇到窄依赖加入当前 Stage；每个 Stage 是一组无 Shuffle 依赖的任务集合，交给 `TaskScheduler` → Executor。
*RDD 运行过程*：创建 RDD → `SparkContext` 计算依赖构建 DAG → `DAGScheduler` 分解 Stage → `TaskScheduler` 分发 Task 给 Executor。

== 12.4 开发命令与常用 API（重点类/命令）
- 交互式：`./bin/spark-shell`（自动创建 `SparkContext` 对象 `sc`）；
- 读文件/计数：`val textFile = sc.textFile("file:///usr/local/spark/README.md")`；`textFile.count()`；`textFile.filter(line => line.contains("Spark")).count()`；
- WordCount：`textFile.flatMap(_.split(" ")).map(word => (word,1)).reduceByKey(_+_).collect()`；
- 持久化：`cache()` / `persist()`；
- 提交应用：`spark-submit --class "SimpleApp" xxx.jar`；Scala 用 sbt、Java 用 Maven、Python 直接提交；应用需 `SparkContext`/`SparkConf`，本地 `setMaster("local[2]")`。

= 13　课后习题速查（教材指定章节）

#tip[用法：看到题号先回忆关键词，再对照正文对应小节；标注「设计题」的按思路记，不背代码。]

== 13.1 第 1 章 · 大数据概述（1.10，12 题）
- *1. 三次信息化浪潮*：① 个人计算机（信息处理）——计算机普及，处理能力提升；② 互联网（信息传输）——全球互联，信息交流共享；③ 物联网/大数据/云计算（信息爆炸）——传感器与移动终端海量数据，存储与计算能力跃升。
- *2. 数据产生方式阶段*：被动记录阶段（运营式系统记录业务）→ 用户原创内容阶段（Web 2.0，UGC）→ 感知式系统阶段（传感器自动持续产生数据）。
- *3. 4V 特征*：规模大 Volume、类型多 Variety、速度快 Velocity、价值密度低 Value（答题各举一例）。
- *4. 数据爆炸特性*：数据量指数级增长、产生速度不断加快、数据类型多样、来源广泛；价值密度低但总价值大，需靠分析与存储技术挖掘。
- *5. 科学研究 4 阶段*：实验科学（观察归纳）→ 理论科学（模型演绎）→ 计算科学（数值模拟）→ 数据密集型科学发现（第四范式，数据驱动）。
- *6. 对思维方式影响*：全体数据而非随机抽样；容忍混杂而非追求绝对精确；重视相关关系而非因果关系（3 个转变）。
- *7. 大数据决策 vs 数据仓库决策*：数据仓库先有假设/模型再取数据、依赖结构化与抽样、强调因果解释、周期长；大数据先有数据再发现模式、多用全量/多源/非结构化、相关性驱动、实时预测；从“用数据验证假设”转向“让数据说话”。
- *8. 应用例子*：电商个性化推荐、Google 流感趋势（搜索预测疫情）、智慧城市交通调度、金融信用评分/反欺诈、精准医疗与基因分析、设备预测性维护、体育训练分析。
- *9. 关键技术例子*：分布式存储 GFS/HDFS、分布式计算 MapReduce/Spark、NoSQL/HBase、分布式协调 ZooKeeper、数据采集 Flume/Kafka/Sqoop、机器学习/数据挖掘、可视化分析、云计算与物联网。
- *10. 大数据产业层面*：IT 基础设施层 → 数据源层 → 数据管理层 → 数据分析层 → 数据平台层 → 数据应用层。
- *11. 定义*：云计算——通过网络以按需、可伸缩的方式提供计算/存储/网络/软件服务（IaaS/PaaS/SaaS）；物联网——通过传感器、RFID、GPS、二维码等感知设备，按协议把物品与互联网连接，进行信息交换通信，实现识别、定位、跟踪、监控和管理。
- *12. 区别与联系*：大数据是对象与目标（海量数据及其分析价值），云计算是承载手段（基础设施与服务模式），物联网是数据来源与触角（采集物理世界数据）；物联网产生数据→大数据分析→云计算提供存储计算支撑，三者融合（云物大智）。

== 13.2 第 2 章 · Hadoop（2.5，9 题）
- *1. 与 Google 技术关系*：HDFS 是 Google GFS 的开源实现，Hadoop MapReduce 是 Google MapReduce 的开源实现；二者共同构成 Hadoop 核心。
- *2. Hadoop 特性*：高可靠性、高效性、高可扩展性、高容错性、成本低、可运行于廉价 Linux 集群、支持多编程语言（Java 开发）。
- *3. 各领域应用*：互联网（日志/搜索/推荐）、电商（用户画像/广告）、金融（风控/反欺诈）、电信/政务/医疗/制造/科研教育（数据仓库、ETL、批量分析、机器学习）。
- *4. 生态系统及功能*：HDFS 分布式存储；MapReduce 批处理计算；HBase 列式数据库；Hive 数据仓库/SQL；Pig 数据流脚本；Mahout 机器学习；ZooKeeper 协调服务；Flume 日志采集；Sqoop 关系库导入导出；Ambari 部署监控；Oozie 工作流；Tez DAG 执行；Kafka 消息队列。
- *5. JAVA_HOME*：用户级在 `~/.bashrc`（或全局 `/etc/profile`）设置 `export JAVA_HOME=...` 并加入 `PATH`；Hadoop 内也可在 `hadoop-env.sh` 显式指定。
- *6. fs.default.name / fs.defaultFS*：`core-site.xml`（Hadoop 2.x 起属性名为 `fs.defaultFS`）。
- *7. 单机 vs 伪分布*：相同——单台机器、本地测试；不同——单机用本地文件系统、不启动 HDFS 守护进程；伪分布启动 NameNode/DataNode/SecondaryNameNode，使用 HDFS，需配置 `core-site.xml`/`hdfs-site.xml`、格式化并启动 HDFS。
- *8. 伪分布启动进程*：`NameNode`、`DataNode`、`SecondaryNameNode`；若启动 YARN 还有 `ResourceManager`、`NodeManager`（`jps` 查看）。
- *9. 全分布式搭建要点*：统一 JDK/Hadoop 版本与路径；配置 SSH 免密；配置 `core-site.xml`、`hdfs-site.xml`、`mapred-site.xml`、`yarn-site.xml`、`slaves` 并同步各节点；主节点 `hdfs namenode -format`；`start-dfs.sh`/`start-yarn.sh`；`jps` 验证；注意时间同步与防火墙。

== 13.3 第 3 章 · HDFS（3.9，11 题）
- *1. 分布式文件系统设计需求*：透明性、并发控制、文件复制、异构性、可伸缩性、容错性、安全性。
- *2. 如何实现扩展*：元数据与数据分离（NameNode 只存元数据、DataNode 存数据）；NameNode 不保存块位置、由 DataNode 汇报；增加 DataNode 横向扩展容量与吞吐；大块减少元数据；Hadoop 2 的 HDFS Federation 支持多 NameNode 横向扩展命名空间。
- *3. HDFS 块 vs 普通文件系统块*：HDFS 块大（教材 64 MB，Hadoop 2/3 默认 128 MB），块是逻辑存储单位、可分散在多个 DataNode；普通文件系统块小（约 4 KB），文件块通常连续存储。大块减少寻址/元数据与建连开销、利于顺序读写；缺点是大量小文件浪费元数据并降低并行度。
- *4. NameNode / DataNode 功能*：NameNode 管理命名空间、目录树、权限与块映射（块位置启动时由 DataNode 块汇报重建），处理元数据请求；DataNode 存储块、响应客户端读写、周期发送心跳与块列表，执行块的创建、删除、复制。
- *5. 减轻中心节点负担*：块位置不持久化在 NN（启动时由 DN 汇报）；客户端拿到块位置后直接连 DataNode 传数据，NN 不参与数据流；SecondaryNameNode 定期合并 FsImage/EditLog 分担检查点；大块减少元数据条目；客户端可缓存块位置信息。
- *6. 单 NameNode 局限性*：单点故障（NN 挂了集群不可用）、内存容量限制命名空间/文件数、元数据操作性能瓶颈、扩展性受限、无法隔离多租户/多业务。
- *7. 冗余保存策略*：默认 3 副本，机架感知放置——第 1 份本机架某 DN，第 2 份同机架另一 DN，第 3 份不同机架 DN；写入用流水线复制；DN 故障时 NN 自动在其他节点补副本。
- *8. 流水线复制细节*：客户端把数据切分成 packet（约 4 KB）写入发送队列，先发给流水线第 1 个 DataNode；该 DN 本地写盘同时转发给第 2 个，第 2 个再转发第 3 个；ACK 沿流水线逆序返回；若有 DN 失败则重新分配副本节点、重建流水线。
- *9. 错误探测与恢复*：DataNode 定期（约 3 s）向 NN 发心跳；NN 超时（约 10 min）判定 DN 死亡，将其块在其他 DN 复制恢复；数据块带校验和，读取时校验发现损坏则从其他副本复制并通知 NN 删除坏副本；NN 故障由 SecondaryNameNode 辅助检查点或 HA 主备切换恢复；客户端读失败自动换副本。
- *10. 读文件过程*：客户端 `open()` 得到 `FSDataInputStream`（封装 `DFSInputStream`）→ 调用 `getBlockLocations()` 向 NameNode 请求起始块位置（NN 返回按距离排序的 DataNode 列表）→ 选最近 DN 建立连接并 `read()` → 块读完关闭该 DN 连接 → 请求下一块 → 读完 `close()`。
- *11. 写文件过程*：客户端 `create()` → NameNode 检查权限/路径并维护文件元数据、分配 DataNode 列表 → 返回 `FSDataOutputStream`；客户端分 packet 写入内部队列 → NameNode 给出流水线 DN 序列，向第 1 个 DN 发送 packet → 流水线复制、ACK 返回 → 写完 `close()` 并通知 NN complete；失败则重分配 DN 重试。

== 13.4 第 4 章 · HBase（4.8，19 题）
- *1. 与 Hadoop 生态关系*：HBase 运行在 HDFS 之上（底层存储）；用 ZooKeeper 做协调与元数据定位；可接入 MapReduce/Spark 离线分析；Flume/Sqoop 负责数据导入；与 Hive 可集成。
- *2. HBase 与 BigTable 技术对应*：HDFS ↔ GFS；Hadoop MapReduce ↔ Google MapReduce；ZooKeeper ↔ Chubby；HBase ↔ BigTable。
- *3. HBase vs 传统关系数据库*：数据模型稀疏列族 vs 二维表；列族预定义但列限定符可动态增加 vs 固定 Schema；物理按列族存储/底层 HDFS vs 按行存/本地文件；仅单行原子性、弱化跨行事务 vs 完整 ACID；Shell/Java API vs SQL；横向 scale-out vs 纵向 scale-up；不支持 JOIN、复杂查询弱 vs JOIN/索引丰富。
- *4. 访问接口*：HBase Shell、Java API（客户端库）、REST API、Thrift 网关、MapReduce 接口、Pig/Hive/Phoenix 等集成接口。
- *5. 数据模型实例*：表 `Student`（列族 `info`、`score`）；行键 `2015001` 标识一行；列限定符 `info:name`、`info:sex`、`score:math` 等；定位单元格需 `[行键, 列族, 列限定符, 时间戳]` 四维坐标；空列不存数据，体现稀疏。
- *6. 行键/列键/时间戳*：行键 Row Key 唯一标识一行、按字典序排序存储、最长约 64 KB；列键由“列族:列限定符”组成，列族建表时预定义（访问控制与物理存储单元），列限定符可动态添加；时间戳为 64 位整数，每单元格保留多版本，按时间倒序取最新，支持版本回收。
- *7. 概念视图 vs 物理视图*：概念视图是稀疏的多维表，逻辑上可有很多行列；物理视图按列族分开存储（每个列族一个 Store 下的 StoreFile），同一列族数据连续，空单元格不占空间，实际按 key-value 格式存放。
- *8. 功能组件及作用*：客户端库（API，缓存元数据，直接读写 RegionServer）；Master（管理 Region 分配/负载均衡/建表删表/Region 分裂与故障恢复，不参与数据读写）；RegionServer（存储并管理多个 Region，处理客户端读写，负责 MemStore 刷写、StoreFile 合并、Region 分裂）；ZooKeeper（保存 `hbase:meta`/`-ROOT-` 位置、选举 Master、监控 RegionServer 心跳与宕机通知）。
- *9. 数据分区机制*：表按行键范围水平划分为 Region（Region 是分配与负载均衡的基本单位）；Region 随数据增长自动分裂（教材阈值约 100–200 MB），分裂后由 Master 迁移/分配到其他 RegionServer；Region 持久化为 HDFS 上的 StoreFile。
- *10. 分区定位*：旧版三层：客户端 → ZooKeeper → `-ROOT-` 表 → `.META.` 表 → 目标 Region 所在 RegionServer；0.96+ 两层：ZooKeeper → `hbase:meta` 表 → 目标 Region；客户端缓存 meta 表位置和 Region 映射，后续直接访问 RegionServer。
- *11. 三层结构名称与作用*：ZooKeeper 记录 `-ROOT-` 表所在位置（RegionServer）；`-ROOT-` 表记录 `.META.` 表各 Region 的位置；`.META.` 表记录用户表各 Region 的起始行键、范围与所在 RegionServer；用户表存实际数据。`-ROOT-` 只有 1 个 Region、永不分裂。
- *12. 三层结构客户端访问过程*：客户端先连接 ZooKeeper 获取 `-ROOT-` 位置 → 查 `-ROOT-` 得到 `.META.` 位置 → 查 `.META.` 按行键范围得到目标 Region 的 RegionServer → 直接连该 RegionServer 读写数据；将查询结果缓存，减少后续寻址。
- *13. 系统基本架构及组成*：Client（客户端）、ZooKeeper（协调）、Master（管理）、RegionServer（数据服务）；RegionServer 内含 Region → Store（每列族一个）→ MemStore（内存写缓冲/有序）+ StoreFile（HFile）；每个 RegionServer 一个 HLog（WAL）；底层存储在 HDFS。
- *14. RegionServer 读写 HDFS 原理*：每个 Region 对应 HDFS 上一个目录，列族对应子目录；写操作先写 HLog 与 MemStore，MemStore 满后刷写生成 StoreFile（HFile）写入 HDFS；读操作先查 MemStore、再查 StoreFile（配合 BlockCache）；HDFS 提供多副本持久化与容错。
- *15. HStore 工作原理*：HStore = 一个 MemStore + 一个或多个 StoreFile（每列族一个）；写先进入 MemStore，达到阈值后 flush 成新 StoreFile；读按 MemStore → StoreFile（BlockCache 加速）；StoreFile 达到阈值触发 compact 合并（minor/major）以清理旧版本、删除标记、减少小文件。
- *16. HLog 工作原理*：每个 RegionServer 维护一个 HLog（WAL），写请求先写 HLog 再写 MemStore，写 HLog 成功才返回客户端；HLog 记录表名、Region、行键、列族/列、时间戳和操作值；RegionServer 异常宕机后由新 RegionServer 读取 HLog 按 Region 重放（replay）重建 MemStore；日志定期滚动与清理。
- *17. 每 RS 一个 HLog 的优缺点*：优点——日志文件集中、数量少、减少磁盘文件打开/切换开销，写入顺序共享，实现与迁移简单；缺点——多个 Region 共用日志存在写竞争/热点，恢复时需拆分日志并重放该 RS 上所有 Region，故障影响面大、恢复时间长。
- *18. Master 发现 RS 宕机及恢复*：RegionServer 定期向 ZooKeeper 写心跳/建立会话；Master 监听 ZooKeeper 得知 RS 会话过期/宕机；把该 RS 上的 Region 标记为不可用并重新分配给其他 RegionServer；新 RegionServer 先从 HDFS 读取故障节点的 HLog 日志，按 Region 拆分并重放到 MemStore，再刷写/打开 Region；更新 `hbase:meta` 元数据；期间客户端重试并刷新缓存。
- *19. 常用 HBase Shell 命令*：`hbase shell` 进入；`list` 列出表；`create 't','cf'` 建表；`describe 't'` 看列族；`put 't','row1','cf:col','val'` 插入；`get 't','row1'` 查单行；`scan 't'` 全表扫描；`delete 't','row1','cf:col'` 删除单元格；`disable 't'`、`drop 't'` 删表；`count 't'` 统计行数。

== 13.5 第 5 章 · NoSQL 与 CAP/BASE（5.8，16 题）
- *1. NoSQL 含义*：Not Only SQL，非关系型数据库；不强制固定二维表模式、弱化 ACID 强一致与 JOIN，面向海量数据、高并发、灵活结构和横向扩展；并非完全取代关系数据库。
- *2. 关系数据库无法满足 Web 2.0 的方面*：海量数据存储与高并发读写、灵活/半结构化数据建模、横向 scale-out 扩展、高可用与容错、快速迭代的 schema。
- *3. 关键特性为何成“鸡肋”*：强事务与锁机制开销大，阻碍分布式横向扩展；很多互联网场景可接受最终一致/弱一致换取高可用；固定 schema 不适应快速变化的数据；复杂 JOIN 与跨表查询在海量数据下代价过高，且高端服务器纵向扩容成本昂贵。
- *4. NoSQL vs 关系数据库优缺点*：NoSQL 优点——易横向扩展、数据模型灵活、高并发/高可用、可存海量半结构化数据、成本低；缺点——弱事务/弱一致、无统一 SQL、JOIN 与复杂查询弱、生态与运维经验相对少。关系库优点——ACID 强事务、SQL 标准、强一致、JOIN/报表成熟；缺点——扩展难（scale-up）、schema 固定、海量并发下性能/成本瓶颈。
- *5. NoSQL 四大类型*：键值数据库（Redis）、列族数据库（HBase）、文档数据库（MongoDB）、图数据库（Neo4j）。
- *6. 四类适用场合与优缺点*：① 键值：适用缓存、Session、简单高频读写；性能高、结构简单、易扩展；只能按 key 查、复杂查询差。② 列族：适用海量稀疏列、日志/时序、大规模写入与分析；高扩展、高并发写、列式压缩；不支持 JOIN、预定义列族。③ 文档：适用 Web 内容、用户画像、半结构化 JSON；schema 灵活、嵌入查询方便；跨文档事务/JOIN 弱、数据有冗余。④ 图：适用社交网络、知识图谱、推荐、关系路径查询；多跳关系高效；分布式大图难、适用面较窄。
- *7. CAP 含义*：一致性 Consistency（所有节点同一时刻看到相同数据）、可用性 Availability（每个请求都得到响应，不保证最新）、分区容错性 Partition tolerance（网络分区时系统仍可用）；分布式系统 P 必选，在 C 和 A 间权衡，最多同时满足两项。
- *8. CAP 运用例子*：HBase/Bigtable/MongoDB 偏 CP（保证一致性，分区时可能拒绝服务）；Cassandra/Dynamo/Riak 偏 AP（保证可用，最终一致）；单机关系数据库近似 CA（不考虑分区）；实际产品按配置与场景在 C/A 间取舍。
- *9. ACID*：原子性 Atomicity（事务全做或全不做）、一致性 Consistency（事务前后满足完整性约束）、隔离性 Isolation（并发事务互不干扰）、持久性 Durability（提交后永久保存）。
- *10. BASE*：Basically Available 基本可用、Soft state 软状态、Eventually consistent 最终一致性；是对 CAP 中 AP 的实践延伸，牺牲强一致换取高可用。
- *11. 软/硬/无状态*：硬状态——数据库始终保存数据并严格保证一致、一直正确；软状态——允许系统在一段时间内不同步、具有滞后性，状态可变；无状态——服务器不保存请求间上下文/会话，每个请求独立处理，可路由到任意实例。
- *12. 最终一致性*：更新后经过一段时间，所有副本/后续访问最终达到并看到最新一致状态；不保证更新后立即可见，但保证最终收敛。
- *13. 不一致性窗口*：从数据更新完成到所有后续访问都能读到最新值之间的时间窗口；窗口内可能读到旧值，系统需保证窗口有界并尽量缩小。
- *14. 最终一致性类型*：因果一致性、读己之写（read-your-writes）、会话一致性、单调读一致性、单调写一致性。
- *15. NewSQL 定义*：结合 NoSQL 的可扩展/高可用与关系数据库的 ACID 事务和 SQL 能力的新一代分布式关系数据库（如 Spanner、VoltDB）。
- *16. 三者区别*：传统关系库——强 ACID/SQL，但横向扩展困难；NoSQL——易扩展、灵活、弱一致、无统一 SQL 与强事务；NewSQL——保留 SQL 与 ACID 的同时支持分布式横向扩展和高可用（融合两者优点）。

== 13.6 第 7 章 · MapReduce（7.7，20 题）
- *1. 与 Hadoop 关系*：MapReduce 是 Google 提出的分布式计算模型；Hadoop MapReduce 是其开源实现；与 HDFS 同为 Hadoop 核心。
- *2. 适合的任务/数据集*：大规模、批处理、可并行拆分、数据局部性好、一次写多次读的离线分析；数据集应是大文件、可分片、追加写；不适合小数据、强依赖/低并行、低延迟交互、频繁随机更新的任务。
- *3. Map 与 Reduce 输入输出及过程*：Map 输入 `<k1,v1>`（一条记录），经过滤/变换输出中间键值对 `list(<k2,v2>)`；框架按 key 分组排序后，Reduce 输入 `<k2,list(v2)>`，聚合/归约输出 `<k3,v3>`。
- *4. 工作流程*：提交作业（Client→JobTracker/ResourceManager，上传 JAR/配置/分片信息）→ 分配任务到 TaskTracker/NodeManager；InputFormat 切分 InputSplit、RecordReader 将分片解析为 `<k,v>` → Map 处理 → Map 端 Shuffle（内存缓冲、溢写、分区排序、合并）→ Reduce 端 Shuffle（拉取、归并）→ Reduce 处理 → OutputFormat 写 HDFS。
- *5. Shuffle 作用*：将 Map 输出按 key 分区、排序、合并并跨节点传输给对应 Reducer，使同一 key 的所有值汇总到同一 Reduce；是 Map 与 Reduce 之间的数据重分布与同步桥梁，也是主要性能开销。
- *6. Map/Reduce 端 Shuffle*：Map 端——Map 输出先写环形内存缓冲（约 100 MB，阈值 0.8）；溢写时按 Reducer 数分区、按 key 排序、可选 Combiner，写本地磁盘；多个溢写文件归并（merge）成一个分区有序文件。Reduce 端——通过 HTTP/RPC 从各 Map 任务拉取属于自己分区的数据（fetch）→ 归并排序（merge，受 `io.sort.factor` 影响）→ 可选 Combiner/聚合 → 作为有序 `<key,values>` 流交给 Reduce 函数。
- *7. 本地计算与移动计算*：数据存储在哪个 DataNode，Map 任务优先调度到该节点（数据本地性），程序移动到数据所在节点执行；移动计算（代码/作业）比移动海量数据便宜得多，可节省网络带宽、降低延迟。
- *8. Map/Reduce 任务数决定因素*：Map 数由输入分片 InputSplit 数决定（通常 `文件大小/块大小` 向上取整，可自定义）；Reduce 数由用户配置 `mapred.reduce.tasks` 决定，也决定输出文件数和分区数；块大小会影响分片与 Map 数。
- *9. 是否都必须有 Map/Reduce*：不一定；可以只有 Map（map-only）无 Reduce，例如数据过滤/投影/格式转换/清洗，可设 Reduce 数为 0；也允许只有 Reduce 的极少数场景（通常由框架处理）。
- *10. Combiner 与适用性*：Combiner 在 Map 端本地先对相同 key 的中间值做一次局部合并，减少溢写和传输到 Reduce 的数据量；不是所有程序可用——必须满足结合律/交换律且不改变语义（求和、求最大值可用；求平均不能直接把局部平均值再平均，需改为输出 `(sum,count)` 再相除；不能依赖全局计数/排序等）。
- *11. 中间结果存本地 vs HDFS*：本地磁盘优点——速度快、不占 HDFS 带宽与副本存储、临时数据无需持久化、减少网络传输；缺点——节点故障时中间结果丢失需重跑 Map，Reduce 拉取失败需重试。HDFS 优点——可靠可恢复、多 Reduce 共享方便；缺点——写副本/网络/延迟开销大，不必要。
- *12. 块 64 MB → 128 MB 影响*：优点——块数/元数据减半，NN 内存压力降低；Map 任务数减少、寻址与建连开销降低，顺序吞吐提高；缺点——并行度可能下降（Map 数变少）、小文件浪费更明显、数据倾斜/单任务粒度过粗；需按集群和数据规模权衡。
- *13. WordCount 过程*：输入句 “Whatever is worth doing is worth doing well”；Map 每词输出 `(word,1)`；Map 端 Combiner 局部合并为 `(Whatever,1),(is,2),(worth,2),(doing,2),(well,1)`；按 word 分区 Shuffle 到 Reducer；Reduce 对每个 word 的 1 列表求和；输出 `Whatever 1 / is 2 / worth 2 / doing 2 / well 1`。
- *14. 相同单词如何到同一 Reducer*：Map 输出时使用 Partitioner（默认 HashPartitioner）按 key 的哈希值对 Reduce 数取模分区；相同 key 哈希相同→进入同一分区→由同一 Reducer 拉取处理；也可自定义 Partitioner 按业务规则分区。
- *15. 4 个 Reducer 对 [1,100] 排序*：设计范围分区器，将值域划分为 `[1,25]`、`[26,50]`、`[51,75]`、`[76,100]` 四个桶对应 4 个 Reducer；Map 输出 `(x, null)`，Partitioner 按 x 所在范围分配；Shuffle 自动按 key 排序；各 Reducer 顺序输出本区间有序结果，按 Reducer 编号拼接即得到全局正序（逆序同理调整区间或比较器）。
- *16. 求最大值（Reducer>1）设计题*：采用两阶段 MapReduce：第 1 阶段按值域/哈希分到多个 Reducer，Map 输出 `(bucket(x), x)`（可用 Combiner 先取局部最大），每个 Reducer 求本桶最大值并输出 `(bucket, localMax)`；第 2 阶段用 1 个 Reducer 读取所有局部最大值，输出全局最大值；或第 1 阶段各 Reducer 直接输出自身局部 max，再由第二个作业汇总。
- *17. 稀疏矩阵乘法另一策略（设计题）*：若小矩阵 B（或 B 的每一行）可装入内存，采用广播策略（DistributedCache 分发 B）：Map 读取 A 的非零元 `(i,j,a)`，在内存中查 B 的第 j 行所有非零元 `(k,b)`，对每个 `(k,b)` 输出 `((i,k), a*b)`；Reduce 对键 `(i,k)` 的所有值求和，输出 `((i,k), sum)`；无需正文的两阶段自然连接；若 B 也很大则需按块切分/分条策略（列块与行块配对）。
- *18. 输入许多整数、输出最大整数*：Map 对每个整数 x 输出 `("max", x)`；可选 Combiner 对每个 Map 的局部最大值输出 `("max", localMax)`；Reduce 遍历 key 为 `"max"` 的值列表，维护最大值得 `m`，输出 `("max", m)`（单 Reducer）。
- *19. 矩阵-向量 vs 矩阵乘法策略不同原因*：矩阵-向量中向量 V 较小、可广播/分条送到每个 Map，元素 `m_ij` 直接配对已知的 `v_j` 产生 `<i, m_ij v_j>`，按行号 i 聚合即可，一次 MR 完成；矩阵乘法两个矩阵都很大，需按公共下标 j 做自然连接（每个 M 元素与对应 j 的所有 N 元素配对），产生大量中间乘积，再按 `(i,k)` 分组聚合，故需两阶段 MR；两者数据依赖、join 结构和中间数据量不同。
- *20. 非方阵矩阵乘法一般化（设计题）*：设 A 为 n×m、B 为 m×p，C = AB 为 n×p，`c_ik = sum_j a_ij b_jk`。阶段 1（自然连接）：Map 对 A 的每个元素 `a_ij` 输出 `<j,<A,i,a_ij>>`，对 B 的每个元素 `b_jk` 输出 `<j,<B,k,b_jk>>`；Reduce 对每个 j 将同一 j 的 A 列表与 B 列表两两配对，输出 `<<i,k>, a_ij*b_jk>`（对所有 `1<=i<=n, 1<=k<=p`，不要求方阵）。阶段 2（分组聚合）：Map 对 `< (i,k), v> ` 原样输出；Reduce 对每个 `(i,k)` 将所有值求和，输出 `<<i,k>, c_ik>`。维度 n、m、p 均可不同。

== 13.7 第 8 章 · Hadoop 再探讨（8.6，11 题）
- *1. 优化发展两方面*：① HDFS 改进——HDFS HA（高可用）与 HDFS Federation（联邦，多 NameNode 扩展）；② MapReduce 框架改进——YARN 资源管理与调度分离，并延伸出 Pig、Tez、Kafka 等生态计算组件。
- *2. HDFS 1.0 单 NameNode 问题*：单点故障（NN 宕机不可用）、内存瓶颈限制文件/块规模、元数据请求性能瓶颈、扩展性受限、维护/升级不便（重启影响集群）。
- *3. HDFS HA 架构组件及功能*：Active NameNode（对外提供元数据服务、写 EditLog）；Standby NameNode（同步元数据、可做检查点、主挂时接管）；共享存储/JournalNode（QJM）或 NFS（共享 EditLog，保证主备同步）；DataNode（同时向两个 NN 汇报块信息）；ZooKeeper + ZKFC（监控 NN 健康、自动选举主备、防脑裂）；Client（透明访问与故障重试）。
- *4. HA 中 DataNode 与 NameNode 通信*：DataNode 同时向 Active 和 Standby 两个 NameNode 发送心跳和块汇报（block report），两者都保存完整块位置；只有 Active NN 向 DN 下发复制/删除等命令；Standby 据此保持元数据热备，便于快速切换。
- *5. 为什么需要 HDFS 联邦*：解决单 NameNode 的命名空间规模与内存瓶颈、元数据性能瓶颈、单命名空间业务隔离与扩展问题；通过多个独立 NameNode 分别管理独立命名空间、共享 DataNode 存储，实现水平和多业务扩展；不解决单个 NN 的高可用（HA 负责）。
- *6. 块池 Block Pool*：每个命名空间对应一组块集合（Block Pool），由该命名空间的 NameNode 独立管理，有自己的 Block Pool ID；DataNode 可存储多个 Block Pool 的块，按 pool 归属管理；某 NN 失效时只影响其 Block Pool，DN 上其他 pool 的块仍可服务其他 NN，不会误删其他 pool 数据。
- *7. MapReduce 1.0 体系结构问题*：JobTracker 单点故障；同时负责资源管理与作业调度，负载过重（约 4000 节点 OOM）；TaskTracker 固定 slot 划分 Map/Reduce 导致资源利用率低；扩展性差；只支持 MapReduce 一种计算框架。
- *8. YARN 组件功能*：ResourceManager（RM）——全局资源管理/调度，含 Scheduler（分配 Container）与 ApplicationsManager（管理应用）；NodeManager（NM）——单节点资源管理与 Container 生命周期监控、向 RM 汇报；ApplicationMaster（AM）——每个应用一个，向 RM 申请资源、与 NM 协调启动任务、监控容错；Container（容器）——CPU/内存等资源的抽象分配单元。
- *9. YARN 执行 MapReduce 步骤*：① 客户端向 RM 提交应用（JAR、配置、AM 启动信息）；② RM 分配 Container 并通知 NM 启动 AM；③ AM 向 RM 注册并申请运行任务的资源；④ RM 根据调度策略分配资源并与 NM 协调；⑤ NM 启动 Map/Reduce Task 的 Container；⑥ Task 向 AM 汇报进度、状态；⑦ AM 处理失败重试、完成后向 RM 注销并释放资源；⑧ 客户端通过 RM/Web 查看作业完成。
- *10. YARN vs MR 1.0 对比*：YARN 优势——资源管理与作业控制解耦，RM 不做作业协调；支持多计算框架（一个集群多个框架）；无 JobTracker 单点故障和负载瓶颈；扩展性好（分布式 NM/AM）；Container 动态资源分配提高利用率；支持 Tez/Spark 等。劣势——架构组件更多、部署运维与调试更复杂，AM 有额外资源/启动开销；MR 1.0 优势只是结构简单。
- *11. Pig / Tez / Kafka*：Pig——Hadoop 平台上的数据流分析语言（Pig Latin），脚本化表达 ETL/聚合，自动转换为 MapReduce 作业；Tez——基于 YARN 的 DAG 执行引擎，将多个 MR 作业合并为 DAG，减少中间落盘与作业启动开销，供 Hive/Drill 使用；Kafka——分布式发布-订阅消息队列，高吞吐、分区副本持久化，用于日志/数据采集与流处理管道缓冲。

== 13.8 第 10 章 · Spark（10.7，8 题）
- *1. Spark 主要特点*：基于内存计算，速度快（内存中比 Hadoop MR 快 10–100 倍）；易用（Scala/Python/Java/R 高阶 API）；通用（批处理、SQL、流处理、机器学习、图计算一体化栈）；多部署模式（Local/Standalone/YARN/Mesos/K8s）；支持多种数据源（HDFS/Hive/HBase/Kafka/数据库）；RDD 血缘容错。
- *2. Hadoop MR 缺陷与 Spark 优点*：MR 缺陷——中间结果落本地磁盘/多次作业反复读写 HDFS、迭代与交互延迟高、Shuffle 开销大、只有 Map/Reduce 表达受限、作业启动调度开销；Spark 优点——RDD 内存缓存与惰性计算、DAG 执行引擎、算子丰富、迭代计算快、统一栈与低延迟交互。注意 Spark 并非完全替代 MR，超大规模单次批处理仍可用 MR。
- *3. BDAS 三类处理*：批量处理（batch）、交互式查询/分析（interactive）、流处理（streaming）；BDAS 以 Spark 为引擎，配合 Spark SQL/Shark、Spark Streaming、MLlib、GraphX。
- *4. Spark 生态系统*：Spark Core（RDD、调度、内存管理、Shuffle 基础）；Spark SQL（DataFrame/SQL）；Spark Streaming（微批流处理）；Structured Streaming（结构化流）；MLlib（机器学习）；GraphX（图计算）；资源管理 YARN/Mesos/K8s；数据源 HDFS/Hive/HBase/Kafka/关系库。
- *5. Hadoop+Storm 转 Spark 好处*：统一批处理、流处理、SQL、机器学习到 Spark 一套栈，减少组件运维与开发成本；Spark Streaming 微批与批处理共享 API、数据与状态，吞吐高、易扩展；可复用 Hadoop 存储与 YARN 资源。注意 Spark Streaming 为微批处理，不是真正毫秒级，极低延迟仍可用 Storm/Flink。
- *6. Spark on YARN 概念*：Spark 应用运行在 YARN 之上，由 YARN RM 统一分配资源，Spark Driver/Executor 作为容器运行在 NM 上；支持 YARN-cluster（Driver 在 AM 容器）和 YARN-client（Driver 在客户端）两种模式；可与 Hadoop 共享集群资源、HDFS 数据。
- *7. Spark 主要概念*：RDD——弹性分布式只读数据集，可分区的内存数据抽象，惰性转换、血缘容错；DAG——由 RDD 转换依赖形成的有向无环图，表示执行计划；Stage（阶段）——DAG 按宽依赖切分的执行阶段，阶段内窄依赖可流水线执行；Partition（分区）——RDD 的水平数据分片，是并行度与任务划分单位；窄依赖——子 RDD 每个分区只依赖父 RDD 的一个/少数固定分区（map/filter/union），容错代价低、可 pipeline；宽依赖——子 RDD 分区依赖父 RDD 多个分区（groupByKey/join/repartition），需 Shuffle、是 Stage 边界。
- *8. 转换 vs 行动*：转换 Transformation——从已有 RDD 生成新 RDD（map、filter、groupByKey、join 等），惰性执行、只记录血缘不计算；行动 Action——触发实际计算并把结果返回 Driver 或写入外部存储（count、collect、reduce、saveAsTextFile 等）；只有遇到 Action 才提交作业执行 DAG。

== 13.9 第 14 章 · 数据可视化（14.5，4 题）
- *1. 数据可视化概念*：用计算机图形学与视觉编码把数据映射为图形、图像、地图等视觉形式，借助视觉感知与认知辅助理解、分析、发现与传播；含科学可视化与信息可视化。
- *2. 重要作用*：① 观测/跟踪数据（看板、监控）；② 分析数据（交互探索、发现模式/异常）；③ 辅助理解与沟通（降低认知负荷）；④ 增强数据吸引力（数据新闻、信息图）；是分析最后、面向用户的重要环节。
- *3. 工具类型及代表*：BI——Excel、Tableau；图表——Chart API、D3.js、Processing；统计——R、Weka、Gephi；地图——Leaflet、QGIS、OpenLayers；时间线——Timetoast、Dipity；补充——ECharts、Power BI、Plotly。
- *4. 有趣案例*：John Snow 霍乱地图、南丁格尔玫瑰图、Minard 拿破仑东征图、黑客攻击地图、互联网/编程语言影响力关系图、健康与财富 3D 动画、Peer 1 3D 互联网地图。

]
