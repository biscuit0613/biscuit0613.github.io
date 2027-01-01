---
title: '深度学习命名实体识别'
published: 2026-12-31
description: '用神经网络替换手工特征：BiLSTM 等编码器逐位置生成发射分数，CRF 解码器学习标签转移矩阵、约束合法序列，二者联合训练'
image: ''
tags: []
category: '11-知识表示与推理'
order: 7.5
draft: false
lang: ''
---

CRF的特征函数需要手动设计，用神经网络替换这个特征编码的步骤。神经网络负责给每个位置提取上下文特征，CRF 负责根据这些特征，找出整体最合理的标签序列。

## 编码器—解码器框架

**编码器**：BiLSTM、CNN、BERT 等编码器生成上下文特征。

**解码器**：CRF 或 Softmax 解码器输出标签序列

## 编码器：以 BiLSTM 为例

设标签数量为 $K$，序列长度为 $n$

BiLSTM参考前文[双向语言模型](/posts/nlp/06-06-elmo/)的结构，输入词向量序列，输出每个位置的上下文表示 $\mathbf{h}_t = [\overrightarrow{\mathbf{h}}_t; \overleftarrow{\mathbf{h}}_t]$，通过 **线性层** 映射到标签空间 **$\mathbf{e}_t\in \mathbb{R}^{K}$**，n个上下文表示经过线性层就得到 **发射分数** 矩阵 $E \in \mathbb{R}^{n \times K}$。其中每个元素表示每个位置的字到标签的匹配程度

:::tip

这里E中每行的元素还不是概率，而是神经网络输出的原始打分。数值越大，说明模型越倾向于给当前位置分配对应标签。

:::

## 解码器：CRF

有了 $E$，每个位置单独选分数最高的标签，不一定能得到合理的标签序列。

- **换成 Softmax 解码器**：每位置独立做 $K$ 分类，交叉熵逐位置分解、训练更简单，但丢掉了转移约束，可能输出非法序列——退回到 [基于分类的方法](/posts/knowledge-reasoning/07-01-classification-ner/) 的局限。

CRF要学一个**标签转移矩阵** $A \in \mathbb{R}^{K \times K}$，$A_{ij}$ 表示从标签 $i$ 转移到标签 $j$ 的分数。

- **转移矩阵学出 BIO 约束**：训练后 $A$ 会把非法转移压低（如 $A_{\text{O},\text{I-PER}}$ 趋于 $-\infty$），不用手写规则，与 [Viterbi 解码](/posts/knowledge-reasoning/07-04-viterbi-decoding/) 里把非法转移设成 $-\infty$ 是同一件事，只是这里的分数从数据学出来。

整个序列的得分是发射分数与转移分数的加和：

$$
\boxed{
Score(X,Y)=
\sum_{t=1}^{n}e_t(y_t)
+
\sum_{t=2}^{n}A_{y_{t-1},y_t}
}
$$

在预测阶段和手工设计CRF一样，都是 $\hat{Y} = \arg\max_Y Score(X,Y)$，用Viterbi算法求解最优路径。

## 编码器与解码器的联合训练

这俩可以一起学，不是先学编码器在学解码器。

- **全部参数一起学**：BiLSTM 的权重、线性层 $\mathbf{e}_t=W\mathbf{h}_t+b$、CRF 的转移矩阵 $A\in\mathbb{R}^{K\times K}$（通常再加起止转移向量处理句首句尾）是同一套参数，用同一个损失做梯度下降。
- **损失是 CRF 的负对数似然**（同 [CRF 的训练](/posts/knowledge-reasoning/07-03-crf/)）：

$$
\mathcal{L} = -\log p(Y\mid X) = -\log\frac{\exp(Score(X,Y))}{Z(X)} = \log Z(X) - Score(X,Y)
$$

其中配分函数 $Z(X)=\sum_{Y'}\exp Score(X,Y')$ 要对所有 $K^n$ 条候选路径的得分求和。

- **配分函数用前向算法**：它和 [Viterbi 解码](/posts/knowledge-reasoning/07-04-viterbi-decoding/) 是同一套链式动态规划，只是把取 max 换成求和（对数域里是 logsumexp），复杂度同样是 $O(nK^2)$：

$$
\log\alpha_1(j)=e_1(j),\qquad
\log\alpha_t(j)=\operatorname{logsumexp}_i\big[\log\alpha_{t-1}(i)+A_{ij}\big]+e_t(j)
$$

$$
\log Z(X)=\operatorname{logsumexp}_j\log\alpha_n(j)
$$

- **梯度 = 期望 − 真实**：前向–后向算法给出每个位置的边缘概率 $p(y_t=j\mid X)$ 与每条转移边的期望经过次数，于是

$$
\frac{\partial\mathcal{L}}{\partial e_t(j)} = p(y_t=j\mid X) - \mathbf{1}[y_t^*=j]
$$

$$
\frac{\partial\mathcal{L}}{\partial A_{ij}} = \mathbb{E}_{Y\sim p(\cdot\mid X)}\big[\#\{t: y_{t-1}=i,\ y_t=j\}\big] - \#\{t: y^*_{t-1}=i,\ y^*_t=j\}
$$

其中 $y^*$ 是真实标签序列。前一项是「模型当前的信念」，后一项是「数据里的事实」，训练就是把前者推向后者。

一次训练迭代的流程：

1. 前向：BiLSTM 编码得到 $\mathbf{h}_t$，线性层得到发射分数矩阵 $E$；
2. 算真实序列得分 $Score(X,Y^*)$，并用前向算法算 $\log Z(X)$；
3. 损失 $\mathcal{L}=\log Z(X)-Score(X,Y^*)$；
4. 反向：前向–后向求出 $\partial\mathcal{L}/\partial e_t$ 与 $\partial\mathcal{L}/\partial A$；
5. 更新：梯度经线性层回传到 BiLSTM，编码器、线性层与 $A$ 一起走一步梯度下降。批内多条序列 pad 到同长，并用 mask 屏蔽 padding。

- **训练用 sum，预测用 max**：训练时对所有路径求和（前向算法）得到归一化的序列概率，预测时对所有路径取最大（Viterbi）得到最优标签序列，二者共享同一套 $E$ 和 $A$。
