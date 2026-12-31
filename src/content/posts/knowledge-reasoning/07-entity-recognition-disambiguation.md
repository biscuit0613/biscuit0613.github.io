---
title: '实体识别与实体消歧：概览'
published: 2026-12-27
description: '命名实体识别的任务定义与评价、模板与规则方法、序列标注视角（BIO/BIOES），以及本章各子主题的阅读索引'
image: ''
tags: []
category: '11-知识表示与推理'
order: 7
draft: false
lang: ''
---

## 命名实体识别的任务定义

**命名实体识别**（Named Entity Recognition，NER）：从非结构化文本中找出实体的 **边界** ，并判断 **实体类型**

- **评价**：实体级精确率、召回率与 F1——预测实体与真实实体**边界与类别都一致**才算正确：$P = \mathrm{TP}/(\mathrm{TP}+\mathrm{FP})$、$R = \mathrm{TP}/(\mathrm{TP}+\mathrm{FN})$、$F_1 = 2PR/(P+R)$。

## 基于模板和规则的方法

- **正则与词典**：电话号码 `^1[3-9]\d{9}$`；机构名形态规则（大写开头词 + University、Hospital、Inc.、Union）。

- **词典的局限**：词表覆盖不全；新名称不断出现；同一实体多种变体（哈工大、HIT、哈尔滨工业大学）；同一名称多个实体（Michael Jordan、HIT、APPLE）。
- **优点**：准确，且特定编号、公式化日期只能靠规则；**缺点**：依赖大量语言学知识、规则易冲突、构建费时、可移植性差。

## 序列标注视角

把 NER 转化为**序列标注**问题：

输入词序列 $X=(x_1,\dots,x_n)$，

输出等长标签序列 $Y=(y_1,\dots,y_n)$。

BIO 中 B（begin）是实体开头、I（inside）是实体内部、O（outside）是非实体：

BIOES 补充 E（end，结尾）与 S（singleton，单词独立成实体）

```text
Bill   Gates  is the CEO and co-founder of Microsoft Inc.

B-PER  I-PER   O  O  O   O       O      O  B-ORG  I-ORG
```

## 本章结构

- [基于分类的命名实体识别](/posts/knowledge-reasoning/07-01-classification-ner/)：把序列标注拆成独立分类，KNN 与决策树
- [HMM：生成式序列标注模型](/posts/knowledge-reasoning/07-02-hmm/)：隐藏状态、$\pi/A/B$ 三组概率与参数学习
- [CRF：判别式序列标注模型](/posts/knowledge-reasoning/07-03-crf/)：特征函数、序列得分与对数似然训练
- [Viterbi 解码](/posts/knowledge-reasoning/07-04-viterbi-decoding/)：HMM 与 CRF 的最优路径动态规划
- [深度学习命名实体识别](/posts/knowledge-reasoning/07-05-deep-learning-ner/)：BiLSTM 编码器与 CRF 解码器
- [中文 NER 与词汇增强](/posts/knowledge-reasoning/07-06-lexicon-enhancement/)：Lattice LSTM、CGN、FLAT 与跨语言词典知识
- [嵌套、不连续与生成式命名实体识别](/posts/knowledge-reasoning/07-07-nested-discontinuous-generative/)：MGNER 与生成式路线
- [实体消歧与实体链接](/posts/knowledge-reasoning/07-08-entity-disambiguation/)：聚类式消歧与候选生成、实体排序

## 相关阅读

- 系列开篇与知识图谱整体图景：[知识表示与知识图谱概论](/posts/knowledge-reasoning/01-knowledge-graph-overview/)
- 文本表示学习的完整脉络：[文本表示学习](/posts/knowledge-reasoning/03-text-representation/)
- 图谱的向量化与链接预测：[知识图谱嵌入与链接预测](/posts/knowledge-reasoning/06-knowledge-graph-embedding/)
- NER 的下游任务：[关系抽取](/posts/knowledge-reasoning/08-relation-extraction/)、[事件抽取与开放域抽取](/posts/knowledge-reasoning/09-event-extraction/)
- 预训练模型与知识图谱的结合：[知识图谱与预训练语言模型](/posts/knowledge-reasoning/15-kg-and-plm/)
- 词向量基础：[Word2Vec](/posts/nlp/06-02-word2vec/)、[子词分词](/posts/nlp/06-04-subword-tokenization/)
- 动态词向量与编码器：[ELMo](/posts/nlp/06-06-elmo/)、[BERT](/posts/nlp/06-07-bert/)、[LSTM/GRU](/posts/deep-learning/rnn-gru-lstm/)
- 生成式 NER 的底座：[BART](/posts/nlp/06-09-bart/)
- NER 与链接的评价口径：[NLP 评价指标](/posts/nlp/05-01-evaluation-metrics/)
