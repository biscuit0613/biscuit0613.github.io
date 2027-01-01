---
title: '关系抽取'
published: 2026-12-27
description: '从手写规则、自提升与特征工程，到 CNN/PCNN、句法树递归网络与 BERT 的关系分类，再到远程监督多实例学习与实体关系联合抽取，梳理限定域关系抽取的方法脉络与取舍'
image: ''
tags: []
category: '11-知识表示与推理'
order: 8
draft: false
lang: ''
---

实体识别回答「文本中有哪些对象」，**关系抽取**（Relation Extraction，RE）回答「这些对象之间是什么关系」：给定句子与句中标注出的实体对，判定二者之间的语义关系。它是从文本获得知识图谱三元组的主要手段，也是信息抽取的核心子任务：「哈工大坐落于哈尔滨」→ (哈工大, 位于, 哈尔滨)；「哈尔滨工业大学的校长是韩杰才」→ 校长(哈尔滨工业大学, 韩杰才)。实体共现只提供候选，句子的语义证据才决定关系。

候选三元组的原料来自三类信息源：

| 信息源 | 置信度 | 规模 | 特点 |
| --- | --- | --- | --- |
| 结构化数据 | 高 | 小 | 缺乏个性化的属性信息 |
| 半结构化数据 | 较高 | 较大 | 个性化、形式多样、含有噪声 |
| 纯文本 | 低 | 大 | 复杂多样 |

结构化与半结构化文本（网页表格、列表）可借页面结构做模板学习与属性抽取，置信度高；但真正规模庞大的知识藏在自由文本中。按关系集合是否预先定义分为**限定域**（closed-domain）与**开放域**（open-domain）：本篇聚焦限定域，开放域见[事件抽取与开放域抽取](/posts/knowledge-reasoning/09-event-extraction/)。

## 手写规则与依存句法模板

### Hearst 模式与实体类型规则

Hearst（1992）对上下位关系（IS-A）的词汇-句法模板（lexico-syntactic pattern）观察：由 "such as" 的结构可推断 Gelidium 是红藻的一种。常见模板：

- Y, such as X
- such Y as X
- X or other Y
- X and other Y
- Y including X
- Y, especially X

每个模板把 X 标记为 Y 的下位概念，抽出 (X, IS-A, Y) 三元组。**优点**：准确率高、可解释性强、完全无监督。

推广到任意关系：特定类型实体之间往往存在特定关系，如 located-in (ORG, LOCATION)、founded (PERSON, ORG)、cures (DRUG, DISEASE)；再用 NER 的实体类型标签 + 触发词（trigger）模式细化。任职关系示例：

- `PERSON, POSITION of ORG`：George Marshall, Secretary of State of the United States
- `PERSON (named|appointed|chose|etc.) PERSON Prep? POSITION`：Truman appointed Marshall Secretary of State
- `PERSON [be]? (named|appointed|etc.) Prep? ORG POSITION`：George Marshall was named US Secretary of State

### 依存句法 Pattern

更系统的模板方法以依存句法分析为基础：分词、词性标注（POS）、NER、依存分析 → 在依存树上以动词为起点匹配规则（限定节点词性与边上的依存关系）→ 每匹配一条规则生成一个三元组 → 按扩展规则归一化实体与触发词。常见依存关系：

| 缩写 | 含义 | 示例 |
| --- | --- | --- |
| SBV | 主谓关系 | 他喜欢苹果 |
| VOB | 动宾关系 | 他喜欢苹果 |
| IOB | 间接宾语 | 送了她一束花 |
| FOB | 前置宾语 | 他我认识 |
| DBL | 兼语关系 | 让他回家 |
| ATT | 定中关系 | 美丽的校园 |
| ADV | 状中关系 | 认真学习 |
| CMP | 动补关系 | 吃完了饭 |
| COO | 并列关系 | 老师和学生 |
| POB | 介宾关系 | 在北京 |

例：「董卿现身国家博物馆看展优雅大方」——主语为人名、核心动词「现身」、宾语为地名，先抽出 (董卿, 现身, 国家博物馆)，再经扩展规则把触发词「现身」归一化为 位于(董卿, 国家博物馆)。

### 规则方法的优劣

- **优点**：小规模数据集上容易实现，构建简单。
- **缺点**：依赖专家构建、难维护、可移植性差；规则集很小时召回率低。

## 自提升方法：从种子到模板的迭代学习

### 基本框架

**自提升**（Bootstrapping）从小种子集合出发，在无监督文本上迭代交替学习实体对与模板：先用种子实体对找句子、泛化出模式（pattern），再用模式抽取更多实例，往复迭代。以出生地关系为例，种子 (Mark Twain, place of birth, Elmira) 匹配到：

- "Mark Twain was born in Elmira, NY."
- "The hometown of Mark Twain is in Elmira."
- "Elmira is Mark Twain's birthplace."

泛化出的 X was born in Y、The hometown of X is in Y、Y is X's birthplace 再检索出新的出生地元组。

### DIPRE 与 Snowball

DIPRE（Brin, 1998）：从 5 个 (author, book) 种子对出发，在 Web 上学习「URL 前缀 + 文本模式」规则：

| URL 前缀 | 文本模式 |
| --- | --- |
| www.sff.net/locus/c* | `<LI><B>title</B> by author (` |
| dns.city-net.com/~…/awards/hugos/1984.html | `title</I> by author (` |
| dolphin.upenn.edu/~…/awards.html | `author \|\| title \|\| (` |

Snowball（2000）两点改进：要求 X、Y 都是命名实体；加启发式评分并选最佳结果。以「机构总部所在地」为例，学到的模式包括 `<ORGANIZATION>'s headquarters in <LOCATION>`、`<LOCATION>-based <ORGANIZATION>`、`<ORGANIZATION>, <LOCATION>`。

| 系统 | 正确 | 错误 | 理想精度 |
| --- | --- | --- | --- |
| DIPRE | 74 | 26 | 90% |
| Snowball（全部元组） | 52 | 48 | 88% |
| Snowball（阈值 $\tau_t = 0.8$） | 93 | 7 | 96% |
| 基线 | 25 | 75 | 66% |

直接采用全部元组时正确率反而不如 DIPRE，按置信度阈值过滤后达 93/100——启发式评分与阈值筛选是控制噪声的关键。

### 语义漂移与固有局限

- 每种关系都需要种子，对种子集合非常敏感；
- 迭代中模板逐渐偏离目标关系——**语义漂移**（semantic drift）：错误元组又泛化出更偏离的模式，误差逐轮放大；
- 准确率不高、参数多、无概率解释，难评估置信度。
- 缓解：置信度评分与阈值过滤、限制迭代轮数与模板泛化程度。

## 特征工程：把关系抽取变成分类问题

### 任务设定与数据集

基于机器学习的方法把关系抽取形式化为分类：给定句子与两个实体，从预定义关系集合 $\mathcal{R}$ 中预测类别。流程：选定关系集合与实体集合 → 选择语料、标注实体与关系 → 训练分类器。核心工作是设计能表征实体间语义关系的有效特征。

ACE 2008 的七大类关系体系：

| 类型 | 含义 | 子类型示例 |
| --- | --- | --- |
| ART | 制品 | User-Owner-Inventor-Manufacturer |
| GEN-AFF | 一般从属 | Citizen-Resident-Religion-Ethnicity、Org-Location |
| METONYMY | 转喻 | 无 |
| ORG-AFF | 组织从属 | Employment、Founder、Ownership、Student-Alum、Sports-Affiliation、Investor-Shareholder、Membership |
| PART-WHOLE | 部分-整体 | Artifact、Geographical、Subsidiary |
| PER-SOC | 人际/社会 | Business、Family、Lasting-Personal |
| PHYS | 空间 | Located、Near |

其他常用评测集：SemEval-2010 Task 8（9 类语义关系 + 1 个其他类）、TACRED（TAC KBP 语料与知识库对齐自动标注，41 种关系 + no_relation）、FewRel（少样本）。

### 常见特征

按预处理程度分轻（词袋、词干、实体类型、实体距离）、中（短语分块路径）、重（依存树路径、句法树）三级。常用的五类：

- **词汇特征**：实体本身词语、两实体之间的词语等；
- **实体属性特征**：实体类型（人物、组织等）；
- **重叠特征**：两实体之间词数、区间内其他实体或词组块数；
- **依存句法特征**：依存树中与两实体相关的标签与路径；
- **句法树特征**：连接两实体的句法路径（不含重复节点）。

例："Jobs was the co-founder of Apple"——词汇特征 "was the co-founder of"；属性特征 PERSON(Jobs)、ORG(Apple)；重叠特征 4 词、0 个其他实体；依存特征 Jobs 依存词 co-founder 的词性 NN；句法树路径 NNP-NP-S-VP-PP-NP-NNP。

### 分类器

可选 SVM（Zhou 等, 2005 用 one-vs-rest）、最大熵（多分类逻辑回归）、朴素贝叶斯等。适用于标注较少、精度要求高、人工能胜任的情形；局限是特征依赖语言学流水线质量，难以覆盖全部表达变体。

## 神经网络有监督方法

### 输入表示：词嵌入与位置嵌入

神经网络把特征工程与分类器合并为端到端模型。输入为词嵌入与位置嵌入的拼接：词嵌入编码词义，**位置嵌入**编码词与目标实体的相对位置。两种位置编码：

- **头-尾-上下文嵌入**：把词分为头实体、尾实体、上下文三类，不区分距离；
- **相对距离嵌入**：编码每个词到头、尾实体的相对距离并拼接，帮助模型跟踪词与实体的接近程度。

### CNN 与分段池化

Zeng 等（2014）：五类词汇特征（实体词 1、实体词 2、各自上下文词、WordNet 上位词）拼接；句子特征由词特征 + 位置特征卷积、池化得到。卷积输出

$$c_i = \mathbf{w} \cdot \mathbf{x}_{i : i+k-1}$$

**PCNN**（piecewise CNN，Zeng 等, 2015）：整句最大池化丢失实体相对位置的结构信息，改为按两实体位置把卷积输出切成三段分别最大池化：

$$\hat{c}_j = \max_{i \in \mathrm{seg}_j} c_i, \qquad j = 1, 2, 3$$

保留「实体之前、之间、之后」三段各自最强特征，成为远程监督关系抽取的标准编码器。

### 递归神经网络与最小子树

**递归神经网络**（RecNN）具有树状结构，与按时间展开的循环神经网络（RNN）相对。Socher 等（2012）的 MV-RNN 每个节点由一个向量（词汇语义，词向量初始化）和一个矩阵（对邻词的作用，高斯初始化）组成；从包含两实体的**最小子树**（minimal subtree）叶节点出发自底向上合并：

$$p = f(A, B, a, b) = g \left( W \begin{bmatrix} B a \\ A b \end{bmatrix} \right), \qquad P = W_M \begin{bmatrix} A \\ B \end{bmatrix}$$

用子树根节点向量分类关系。有效结合句法树与语义信息，但未显式考虑实体位置与语义。

### 树状 LSTM

句法树上相距很远的实体未必远：沿句法结构组合只关注连接目标实体的路径或子树，直接呈现长程依赖，缓解梯度消失。**Tree-LSTM**（Tai 等, 2015）把 LSTM 门控推广到树结构：

- **Child-sum Tree LSTM**：子节点隐状态求和后计算门控，各子节点共享门权重，丢失子节点顺序；适合分支因子高的结构（依存树）。
- **N-ary Tree LSTM**：每个子节点位置用不同参数，遗忘门令兄弟节点相互影响；适合子节点数固定的结构（短语结构树，通常为二叉）。

### 增强技巧与模型对比

- 随机丢弃一些词，平衡 OOV 分布；**实体屏蔽**（entity masking）：用占位符替换实体词，聚焦关系而非具体实体；引入词性、NER 嵌入作为语言信息。

一组关系分类评测（P / R / F1）：

| 家族 | 模型 | P | R | F1 |
| --- | --- | --- | --- | --- |
| 传统 | Patterns | 86.9 | 23.2 | 36.6 |
| 传统 | LR | 73.5 | 49.9 | 59.4 |
| 传统 | LR + Patterns | 72.9 | 51.8 | 60.5 |
| 神经 | CNN | 75.6 | 47.5 | 58.3 |
| 神经 | CNN-PE | 70.3 | 54.2 | 61.2 |
| 神经 | SDP-LSTM | 66.3 | 52.7 | 58.7 |
| 神经 | LSTM | 65.7 | 59.9 | 62.7 |

规律：规则方法准确率高但召回极低；CNN 偏准确率、LSTM 偏召回；所有分类器的类别集合都含特殊类别 **NA**（实体对间无关系，或关系不在预定义集合中）。监督学习前提是大量人工标注，且难推广到不同关系——引出**远程监督**与**预训练表示迁移**两条出路。

## BERT 与预训练模型的关系抽取

预训练模型给出强上下文表示，但需指明当前判断哪对实体：同句多实体（Jobs founded Apple with Wozniak）时句向量并不够。注入实体信息的做法：

- **单轮多关系抽取**（Wang 等, 2019）：注意力中引入实体间相对距离向量，一次前向输出多个实体对的关系预测。
- **实体标记**（Soares 等, 2019）：用 `[E1] Jobs [/E1] founded [E2] Apple [/E2] with Wozniak` 包裹实体，取两实体起始标记的末层隐状态作关系表示；对比显示只用 `[CLS]` 最差，实体标记最好。
- **Matching the Blanks**：自监督预训练——把实体提及替换为空白标记，让模型判断两个上下文中的空位是否描述同一关系，学到的关系表示可迁移到少样本关系分类。

## 远程监督与多实例学习

### 用知识库对齐文本

**远程监督**（distant supervision）核心假设：如果两实体在知识库中属于某关系，则包含这两个实体的任何句子很可能表达该关系。据此把知识库元组与文本对齐，自动获得训练样本。兼有两边优点：像监督学习一样利用可靠的知识库与丰富特征（含句法特征）；像无监督学习一样利用无限量文本、对文体不敏感。

假设过强会带来错误标注：(Obama, spouse, Michelle) 配上的 "Obama is three years older than Michelle" 并不表达配偶关系。人工验证约 80% 正确、20% 错误，噪声损害模型性能。

### 多实例学习与「至少一个」假设

把远程监督视为**多实例问题**：若干包含相同实体对的句子构成一个 bag，bag 标签是实体对在知识库中的关系，句中实例（instance）没有单独标签，预测未见 bag 的标签：

```text
Bag1（位置）：哈工大位于哈尔滨市南岗区。/ 哈工大的一个校区在哈尔滨市南岗区。/ 哈工大和南岗区政府签署了合作协议。
Bag3（附属院系）：航院是哈工大的一个学院。/ 哈工大最大的学院是航院。/ 哈工大自动化系归属于航院。
Bag4（上级部门）：哈工大由工信部直接管辖。/ 哈工大是工信部直属大学。/ 工信部向哈工大下达了通知。
```

每个 bag 混有不表达目标关系的句子，但包级监督下这些噪声对模型不可见。**「至少一个」**（at-least-one）假设：包被标为 $r$ 当且仅当至少有一个实例是 $r$。训练目标：

$$\mathcal{L} (\theta) = \sum_{i=1}^{T} \log p \left( y_i \mid m_i^{j^*}; \theta \right), \qquad j^* = \arg\max_j p \left( y_i \mid m_i^{j}; \theta \right)$$

只选得分最高的一句——被忽略句子中的丰富信息随之丢失。

### 句子级注意力

**句子级注意力**（Lin 等, 2016）用注意力把关系表示为包内句子嵌入的加权和，动态降低噪声实例权重：

$$s = \sum_i \alpha_i s_i, \qquad \alpha_i = \frac{\exp (e_i)}{\sum_k \exp (e_k)}, \qquad e_i = s_i^{\top} \mathbf{A} \, r$$

$e_i$ 由双线性函数给出，衡量句子 $s_i$ 与关系 $r$ 的符合程度；所有关系的分数 $o = \mathbf{M} s + d$，包属于关系 $r$ 的概率由 softmax 给出。句子级注意力 + PCNN 编码器是远程监督关系抽取的经典组合。

## 实体与关系联合抽取

### 流水线的三个问题

先抽实体、再对实体两两配对的流水线（pipeline）易于实现，但：

- **误差积累**（error propagation）：实体抽取的错误传导到关系抽取；
- **实体冗余**：无关系的候选对带来冗余与计算开销；
- **交互缺失**：忽略两个任务之间的内在联系。

**联合抽取**让实体与关系共享信息，同时输出 (实体1, 关系, 实体2)。

### 序列标注方案

Zheng 等（2017）：每个词的标签由「BIES 位置标记 + 关系类型 + 1/2（第 1 或第 2 个实体）」组成，标签类别数

$$N_t = 2 \times 4 \times |\mathcal{R}| + 1$$

一条标注序列直接解码出实体对及其关系；但每个词只能打一个标签，难以表示一个实体参与多个三元组的重叠情形。

### 生成式联合抽取

**CopyRE**（Zeng 等, 2018）：带复制机制的 Seq2Seq——解码端先输出关系名，再从源句复制两个实体，不依赖预设实体词表；每个解码序列对应一个三元组，天然支持重叠情形。复制的是文本片段而非规范实体，输出还需实体链接才能并入知识图谱。

## 相关阅读

- 知识图谱概念与构建流程：[知识表示与知识图谱概论](/posts/knowledge-reasoning/01-knowledge-graph-overview/)
- 知识图谱嵌入与链接预测：[知识图谱嵌入与链接预测](/posts/knowledge-reasoning/06-knowledge-graph-embedding/)
- 实体识别与实体消歧：[实体识别与实体消歧](/posts/knowledge-reasoning/07-entity-recognition-disambiguation/)
- 事件抽取与开放域抽取：[事件抽取与开放域抽取](/posts/knowledge-reasoning/09-event-extraction/)
- 知识图谱与预训练语言模型：[知识图谱与预训练语言模型](/posts/knowledge-reasoning/15-kg-and-plm/)
- 词向量基础：[Word2Vec](/posts/nlp/06-02-word2vec/)
- 关系分类的预训练底座：[BERT](/posts/nlp/06-07-bert/)
- 循环神经网络基础：[RNN 基础](/posts/deep-learning/rnn-basic/)
- 门控单元与长程依赖：[LSTM/GRU](/posts/deep-learning/rnn-gru-lstm/)
