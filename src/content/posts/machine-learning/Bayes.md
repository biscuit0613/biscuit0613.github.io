---
title: '贝叶斯分类器与生成式/判别式模型'
published: 2026-05-14
description: '贝叶斯公式与分类流程、朴素贝叶斯的 MNB/BNB/GNB 三种变体、图模型视角；MLE/MAP/贝叶斯估计与三条决策准则分别链接到概率密度估计与 Bayes 判别准则正典'
image: ''
tags: []
category: '06-机器学习'
order: 5
draft: true
lang: ''
---

## 贝叶斯公式

设事件 $B$ 已经发生，需要评估哪个事件 $A_i$ 最有可能导致 $B$ 的发生。贝叶斯定理给出后验概率：

$$
P(A_i \mid B) =\frac{P(AB)}{P(B)} = \frac{P(B \mid A_i) P(A_i)}{P(B)}=\frac{P(B \mid A_i) P(A_i)}{\sum_j P(B \mid A_j) P(A_j)}.
$$

- 先验概率：$P(A_i)$，表示在观察到事件 $B$ 之前对 $A_i$ 的信念；
- 似然函数：$P(B \mid A_i)$，表示在 $A_i$ 发生的条件下 $B$ 发生的概率；
- 后验概率：$P(A_i \mid B)$，表示在观察到 $B$ 之后对 $A_i$ 的信念。

后验 $\propto$ 似然 $\times$ 先验。由这个公式可以直接引出两种参数估计：只最大化似然的 **MLE**，和最大化后验（多乘一个参数先验）的 **MAP**；它们的定义、闭式解与偏差-方差对比见 [概率密度估计：参数法与非参数法](/posts/machine-learning/bayes-estimation/)。

## 生成式与判别式

两种建模路径：

- **生成式模型**：建模联合分布 $P(\mathbf{x},\omega)$，再用贝叶斯公式反推 $P(\omega\mid\mathbf{x})$ 来分类。典型例子是贝叶斯分类器、朴素贝叶斯、GMM、HMM。
- **判别式模型**：直接建模条件分布 $P(\omega\mid\mathbf{x})$ 或决策边界，不关心特征本身的分布。典型例子是逻辑回归、感知机、SVM、神经网络。

生成式模型可以导出判别式模型，反过来不行。两种范式的对比表、直观例子与适用场景见 [Bayes 判别准则](/posts/machine-learning/bayes-desicion/) 的「生成式与判别式分类器」一节。本篇走生成式路线；判别式的逻辑回归在文末简述，完整推导见 [逻辑回归](/posts/machine-learning/linear-logistic/)。

## 贝叶斯分类器的流程

数据 → 概率建模 → 后验推断 → 判别函数 → 决策规则 → 决策边界。

给定特征向量 $\mathbf{x}=(x_1,\dots,x_n)$ 与类别 $\omega\in\{\omega_1,\dots,\omega_c\}$，分类的依据是

$$
P(\omega\mid\mathbf{x})=\frac{p(\mathbf{x}\mid\omega)P(\omega)}{p(\mathbf{x})},
$$

其中 $P(\omega)$ 是**先验概率**，$p(\mathbf{x}\mid\omega)$ 是**似然/类条件概率密度**，$P(\omega\mid\mathbf{x})$ 是**后验概率**，$p(\mathbf{x})$ 是**边缘概率**——它对所有类别相同，分类时是常数，可以忽略。

工程上分四步：

1. **估计先验概率**：频率计数 $P(\omega_i)\approx N_i/N$（训练集中第 $i$ 类占比），或无特殊知识时取均匀先验 $1/c$。
2. **估计类条件概率密度**：参数法先假设分布形式（高斯、伯努利等）再估参数，非参数法直接由样本拼出密度（Parzen 窗、k-NN）。MLE、MAP、完全贝叶斯估计以及两种非参数方法的完整内容见 [概率密度估计：参数法与非参数法](/posts/machine-learning/bayes-estimation/)。
3. **确定决策准则**：最小错误率准则（$\hat\omega=\arg\max_i P(\omega_i\mid\mathbf{x})$）、最小风险准则（引入损失 $\lambda_{ij}$）与聂曼-皮尔逊准则，定义与推导见 [Bayes 判别准则](/posts/machine-learning/bayes-desicion/)。
4. **构造判别函数与评估**：判别函数 $g(\mathbf{x})$ 配合阈值划分特征空间，总体错误率与贝叶斯错误率下界同样见 Bayes 判别准则。

不同分类器都是这套流程的不同实例：

- **LDA** = 参数法 MLE + 协方差相等假设 + 最小错误率准则；
- **朴素贝叶斯** = 参数法 MLE + 特征独立性假设 + 最小错误率准则；
- **高斯过程** = 完全贝叶斯估计 + 最小错误率准则；
- **k-NN** = 非参数估计 k 近邻 + 最小错误率准则（无需显式建模密度）；
- **Parzen 窗分类器** = 非参数估计 Parzen 窗 + 最小错误率准则；
- **图像复原** = 参数法 MAP + 拉普拉斯先验 + 最小化均方误差/风险。

## 朴素贝叶斯

朴素贝叶斯的关键假设是**特征在给定类别下条件独立**：

$$
P(\mathbf{x}\mid\omega)=P(x_1,\dots,x_n\mid\omega)=\prod_{i=1}^n P(x_i\mid\omega).
$$

这把一个高维联合密度的估计拆成 $n$ 个一维估计，参数量从指数级降到线性级，代价是假设往往不成立。下面三种变体的区别只在 $P(x_i\mid\omega)$ 的形式。

### 多项式 MNB

MNB 的特征向量 $\mathbf{x}=(x_1,\dots,x_n)$ 中，$x_i$ 是文档中词表第 $i$ 个词的词频：

$$
P(v_i\mid\omega)=\frac{N_{i\omega}+\alpha}{N_\omega+\alpha D},
$$

其中 $N_{i\omega}$ 是类别 $\omega$ 下特征 $x_i$ 出现的次数，$N_\omega$ 是类别 $\omega$ 下所有特征出现的总次数，$\alpha=1$ 是拉普拉斯平滑参数，$D$ 是特征空间维度（词表大小）。决策时 $x_i$ 在右上角作为幂指数。

| 文档ID | 文档中的词                         | 类别   |
| ------ | ---------------------------------- | ------ |
| 1      | apple banana                       | 水果   |
| 2      | apple apple                        | 水果   |
| 3      | apple orange                       | 水果   |
| 4      | cucumber cabbage Apple             | 非水果 |
| 5      | apple apple apple cucumber cabbage | ？     |

定义词表 $apple, banana, orange, cucumber, cabbage$，特征空间维度 $D=5$。以 id 为下标，特征向量为

$$
x_1=(1,1,0,0,0),\ x_2=(2,0,0,0,0),\ x_3=(1,0,1,0,0),\\
x_4=(1,0,0,1,1),\ x_5=(3,0,0,1,1).
$$

取前四个文档作为训练集，先验概率 $P(\text{水果})=\frac34,\ P(\text{非水果})=\frac14$，类条件概率：

![MNB 类条件概率示例](assets/optimization/image-11.png)![MNB 类条件概率示例续](assets/optimization/image-12.png)

### 伯努利 BNB

条件概率 $P(x_i\mid\omega)$ 是伯努利分布：

$$
P(x_i\mid\omega)=
\begin{cases}
P(x_i=1\mid\omega), & x_i=1,\\
1-P(x_i=1\mid\omega), & x_i=0,
\end{cases}
\qquad
P(x_i=1\mid\omega)=\frac{N_{i\omega}+\alpha}{N_\omega+2\alpha}.
$$

这里 $N_{i\omega}$ 是类别 $\omega$ 下特征 $x_i$ 出现的**文档数量**，$N_\omega$ 是类别 $\omega$ 下的**文档总数**，$\alpha=1$ 是拉普拉斯平滑参数。伯努利贝叶斯只关注词是否出现，不关注频率。

### 高斯 GNB

假设每个特征的条件概率是高斯分布 $\mathcal N(\mu_{i\omega},\sigma^2_{i\omega})$：

$$
P(x_i\mid\omega)=\frac{1}{\sqrt{2\pi}\sigma_{i\omega}}\exp\left(-\frac{(x_i-\mu_{i\omega})^2}{2\sigma_{i\omega}^2}\right),
$$

其中 $\mu_{i\omega}$、$\sigma_{i\omega}$ 是类别 $\omega$ 下特征 $x_i$ 的均值和标准差，需要从数据估计。

### 图模型视角

朴素贝叶斯本质上是一个极简的贝叶斯网络：节点是特征 $x_i$ 与类别 $\omega$，边只有 $\omega\to x_i$（类别影响特征的生成），特征之间没有边（条件独立）。联合分布因此是

$$
P(\omega,x_1,\dots,x_n)=P(\omega)\prod_{i=1}^n P(x_i\mid\omega)=P(\omega)P(\mathbf{x}\mid\omega).
$$

```plaintext
        w
    /   |    \
  x1   x2 ... xn
```

## 判别式模型：逻辑回归

判别式模型直接建模 $P(Y\mid X)$，不关心特征的分布。二分类时逻辑回归用 sigmoid 把线性组合映射到概率：

$$
P(Y=1\mid X)=\sigma(w^T X+b)=\frac{1}{1+e^{-(w^T X+b)}},\qquad
P(Y=0\mid X)=1-\sigma(w^T X+b).
$$

训练目标是最大化似然，等价于最小化交叉熵损失

$$
\min_{w,b}\ -\frac1N\sum_{n=1}^N\Big[Y^{(n)}\log\sigma(w^T X^{(n)}+b)+(1-Y^{(n)})\log\big(1-\sigma(w^T X^{(n)}+b)\big)\Big],
$$

用梯度下降求解。交叉熵的由来、对数似然的展开与梯度公式见 [逻辑回归](/posts/machine-learning/linear-logistic/)；"为什么分类用交叉熵、回归用 MSE"的讨论见 [网络优化](/posts/deep-learning/network-optimization/)。
