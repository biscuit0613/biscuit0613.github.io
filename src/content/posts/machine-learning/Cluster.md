---
title: 聚类基础：距离、准则与评价
published: 2026-06-21
description: ''
image: ''
tags: []
category: '06-机器学习'
order: 24
draft: false 
lang: ''
---

聚类是无监督学习：样本没有标签，只能依据样本间的邻近关系与分布结构划分簇。它要回答三个问题：什么叫“近”（距离度量）、什么叫“分得好”（准则函数）、怎么判断划分质量（评价指标）。具体算法见文末一览。

## 距离与相似度

设样本 $\mathbf{x},\mathbf{y}\in\mathbb{R}^d$。

**闵可夫斯基距离**：

$$
d_p(\mathbf{x},\mathbf{y})=\left(\sum_{i=1}^d |x_i-y_i|^p\right)^{1/p},\quad p\ge 1
$$

- $p=1$：曼哈顿距离（L1）
- $p=2$：欧氏距离（L2），最常用
- $p\to\infty$：切比雪夫距离，$\max_i |x_i-y_i|$

**余弦相似度**：

$$
\cos(\mathbf{x},\mathbf{y})=\frac{\mathbf{x}^T\mathbf{y}}{\|\mathbf{x}\|\,\|\mathbf{y}\|},
\qquad d_{\cos}=1-\cos(\mathbf{x},\mathbf{y})
$$

只看向量方向，不看长度，适合文本、Embedding 等高维稀疏数据。严格来说余弦距离不满足三角不等式，不是度量（metric）。

**马氏距离**：

$$
d_M(\mathbf{x},\mathbf{y})=\sqrt{(\mathbf{x}-\mathbf{y})^T\boldsymbol{\Sigma}^{-1}(\mathbf{x}-\mathbf{y})}
$$

用协方差 $\boldsymbol{\Sigma}$ 消除特征量纲与相关性；$\boldsymbol{\Sigma}=\mathbf{I}$ 时退化为欧氏距离。

**Jaccard 距离**（集合或二元特征）：

$$
J(A,B)=\frac{|A\cap B|}{|A\cup B|},\qquad d_J=1-J(A,B)
$$

:::tip

距离对量纲敏感。聚类前通常先做 Z-score 标准化，否则数值范围大的特征会主导距离。

:::

## 准则函数

准则函数把“聚类质量”变成一个可优化的数，不同准则对应不同算法族。

### 误差平方和（SSE）

给定划分 $C_1,\dots,C_k$ 与簇中心 $\boldsymbol{\mu}_i$：

$$
J_e=\sum_{i=1}^k\sum_{\mathbf{x}\in C_i}\|\mathbf{x}-\boldsymbol{\mu}_i\|^2
$$

类内越紧凑，$J_e$ 越小。K-Means 直接最小化它。注意 $J_e$ 会随簇数 $k$ 单调下降，不能只用它比较不同 $k$ 的划分。

### 散布矩阵准则

把聚类产生的簇当作伪类别，可以套用特征选择中的类内/类间散布矩阵 $S_w,S_b$（定义见 [可分性准则与特征选择](/posts/machine-learning/featureselection/)）：

$$
J_1=\operatorname{tr}(S_w^{-1}S_b)\ \text{越大越好},\qquad
J_d=|S_w|\ \text{越小越好}
$$

$J_1$ 大表示类间分散、类内紧凑；$|S_w|$ 小表示类内散布椭球的体积小。这里的类别标签来自聚类本身，所以指标只用于比较同一数据上的不同划分。

### 大间隔准则

借鉴 SVM 的思想：不仅要求类内紧凑，还要求不同簇之间存在尽可能大的间隔（margin）。对应的最大间隔聚类通常要解非凸优化，是聚类与判别式学习结合的一条路线。

## 聚类评价

### 外部指标

有真实标签（或人工标注的 benchmark）时，用真实划分 $U$ 与聚类结果 $V$ 的一致程度评价。设 $n_{ij}=|U_i\cap V_j|$，$a_i=|U_i|=\sum_j n_{ij}$，$b_j=|V_j|=\sum_i n_{ij}$。

**Rand 指数**统计样本对是否被两种划分一致地放在同簇或异簇：

$$
\text{RI}=\frac{a+b}{\binom{n}{2}}
$$

其中 $a$ 是在 $U$ 与 $V$ 中都属于同一组的样本对数，$b$ 是在两者中都属于不同组的样本对数。RI 在随机划分下也会偏高，因此常用调整版。

**调整 Rand 指数（ARI）**：

$$
\text{ARI}=
\frac{\sum_{ij}\binom{n_{ij}}{2}
-\frac{\left(\sum_i\binom{a_i}{2}\right)\left(\sum_j\binom{b_j}{2}\right)}{\binom{n}{2}}}
{\frac12\left[\sum_i\binom{a_i}{2}+\sum_j\binom{b_j}{2}\right]
-\frac{\left(\sum_i\binom{a_i}{2}\right)\left(\sum_j\binom{b_j}{2}\right)}{\binom{n}{2}}}
$$

完美一致为 $1$，随机划分的期望为 $0$，可以取负值。

**归一化互信息（NMI）**：

$$
\text{NMI}(U,V)=\frac{I(U;V)}{\sqrt{H(U)H(V)}}
$$

$I$ 是互信息，$H$ 是熵。取值 $[0,1]$，$1$ 表示两种划分完全一致。也有使用 $\frac{2I}{H(U)+H(V)}$ 的变体，比较时注意口径。

:::tip

外部指标需要真实标签，真实聚类任务通常没有；它主要用于算法评测、调参与教学实验。Purity（每个簇取多数类后统计正确率）虽然直观，但簇数越多越容易偏高，不能单独使用。

:::

### 内部指标

没有标签时，只能利用簇内紧凑度与簇间分离度。

**轮廓系数**：对样本 $i$，设

$$
a(i)=\frac{1}{|C_i|-1}\sum_{j\in C_i,j\ne i}\|\mathbf{x}_i-\mathbf{x}_j\|
$$

为到同簇其他样本的平均距离，

$$
b(i)=\min_{l\ne i}\frac{1}{|C_l|}\sum_{j\in C_l}\|\mathbf{x}_i-\mathbf{x}_j\|
$$

为到最近的其他簇的平均距离，则

$$
s(i)=\frac{b(i)-a(i)}{\max\{a(i),b(i)\}}
$$

整体轮廓系数取所有样本的均值，范围 $[-1,1]$，越大越好。单样本簇约定 $s(i)=0$。

**Davies-Bouldin 指数**：设 $s_i$ 为簇 $C_i$ 内样本到质心 $\mathbf{c}_i$ 的平均距离，

$$
\text{DB}=\frac1k\sum_{i=1}^k\max_{j\ne i}\frac{s_i+s_j}{\|\mathbf{c}_i-\mathbf{c}_j\|}
$$

越小越好。它偏好簇内紧凑、簇间中心远离的划分。

**Dunn 指数**：

$$
\text{DI}=
\frac{\min_{i\ne j}\min_{\mathbf{x}\in C_i,\mathbf{y}\in C_j}\|\mathbf{x}-\mathbf{y}\|}
{\max_l\max_{\mathbf{x},\mathbf{y}\in C_l}\|\mathbf{x}-\mathbf{y}\|}
$$

即最小簇间距离与最大簇内直径之比，越大越好。计算需要样本对的极值，复杂度较高。

## 算法一览

| 算法 | 簇的形状 | 是否需预先给定 $k$ | 归属方式 | 典型复杂度 |
| --- | --- | --- | --- | --- |
| [K-Means](/posts/machine-learning/cluster-kmeans/) | 凸、近似球形 | 是 | 硬划分 | $O(nkd)$/轮 |
| [层次聚类](/posts/machine-learning/cluster-hierarchical/) | 取决于 linkage | 否（可切树） | 硬划分 | $O(n^3)$ 朴素 |
| [DBSCAN](/posts/machine-learning/cluster-density/) | 任意形状，含噪声 | 否 | 硬划分 | $O(n\log n)$～$O(n^2)$ |
| [GMM + EM](/posts/machine-learning/cluster-gmm/) | 椭圆（协方差决定） | 是（成分数） | 软划分（概率） | $O(nMd^2)$/轮 |
