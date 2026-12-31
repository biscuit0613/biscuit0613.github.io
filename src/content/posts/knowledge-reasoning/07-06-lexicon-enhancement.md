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

假设词典中匹配到了一个词 $w_{s,t}$，它覆盖从位置 $s$ 到位置 $t$ 的字符，那么就增加一条从字符位置 $s$ 指向字符位置 $t$ 的词汇信息路径。

因此，字符位置 $t$ 不仅能接收前一个字符传来的信息，还能接收所有以 $t$ 为终点的候选词所携带的信息。

这个词的词嵌入向量记为 $\mathbf{x}^{w}_{s,t}$

span起点s处字符的隐藏状态记为 $\mathbf{h}^c_s$

那么这个词汇路径的LSTM计算为：词汇单元没有输出门，也不需要计算词汇隐藏状态。 因为模型最终只对字符位置进行 NER 序列标注，词汇单元的作用是为字符位置提供额外的记忆信息。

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

Lattice LSTM的缺点

1. 每个字符只能获取以它为结尾的词汇信息，对于其之前的词汇信息也没有持续记忆。如对于「江」，无法获得「长江大桥」的词汇信息。
2. 由于RNN的特性，采用BiLSTM时其前向和后向的词汇信息不能共享
3. 可迁移性差，只适配于LSTM
4. 计算性能低下，由于增加的词汇节点数目不一致，较难并行

## CGN：图结构融合词汇

**协同图网络**（CGN，2019）：字符与词都作节点，三种图传递词汇线索——词与其内部字相连（构成信息）、词与前后字符相连（局部上下文）、词与首尾字符相连（边界信息）；多图并行编码后融合，摆脱 LSTM 的顺序依赖。

## FLAT：扁平格与相对位置编码

**FLAT**（2020）把格结构拍平交给 Transformer：每个字符是长度 1 的 span，每个匹配词是长度不等的 span，全部节点排成扁平序列；用 head/tail 位置在注意力中做**相对位置编码**（四类 head/tail 距离）。并行化解决了 Lattice LSTM 的性能瓶颈。

## 跨语言词汇知识

利用跨语言信息提升低资源语言 NER：通过双语词典把目标语言词映射到源语言，借助源语言预训练词向量；难点是**词典词条消歧**。Feng 等（2018）逐级把跨语言词典知识注入 LSTM-CRF，中文数据 F1 从 79.65 逐级升至 83.07。
