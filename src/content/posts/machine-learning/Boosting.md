---
title: Boosting：AdaBoost、GBDT 与 XGBoost 家族
published: 2026-12-02
description: ''
image: ''
tags: []
category: '06-机器学习'
order: 17
draft: false 
lang: ''
---

Boosting 串行训练弱学习器，每一轮关注前一轮做错的样本，或拟合损失函数的负梯度，把许多弱模型加成一个强模型。与 Bagging 并行降方差不同，Boosting 主要降低偏差，再用学习率与正则化控制方差。本文按 AdaBoost → GBDT → XGBoost/LightGBM/CatBoost 展开；Bagging 与随机森林见 [集成学习](/posts/machine-learning/ensemble/)，CART 回归树见 [决策树](/posts/machine-learning/decisiontree/)。

## 前向分步加法模型

所有 Boosting 方法都可以写成加法模型：

$$
F_t(\mathbf x)=F_{t-1}(\mathbf x)+\nu\,\alpha_t h_t(\mathbf x),
$$

$h_t$ 是第 $t$ 轮的基学习器，$\alpha_t$ 是它的系数，$\nu\in(0,1]$ 是学习率（收缩系数）。每轮只训练一个新的 $h_t$，之前的所有模型保持固定。不同方法的区别只有三点：损失函数是什么、$h_t$ 拟合什么、系数怎么定。

因为第 $t$ 轮依赖第 $t-1$ 轮的 $F$，Boosting 的**轮与轮之间无法并行**；但单棵树内部寻找分裂点时可以在特征/直方图层面并行。

## AdaBoost

考虑二分类 $y_i\in\{-1,+1\}$。初始化样本权重 $w_i=1/n$，对 $t=1,\dots,T$ 重复：

1. 在当前权重下训练弱学习器 $h_t$，使其加权错误率最小：
   $$
   \epsilon_t=\sum_{i=1}^{n}w_i\,\mathbf 1\left[h_t(\mathbf x_i)\neq y_i\right];
   $$
2. 若 $\epsilon_t\ge\frac12$，弱学习器不比随机猜测好，停止或重新采样；
3. 计算系数
   $$
   \alpha_t=\frac12\ln\frac{1-\epsilon_t}{\epsilon_t};
   $$
4. 更新并归一化权重
   $$
   w_i\leftarrow w_i\exp\left(-\alpha_t y_i h_t(\mathbf x_i)\right).
   $$

最终分类器为 $H(\mathbf x)=\operatorname{sign}\left(\sum_{t=1}^{T}\alpha_t h_t(\mathbf x)\right)$。

当 $\epsilon_t<\frac12$ 时 $\alpha_t>0$：误分类样本满足 $y_i h_t(\mathbf x_i)=-1$，权重乘以 $e^{\alpha_t}>1$；正确分类的权重乘以 $e^{-\alpha_t}<1$。于是下一轮被迫关注难例。

**指数损失视角**：AdaBoost 等价于以

$$
L(y,F)=\exp\left(-yF(\mathbf x)\right)
$$

为损失的前向分步加法模型。第 3 步的 $\alpha_t$ 正是该损失下对系数的闭式最优解，第 4 步的权重就是当前模型损失对各样本的取值。由此可证训练误差界：记 $\gamma_t=\frac12-\epsilon_t>0$，则

$$
\frac{1}{n}\sum_{i=1}^{n}\mathbf 1\left[H(\mathbf x_i)\neq y_i\right]
\le\exp\left(-2\sum_{t=1}^{T}\gamma_t^2\right).
$$

只要每轮略优于随机猜测，训练误差就指数下降。

局限也很直接：指数损失对“分错且 margin 负得很大”的样本惩罚极重，标签噪声与异常点会主导训练。多分类有 SAMME 等扩展；弱学习器通常用深度为 1 的决策树（决策 stump）。

## 梯度提升树（GBDT）

GBDT 把 Boosting 看成函数空间中的梯度下降：每轮让 $F$ 沿损失的负梯度方向走一步。对样本 $i$，定义伪残差

$$
r_{it}
=-\left.\frac{\partial L(y_i,F(\mathbf x_i))}{\partial F(\mathbf x_i)}
\right|_{F=F_{t-1}}.
$$

然后用一棵回归树 $h_t$ 拟合 $\{(\mathbf x_i,r_{it})\}$。叶子区域的输出值用线搜索确定：

$$
\gamma_{jm}
=\arg\min_{\gamma}
\sum_{\mathbf x_i\in R_{jm}}
L\left(y_i,F_{t-1}(\mathbf x_i)+\gamma\right),
$$

最后更新 $F_t=F_{t-1}+\nu h_t$。不同损失给出不同的伪残差：

- 平方损失：$r_{it}=y_i-F_{t-1}(\mathbf x_i)$，就是普通残差；
- 绝对值损失：$r_{it}=\operatorname{sign}\left(y_i-F_{t-1}(\mathbf x_i)\right)$；
- 对数损失（$y_i\in\{0,1\}$，$p_i=\sigma(F_{t-1}(\mathbf x_i))$）：$r_{it}=y_i-p_i$。

学习率 $\nu$ 越小，每棵树贡献越小，需要越多树，但通常泛化更好；每轮只用一部分样本或特征（随机梯度提升）可以进一步降方差、防过拟合。多分类时每轮为每个类别训练一棵树，用 softmax 输出、交叉熵训练，所以一轮要训练 $K$ 棵树。

AdaBoost 可以看作指数损失下的 GBDT 特例；GBDT 把这一框架推广到任意可微损失，因而能直接做回归与概率输出。

## XGBoost

XGBoost 在 GBDT 上加入显式正则项与二阶近似。第 $t$ 轮的目标为

$$
\mathcal L^{(t)}
=\sum_{i=1}^{n}L\left(y_i,\hat y_i^{(t-1)}+f_t(\mathbf x_i)\right)
+\Omega(f_t),
\qquad
\Omega(f_t)=\gamma T+\frac12\lambda\sum_{j=1}^{T}w_j^2,
$$

其中 $f_t(\mathbf x)=w_{q(\mathbf x)}$，$q$ 把样本映射到叶子，$T$ 是叶子数，$w_j$ 是第 $j$ 个叶子的输出。对损失做二阶泰勒展开：

$$
\mathcal L^{(t)}
\approx
\sum_{i=1}^{n}\left[g_i f_t(\mathbf x_i)+\frac12 h_i f_t^2(\mathbf x_i)\right]
+\Omega(f_t),
$$

$$
g_i=\frac{\partial L(y_i,\hat y_i^{(t-1)})}{\partial \hat y},
\qquad
h_i=\frac{\partial^2 L(y_i,\hat y_i^{(t-1)})}{\partial \hat y^2}.
$$

固定树结构时，每个叶子的最优权重与对应目标值为

$$
w_j^*=-\frac{G_j}{H_j+\lambda},
\qquad
\mathcal L^*=-\frac12\sum_{j=1}^{T}\frac{G_j^2}{H_j+\lambda}+\gamma T,
$$

$G_j=\sum_{i\in I_j}g_i$，$H_j=\sum_{i\in I_j}h_i$。由此得到分裂增益：

$$
\mathrm{Gain}
=\frac12\left[
\frac{G_L^2}{H_L+\lambda}
+\frac{G_R^2}{H_R+\lambda}
-\frac{(G_L+G_R)^2}{H_L+H_R+\lambda}
\right]-\gamma.
$$

只有增益为正才分裂；$\gamma$ 越大，树越保守。$\lambda$ 压缩叶子输出，抑制单棵树过大。

工程上，XGBoost 还支持行采样与列采样、为缺失值学习默认分裂方向、用加权分位数草图近似候选分裂点，以及在特征维度并行寻找分裂点。注意 `learning_rate` 是收缩系数 $\nu$，不是梯度下降的步长；树越多、学习率越低通常越稳，但要配合验证集 early stopping。

## LightGBM

LightGBM 面向大数据，核心是三个加速手段：

- **直方图算法**：把连续特征离散成若干桶（默认约 255 个），分裂时在直方图上累加梯度与二阶导，内存与计算都显著降低。
- **按叶生长（leaf-wise）**：每次选择增益最大的叶子分裂，而不是像按层生长那样分裂整层；配合 `num_leaves`、`max_depth`、`min_data_in_leaf` 限制复杂度。它更快、精度通常更高，但小数据上更容易过拟合。
- **GOSS（Gradient-based One-Side Sampling）**：按梯度绝对值保留前 $a$ 比例的大梯度样本，再从其余样本中随机抽 $b$ 比例，并给抽中的小梯度样本乘权重 $\frac{1-a}{b}$，使梯度估计近似无偏。这样在不丢重要样本的前提下减少每轮计算量。
- **EFB（Exclusive Feature Bundling）**：把几乎互斥的稀疏特征（如 one-hot 的不同列）捆绑成一个特征，减少特征数。

此外，LightGBM 原生支持类别特征，常用于高维稀疏的表格数据。

## CatBoost

CatBoost 主要解决类别特征与目标泄漏：

- **有序目标统计**：用类别对应的历史标签均值编码，但直接用全量标签会造成目标泄漏。CatBoost 对样本做随机排列，只用排列中排在该样本之前的样本计算：
  $$
  \hat x_{i,k}
  =\frac{\sum_{j\prec i}\mathbf 1\left[x_{j,k}=x_{i,k}\right]y_j+a\bar y}
  {\sum_{j\prec i}\mathbf 1\left[x_{j,k}=x_{i,k}\right]+a},
  $$
  $a$ 是平滑强度，$\bar y$ 是先验均值。
- **有序提升（ordered boosting）**：用不同的随机排列训练多个模型，缓解训练与推断时目标统计分布不一致造成的“预测偏移”。
- **对称树（oblivious trees）**：同一层的所有节点使用相同的分裂条件，树是平衡的，推理快、抗过拟合；代价是灵活性低于普通树。

CatBoost 默认参数通常较稳，类别特征多时优势明显。

## 方法对照

| 方法 | 损失/拟合目标 | 关键机制 | 优势 | 局限 |
| --- | --- | --- | --- | --- |
| AdaBoost | 指数损失 | 样本重加权 | 简单、理论清晰 | 对噪声与异常敏感 |
| GBDT | 任意可微损失 | 负梯度/伪残差 | 灵活、精度高 | 串行训练、需调参 |
| XGBoost | 二阶近似 + 正则 | 增益公式、缺失默认方向 | 精度与工程兼顾 | 参数多、精确算法内存高 |
| LightGBM | 直方图 + GOSS/EFB | 按叶生长 | 大数据快、内存低 | 小数据易过拟合 |
| CatBoost | 有序目标统计 | 类别编码、对称树 | 类别特征强、默认稳 | 树结构受限、推理模式固定 |

## 调参与实践

- 先取较小学习率（如 $0.01\sim0.1$）与较大树数，用验证集 early stopping 决定实际轮数；
- 控制复杂度：XGBoost 的 `max_depth`，LightGBM 的 `num_leaves` 与 `min_data_in_leaf`，以及叶子的最小权重和 `min_child_weight`；
- 增加随机性：行采样 `subsample`/`bagging_fraction`、列采样 `colsample_bytree`/`feature_fraction`；
- 正则化：$\lambda$（L2）、$\alpha$（L1）、$\gamma$（分裂门槛）；
- 类别不平衡：用 `scale_pos_weight` 或类别权重，评估看 precision/recall、PR-AUC，不只看准确率；
- 验证集只用于 early stopping 与调参，最终指标要来自独立的测试集。

:::tip

Boosting 的“学习率”是每棵树的收缩系数，不是梯度下降的步长；调小它必须同步增加树数。树不是越多越好：噪声标签下后期树会拟合噪声，early stopping 是必需项。集成与 Boosting 都不能修复泄漏、分布偏移或错误标签。

:::
