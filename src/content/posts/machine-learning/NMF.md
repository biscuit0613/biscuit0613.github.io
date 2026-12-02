---
title: 非负矩阵分解 NMF
published: 2026-12-02
description: ''
image: ''
tags: []
category: '06-机器学习'
order: 20
draft: false 
lang: ''
---

非负矩阵分解（NMF）在“所有元素非负”的约束下做低秩近似，常用于具有加性、局部结构的数据。

## 问题定义

给定非负矩阵 $\mathbf{V}\in\mathbb{R}_+^{m\times n}$（$m$ 个特征、$n$ 个样本），找两个非负矩阵

$$
\mathbf{V}\approx\mathbf{W}\mathbf{H},
\qquad
\mathbf{W}\in\mathbb{R}_+^{m\times r},\ 
\mathbf{H}\in\mathbb{R}_+^{r\times n},
\quad r<\min(m,n)
$$

$\mathbf{W}$ 的每一列是一个基向量（“部件”），$\mathbf{H}$ 的每一列是样本在基上的系数。因为 $\mathbf{W},\mathbf{H}$ 非负，重构是基的加性组合，不会出现正负抵消，所以表示更具“部分构成整体”的可解释性。

## 目标函数

最常用 Frobenius 范数：

$$
\min_{\mathbf{W},\mathbf{H}\ge 0}\ \|\mathbf{V}-\mathbf{W}\mathbf{H}\|_F^2
=\sum_{ij}\left(V_{ij}-(\mathbf{W}\mathbf{H})_{ij}\right)^2
$$

也可以用广义 KL 散度：

$$
D_{KL}(\mathbf{V}\|\mathbf{W}\mathbf{H})
=\sum_{ij}\left(
V_{ij}\log\frac{V_{ij}}{(\mathbf{W}\mathbf{H})_{ij}}
-V_{ij}+(\mathbf{W}\mathbf{H})_{ij}
\right)
$$

KL 形式更适合计数型数据（如词频）。两种目标对 $\mathbf{W},\mathbf{H}$ 都非凸。

## 乘法更新

对 Frobenius 目标，Lee 与 Seung 的乘法更新为（$\odot$ 表示逐元素乘，除法也逐元素）：

$$
\mathbf{W}\leftarrow\mathbf{W}\odot
\frac{\mathbf{V}\mathbf{H}^T}{\mathbf{W}\mathbf{H}\mathbf{H}^T},
\qquad
\mathbf{H}\leftarrow\mathbf{H}\odot
\frac{\mathbf{W}^T\mathbf{V}}{\mathbf{W}^T\mathbf{W}\mathbf{H}}
$$

非负初值下更新保持非负，且目标值单调不增。它只保证收敛到局部最优或驻点，初值与 $r$ 的选择会影响结果。常用初始化有随机非负矩阵和 NNDSVD。

## 尺度不确定性与归一化

若 $\mathbf{D}$ 是正对角矩阵，则 $\mathbf{W}\mathbf{D}$ 与 $\mathbf{D}^{-1}\mathbf{H}$ 给出相同的 $\mathbf{W}\mathbf{H}$，因此分解不是唯一的。常见做法是把 $\mathbf{W}$ 的列归一化为单位范数，把尺度吸收进 $\mathbf{H}$，便于比较各“部件”的权重。

## 与 PCA 的对比

| 维度 | PCA | NMF |
| --- | --- | --- |
| 约束 | 正交基，系数可正可负 | 基与系数都非负 |
| 表示 | 全局、整体基（如 eigenface） | 局部、加性部件（如眼睛、鼻子） |
| 目标 | 最大化投影方差 | 最小化重构误差或 KL |
| 唯一性 | 主子空间唯一（符号与旋转除外） | 一般不唯一，依赖初值与 $r$ |
| 适用数据 | 任意实数 | 非负数据（像素、词频、频谱） |

PCA 的基是正交的，NMF 的基一般不正交；NMF 的可解释性来自非负约束与数据的局部性，不是数学上必然的。

## 选择 r 与初始化

- $r$ 太小欠拟合，太大会过拟合且部件重复。可以看重构误差随 $r$ 的拐点，也要看部件的可解释性与跨随机种子的稳定性。
- 多组初始化取重构误差最小且结果稳定者；不同初始化可能给出不同的部件分解。

## 应用与注意

- **文本**：$\mathbf{V}$ 为词-文档矩阵，$\mathbf{W}$ 为词-主题，$\mathbf{H}$ 为主题-文档，得到软主题分配。
- **图像**：$\mathbf{V}$ 的列为展平的人脸或图像，$\mathbf{W}$ 的列为局部部件。
- **音频**：对幅度谱做分解，可用于源分离。
- **推荐**：分解非负评分矩阵。

注意：Z-score 标准化会产生负值，破坏非负性；NMF 输入应使用 Min-Max 缩放或保持原始非负计数。含负值的数据应先平移，或改用其他方法。
