---
title: 高斯混合模型：GMM 与 EM
published: 2026-12-02
description: ''
image: ''
tags: []
category: '06-机器学习'
order: 28
draft: false 
lang: ''
---

K-Means 给出硬划分；GMM 假设数据由若干个高斯分布混合生成，用概率表达“样本属于某簇的置信度”。参数用 EM 算法估计。

## 模型

设有 $M$ 个高斯成分，混合系数 $\pi_m$ 满足 $\pi_m\ge 0$、$\sum_m\pi_m=1$：

$$
p(\mathbf{x})=\sum_{m=1}^M \pi_m\,\mathcal{N}(\mathbf{x}\mid\boldsymbol{\mu}_m,\boldsymbol{\Sigma}_m)
$$

其中

$$
\mathcal{N}(\mathbf{x}\mid\boldsymbol{\mu},\boldsymbol{\Sigma})
=\frac{1}{(2\pi)^{d/2}|\boldsymbol{\Sigma}|^{1/2}}
\exp\left(-\frac12(\mathbf{x}-\boldsymbol{\mu})^T\boldsymbol{\Sigma}^{-1}(\mathbf{x}-\boldsymbol{\mu})\right)
$$

每个成分对应一个簇。与 K-Means 不同，成分可以有自己的协方差，因此簇可以是任意方向的椭球。

引入隐变量 $z\in\{1,\dots,M\}$，$p(z=m)=\pi_m$，$p(\mathbf{x}\mid z=m)=\mathcal{N}(\mathbf{x}\mid\boldsymbol{\mu}_m,\boldsymbol{\Sigma}_m)$。对 $z$ 求和就得到上面的边缘分布。参数集合记为 $\theta=\{(\pi_m,\boldsymbol{\mu}_m,\boldsymbol{\Sigma}_m)\}_{m=1}^M$。

## EM 算法

直接最大化对数似然

$$
\ell(\theta)=\sum_{t=1}^n\log\left(\sum_{m=1}^M\pi_m\mathcal{N}(\mathbf{x}_t\mid\boldsymbol{\mu}_m,\boldsymbol{\Sigma}_m)\right)
$$

要对数里面的和求导，没有闭式解。EM 改为迭代优化：先猜一组参数，再在“给定参数下隐变量的后验”和“更新参数”之间交替。

### E 步

用当前参数计算每个样本属于每个成分的后验概率，也称责任度：

$$
\gamma_{tm}=P(z_t=m\mid\mathbf{x}_t,\theta)
=\frac{\pi_m\mathcal{N}(\mathbf{x}_t\mid\boldsymbol{\mu}_m,\boldsymbol{\Sigma}_m)}
{\sum_{j=1}^M\pi_j\mathcal{N}(\mathbf{x}_t\mid\boldsymbol{\mu}_j,\boldsymbol{\Sigma}_j)}
$$

$\gamma_{tm}$ 是软划分：一个样本可以以不同概率属于多个成分。

### M 步

记 $N_m=\sum_{t=1}^n\gamma_{tm}$，用责任度加权更新参数：

$$
\pi_m=\frac{N_m}{n}
$$

$$
\boldsymbol{\mu}_m=\frac{1}{N_m}\sum_{t=1}^n\gamma_{tm}\mathbf{x}_t
$$

$$
\boldsymbol{\Sigma}_m=\frac{1}{N_m}\sum_{t=1}^n\gamma_{tm}
(\mathbf{x}_t-\boldsymbol{\mu}_m)(\mathbf{x}_t-\boldsymbol{\mu}_m)^T
$$

重复 E 步与 M 步，直到对数似然变化小于阈值或达到最大迭代数。每一步都不会让 $\ell(\theta)$ 下降，因此 EM 收敛到局部最优或鞍点。

## 初始化与模型选择

- **初始化**：常用 K-Means 的结果给每个成分一个初始均值，再按簇内协方差初始化 $\boldsymbol{\Sigma}_m$；也可以多组随机初始化取似然最大者。
- **协方差奇异**：若某个成分只“抓住”少数几个点，$\boldsymbol{\Sigma}_m$ 可能接近奇异，似然发散。常用做法是加正则项 $\boldsymbol{\Sigma}_m+\lambda\mathbf{I}$，或限制为对角、球形协方差。
- **成分数 $M$**：没有真实标签时可用 BIC：

$$
\text{BIC}=-2\ell(\hat\theta)+p\log n
$$

其中 $p$ 是自由参数个数（含混合系数、均值与协方差），$n$ 是样本数。BIC 越小越好，它在拟合优度与模型复杂度之间做惩罚。AIC 类似，惩罚项为 $2p$。

## 与 K-Means 的关系

当各成分协方差相同且为各向同性 $\boldsymbol{\Sigma}_m=\sigma^2\mathbf{I}$，并令 $\sigma^2\to 0$ 时，责任度趋于 $0/1$，GMM 退化为 K-Means 的硬分配。因此 K-Means 可以看作 GMM 的一个极端特例。

| 对比维度 | K-Means | GMM + EM |
| --- | --- | --- |
| E 步（分配） | 硬划分：样本只给最近的中心 | 软划分：样本按概率属于各成分 |
| M 步（更新） | 算术平均 | 责任度加权平均 |
| 聚类形状 | 球形（各向同性） | 任意方向的椭球（协方差决定） |
| 输出结果 | 类别标签 | 每个成分的概率，信息更丰富 |
| 噪声与离群点 | 强制归簇，影响均值 | 可被低责任度稀释，但仍受高斯假设约束 |

## 局限

- 假设每个簇服从高斯分布；明显非高斯、重尾、环形的数据不适合。
- 对数似然非凸，EM 收敛到局部最优，依赖初始化。
- 协方差矩阵可能奇异，需要正则化。
- 需要给定成分数 $M$，$M$ 的选择依赖 BIC 等近似准则。
- 全协方差的计算量随维度增长，每个成分的协方差求逆是 $O(d^3)$。
