---
title: '视觉表示学习'
published: 2026-12-27
description: '视觉表示学习：CNN 与 ViT 的架构演进、CLIP 的图文对比对齐与零样本分类，以及视觉与文本表示向同一语义空间的收敛'
image: ''
tags: []
category: '11-知识表示与推理'
order: 4
draft: false
lang: ''
---

## 典型视觉任务

按输出结构由粗到细：

- **图像分类**：给整幅图像分配一个类别标签；
- **分类 + 定位**：分类的同时给出目标物体的边界框；
- **目标检测**：为图中每个物体给出类别与边界框；
- **实例分割**：为每个物体实例给出像素级掩码，区分同类中的不同个体。

专门任务：

- **OCR（光学字符识别）**：把图像中的文字转为可编辑、可检索的文本——从视觉信号通往符号知识的桥；
- **医学影像分析**：MR、CT、超声、X 射线等模态，任务覆盖成像重建、分割分类、去噪生成、配准融合。

## 从特征工程到表示学习

| | 传统视觉流程 | 深度学习端到端流程 |
| --- | --- | --- |
| 特征来源 | 专家手工设计（边缘、描述子、直方图） | 从数据自动学习 |
| 特征与分类器 | 分离设计、分别优化 | 联合训练、整体优化 |
| 对先验的依赖 | 强，依赖领域知识 | 弱，主要依赖数据 |
| 迁移到新任务 | 重新设计特征 | 预训练表示 + 微调 |

## 卷积神经网络

完整原理见 [CNN：卷积神经网络概述](/posts/deep-learning/cnn/)。

- **局部连接**：每个神经元只连接输入的局部感受野；
- **权值共享**：同一个卷积核在图像所有位置复用同一组权重。

参数量因而与图像尺寸解耦，并带来平移等变性：输入平移，特征图跟着平移。

## Transformer 与 ViT

自注意力让任意两个位置直接交互，把图像变成序列即可用上全局建模。自注意力原理见[自注意力](/posts/deep-learning/trasformer-attetion/)。

Vision Transformer（ViT，ICLR 2021）把 Transformer 编码器几乎原样搬到图像上，核心转换只有一步——**把图像切成块当词的序列**  [VIT原理](/posts/deep-learning/trasformer-vit/).

## CLIP 与多模态视觉表示

分类头的根本局限是类别集合在训练时固定。CLIP（ICML 2021）收集 **4 亿图文对**，训练**双塔（dual encoder）**：图像编码器（ViT/ResNet）与文本编码器（Transformer）输出进入同一向量空间、可直接比较相似度。

- **对比学习目标**：一个 batch 内 $N$ 对正确图文相似度尽量高、其余 $N(N-1)$ 个错误组合尽量低；温度 $\tau$，对称 InfoNCE 损失：

$$\mathcal{L} = -\frac{1}{2N} \sum_{i=1}^{N} \left( \log \frac{e^{s_{i,i}/\tau}}{\sum_{j=1}^{N} e^{s_{i,j}/\tau}} + \log \frac{e^{s_{i,i}/\tau}}{\sum_{j=1}^{N} e^{s_{j,i}/\tau}} \right)$$

  前项图像→文本检索，后项文本→图像检索。

- **零样本分类**：分类退化为相似度检索——把候选类别写成「一张 {类别} 的照片」编码，取与图像相似度最高的类别，**无需针对类别重新训练**；可迁移到训练中未见过的类别与数据集。
- **局限**：依赖大规模高质量图文对；匹配粒度粗，对细粒度类别、组合关系（「骑马的猫」）与空间关系刻画有限。

## 收束：走向同一语义空间

词向量与语言模型把词句映射为向量，CNN 与 ViT 把图像映射为向量，CLIP 用图文对比把两套坐标对齐——「猫的图像」「"猫"这个词」「"一张猫的照片"这句话」落在相近位置。这与知识表示的方向一致：知识图谱实体既有符号化名称（[概论](/posts/knowledge-reasoning/01-knowledge-graph-overview/)），也配有图像；多模态知识图谱需要文本、视觉与图结构（[图表示学习](/posts/knowledge-reasoning/05-graph-representation/)）在统一空间中对齐。

## 相关阅读

- 文本表示学习：[文本表示学习](/posts/knowledge-reasoning/03-text-representation/)
- 图表示学习：[图表示学习](/posts/knowledge-reasoning/05-graph-representation/)
- 知识表示与知识图谱概论：[知识表示与知识图谱概论](/posts/knowledge-reasoning/01-knowledge-graph-overview/)
- CNN 总览：[CNN：卷积神经网络概述](/posts/deep-learning/cnn/)
- LeNet：[LeNet-5](/posts/deep-learning/cnn-lenet5/)
- AlexNet：[AlexNet](/posts/deep-learning/cnn-alexnet/)
- VGG：[VGG](/posts/deep-learning/cnn-vggnet/)
- ResNet：[ResNet](/posts/deep-learning/cnn-resnet/)
- ViT：[ViT](/posts/deep-learning/trasformer-vit/)
- 自注意力：[自注意力](/posts/deep-learning/trasformer-attetion/)
