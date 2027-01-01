---
title: '知识图谱嵌入与链接预测'
published: 2026-12-27
description: '知识图谱嵌入的动机与模型谱系：TransE 平移假设及其 TransH/TransR/TransD 投影修正、RESCAL/DistMult/ComplEx/Analogy 双线性匹配与 RotatE/ConvE，以及链接预测的训练流程、评价指标与基准数据集'
image: ''
tags: []
category: '11-知识表示与推理'
order: 6
draft: false
lang: ''
---

## 为什么把知识图谱向量化

RDF 三元组显式、可查询、可解释，但作为推理载体有两个根本困难：**离散符号没有相似度**（无法从「罗马是意大利首都」泛化到「巴黎是？的首都」）；**符号难接神经网络**（需要连续可微输入）。词向量的平移类比（$\mathrm{vec}(\text{Rome}) - \mathrm{vec}(\text{Italy}) \approx \mathrm{vec}(\text{Paris}) - \mathrm{vec}(\text{France})$，见 [Word2Vec](/posts/nlp/06-02-word2vec/)）给出模板：Bordes 等 2013 年提出 TransE，把「关系 = 向量空间中的平移」搬到知识图谱。

- **知识图谱嵌入**（Knowledge Graph Embedding，KGE）：为每个实体和关系学低维稠密向量，设计**评分函数** $f_r (h, t)$ 度量三元组 $(h, r, t)$ 的合理程度；已有事实得分高于不成立的事实。
- **与通用图节点嵌入的区别**：边带**关系类型**（评分函数接受头实体、关系、尾实体三项）；关系本身也有向量；任务从「哪些节点相似」变为「这个三元组成不成立」。
- **三类问题**：**缺失实体**——$(h, r, ?)$ / $(?, r, t)$ 对候选排序（链接预测）；**缺失关系**——给定 $h,t$ 预测 $r$（多分类）；**事实似真性**——判断三元组是否成立（二分类）。

## TransE：平移与间隔损失

关系建模为头实体到尾实体的**平移**：

$$\mathbf{h} + \mathbf{r} \approx \mathbf{t}$$

评分函数取平移后的距离（越小越可信）：

$$f_r (h, t) = \lVert \mathbf{h} + \mathbf{r} - \mathbf{t} \rVert_{1/2}$$

**最大间隔目标**（margin ranking loss）：随机替换头或尾实体构造负例，要求正例距离至少比负例小一个间隔 $\gamma$：

$$L = \sum_{(h,r,t) \in S} \sum_{(h',r,t') \in S'_{(h,r,t)}} \max\left(0,\ \gamma + f_r (h,t) - f_r (h',t')\right)$$

其中 $S'_{(h,r,t)}$ 是替换 $h$ 或 $t$ 得到的负例集合。

- **负采样**：50% 替换头实体、否则替换尾实体；替换后仍是已知正例则重新采样。
- **参数约束**：实体向量 L2 范数约束为 1（防止靠放大范数压低正例距离）。

算法流程：

$$
\boxed{\begin{array}{l}  \\ \text{\textbf{输入}：训练集 } S = \{(h, \ell, t)\}\text{，实体集合 } E \text{ 与关系集合 } L\text{，间隔超参数 } \gamma\text{，嵌入维度 } k\text{。} \\ \text{1: \textbf{初始化} } \ell \leftarrow \text{uniform}\!\left(-\frac{6}{\sqrt{k}}, \frac{6}{\sqrt{k}}\right)\text{，对每个关系 } \ell \in L \\ \text{2: } \qquad \ell \leftarrow \ell / \Vert{}\ell\Vert{}\text{，对每个关系 } \ell \in L \\ \text{3: } \qquad \mathbf{e} \leftarrow \text{uniform}\!\left(-\frac{6}{\sqrt{k}}, \frac{6}{\sqrt{k}}\right)\text{，对每个实体 } e \in E \\ \text{4: \textbf{循环}} \\ \text{5: } \qquad \mathbf{e} \leftarrow \mathbf{e} / \Vert{}\mathbf{e}\Vert{}\text{，对每个实体 } e \in E \\ \text{6: } \qquad S_{\text{batch}} \leftarrow \text{sample}(S, b) \quad \text{// 抽取大小为 } b \text{ 的小批量三元组} \\ \text{7: } \qquad T_{\text{batch}} \leftarrow \emptyset \quad \text{// 初始化三元组对集合} \\ \text{8: } \qquad \text{\textbf{对于} } (h, \ell, t) \in S_{\text{batch}} \text{ \textbf{执行}} \\ \text{9: } \qquad\quad (h', \ell, t') \leftarrow \text{sample}\!\left(S'_{(h, \ell, t)}\right) \quad \text{// 抽取一个负样本三元组} \\ \text{10: } \qquad\quad T_{\text{batch}} \leftarrow T_{\text{batch}} \cup \left\{\left((h, \ell, t), (h', \ell, t')\right)\right\} \\ \text{11: } \qquad \text{\textbf{结束循环}} \\ \text{12: } \qquad \text{依据以下梯度更新嵌入向量：} \displaystyle\sum_{((h, \ell, t), (h', \ell, t')) \in T_{\text{batch}}} \nabla \left[\gamma + d(\mathbf{h} + \boldsymbol{\ell}, \mathbf{t}) - d(\mathbf{h}' + \boldsymbol{\ell}, \mathbf{t}')\right]_{+} \\ \text{13: \textbf{结束循环}} \end{array}}
$$

**优势**：简洁、快、参数少（约 $O((|\mathcal{E}| + |\mathcal{R}|)\,d)$）。

**局限**：

1. **复杂映射类型差**：1-N 关系（如（莫言，作品，?））的多个尾实体被强制满足 $\mathbf{t} \approx \mathbf{h} + \mathbf{r}$，塌缩到同一点；N-1、N-N 同理。
2. **无法表达对称关系**：「兄弟」要求 $\mathbf{h} + \mathbf{r} = \mathbf{t}$ 且 $\mathbf{t} + \mathbf{r} = \mathbf{h}$，得 $\mathbf{r}=0$、$\mathbf{h}=\mathbf{t}$。
3. 只利用单个三元组的一阶信息，看不到路径、规则。

## Trans 系列的投影修正

思路一致：先投影、再平移，让同一实体在不同关系下有不同的表示。

### TransH：关系超平面

为每个关系引入超平面（单位法向量 $\mathbf{w}_r$、超平面内平移向量 $\mathbf{r}$），实体先投影再平移：

$$\mathbf{h}_{\perp} = \mathbf{h} - \mathbf{w}_r^{\top} \mathbf{h} \, \mathbf{w}_r ,\qquad \mathbf{t}_{\perp} = \mathbf{t} - \mathbf{w}_r^{\top} \mathbf{t} \, \mathbf{w}_r$$

$$f_r (h, t) = \lVert \mathbf{h}_{\perp} + \mathbf{r} - \mathbf{t}_{\perp} \rVert_2^2$$

投影拆分实体的不同「角色」，1-N 的塌缩得到缓解。还引入**伯努利采样**：按映射类型调整替换概率（1-N 更常替换头实体，N-1 更常替换尾实体），减少把真实事实误当负例。

### TransR：关系专属空间

为每个关系学投影矩阵 $\mathbf{M}_r \in \mathbb{R}^{k \times d}$，实体映射到关系专属空间再平移：

$$f_r (h, t) = \lVert \mathbf{M}_r \mathbf{h} + \mathbf{r} - \mathbf{M}_r \mathbf{t} \rVert_2^2$$

代价：每关系一个 $d \times k$ 矩阵，参数与计算量急剧增加；头尾共用同一矩阵。

### TransD：动态构造映射矩阵

为每个实体学两个投影向量（$\mathbf{h}_p$、$\mathbf{t}_p$）、每个关系一个投影向量 $\mathbf{r}_p$，动态构造两个映射矩阵：

$$\mathbf{M}_{rh} = \mathbf{r}_p \mathbf{h}_p^{\top} + \mathbf{I} ,\qquad \mathbf{M}_{rt} = \mathbf{r}_p \mathbf{t}_p^{\top} + \mathbf{I}$$

$$f_r (h, t) = \lVert \mathbf{M}_{rh} \mathbf{h} + \mathbf{r} - \mathbf{M}_{rt} \mathbf{t} \rVert_2^2$$

参数从每关系 $O(dk)$ 降到 $O(d)$，头尾独立投影。同类改进还有 TransA（自适应度量）、TransG（高斯混合）、TranSparse（稀疏矩阵）等。

| 模型 | 核心机制 | 评分函数 | 相对 TransE 的改进 |
| --- | --- | --- | --- |
| TransE | 共享空间直接平移 | $\lVert \mathbf{h} + \mathbf{r} - \mathbf{t} \rVert_{1/2}$ | 基线；1-N/N-N 表现差 |
| TransH | 投影到关系超平面再平移 | $\lVert \mathbf{h}_{\perp} + \mathbf{r} - \mathbf{t}_{\perp} \rVert_2^2$ | 实体表示随关系变化；伯努利采样 |
| TransR | 投影到关系专属空间 | $\lVert \mathbf{M}_r \mathbf{h} + \mathbf{r} - \mathbf{M}_r \mathbf{t} \rVert_2^2$ | 关系专属语义空间；参数多、计算重 |
| TransD | 实体+关系动态投影 | $\lVert \mathbf{M}_{rh} \mathbf{h} + \mathbf{r} - \mathbf{M}_{rt} \mathbf{t} \rVert_2^2$ | 参数少；头尾独立投影 |


## 双线性与复数：RESCAL 到 Analogy

另一条路线把评分解释为**语义匹配**（线性/双线性函数）：

- **RESCAL**：每实体一个向量、每关系一个完整矩阵 $\mathbf{M}_r \in \mathbb{R}^{d \times d}$：

$$f_r (h, t) = \mathbf{h}^{\top} \mathbf{M}_r \mathbf{t}$$

  表达力最强，但每关系 $d^2$ 个参数，易过拟合。

- **DistMult**：关系矩阵取对角 $\operatorname{diag}(\mathbf{r})$：$f_r (h, t) = \mathbf{h}^{\top} \operatorname{diag}(\mathbf{r})\,\mathbf{t} = \sum_i h_i r_i t_i$。参数降到 $d$，但评分对头尾对称——**强制每个关系都对称**。
- **ComplEx**：嵌入扩展到复数空间 $\mathbb{C}^d$，评分取实部：

$$f_r (h, t) = \operatorname{Re}\left(\mathbf{h}^{\top} \operatorname{diag}(\mathbf{r})\,\bar{\mathbf{t}}\right) = \operatorname{Re}\left(\sum_i h_i\, r_i\, \bar{t}_i\right)$$

  共轭打破 $h \leftrightarrow t$ 对称：对称关系对应纯实数向量、反对称对应纯虚数向量；能表达反对称，仍不能表达组合。

- **Analogy**：从类比推理出发（太阳之于行星犹如原子核之于电子），对关系矩阵施加**正规矩阵约束**（可正交对角化，关系 = 旋转 + 缩放）与**分块对角约束**（$1\times 1$ 块 = DistMult，$2\times 2$ 块 ≅ ComplEx），把 DistMult 与 ComplEx 统一为特例。

### 关系模式的表达能力

四类关系模式：**对称** $r(x, y) \Rightarrow r(y, x)$；**反对称** $r(x, y) \Rightarrow \neg r(y, x)$；**逆** $r_1 (x, y) \Rightarrow r_2 (y, x)$；**组合** $r_1 (x, y) \wedge r_2 (y, z) \Rightarrow r_3 (x, z)$。

| 关系模式 | TransE | DistMult | ComplEx | RotatE |
| --- | --- | --- | --- | --- |
| 对称 | 不能 | 能 | 能 | 能 |
| 反对称 | 能 | 不能 | 能 | 能 |
| 逆 | 能 | 不能 | 能 | 能 |
| 组合 | 能 | 不能 | 不能 | 能 |

TransE 支持反对称、逆（$\mathbf{r}_2 = -\mathbf{r}_1$）、组合（$\mathbf{r}_1 + \mathbf{r}_2 = \mathbf{r}_3$），唯独对称要求 $\mathbf{r}=0$；DistMult 强制对称；ComplEx 补上反对称与逆；只有 RotatE 四种全覆盖。

## RotatE 与 ConvE：旋转与卷积

- **RotatE**：关系 = 复数空间中的**旋转**，$\mathbf{t} \approx \mathbf{h} \circ \mathbf{r}$（$\circ$ 逐元素乘积）。约束 $\lvert r_i \rvert = 1$，$r_i = e^{i\theta_i}$ 表示旋转 $\theta_i$。评分：

$$f_r (h, t) = \lVert \mathbf{h} \circ \mathbf{r} - \mathbf{t} \rVert$$

  对称 → $r_i = \pm 1$；反对称 → 非实数旋转；逆 → $\mathbf{r}_2 = \bar{\mathbf{r}}_1$；组合 → $\mathbf{r}_1 \circ \mathbf{r}_2 = \mathbf{r}_3$。采用**自我对抗负采样**：负样本按当前评分经 softmax 加权，难负例权重大。

- **ConvE**：评分函数是可学习的神经网络——$\mathbf{h}$ 与 $\mathbf{r}$ 重排为二维矩阵、拼接后 2D 卷积提取非线性交互，展平投影后与候选尾实体做内积。训练用 1-N 评分批量打分，效率高。同属神经评分的还有 ConvKB、CapsE。
- **KGE 设计空间三轴**：度量函数（距离 / 线性变换 / 神经网络）、表示空间（欧氏 / 复数 / 双曲，如 MuRP、RotH）、变换函数（仿射变换 / 神经网络）。

## 训练、预测与评价

### 训练与预测流程

- **训练**：向量随机初始化；三元组构造成查询项；采样负样本（替换头或尾）；优化间隔损失（神经评分模型多用交叉熵）。
- **预测**：链接预测给定两项预测第三项——$(h, r, ?)$ 预测尾实体，$(?, r, t)$ 预测头实体；全部实体依次填入问号打分排序，输出得分最高的实体。
- **多答案与过滤设置**（filtered setting）：同一查询可能有多个正确答案；标准协议先把使 $(h, r, e)$ 已知为真的实体从候选中剔除，再算正确实体的排名。
- **三元组分类**：对每个关系选阈值，测试三元组距离低于阈值判为真。

### 评价指标

- **MR**（Mean Rank）：平均排名，越低越好，对极端排名敏感。
- **MRR**（Mean Reciprocal Rank）：

$$\mathrm{MRR} = \frac{1}{N} \sum_{i=1}^{N} \frac{1}{\mathrm{rank}_i}$$

  越高越好，对极端值更稳健。

- **Hits@k**：正确实体排名进入前 $k$ 的样本比例（$k$ 常取 1、3、10）；Hits@10 是链接预测最常用的主指标。

### 基准数据集

| 数据集 | 来源 | 规模与特点 |
| --- | --- | --- |
| FB15k | Freebase | 约 1.5 万实体、1345 个关系、约 59 万三元组 |
| WN18 | WordNet | 约 4.1 万实体、18 个关系、约 15 万三元组 |
| FB15k-237 | Freebase | 移除可逆关系后的 237 个关系 |
| WN18RR | WordNet | 11 个关系，同样移除了易泄漏的三元组 |
| CoDEx-S / M / L | Wikidata 与 Wikipedia | 小、中、大三个规模 |

FB15k 与 WN18 存在**测试泄漏**：大量可逆关系让「反向记忆」就能得高分。FB15k-237 与 WN18RR 移除这类三元组，已成为更主流的基准。

## 多模态类比推理

类比关注关系结构对应而非对象相同；可与图像结合构造**多模态类比任务**（判断两组图像对象的视觉关系是否与图谱中某关系同构）。2022 年的工作比较了 KGE、预训练与提示学习三类方法。

## 总结：符号表示与嵌入推理

| 维度 | 符号本体表示 | 数值向量表示 |
| --- | --- | --- |
| 载体 | 实体、关系与本体公理 | 向量、矩阵与几何变换 |
| 知识形态 | 显式、可解释 | 隐式、难以解释 |
| 推理方式 | 演绎、规则 | 评分、排序、关系组合 |
| 扩展性 | 规则扩展难 | 易并行、天然对接神经网络 |

**嵌入推理**的本质：把符号结构映射到向量空间，把「事实是否成立」变成可微的评分问题。模型谱系即评分函数的设计史——TransE 确立平移范式；TransH/R/D 用投影修正复杂映射；RESCAL→DistMult→ComplEx→Analogy 在参数规模与表达力间权衡；RotatE 用旋转统一四种模式；ConvE 引入非线性。符号推理精确可解释、嵌入推理鲁棒可扩展，二者互补。

## 相关阅读

- 符号表示体系与 TransE 的入门引入，margin 损失与 MR/MRR/Hits@k 的基础定义：[知识表示方法：从经典方法到 RDF/OWL](/posts/knowledge-reasoning/02-knowledge-representation/)
- 通用图上的节点嵌入与图神经网络，以及图表示学习与 KGE 异同的讨论：[图表示学习](/posts/knowledge-reasoning/05-graph-representation/)
- 嵌入推理之外的演绎路线：一阶逻辑、描述逻辑与符号推理机制：[符号逻辑推理](/posts/knowledge-reasoning/10-symbolic-reasoning/)
- 与嵌入推理互补的规则学习（PRA、AMIE、NeuralLP 等）与神经符号方法：[规则学习与神经符号推理](/posts/knowledge-reasoning/11-neuro-symbolic-reasoning/)
- 知识图谱的基本概念、构建流程与整体图景：[知识表示与知识图谱概论](/posts/knowledge-reasoning/01-knowledge-graph-overview/)
