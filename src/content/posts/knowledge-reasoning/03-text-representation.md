---
title: '文本表示学习'
published: 2026-12-27
description: '文本如何从离散符号变成数值向量：one-hot、TF-IDF、LSA/PMI 的传统表示，Word2Vec/GloVe/fastText 的分布式词向量，与 RNN/LSTM、Transformer、BERT/GPT 的上下文表示'
image: ''
tags: []
category: '11-知识表示与推理'
order: 3
draft: false
lang: ''
---

## 传统文本表示：计数、加权与降维

### One-hot 与词袋模型

- **独热编码**（one-hot）：统计词表，每个词占一个坐标，出现哪个词就点亮哪个坐标；如「我爱中国」与「人人爱中国」共 4 个词，「我」= $[1,0,0,0]^\top$。
- **词袋模型**（Bag-of-Words，BoW）：句中各词的独热向量相加，只保留词的出现及计数，丢弃词序。
- **向量空间模型**（Vector Space Model，VSM）：词表选定坐标，每篇文档是空间中的一个点，文档间可比较距离或夹角。
- **优点**：编码简单、无需训练。
- **局限**：一是**稀疏与维度灾难**——维度等于词表大小（十万量级），向量几乎全是零；二是**正交**——不同词内积为 0，「汽车」与「轿车」并不更相似。

### TF-IDF：按区分度为词加权

**词频-逆文档频率**（TF-IDF）同时考虑词在文档内的频率与词的稀有程度：

$$
\mathrm{TF}(t,d)=\frac{n_{t,d}}{\sum_{k} n_{k,d}},\qquad
\mathrm{IDF}(t)=\log\frac{N}{\mathrm{df}(t)},\qquad
\mathrm{TF\text{-}IDF}(t,d)=\mathrm{TF}(t,d)\cdot\mathrm{IDF}(t)
$$

其中 $n_{t,d}$ 是词 $t$ 在文档 $d$ 中的出现次数，$N$ 是文档总数，$\mathrm{df}(t)$ 是包含词 $t$ 的文档数——出现在越多文档中，IDF 越小。以「我爱中国」「人人爱中国」为例（$N=2$，未平滑）：「爱」「中国」出现在全部文档中，IDF 为 0，权重归零，只有「我」「人」具有区分度。

- **长度归一化**：长文档 TF 天然更大，比较前常把向量除以其 L2 范数，$\mathbf{d}\leftarrow\mathbf{d}/\|\mathbf{d}\|_2$。
- **局限**：仍是词袋——忽略词序与句法；同义词占据不同坐标；一词一权、无法表达多义；高维稀疏。

细节见[词向量基础](/posts/nlp/06-01-word-representation/)。

### LSA：截断 SVD 提取潜在语义

- **思路**：字面不同的词若共现模式相近（「汽车」「轿车」都出现在谈「发动机、驾驶、油耗」的文档里），就应在向量空间中靠近。对词—文档矩阵 $\mathbf{A}\in\mathbb{R}^{|V|\times D}$（元素常用 TF-IDF 加权）做**截断奇异值分解**，只保留前 $k$ 个奇异值，得到**低秩近似**：

$$
\mathbf{A}\approx\mathbf{U}_k\mathbf{\Sigma}_k\mathbf{V}_k^\top
$$

- 词与文档被投影到前 $k$ 个奇异向量张成的低维空间，共现模式相近者彼此靠近；用于检索时称为**潜在语义索引**（LSI）。
- **局限**：线性且静态；矩阵分解开销大、难增量更新；不刻画词序与语境。

### PMI / PPMI：共现是否超出偶然

- **词—上下文共现矩阵**：在滑动窗口内统计同现次数；原始计数受词频主导，需以独立时的预期共现作基线。
- **点互信息**（Pointwise Mutual Information，PMI）衡量实际共现超出预期的程度：

$$
\mathrm{PMI}(w,c)=\log\frac{P(w,c)}{P(w)P(c)}
$$

  正值表示比随机预期更频繁，负值更少，零表示独立。**PPMI** 把负值截为 0：$\mathrm{PPMI}(w,c)=\max\bigl(\mathrm{PMI}(w,c),\,0\bigr)$。

- 对 PPMI 矩阵再做 SVD 即得低维稠密词向量——与 LSA 流程同构，只是「词—文档」换成「词—上下文」、计数换成点互信息。
- **局限**：对低频事件极不稳定、偏向罕见词对；矩阵稀疏高维；静态、忽略词序。
- **TF-IDF 与 PMI 的区别**：二者都形如「实际频率除以常见程度再取对数」；TF-IDF 以文档集合为背景衡量**区分度**，PMI 以独立共现为背景衡量**关联强度**。

## 分布式词向量：Word2Vec 与相关模型

### Word2Vec：用局部上下文预测学习词向量

- **分布式假设**：出现在相似上下文中的词往往有相近含义。Word2Vec（Mikolov 等，2013）在语料上滑动窗口自动构造「中心词—上下文词」样本，属于**自监督学习**；可看作对[神经网络语言模型](/posts/nlp/06-05-nnlm-rnnlm/)的简化——去掉隐藏层，改为中心词与上下文词互预测。语言模型背景见[统计语言模型](/posts/nlp/03-01-language-model/)。
- **两个任务**：**Skip-gram** 用中心词预测窗口内上下文词；**CBOW** 用上下文词的平均预测中心词。
- **负采样**：把 $V$ 分类改成二分类——每个正例配 $k$ 个噪声负例。以 SGNS 为例，单个正例及其 $k$ 个负例的对数似然目标为

$$
\log\sigma\bigl(\mathbf{v}_c^\top\mathbf{v}_t\bigr)+\sum_{i=1}^{k}\log\sigma\bigl(-\mathbf{v}_{c_i}^\top\mathbf{v}_t\bigr)
$$

- **层次 Softmax**：按词频构造 Huffman 树，把 $V$ 分类拆成约 $\log V$ 次二分类。
- 在一定假设下，SGNS 隐式分解的是移位 PMI 矩阵——局部预测与共现统计在此汇合。细节见[Word2Vec](/posts/nlp/06-02-word2vec/)。
- **局限**：**静态词向量**——「吃苹果」与「苹果公司」共用一个向量。下游评价方式见[词向量评价](/posts/nlp/05-02-embedding-evaluation/)。

### GloVe：全局共现统计与预测式训练

GloVe（Pennington 等，2014）显式构造全局共现矩阵 $X$，让词向量点积拟合共现次数的对数，用加权最小二乘求解：

$$
\sum_{i,j}f(X_{ij})\bigl(\mathbf{w}_i^\top\tilde{\mathbf{w}}_j+b_i+\tilde{b}_j-\log X_{ij}\bigr)^2
$$

权重函数 $f$ 压低零共现与过高频词对的贡献。动机来自**共现概率的比值**：$P(k\mid\text{ice})/P(k\mid\text{steam})$ 对「solid」「gas」远偏离 1，对「water」「fashion」接近 1——比值能过滤词频、捕捉区分性的语义关系。推导与例子见[GloVe](/posts/nlp/06-03-glove/)。

### fastText：字符 n-gram 子词

fastText（Bojanowski 等，2017）把词拆成字符 n-gram：加边界符后取长度 3–6 的子串，词的向量是子词向量与整词向量之和，训练目标仍为上下文预测。**优点**：未登录词只要有子词就能拼出向量，对拼写变体与形态变化稳健；**代价**：子词累加使存储与计算开销更大，仍是一个词一个静态向量。细节见[子词分词](/posts/nlp/06-04-subword-tokenization/)。

## 上下文表示：从 RNN 到 Transformer

### RNN：隐藏状态随词序更新

**循环神经网络**（RNN）按词序读入文本，每步用当前词与前一隐藏状态计算新状态，所有时间步共享参数：

$$
\mathbf{h}_t=f\bigl(\mathbf{W}_x\mathbf{x}_t+\mathbf{W}_h\mathbf{h}_{t-1}+\mathbf{b}\bigr)
$$

输入端同一词用同一基础向量，但隐藏状态随前文变化——同一个「苹果」随语境得到不同表示。**局限**：梯度经多步连乘消失或爆炸；历史压缩在固定维度状态中易衰减；各时间步无法并行。结构细节见[RNN 基础](/posts/deep-learning/rnn-basic/)。

### LSTM：门控决定保留、写入与读出

**长短时记忆网络**（LSTM）增设记忆单元 $\mathbf{C}_t$，用三个 $[0,1]$ 门控制信息流：

- **遗忘门** $\mathbf{f}_t$ 控制旧记忆保留程度；**输入门** $\mathbf{i}_t$ 决定候选记忆 $\tilde{\mathbf{C}}_t$ 有多少写入；**输出门** $\mathbf{o}_t$ 决定有多少记忆经 $\mathbf{h}_t$ 读出。

$$
\mathbf{C}_t=\mathbf{f}_t\odot\mathbf{C}_{t-1}+\mathbf{i}_t\odot\tilde{\mathbf{C}}_t
$$

保留的旧记忆与写入的新信息做**加法**而非整体覆盖，梯度更容易流动；但状态仍按时间步顺序更新，长距离信息仍需逐步传递，训练仍无法并行。门控公式与 GRU 见[LSTM/GRU](/posts/deep-learning/rnn-gru-lstm/)。

### Transformer：自注意力直接连接任意位置

Transformer（Vaswani 等，2017）用**自注意力**让每个位置按相关性加权聚合全句信息：任意两个位置在一层内直接交互，训练可并行。

- **位置编码**：自注意力不区分位置，输入 = 词元嵌入 + 位置编码（「我爱猫猫」与「猫猫爱我」由此不同）。
- **缩放点积注意力**（Query-Key-Value）：

$$
\mathrm{Attention}(Q,K,V)=\mathrm{softmax}\left(\frac{QK^\top}{\sqrt{d_k}}\right)V
$$

  除以 $\sqrt{d_k}$ 防止点积过大使 softmax 饱和。

- **多头注意力**在多个投影子空间并行做自注意力再拼接；编码器由注意力 + 前馈层 + 残差连接 + 层归一化堆叠而成；解码器加因果掩码与交叉注意力（$Q$ 来自解码器、$K,V$ 来自编码器输出）。
- **代价**：全量注意力复杂度随序列长度**平方增长** $O(n^2)$。推导见[自注意力](/posts/deep-learning/trasformer-attetion/)。

### BERT 与 GPT：两种预训练方向

- **BERT**（Devlin 等，2018）：双向编码器 + **掩码语言模型**（MLM）——随机掩掉部分词元，根据两侧上下文预测；下游任务接任务头**微调**。
- **GPT**（Radford 等，2018）：单向解码器 + **自回归**下一词元预测；下游任务可**提示**（零样本/少样本）或微调。

|            | BERT                         | GPT                     |
| ---------- | ---------------------------- | ----------------------- |
| 结构       | 双向 Transformer 编码器      | 单向 Transformer 解码器 |
| 预训练目标 | 掩码语言模型（MLM）          | 自回归下一词元预测      |
| 上下文方向 | 双向                         | 单向（从左到右）        |
| 下游适配   | 微调                         | 提示 / 微调             |
| 擅长任务   | 理解（分类、序列标注、抽取） | 生成                    |

中间形态 **ELMo**：双向 LSTM 预训练语言模型，各层状态加权组合成上下文词向量，但下游只做特征接入、编码器不微调。详见[ELMo](/posts/nlp/06-06-elmo/)、[BERT](/posts/nlp/06-07-bert/)、[GPT](/posts/nlp/06-08b-gpt/)与[预训练范式](/posts/nlp/06-08-pretrain-overview/)。

## 方法总览

| 方法               | 表示单位           | 上下文相关 | 可并行           | 主要局限                     | 相关文章                                                                                    |
| ------------------ | ------------------ | ---------- | ---------------- | ---------------------------- | ------------------------------------------------------------------------------------------- |
| One-hot / 词袋     | 词、文档（计数）   | 否         | —               | 稀疏、维度灾难、正交无相似性 | [词向量基础](/posts/nlp/06-01-word-representation/)                                          |
| TF-IDF             | 文档（加权词频）   | 否         | —               | 忽略词序，一词一权           | [词向量基础](/posts/nlp/06-01-word-representation/)                                          |
| LSA（截断 SVD）    | 词、文档（低维）   | 否         | —               | 线性、静态，分解开销大       | [词向量基础](/posts/nlp/06-01-word-representation/)                                          |
| PPMI + SVD         | 词（低维稠密）     | 否         | —               | 低频不稳定、静态             | [词向量基础](/posts/nlp/06-01-word-representation/)                                          |
| Word2Vec           | 词（低维稠密）     | 否         | —               | 静态，多义词无法区分         | [Word2Vec](/posts/nlp/06-02-word2vec/)                                                       |
| GloVe              | 词（低维稠密）     | 否         | —               | 静态                         | [GloVe](/posts/nlp/06-03-glove/)                                                             |
| fastText           | 词（子词组合）     | 否         | —               | 静态，子词累加开销大         | [子词分词](/posts/nlp/06-04-subword-tokenization/)                                           |
| RNN / LSTM         | 位置（隐藏状态）   | 是         | 否（逐步）       | 长程衰减、梯度问题           | [RNN 基础](/posts/deep-learning/rnn-basic/) · [LSTM/GRU](/posts/deep-learning/rnn-gru-lstm/) |
| Transformer / BERT | 词元（上下文向量） | 是         | 是               | 注意力复杂度 $O(n^2)$      | [自注意力](/posts/deep-learning/trasformer-attetion/) · [BERT](/posts/nlp/06-07-bert/)       |
| GPT                | 词元（自回归状态） | 是         | 训练是、推理逐步 | 单向，看不到后文             | [GPT](/posts/nlp/06-08b-gpt/)                                                                |

## 与知识表示的关系

- 知识图谱中的实体、概念与关系大量以文本形式出现（名称、别名、描述、抽取决句子），要先向量化才能进入模型——文本表示是信息抽取的基础，也是把非结构化文本结构化为知识的前提。
- 但文本表示不能替代图谱自身的嵌入：词向量捕捉的是**分布语义**；知识图谱还需为**实体**和**关系**分别学习向量，让向量服从图的结构约束（如三元组平移关系）以支持链接预测。见[知识图谱嵌入与链接预测](/posts/knowledge-reasoning/06-knowledge-graph-embedding/)。

## 相关阅读

- [词向量基础：从 one-hot 到共现矩阵与 SVD](/posts/nlp/06-01-word-representation/)
- [Word2Vec：Skip-gram、CBOW 与负采样](/posts/nlp/06-02-word2vec/)
- [GloVe：全局共现+局部上下文窗口](/posts/nlp/06-03-glove/)
- [子词分词：BPE、WordPiece 与 SentencePiece](/posts/nlp/06-04-subword-tokenization/)
- [ELMo：上下文相关的动态词向量](/posts/nlp/06-06-elmo/)
- [BERT：掩码预训练语言模型](/posts/nlp/06-07-bert/)
- [GPT：自回归预训练语言模型](/posts/nlp/06-08b-gpt/)
- [预训练语言模型：四种范式速览](/posts/nlp/06-08-pretrain-overview/)
- [RNN：概念、典型设计模式与有向图模型解释](/posts/deep-learning/rnn-basic/)
- [GRU 与 LSTM：门控循环网络](/posts/deep-learning/rnn-gru-lstm/)
- [Transformer 编码器核心：自注意力](/posts/deep-learning/trasformer-attetion/)
- [知识图谱嵌入与链接预测](/posts/knowledge-reasoning/06-knowledge-graph-embedding/)
