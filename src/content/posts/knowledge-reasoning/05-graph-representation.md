---
title: '图表示学习'
published: 2026-12-27
description: '图结构数据上的表示学习：从随机游走的节点嵌入到消息传递的图神经网络，梳理图任务、节点相似性的三种定义与深层图编码器的设计思路'
image: ''
tags: []
category: '11-知识表示与推理'
order: 5
draft: false
lang: ''
---

社交网络关注、论文引用、知识图谱、分子化学键、交通路网——都由**节点**与**边**构成，是描述关系数据的通用语言。这类数据没有规则的网格与坐标系，属于**非欧几里得结构**（区别于图像、序列等欧几里得数据）。

## 图的基本概念

- 形式化：$G=(V,E)$，$V$ 为节点集，$E \subseteq V \times V$ 为边集。
- **特征矩阵** $\mathbf{X} \in \mathbb{R}^{|V| \times d}$：每行是一个节点的输入特征；
- **邻接矩阵** $\mathbf{A}$：$A_{ij}=1$ 表示 $i,j$ 有边；无向图对称，有向图不对称；
- **度矩阵** $\mathbf{D}$：对角矩阵，$D_{vv}=d_v=\sum_j A_{vj}$，表示节点 $v$ 的度；
- **邻居集合** $\mathcal{N}(v)$，$\mathcal{N}^+(v)=\mathcal{N}(v)\cup\{v\}$。
- 变体：**无向图 / 有向图**，边可带**权重**或属性；节点和边分属不同类型时为**异构图** $G=(V,E,R,T)$，知识图谱就是典型的异构图。

### 图上的任务

| 层级 | 任务 | 例子 |
| --- | --- | --- |
| 节点级 | 节点分类 / 回归 / 聚类 | 按引用关系判断论文主题 |
| 边级 | 链接预测（关系预测） | 预测节点间缺失或即将出现的边 |
| 子图级 | 子图分类、社区发现 | 识别分子中的功能基团 |
| 图级 | 图分类 / 回归 / 生成 | 分子毒性预测、新材料生成 |

**链接预测**：对尚无连边的候选节点对打分排序，取最高 $k$ 对作为新链接；知识图谱补全是它在带关系类型图上的推广。应用例：推荐系统（预测用户—商品缺失的边）、药物副作用预测（药物—靶点—疾病网络上的边级预测）。

## 图节点嵌入

编码器—解码器框架

- **编码器** $\mathrm{ENC}(v)=\mathbf{z}_v \in \mathbb{R}^d$；**解码器** $\mathrm{DEC}(\mathbf{z}_u,\mathbf{z}_v)$ 常用内积。优化目标：

$$
\operatorname{similarity}(u,v) \approx \mathbf{z}_u^{\top}\mathbf{z}_v .
$$

- 关键选择是**如何定义节点相似度**：直接相连？共享邻居？结构角色相似？相似度定义决定编码方式与训练目标。
- **浅层编码**（embedding lookup 矩阵 $\mathbf{Z} \in \mathbb{R}^{|V| \times d}$）有三个局限：**参数不共享**（$O(|V|d)$）、**直推式**（无法给新节点算嵌入）、**不用节点特征**。

### DeepWalk：游走序列当作句子

- **随机游走**：每步在邻居中等概率随机走，得到访问序列

对每个节点采 $\gamma$ 条长度 $l$ 的游走，序列当「句子」、节点当「词」；在长 $2w+1$ 的滑动窗口内共现的节点对作为「中心节点—上下文节点」正样本，用 Skip-gram 目标训练：

$$
\mathcal{L}=\sum_{u \in V}\sum_{v \in \mathrm{Ctx}(u)}\log P(v \mid \mathbf{z}_u),\qquad
P(v \mid \mathbf{z}_u)=\frac{\exp\left(\mathbf{z}_v^{\top}\mathbf{z}_u\right)}{\sum_{w \in V}\exp\left(\mathbf{z}_w^{\top}\mathbf{z}_u\right)} .
$$

- 与 Word2Vec 同构；优势是**表达性**（结合局部与高阶邻域）、**效率**（只考虑游走中实际共现的节点对）与**并行性**（不同起点可同时独立游走采样）。
- 游走的局部性还带来**适应性**：图中个别点或边变化只影响少数游走序列，不必整图重新采样。

### Node2Vec：有偏随机游走

游走刚从 $t$ 经 $v$ 到达，下一步走向 $x$ 的概率正比于

$$
\alpha(t,x)=
\begin{cases}
1/p, & d(t,x)=0 \\
1,   & d(t,x)=1 \\
1/q, & d(t,x)=2
\end{cases}
$$

- **返回参数 $p$**：$p$ 大则不愿回头、鼓励探索新区域；$p$ 小则在局部打转；
- **探索参数 $q$**：$q>1$ 偏向近处（BFS，强调局部邻域）；$q<1$ 偏向远处（DFS，捕捉社区与结构等价）。
- 设计原则：改变采样分布，就改变向量保留的邻域信息。

### Struc2Vec：按结构角色建图

DeepWalk/Node2Vec 的相似性基于 **连接**；Struc2Vec 节点像不像，看它周围的结构形状，与两者是否相连、距离多远无关。

对于节点 $v$

1. 距离 $k$ 内的邻居集合记为 $\mathcal{N}_k(v)$，这些邻居按照度数分布记为 $g_k(v)$。整理成 k跳：（邻居节点度数，个数）的形式
  
2. 计算结构距离：第 $k$ 层内节点 $u,v$ 距离由度统计量之比定义：
    $$
    d_k(u,v)=\frac{\max\left(g_k(u),\,g_k(v)\right)}{\min\left(g_k(u),\,g_k(v)\right)}-1 ,
    $$
3. 构建多层带权图：相邻层连接同一节点，允许层次间切换；在多层图上随机游走，按 DeepWalk 方式学嵌入。

### LINE：一阶与二阶相似度

- **一阶相似度**：直连节点 $(u,v)$ 的边权 $w_{uv}$（无权图取 1），不直连为 0。用嵌入拟合经验分布 $\hat p_1(u,v)=w_{uv}/W$（$W$ 为总边权），模型 $p_1(u,v)=\sigma(\mathbf{z}_u^{\top}\mathbf{z}_v)$，目标为两分布的 KL 散度。
- **二阶相似度**：$u$ 到邻居的边权归一化为条件分布 $\hat p_2(v\mid u)=w_{uv}/d_u$；两节点**拥有相似的邻居**就相近，不要求直连，模型 $p_2(v\mid u)=\exp(\mathbf{z}_v^{\prime\top}\mathbf{z}_u)/\sum_w\exp(\mathbf{z}_w^{\prime\top}\mathbf{z}_u)$，以 KL 散度拟合（$\mathbf{z}'$ 为上下文向量）。
- 一阶与二阶**分别**优化，两套嵌入可拼接使用；本质上仍是浅层嵌入。

### 训练技巧与延伸

- **负采样**：对正样本按度数分布采样 $k$ 个负节点，用 sigmoid 二分类近似（$k$ 常取 5–20）；
- **层次 softmax**：节点挂在二叉树上，$|V|$ 项归一化化为 $O(\log |V|)$（DeepWalk 原文采用）；
- 其他：HARP（粗化图预训练再细化）、属性/权重偏置游走。

## 图神经网络：深层图编码器

随机游走嵌入无法给**新节点**直接算表示。**图神经网络**（GNN）用共享参数的函数按图结构聚合邻居与自身特征，得到归纳式（inductive）表示。

### 置换不变性与置换等变性

- **置换不变性**：图级函数 $\phi$ 满足

$$
\phi(\mathbf{X},\mathbf{A})=\phi\left(\mathbf{P}\mathbf{X},\,\mathbf{P}\mathbf{A}\mathbf{P}^{\top}\right) ;
$$

  置换输入，输出不变（图分类/回归）。

- **置换等变性**：节点级函数 $\psi$ 满足

$$
\mathbf{P}\,\psi(\mathbf{X},\mathbf{A})=\psi\left(\mathbf{P}\mathbf{X},\,\mathbf{P}\mathbf{A}\mathbf{P}^{\top}\right) ;
$$

  置换输入，输出按相同方法置换（节点分类）。

- GNN = 多层置换等变的节点更新 + 置换不变的读出。普通 MLP 不具备这些性质，参数量还是 $O(|V|)$ 级。

### 消息传递与邻居聚合

每个节点 $v_i\in V$ 以它的特征向量 $\mathbf{x}_i$ 作为初始表示（$\mathbf{h}_i^0=\mathbf{x}_i$），然后不断把表示从 $\mathbf{h}_i^{k-1}$ 更新到 $\mathbf{h}_i^k$：第 $k$ 层表示由自身与邻居在第 $k-1$ 层的表示计算得到，邻居集合的顺序不影响结果。每层分两步——**聚合**（Aggregate）把邻居消息汇总成 $\mathbf{m}_i^k$，**更新**（Update）把自身旧表示与消息融合成新表示：

![1798625922149](image/05-graph-representation/1798625922149.png)

**步骤一：从邻居节点聚合消息**。邻居 $v_j$ 的表示经线性变换 $\mathbf{W}_1^k$ 成为它发出的消息，聚合函数 $f(\cdot)$ 对邻居集合排列不敏感：

$$
\mathbf{m}_i^k=f\left(\left\{\mathbf{W}_1^k\mathbf{h}_j^{k-1}\mid v_j\in\mathcal{N}(v_i)\right\}\right)
$$

$f$ 可取求和 / 平均 / 最大 / 注意力等；更一般的消息还可显式带上边特征，写成 $M\left(\mathbf{h}_j^{k-1},\mathbf{h}_i^{k-1},e_{ij}\right)$（下文 GCN/GAT 不显式使用）。

**步骤二：更新节点表示**。更新函数 $g(\cdot)$ 结合自身旧表示与聚合到的消息：

$$
\mathbf{h}_i^k=g\left(\mathbf{h}_i^{k-1},\mathbf{m}_i^k\right) .
$$

把自身也算作邻居时记 $\mathcal{N}^+(v_i)=\mathcal{N}(v_i)\cup\{v_i\}$。第 $k$ 层所有节点的表示按节点顺序拼成矩阵 $\mathbf{H}^k=[\mathbf{h}_A^k,\mathbf{h}_B^k,\dots]$。图级任务还需**读出**函数：

$$
\mathbf{h}_G=\operatorname{READOUT}\left(\left\{\mathbf{h}_i^L\mid v_i\in V\right\}\right) ,
$$

$L$ 为最后一层。不同 GNN 的差别就在 $f$ 如何给邻居消息加权、$g$ 如何更新——下一节看权重来自哪里。

### GCN 与 GAT：邻居权重从哪来

- **经典图神经网络：邻居消息均等对待**——先对邻居表示取平均、乘 $\mathbf{W}_1^k$ 构成消息，再把自身旧表示经 $\mathbf{W}_0^k$ 变换后与消息相加：

$$
\mathbf{m}_i^k=f\left(\left\{\mathbf{W}_1^k\mathbf{h}_j^{k-1}\mid v_j\in\mathcal{N}(v_i)\right\}\right)
=\sum_{v_j\in\mathcal{N}(v_i)}\frac{\mathbf{W}_1^k\mathbf{h}_j^{k-1}}{|\mathcal{N}(v_i)|} ,
$$

$$
\mathbf{h}_i^k=g\left(\mathbf{h}_i^{k-1},\mathbf{m}_i^k\right)=\sigma\left(\mathbf{W}_0^k\mathbf{h}_i^{k-1}+\mathbf{m}_i^k\right) .
$$

- **直推式与归纳式**：直推：训练测试用一张图，归纳：训练测试用不同图。GCN 可归纳——训练时学到的 $\mathbf{W}_1^k$ 可直接用于新图的邻居聚合。

- **GCN**：按图结构的归一化系数汇总邻居消息。聚合范围扩到含自身的 $\mathcal{N}^+(v_i)$，邻居 $v_j$ 的贡献按 $\frac{1}{\sqrt{d_id_j}}$（$d_i=|\mathcal{N}^+(v_i)|$，含自环的度数）加权：

    $$
    \mathbf{m}_i^k=f\left(\left\{\mathbf{W}_1^k\mathbf{h}_j^{k-1}\mid v_j\in\mathcal{N}^+(v_i)\right\}\right)
    =\sum_{v_j\in\mathcal{N}^+(v_i)}\frac{\mathbf{W}_1^k\mathbf{h}_j^{k-1}}{\sqrt{|\mathcal{N}^+(v_i)|\,|\mathcal{N}^+(v_j)|}} ,
    $$

    $$
    \mathbf{h}_i^k=g\left(\mathbf{h}_i^{k-1},\mathbf{m}_i^k\right)=\mathbf{m}_i^k .
    $$

  更新即恒等——自身已通过 $\mathcal{N}^+$ 进入聚合，消息就是新表示。

:::tip
归一化系数只由图结构决定、与节点特征无关，卷积核可视作谱图卷积的一阶近似。
:::

- **GAT**：权重由节点特征学出来。用注意力系数 $\alpha_{ij}$（每个系数是一个标量）给邻居消息加权：

    $$
    \mathbf{m}_i^k=f\left(\left\{\mathbf{W}_1^k\mathbf{h}_j^{k-1}\mid v_j\in\mathcal{N}^+(v_i)\right\}\right)
    =\sum_{v_j\in\mathcal{N}^+(v_i)}\alpha_{ij}\cdot\left(\mathbf{W}_1^k\mathbf{h}_j^{k-1}\right) ,
    $$

    注意力系数是相似度打分在邻域上的 softmax：

  $$
  \alpha_{ij}=\operatorname{softmax}_{v_j\in\mathcal{N}^+(v_i)}\left(\operatorname{sim}\left(\mathbf{h}_j^{k-1},\mathbf{h}_i^{k-1}\right)\right) .
  $$

    $\operatorname{sim}$ 衡量节点对 $(v_j,v_i)$ 的相似程度，两种常见取法：

  - $\operatorname{sim}\left(\mathbf{h}_j^{k-1},\mathbf{h}_i^{k-1}\right)=\left(\mathbf{W}_{a1}^k\mathbf{h}_j^{k-1}\right)^{\top}\left(\mathbf{W}_{a2}^k\mathbf{h}_i^{k-1}\right)$——各自线性变换后做内积；
  - $\operatorname{sim}\left(\mathbf{h}_j^{k-1},\mathbf{h}_i^{k-1}\right)=\operatorname{FFN}\left([\mathbf{h}_j^{k-1},\mathbf{h}_i^{k-1}]\right)$——拼接后过前馈网络；常见的 $\operatorname{LeakyReLU}\left(\mathbf{a}^{\top}[\mathbf{W}\mathbf{h}_j\,\Vert\,\mathbf{W}\mathbf{h}_i]\right)$ 属于此类。

  更新同 GCN：$\mathbf{h}_i^k=g\left(\mathbf{h}_i^{k-1},\mathbf{m}_i^k\right)=\mathbf{m}_i^k$。常用多头注意力：多组系数独立计算，结果拼接或平均。

| 方法 | 邻居权重 | 权重是否随输入特征变化 | 特点 |
| --- | --- | --- | --- |
| 经典平均聚合 | 全部相等 | 否 | 最简基线 |
| GCN | 度结构归一化系数 | 否 | 计算高效，谱归一化 |
| GAT | 学习到的注意力系数 | 是 | 权重可解释、支持多头，计算量更大 |

取舍：GCN 权重来自固定图结构，GAT 让模型自己决定关注谁，代价是更多计算。

### 深层 GNN 的问题

- **过平滑**：反复聚合使邻居表示混合、不同节点趋同；
- **过拟合**：标注数据有限；
- **邻居爆炸**：感受野随层数指数增长。
- 缓解：残差连接、GRU/LSTM 循环更新、**GraphSAGE** 按层采样固定数量邻居。这些是经验观察与主流解释，不宜当普适定律。

## 与知识图谱表示学习的区别与联系

- 通用图：节点无类型、边无标签，相似度由结构定义；**知识图谱**是异构图——三元组是**带关系类型的有向边**。
- 目标不同：通用图节点嵌入回答「哪些节点相似」；**知识图谱嵌入**（KGE）回答「三元组是否成立」，评分函数 $f_r(\mathbf{h},\mathbf{t})$，如 TransE 的 $\mathbf{h}+\mathbf{r}\approx\mathbf{t}$——关系也有向量。
- 联系：KGE 是链接预测在关系类型图上的专门化；GNN 的邻居聚合可按关系类型用不同变换矩阵，把多跳结构注入实体表示。见[知识图谱嵌入与链接预测](/posts/knowledge-reasoning/06-knowledge-graph-embedding/)。

## 相关阅读

- 消息传递与读出函数的应用实践：[GNN 做晶体性质预测：从 CIF 到物理量的端到端图学习](/posts/research/gnn-property-prediction/)
- 表示学习的另一条主线：[文本表示学习](/posts/knowledge-reasoning/03-text-representation/)
- DeepWalk 借用的 Skip-gram 目标：[词向量训练：Word2Vec](/posts/nlp/06-02-word2vec/)
- 关系类型图上的表示学习：[知识图谱嵌入与链接预测](/posts/knowledge-reasoning/06-knowledge-graph-embedding/)
- 知识图谱的基本概念与构建：[知识图谱概论](/posts/knowledge-reasoning/01-knowledge-graph-overview/)
