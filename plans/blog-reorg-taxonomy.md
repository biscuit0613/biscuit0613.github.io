# 博客知识体系重构：最终分类与逐篇处置（待确认）

## 0. 原则

1. **一个概念一篇正典**：定义、推导、例子只写在正典文章里。
2. **应用侧不定义借用概念**：应用文章只保留本主题需要的结论和 1 条必要公式；借用来的概念（熵、KL、PPO、KV Cache、U-Net、相机模型等）最多给 1 条公式 + 1 个直达正典的链接，不重复推导，不重复例子。
3. **系列入口只做地图**：只放依赖图、对比表、阅读顺序，不放新内容。
4. **考试内容加 `复习` 标签**：不进入主线推荐，不再使用课程 map。
5. **链接直达正典**：不链到"只负责再链一次"的中间页，避免链接链。

## 1. 最终分类（17 个一级分类）

| # | 分类 | 篇数 | 说明 |
|---|---|---:|---|
| 1 | 线性代数 | 19 | 线性空间、矩阵、分解、特征值；`navigation` 作为系列入口 |
| 2 | 概率论与数理统计 | 21 | 随机变量、分布、估计、习题（习题带复习标签） |
| 3 | 复变函数与积分变换 | 19 | 复变、留数、Fourier、Laplace |
| 4 | 信息论 | 4 | 熵、互信息、KL/交叉熵、困惑度；所有引用方只给公式 + 链接 |
| 5 | 优化理论 | 7 | LP、对偶、凸优化、KKT、次梯度、收敛 |
| 6 | 机器学习 | 19 | 经典分类、回归、树、降维、聚类、贝叶斯决策与估计 |
| 7 | 深度学习 | 29 | 训练与泛化、CNN、RNN、Transformer、GNN、训练系统 |
| 8 | 生成模型 | 9 | AE/VAE、GAN 理论、GAN 架构演进、隐空间与反演、生成先验 |
| 9 | 计算机视觉 | 33 | 低层视觉、特征与几何、分割、立体视觉、图像恢复、视觉先验 |
| 10 | 自然语言处理 | 29 | 语言学基础、词表示、预训练、LLM 生命周期、RAG/Agent |
| 11 | 知识表示与推理 | 2 | 知识图谱表示/构建、知识增强 LLM；RAG/CoT 仍留在 NLP |
| 12 | 强化学习 | 16 | 基础、值方法、策略方法、模型学习、对齐算法、应用 |
| 13 | 算法与数据结构 | 20 | 线性表、树、图、排序、哈希、复杂度 |
| 14 | 计算机系统 | 24 | CSAPP、自动机、网络、分布式、数据库 |
| 15 | 工程实践 | 23 | 机器人、开发工具与语言、游戏开发、安全 |
| 16 | 研究与项目 | 12 | MiniMind、论文阅读 |
| 17 | 杂记 | 2 | 美食、英语等 |

最终发布 288 篇；合并/删除 12 篇；另有 `programming/dachuang.md` 已在工作区删除（git status 显示 D），按已删除处理。

## 2. 全量归属（按旧目录）

标记说明：`迁`=迁移，`正`=正典，`剪`=裁剪为公式+链接，`合`=合并，`删`=删除，`复`=加 `复习` 标签。

### 2.1 math/（61 篇）

**线性代数（19）**
`Approximation`、`Ax`、`BasicChange`、`DiagonalMatrix`、`EigenValueAndEigennVector`、`innerProduct`、`JacobianMatrix`、`linearSpace`、`Matrix`、`navigation`（迁，系列入口）、`Norm`、`Orthogonal`、`projection`、`QR`、`Rank`、`reverse`、`SingularAndSVD`（正，SVD）、`solveAx=B`、`trace`。

**概率论与数理统计（21）**
`cheat_sheet`（复）、`ClassicProbabilityExercise`（复）、`Pt_1DRandomVar&Distri`、`Pt_1DrandVarFunc`、`Pt_1DranVarExercises`（复）、`Pt_2DrandVar&distri`、`Pt_2DrandVarExercises`（复）、`Pt_2DRandVarFunc`、`Pt_2DrandVarIsolation`、`Pt_AreaEstimate`、`Pt_BigNumberTheory`、`Pt_Bionomial&PoissonDistri`、`Pt_budengshi`、`Pt_Chptr1Exercises`（复）、`Pt_ConvergenceInProbability&Distribution`、`Pt_covariance`、`Pt_Expectation`、`Pt_MathematicalStatistics`、`Pt_PointEstimate`（剪：MLE/MAP 理论链接机器学习参数估计）、`Pt_RandomEvents`、`Pt_Variance`。

**复变函数与积分变换（19）**
`atanVSatan2`、`Cmplxfunc_BasicFuncs`、`Cmplxfunc_Complex&Plane`、`Cmplxfunc_Deriv&Diff`、`Cmplxfunc_DiffExercises`（复）、`Cmplxfunc_exams`（复）、`Cmplxfunc_Fourier`、`Cmplxfunc_Fourier_test`（复）、`Cmplxfunc_HigherOrderDeriv`、`Cmplxfunc_IntExercises`（复）、`Cmplxfunc_Int`、`Cmplxfunc_Laplace`、`Cmplxfunc_Lim&Continuity`、`Cmplxfunc_Points&Regions`、`Cmplxfunc_Residue`、`Cmplxfunc_Revision`（复）、`Cmplxfunc_SerieExercises`（复）、`Cmplxfunc_Series`、`Cmplxfunc_TayLor_LaurentSeries`。

**信息论（4）**
`math/TransInformation`（正，互信息）、`dl-basics/InformationTheory`（正，熵）、`dl-basics/KLDivergenceAndCrossEntropy`（正）、`dl-basics/Perplexity`（正，作为交叉熵的指数应用）。

**机器学习（19）**
来自 `dl-basics/`（17）：`Bayes-desicion`（正，贝叶斯决策；合并 `Bayes-test`）、`Bayes-Estimation`（正，参数估计）、`Bayes-Gauss`、`Cluster`、`DecisionTree`（剪：熵定义链接信息论）、`FeatureSelection`、`Kernel-Methods`、`kPCA`、`LDA`、`LinearCLF`、`LinearCLF-MultiCLF`、`LinearCLF-SVM`、`Linear-Logistic`、`Linear-Regression`、`ML-Overview`（入口）、`Nonlinear-KnnClf`、`PCA`（正）。
来自 `math/`：`rPCA`（迁）。
来自 `optimization/`：`Bayes`（迁，改名/改题"贝叶斯分类器与生成式/判别式"；MLE/MAP 与决策准则改为链接，保留朴素贝叶斯）。

**优化理论（7）**
`Convergence-TC`、`convexity`、`Fenchel-dual`、`KKT-condition`、`LPdual`、`LP`、`Subgradient`。

### 2.2 dl-basics/（26 篇）

- 删除：`00-course-map`。
- 信息论：`InformationTheory`、`KLDivergenceAndCrossEntropy`、`Perplexity`。
- 生成模型：`Generative-Paradigms`（正，AE/VAE 范式；剪 GAN 最优判别器，链接 GAN 理论）、`DCGAN-cGAN`（正，GAN 架构基础）、`pix2pix-CycleGAN`。
- 深度学习：`Network-Optimization`（正，训练与优化器；剪信息论小节，链接信息论）、`Nonlinear-MLPClf`（正，MLP 与反向传播）。
- 机器学习：`Bayes-desicion`、`Bayes-Estimation`、`Bayes-Gauss`、`Cluster`、`DecisionTree`、`FeatureSelection`、`Kernel-Methods`、`kPCA`、`LDA`、`LinearCLF`、`LinearCLF-MultiCLF`、`LinearCLF-SVM`、`Linear-Logistic`、`Linear-Regression`、`ML-Overview`、`Nonlinear-KnnClf`、`PCA`。

### 2.3 cnn / rnn / transformer / gcn（25 篇）

全部迁入**深度学习**。

- CNN（11）：`CNN`（正，CNN 概述；卷积数学裁剪为公式 + 链接 `CV-Filter-Convolution`）、`CNN-LeNet5`、`CNN-AlexNet`、`CNN-VGGnet`、`CNN-GooLeNet`、`CNN-ResNet`、`CNN-DenseNet`、`CNN-BatchNorm`、`CNN-ChannelAttention`、`CNN-SpatialAttention`、`CNN-SC-Unet`（正，U-Net）。
- RNN（6）：`RNN-basic`（正）、`RNN-BPTT`、`RNN-GRU-LSTM`、`RNN-BialRNN`、`RNN-Seq2Seq`、`RNN-Recursive`。
- Transformer（7）：`Trasformer-Attetion`（正，注意力）、`Trasformer-OtherPartsInEncoder`（正，位置编码；修正过期 description）、`Trasformer-OtherPartsInEncoder-FFN`、`Trasformer-OtherPartsInEncoder-AddAndNorm`（剪 RMSNorm，链接现代组件）、`decoder-only-transformer`、`modern-llm-components`（正，RoPE/RMSNorm/SwiGLU/GQA/KV Cache）、`Trasformer-ViT`。
- GNN（1）：`GCN`。

### 2.4 computer-vision/（39 篇）

**生成模型（迁出 6 篇，另 1 篇合并删除）**
`CV-GAN-Theory`（正，GAN 理论：最优判别器/JSD/WGAN）、`CV-GAN-StyleGAN`、`CV-GAN-LatentSpace`（正，隐空间）、`CV-GAN-Inversion`（正，反演）、`CV-GAN-Edit`（剪：反演/编辑细节链接正典）、`CV-GenerativePrior`（迁，剪：隐空间/反演链接正典）。`CV-GAN-Variants`（合入 `DCGAN-cGAN` / `StyleGAN` 后删除）。

**计算机视觉（33）**
- 低层视觉与图像处理（9）：`CV-Img-Basics`、`CV-Img-HDR`、`CV-LowLevelVision-ISP`、`CV-Filter-Convolution`（正，卷积/互相关数学）、`CV-Filter-EdgeSharpen`（修正 description 中的 Canny 表述）、`CV-Filter-Smooth`、`CV-Pyramid-ScaleSpace`、`CV-OpticalFlow-LK`、`CV-OpticalFlow-HS-Pyramid`。
- 特征与几何（8）：`CV-Feature-Harris`、`CV-Feature-BlobSIFT`、`CV-Feature-HOG-LBP`、`CV-SV-GeometryBasic`（剪相机模型，链接 `camera-model`）、`CV-SV-pipeline`、`CV-SV-2Eye`、`CV-SV-3DConstruction`、`misc/camera`（迁，正，相机模型）。
- 分割（7）：`CV-Seg-Canny`（正）、`CV-Seg-Contour`、`CV-Seg-DeepLearning`（剪 U-Net，链接深度学习）、`CV-Seg-FastMarching`、`CV-Seg-KMeans`、`CV-Seg-Threshold`、`CV-Seg-Watershed`。
- 图像恢复（5）：`CV-DN-Overview`、`CV-DN-NLM-BM3D`、`CV-DN-DnCNN`、`CV-DN-FFDNet`、`CV-DN-Advanced`。
- 视觉先验（4）：`CV-Prior`（正）、`CV-PriorInLoss`、`CV-PriorInLowLevelVision`、`CV-PriorInNetStructure`。

### 2.5 nlp/（34 篇）

- 删除：`00-course-map`。
- 迁出：`07-02-llm-training-systems` → 深度学习/训练系统（推荐；如要保留 NLP 生命周期完整，可留在 NLP）；`09-02-dpo` → 强化学习/对齐算法。
- 留在 NLP（29）：
  - 语言学与经典任务：`03-02-lexical-analysis`、`03-03-syntax-semantics`、`03-04-classic-tasks`。
  - 统计语言模型：`03-01-language-model`（剪 PPL 推导，链接信息论/困惑度）。
  - 评价：`05-01-evaluation-metrics`（不定义熵/PPL；只保留指标本身）、`05-02-embedding-evaluation`。
  - 词表示：`06-01-word-representation`（SVD 小节裁剪为应用 + 链接线性代数/SVD）、`06-02-word2vec`、`06-03-glove`、`06-04-subword-tokenization`。
  - 神经语言模型与预训练：`06-05-nnlm-rnnlm`（剪 RNN 结构，链接深度学习/RNN）、`06-06-elmo`、`06-07-bert`、`06-08b-gpt`、`06-08-pretrain-overview`（入口）、`06-09-bart`、`06-10-bert-finetune`。
  - LLM 生命周期：`08-01-llm-sft`、`08-02-peft-lora`、`09-01-rlhf-ppo`（剪 PPO/GAE，链接强化学习；保留奖励模型与对齐流程）、`11-01-inference-frameworks`（剪 KV Cache 机制，链接现代组件；保留 PagedAttention/调度）、`11-02-quantization-distillation`。
  - 评价与应用：`10-03-llm-evaluation`、`12-01-prompt-engineering`、`12-02-cot-tot-got`、`12-03-rag`（入口，裁剪查询优化）、`12-04-agent`、`12-05-rag-advanced`（正，查询优化）、`12-06-rag-modular`。

### 2.6 知识表示与推理（2 篇）

从 `nlp/` 迁出：`10-01-knowledge-graph`（正，知识图谱表示/构建/推理）、`10-02-knowledge-enhanced-llm`（剪：只讲知识内化与知识外用；RAG 与 CoT 链接 NLP 正典）。

### 2.7 reinforcement-learning/（16 篇）

- 删除：`00-course-map`。
- 留在强化学习（15）：`RL_basicConception`（正）、`RL_BellmanEquation`（正）、`RL_GridworldExample`、`RL_PassiveRL`（正，MC/TD）、`RL_ActiveRL`（正，SARSA/Q-learning）、`RL_Paradigms`、`RL_DQN`（正）、`RL_PolicyLearning`（正，REINFORCE）、`RL_ActorCritic`（正，优势/GAE）、`PPO`（正）、`GRPO`、`RL_ModelBased`、`RL_Exploration`、`RL_AlphaGo`、`RL_VLAGraph`。
- 迁入：`nlp/09-02-dpo`（正，DPO；奖励模型/Bradley-Terry 链接 NLP/09-01）。

### 2.8 cs-core/（45 篇）

**算法与数据结构（20）**
`algorithm`、`alg_OrderedTable`、`alg_Bitree`、`alg_Tree`、`alg_BitreeWithClue`、`alg_AVLtree`、`alg_Bplustree`、`alg_Btreeee`、`alg_HashMap`、`alg_BubbleSort`、`alg_InsertSort`、`alg_QuickSort`、`alg_GraphStore`、`alg_GraphSearch`、`alg_bcj`、`alg_Exams`（复）、`Djikstra`、`Floyd-Warshall`、`halfman`、`topologicalSorting`。

**计算机系统（23）**
- CSAPP（7）：`CSAPP_booleanAlgebra`、`CSAPP_byte`、`CSAPP_float`、`CSAPP_Int`、`CSAPP_hexAssignment`、`CSAPP_Unicode`、`CSAPP_MachineLevelProgramming`。
- 计算理论（5）：`automationDFA`、`automationNFA`、`regularLanguage`、`FLA-homework1`（复）、`Questions`（复）。
- 网络（5）：`net1_intro`、`TCP-UDP`、`IP`、`DNS`、`NAT`。
- 分布式（6）：`RPC-socket`、`RPC-rpc`、`RPC-robustness`、`RAFT`、`Repilcation-Consistency`、`Repilcation-ImplOfReplication`。
- 数据库（1）：`misc/rmdb-storage`（迁）。

**迁出/合并**
`DSML-sgd`（合入深度学习 `Network-Optimization` 后删除）；`DSML-DistributiveSGD`（迁入深度学习/训练系统）。

### 2.9 programming / CTF / misc（34 篇）

**工程实践（23）**
- 机器人（9）：`RM_FrameTransform`、`RM_kmfilter`、`RM_opencv`、`RM_stm32port`、`RM_ubuntu22withROS1`、`RM_yolo`、`ROS2_SpeedRun`、`solvePnP`、`UbuntuCondaRos`。
- 工具与语言（10）：`AndroidStudioOpenUp`、`CachyosInstall`、`cmake`、`cppbasic`、`distrobox`、`Java_SpeedRun`、`jlink_path`、`Kotlin`、`rust-cargo`、`SnapShotsCmd`。
- 游戏开发（3）：`MCMods_DyingStatus`、`Forge_Mod_Dev`、`vintagestory`。
- 安全（1）：`CTF/ctf-reverse-exe`。

**删除模板/示例（6）**
`misc/index`、`programming/draft`、`programming/markdown-extended`、`programming/markdown-mermaid`、`programming/markdown-tutorial`、`programming/video`。

**其他**
`misc/camera` → 计算机视觉（正，相机模型）；`misc/rmdb-storage` → 计算机系统（数据库）；`misc/delicious` → 杂记；`programming/CET6` → 杂记（复）；`programming/dachuang` 已在工作区删除，不再处理。

### 2.10 minimind / paper-reading（12 篇）

全部迁入**研究与项目**。MiniMind 6 篇（`000-dataset-and-tokenizer`、`00-learning-summary`、`01-model-forward-pass`、`02-attention-forward-pass`、`03-training-pipeline`、`04-lora`）；论文阅读 6 篇（`Diffusion-Crystal-Generation`、`GNN-Property-Prediction`、`MatMind`、`SAGA`、`The-AI-Scientist`、`The-AI-Scientist-v2`）。

## 3. 合并/删除清单（12 篇 + 1 篇已删）

| 文件 | 动作 |
|---|---|
| `dl-basics/00-course-map.md` | 下线归档/删除 |
| `nlp/00-course-map.md` | 下线归档/删除 |
| `reinforcement-learning/00-course-map.md` | 下线归档/删除 |
| `misc/index.md` | 删除（Mizuki 模板） |
| `programming/draft.md` | 删除（模板） |
| `programming/markdown-extended.md` | 删除（模板） |
| `programming/markdown-mermaid.md` | 删除（模板） |
| `programming/markdown-tutorial.md` | 删除（模板） |
| `programming/video.md` | 删除（模板） |
| `optimization/Bayes-test.md` | 合并到 `Bayes-desicion` 后删除 |
| `cs-core/DSML-sgd.md` | 优化器变体并入 `Network-Optimization` 后删除 |
| `computer-vision/CV-GAN-Variants.md` | 并入 `DCGAN-cGAN` / `StyleGAN` 后删除 |
| `programming/dachuang.md` | 已在工作区删除 |

## 4. 正典与裁剪清单

| 概念 | 正典 | 需要裁剪的文章 |
|---|---|---|
| 熵/互信息/ KL/交叉熵/困惑度 | 信息论 4 篇 | `Network-Optimization`、`DecisionTree`、`Generative-Paradigms`、`03-01-language-model`、`05-01-evaluation-metrics`、`PPO`/`RLHF` 的 KL/熵项 |
| 参数估计 MLE/MAP/贝叶斯估计 | `Bayes-Estimation` | `optimization/Bayes`、`Pt_PointEstimate`、`Linear-Logistic` 的 MLE 推导 |
| 贝叶斯决策准则 | `Bayes-desicion` | `optimization/Bayes`（决策部分改为链接） |
| GAN 理论（最优判别器/JSD/WGAN） | `CV-GAN-Theory` | `Generative-Paradigms` |
| GAN 架构（DCGAN/cGAN/pix2pix/StyleGAN） | `DCGAN-cGAN` / `pix2pix-CycleGAN` / `StyleGAN` | `CV-GAN-Variants`（合并删除） |
| 隐空间/反演 | `CV-GAN-LatentSpace` / `CV-GAN-Inversion` | `CV-GenerativePrior`、`CV-GAN-Edit` |
| PPO | `PPO` | `09-01-rlhf-ppo`（只保留奖励模型 + 对齐流程） |
| GAE | `RL_ActorCritic` | `PPO`、`09-01-rlhf-ppo` |
| DPO/偏好建模 | `DPO` | `09-01-rlhf-ppo` 的 DPO 部分（如保留） |
| KV Cache/RoPE/GQA/RMSNorm | `modern-llm-components` | `11-01-inference-frameworks`、`minimind/02-attention-forward-pass`、`AddAndNorm` |
| U-Net | `CNN-SC-Unet` | `CV-Seg-DeepLearning` |
| 相机模型 | `camera-model`（由 `misc/camera` 迁入） | `CV-SV-GeometryBasic` |
| 卷积/互相关数学 | `CV-Filter-Convolution` | `CNN`（只留 CNN 特有性质） |
| RNN 基础结构 | `RNN-basic` | `06-05-nnlm-rnnlm` |
| SVD | `SingularAndSVD` | `06-01-word-representation` |
| 优化器/SGD | `Network-Optimization` | `DSML-sgd`（合并）、`07-02-llm-training-systems`（只讲系统） |
| 知识图谱表示/构建 | `10-01-knowledge-graph` | `10-02-knowledge-enhanced-llm`（RAG/CoT 链接 NLP 正典） |
| RAG 查询优化 | `12-05-rag-advanced` | `12-03-rag`（入口只给流程） |
| 预训练模型对比 | `06-08-pretrain-overview`（入口） | 单模型文章各自只讲自己的结构/目标，不重复横向对比 |

## 5. `复习` 标签清单

`math/cheat_sheet`、`math/ClassicProbabilityExercise`、`math/Pt_1DranVarExercises`、`math/Pt_2DrandVarExercises`、`math/Pt_Chptr1Exercises`、`math/Cmplxfunc_DiffExercises`、`math/Cmplxfunc_IntExercises`、`math/Cmplxfunc_SerieExercises`、`math/Cmplxfunc_exams`、`math/Cmplxfunc_Revision`、`math/Cmplxfunc_Fourier_test`、`cs-core/alg_Exams`、`cs-core/FLA-homework1`、`cs-core/Questions`、`programming/CET6`。

## 6. URL 迁移与 redirect

- 第一阶段只改 `category`、`tags`、`order`，不移动文件，URL 不变。
- 第二阶段按新分类移动文件；移动后：
  - 用脚本重写站内 656 个内部链接；
  - 在 `astro.config.mjs`/`vercel.json` 为旧路径加 301 redirect；
  - 合并掉的页面（`Bayes-test`、`DSML-sgd`、`CV-GAN-Variants`、3 个 course map）redirect 到正典或分类页；
  - 每篇的 `order` 在新系列内重排。
- 迁移后跑一次构建和链接检查，确认无 404。

## 7. 我按推荐处理的几个小项

1. `nlp/07-02-llm-training-systems` → 深度学习/训练系统（理由：它是通用训练系统，不是 NLP 专属；与 DSML 分布式训练合并成一个系列）。
2. `math/navigation` 保留，作为线性代数系列入口（与 course map 不同，它是领域依赖图）。
3. `optimization/Bayes` 保留，迁入机器学习并改题，裁剪 MLE/MAP/决策准则为链接；不拆散成多篇。
4. 知识表示与推理目前只有 KG 和知识增强 LLM 两篇；CoT/RAG 仍按应用留在 NLP，后续补逻辑推理、本体、知识补全时直接进这个分类。

## 8. 执行顺序

- **P0（机械清理）**：删模板 6 篇、删 3 个 course map、修分类错位、加 `复习` 标签、修过期 description。
- **P1（迁移）**：按 17 类移动文件 + 改 `category`/`order` + 建系列入口 + 配 redirect + 重写内部链接。
- **P2（内容去重）**：按第 4 节裁剪应用侧定义，合并 `Bayes-test`、`DSML-sgd`、`CV-GAN-Variants`，统一正典。
- **P3（验证）**：构建、链接检查、抽查 10 篇跨域文章是否只留公式 + 链接。
