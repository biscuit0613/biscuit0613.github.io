---
title: '中文 NER 与词汇增强'
published: 2026-12-31
description: '中文没有自然分词带来的边界难题，以及把词典匹配的候选词注入编码器的词汇增强路线：Lattice LSTM、CGN、FLAT 与跨语言词典知识'
image: ''
tags: []
category: '11-知识表示与推理'
order: 7.6
draft: false
lang: ''
---

## 中文命名实体识别的特点

- **没有自然分词**，无大小写等形态特征，边界难判别，分词错误直接传导；
- **多嵌套实体**：「哈尔滨工业大学附属中学」内嵌「哈尔滨工业大学」；

**词汇增强（Lexicon Enhancement）**：保留原始字符序列$X=x_1x_2...x_n$，同时把词典匹配得到的词汇信息$W=w_1w_2...w_m$融入模型，让模型利用词汇边界和词汇语义辅助实体识别。

每个词 $w_i$ 对应一个 span $(s_i, e_i)$，表示它覆盖的字符范围 $x_{s_i}...x_{e_i}$。

词汇增强的核心是**如何把词汇信息注入编码器**

:::tip

**按字输入，同时利用可能的词边界**

这里的输入依然是单字，不是先分词再输入。传统先分词再输入会丢失边界信息，且分词错误会直接传导到 NER

:::

## Lattice LSTM：字词格

LSTM参考[LSTM](/posts/deep-learning/rnn-gru-lstm/)的结构

### 原始lstm（字符信息路径）

这里用右上角 $c$ 标记这是对字符的 LSTM，右上角 $w$ 标记这是对词汇的 LSTM

原始 LSTM 在位置 $t$ 的计算可以写成：

$$
\mathbf{h}^c_{t-1},\mathbf{c}^c_{t-1} \mathbf{x}^c_t \xrightarrow{LSTM} \mathbf{h}^c_t,\mathbf{c}^c_t
\\[4pt]
\begin{aligned}
\mathbf{i}^c_t &= \sigma(W^c_i[\mathbf{x}_t;h_{t-1}]+\mathbf{b_i})\\
\mathbf{f}^c_t &= \sigma(W^c_f[\mathbf{x}_t;h_{t-1}]+\mathbf{b_f})\\
\mathbf{o}^c_t &= \sigma(W^c_o[\mathbf{x}_t;h_{t-1}]+\mathbf{b_o})\\
\widetilde{\mathbf{c}}^c_t &= \tanh(W^c_c[\mathbf{x}_t;h_{t-1}]+\mathbf{b_c})\\
\mathbf{c}^c_t &= \mathbf{f}^c_t\odot \mathbf{c}^c_{t-1}+\mathbf{i}^c_t\odot\widetilde{\mathbf{c}}^c_t\\
\mathbf{h}^c_t &= \mathbf{o}^c_t\odot\tanh(\mathbf{c}^c_t)
\end{aligned}\\
$$

### 词汇信息路径

假设词典中匹配到了一个词 $w_{s,t}$，它覆盖从位置 $s$ 到位置 $t$ 的字符，那么就增加一条从字符位置 $s$ 指向字符位置 $t$ 的词汇信息路径。

因此，字符位置 $t$ 不仅能接收前一个字符传来的信息，还能接收所有以 $t$ 为终点的候选词所携带的信息。

这个词的词嵌入向量记为 $\mathbf{x}^{w}_{s,t}$

span起点s处字符的隐藏状态记为 $\mathbf{h}^c_s$

那么这个词汇路径的LSTM计算为：

$$
\mathbf{h}^c_s,\mathbf{c}^c_s,\mathbf{x}^{w}_{s,t} \xrightarrow{LSTM^{w}} \mathbf{h}^{w}_{s,t},\mathbf{c}^{w}_{s,t}
\\[4pt]
\begin{aligned}
\mathbf{i}^{w}_{s,t} &= \sigma(W^{w}_i[\mathbf{x}^{w}_{s,t};\mathbf{h}^c_s]+\mathbf{b^{w}_i})\\
\mathbf{f}^{w}_{s,t} &= \sigma(W^{w}_f[\mathbf{x}^{w}_{s,t};\mathbf{h}^c_s]+\mathbf{b^{w}_f})\\
\widetilde{\mathbf{c}}^{w}_{s,t} &= \tanh(W^{w}_c[\mathbf{x}^{w}_{s,t};\mathbf{h}^c_s]+\mathbf{b^{w}_c})\\
\mathbf{c}^{w}_{s,t} &= \mathbf{f}^{w}_{s,t}\odot \mathbf{c}^c_s+\mathbf{i}^{w}_{s,t}\odot\widetilde{\mathbf{c}}^{w}_{s,t}\\

\end{aligned}\\
$$

词汇单元没有输出门，也不需要计算词汇隐藏状态。 因为模型最终只对字符位置进行 NER 序列标注，词汇单元的作用是为字符位置提供额外的记忆信息。

<iframe src="/embeds/lattice-lstm.html" title="Lattice LSTM 与原始 LSTM 数据流交互对比图" style="display: block; width: 100%; height: 1800px; border: 0;"></iframe>

### t位置两种信息的融合

位置t的字 $\mathbf{x}^c_t$ 可能作为好几个词的结尾，那么这些词都可以向这个字传递信息。这些词表示成 span $(s_1, t), (s_2, t), ..., (s_k, t)$，它们的词汇记忆单元记为 $\mathbf{c}^{w}_{s_1,t}, \mathbf{c}^{w}_{s_2,t}, ..., \mathbf{c}^{w}_{s_k,t}$。

通过门控计算：

1. 对于每条词汇路径，使用当前字符的嵌入 $\mathbf{x}^c_t$ 和该词汇单元的记忆状态 $\mathbf{c}^{w}_{s,t}$ 计算一个额外的融合门
    $$
    \mathbf{i}_{s,t}^c = \sigma(W^l[\mathbf{x}^c_t;\mathbf{c}^{w}_{s,t}]+\mathbf{b^l})
    $$
   - 这个门有很多个，每个词汇路径都有一个，表示这个词汇路径对当前字符的贡献程度。$\mathbf{i}_{s_1,t}^c,\mathbf{i}_{s_2,t}^c, ..., \mathbf{i}_{s_k,t}^c$

2. 当前字符也有自己的输入门 $\mathbf{i}^c_t$，表示当前字符自身的贡献程度。把这些个门一块softmax成 **权重**：
    $$
    \alpha_{s,t}^c = \frac{\exp(\mathbf{i}_{s,t}^c)}{\exp(\mathbf{i}^c_t)+\sum_{j=1}^{k}\exp(\mathbf{i}_{s_j,t}^c)}
    $$
   - $\alpha_{s,t}^c$ 表示每条词汇路径对当前字符的贡献程度，$\alpha_{s_1,t}^c,\alpha_{s_2,t}^c, ..., \alpha_{s_k,t}^c$，
   - 当前字符自身的贡献程度
        $$
        \alpha_t^c = \frac{\exp(\mathbf{i}^c_t)}{\exp(\mathbf{i}^c_t)+\sum_{j=1}^{k}\exp(\mathbf{i}_{s_j,t}^c)}
        $$
3. 字符自身的候选记忆状态 $\widetilde{\mathbf{c}}^c_t$，以及各个词汇路径的记忆状态 $\mathbf{c}^{w}_{s,t}$ 按照权重加权融合（带上普通LSTM的遗忘门）
    $$
    \mathbf{c}^c_t = \alpha_t^c \odot \widetilde{\mathbf{c}}^c_t + \sum_{j=1}^{k}\alpha_{s_j,t}^c \odot \mathbf{c}^{w}_{s_j,t} + \mathbf{f}^c_t \odot \mathbf{c}^c_{t-1}
    $$
4. 最后回到普通LSTM的输出门：
    $$
    \mathbf{h}^c_t = \mathbf{o}^c_t\odot\tanh(\mathbf{c}^c_t)
    $$

### Lattice LSTM的缺点

1. 每个字符只能获取以它为结尾的词汇信息，对于其之前的词汇信息也没有持续记忆。如对于 `江`，无法获得 `长江大桥`的词汇信息。
2. 由于RNN的特性，采用BiLSTM时其前向和后向的词汇信息不能共享
3. 可迁移性差，只适配于LSTM
4. 计算性能低下，由于增加的词汇节点数目不一致，较难并行

## CGN：图结构融合词汇

RNN架构的LSTM要求所有信息都沿着字符序列逐步传递，CGN直接建立字符和词汇之间的连接，让它们通过图上的消息传递进行交互。

### 节点定义

图的节点是字符节点和词汇节点的并集：

1. 字符节点$V^c$：每个字符是一个节点
2. 词汇节点$V^w$：每个匹配到的词汇是一个节点

### 三种图结构（不同边）

- C-graph：Containing Graph，包含关系图：

  - 一个词汇包含了哪些字符
  - 连接形式：字符之间无连接，词与其内部的字有连接
  ![1798779820084](assets/07-06-lexicon-enhancement/1798779820084.png)
- T-graph：Transition Graph，转移关系图。
  - 当前字符附近有哪些上下文词汇
  - 连接形式：相邻字符相连接，词与其前后字符连接
  ![1798779848243](assets/07-06-lexicon-enhancement/1798779848243.png)
- L-graph：Lattice Graph，格结构图。
  - 字符和词汇之间的关系
  - 连接形式：相邻字符相连接，词与其开始结束字符相连接
    ![1798779869403](assets/07-06-lexicon-enhancement/1798779869403.png)

:::tip

三种图在作用上是互补的：

- C-graph：让字符能够直接获取包含它的词汇信息，有助于区分字符在不同词里的含义并划定词边界
- T-graph：上下文词汇可以提供字符自身匹配词汇之外的语义线索
- L-graph：保留了字词格的结构思想

:::

### CGN的Net

采用[GAT](/posts/knowledge-reasoning/05-graph-representation/). 每个节点从自己的邻居节点接收信息，并根据注意力权重决定不同邻居的重要程度

节点的初始表示可以由LSTM编码器得到

CGN 分别在三种图上运行 GAT，得到节点表示（both 字符节点 and 词汇节点），然后使用线性变换把三张图的表示加一块。

![1798780375759](assets/07-06-lexicon-enhancement/1798780375759.png)

NER最终只需要字符节点的表示，最后标注还是交给CRF

## FLAT：扁平格与相对位置编码

力大砖飞这一块

### Flat Structure

token： 这里的token是指字符和词汇，从输入上来讲，和transformer的区别在于只喂进去了token的embedding，并没有加上绝对位置编码 $P$。位置信息不在输入端 $X\leftarrow X+P$ 注入，而是由相对位置编码 $\mathbf R_{ij}$ 在 Attention 得分里提供。

span：token的覆盖范围，用（head, tail）表示，head是token的起始位置，tail是token的结束位置

- 字符token：长度为1的span，head=tail=字符位置
- 词汇token：长度不等的span，head=词汇起始位置，tail=词汇结束位置

### 相对位置编码

FLAT中每个token有起点和终点，需要有一个位置编码能反映这些头尾的位置关系。这里采用的方法叫做 **相对位置编码**

对于两个token：token1(head1, tail1) 和 token2(head2, tail2)，有四个相对距离可以计算：

$$
\begin{aligned}
d^{hh}_{12} &= head1 - head2\\
d^{ht}_{12} &= head1 - tail2\\
d^{th}_{12} &= tail1 - head2\\
d^{tt}_{12} &= tail1 - tail2
\end{aligned}
$$

四个距离是为了覆盖span的几何关系，span之间可能相交，包含，分离,还要考虑token1和token2谁先谁后的顺序

然后四种距离 **分别** 带入正余弦编码的公式（$k=0,1,\dots,d_{model}/2-1$，$2k$ 与 $2k+1$ 拼满一个 $d_{model}$ 维向量）：

$$
\mathbf p_d^{(2k)}
=
\sin\left(
\frac{d}{10000^{2k/d_{model}}}
\right)
\\
\mathbf p_d^{(2k+1)}
=
\cos\left(
\frac{d}{10000^{2k/d_{model}}}
\right)
$$

得到四个位置编码 $\mathbf p^{hh}_{12}, \mathbf p^{ht}_{12}, \mathbf p^{th}_{12}, \mathbf p^{tt}_{12}$（每个都是 $d_{model}$ 维），拼接后经线性变换和ReLU（确保编码可学习）得到最终的相对位置编码：

$$
\mathbf R_{12} = ReLU(W_r[\mathbf p^{hh}_{12}; \mathbf p^{ht}_{12}; \mathbf p^{th}_{12}; \mathbf p^{tt}_{12}])
$$

维度变化：

$$
\mathbb{R}^{d_{model}} \xrightarrow{\text{拼接 4 个}} \mathbb{R}^{4d_{model}} \xrightarrow{W_r\in\mathbb{R}^{d_{model}\times 4d_{model}},\,ReLU} \mathbb{R}^{d_{model}} \xrightarrow{W_{k,R}\in\mathbb{R}^{d_k\times d_{model}}} \mathbb{R}^{d_k}
$$

即拼接后是 $4d_{model}$ 维，$W_r$ 投影回 $d_{model}$ 维的 $\mathbf R_{12}$；参与 Attention 计算时再由 $W_{k,R}$ 投影到与 Key 相同的 $d_k$ 维。

### 相对位置编码参与Attention计算

这里ppt讲的是一坨大狗粪，我让gpt结合原文修改了一下

FLAT 的相对位置编码并不是加到token的输入Embedding上，而是直接参与Attention的计算过程。
transfomer 参考[Attention的计算](/posts/deep-learning/transformer-attetion/)

沿用符号体系 $\mathbf q_i = W_Q \mathbf{x}_i$，$\mathbf k_j = W_K \mathbf{x}_j,W_Q,W_K\in \mathbb{R}^{d_k\times d_{model}}, \mathbf{x}\in \mathbb{R}^{d_{model}\times 1}$。原始 Attention 中位置 $i$ 的 Query 和位置 $j$ 的 Key 的注意力得分(scaled后)是：

$$
\hat{s}_{ij} = \frac{\mathbf q_i^T \mathbf k_j}{\sqrt{d_k}} = \frac{(W_Q \mathbf{x}_i)^T (W_K \mathbf{x}_j)}{\sqrt{d_k}}
$$

FLAT加入了新的参数矩阵 $W_{k,R}$（FLAT 原文把内容 key 的投影记为 $W_{k,E}$，即这里的 $W_K$），把相对位置编码 $\mathbf R_{ij}$ 投影到和Key同样的维度$\mathbb{R}^{d_{model}}\rightarrow\mathbb{R}^{d_k}$；

此外还加入了两个可学习向量 $\mathbf{u},\mathbf{v}\in\mathbb{R}^{d_k}$，$\mathbf{u}$ 相当于把第一项里的 $\mathbf q_i$ 换成可学习向量（key 内容的全局偏置），$\mathbf{v}$ 相当于把第二项里的 $\mathbf q_i$ 换成可学习向量（相对位置的全局偏置）：

$$
\hat{s}^{*}_{ij} = \frac{\mathbf q_i^T \mathbf k_j + \mathbf q_i^T W_{k,R} \mathbf R_{ij} + \mathbf u^T \mathbf k_j + \mathbf v^T W_{k,R} \mathbf R_{ij}}{\sqrt{d_k}}
$$

后续的softmax（按行归一化）和加权求和过程不变

## 跨语言词汇知识

利用跨语言信息提升低资源语言 NER：通过双语词典把目标语言词映射到源语言，借助源语言预训练词向量；难点是**词典词条消歧**。
