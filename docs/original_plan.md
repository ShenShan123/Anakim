# Anakim 早期研究方案

**当电路拓扑和制造工艺都没见过时，模型需要多少次目标电路仿真，才能达到指定的预测精度？**

原始讨论提出，将电路连接关系、设计参数、工艺特性和测试条件分别编码，再用少量已知的仿真结果帮助模型预测新设计。第一项关键实验是固定目标精度，比较不同方法需要的仿真预算。

> **归档说明**　本页整理自[原始讨论](https://chatgpt.com/share/6b25f0fe-2534-83ea-a845-ec5ec1a6ec3d)，沿用当时的模型暂名 **AnalogFM**。文中的双工艺起步方案、射频方向、PVT 网格和时间表均属于早期设想。当前范围、仿真流程和验收标准以 [Anakim 项目计划](plan.md) 为准。
>
> 当前的 Phase 5 指[复杂模拟与混合信号电路集](plan.md#phase-5-build-complex-analog-and-mixed-signal-design-collections)。[数据说明](collections.md)列出了最新的拓扑、仿真覆盖范围和验证结果。下文第 10 节保留原讨论的阶段编号。
>
> 文献和数据集的数字沿用讨论时的记录。本文中的规模、成本和精度目标均为估算或研究假设，Anakim 尚未验证这些数值。

## 目录

- **研究依据**　[1. 相关工作](#1-相关工作) · [2. 公开数据集](#2-公开数据集) · [3. 工艺选择](#3-工艺选择)
- **模型与数据**　[4. 模型架构](#4-模型架构) · [5. 数据集设计](#5-数据集设计) · [6. 规模与成本](#6-规模与成本)
- **训练与验证**　[7. 预训练与适配](#7-预训练与适配) · [8. 模型规模与工具](#8-模型规模与工具) · [9. 实验设计](#9-实验设计)
- **项目规划**　[10. 时间表](#10-时间表) · [11. 论文构想](#11-论文构想)

## 1. 相关工作

### 1.1 INSIGHT 与自回归预测

[INSIGHT: A Universal Neural Simulator Framework for Analog Circuits with Autoregressive Transformers](https://arxiv.org/abs/2407.07346)（Souradip Poddar 等，DAC 2025）将性能预测写成序列建模问题。给定电路输入 $x$，仅解码器架构的 Transformer 依次预测 $M$ 个性能指标。

```math
P(\mathbf{y}\mid\mathbf{x})
= \prod_{i=1}^{M} P(y_i\mid\mathbf{x},y_{<i})
```

例如，模型可以依次预测 **直流增益 → 单位增益频率（UGF）→ 相位裕度（PM）→ 压摆率（SR）**。前面已预测的指标为后面的预测提供上下文。

原讨论记录的实验对象包括两级 Miller 补偿运放、两级和三级跨阻放大器（TIA）、比较器及电平转换器，涉及 BSIM 45 nm、SkyWater 130 nm、BSIM 180 nm 和 FreePDK45。部分指标的 $R^2$ 达到 0.99。

值得复现的部分包括连续数值嵌入、指标排序、低成本指标辅助预测和跨工艺迁移。原讨论还指出，公开示例按电路和工艺分别收集数据，部分排序代码当时未公开。Anakim 希望进一步用图神经网络（GNN）编码不同网表，使多个拓扑能够共享模型。

### 1.2 ACCFormer 与指标查询

[ACCFormer: Predicting Analog Circuit Performance Metrics via Topology-Aware Transformers](https://www.ijcai.org/proceedings/2026/720)（Bowen Liao 等，IJCAI 2026）结合器件参数嵌入、拓扑感知注意力和面向性能指标的交叉注意力。每项指标拥有独立的可学习查询向量。

下表给出可以检验的电路直觉。实际的注意力分布需要通过实验分析。

| 指标查询 | 可能相关的器件或结构 |
|---|---|
| 直流增益 | 输入差分对、有源负载、影响输出电阻的器件 |
| UGF | 输入级跨导、补偿电容 |
| 相位裕度 | 补偿网络、与非主极点相关的节点 |
| 压摆率 | 尾电流源、补偿电容 |
| 功耗 | 各级偏置支路 |

原讨论记录的迁移实验从 SMIC 180 nm 转到 SMIC 65 nm，覆盖五管 OTA 和两级运放。每种拓扑有 10,000 个源工艺样本和 1,000 个目标工艺样本。后续可以把目标预算逐步降至 100、50 和 10 个样本，观察不同电路类别的误差变化。

### 1.3 用低成本仿真预训练 GNN

[Pretraining Graph Neural Networks for Few-Shot Analog Circuit Modeling and Design](https://arxiv.org/abs/2203.15913)（Kourosh Hakhamaneshi、Pieter Abbeel、Vladimir Stojanović 等，IEEE TCAD 2023）先用直流工作点数据训练 GNN 预测节点电压，再迁移到成本更高的任务。原讨论引用的部分新拓扑和新任务中，样本效率最高提升约 10 倍。

可以把这一思路扩展为多保真度预训练。表中的成本等级仅用于安排实验顺序。

| 任务 | 相对成本 | 学习目标 |
|---|---|---|
| 遮蔽器件类型 | 极低 | 器件与连接关系 |
| 直流工作点 | 低 | 节点电压、支路电流 |
| MOS 工作区 | 低 | 截止区、线性区、饱和区 |
| 小信号参数 | 低 | $g_m,\,g_{ds},\,g_{mb}$ |
| 交流分析 | 中 | 增益、带宽、相位 |
| 瞬态分析 | 高 | 压摆率、建立时间 |
| 噪声分析 | 中高 | 输入参考噪声 |
| Monte Carlo | 很高 | 失配、性能分布 |

### 1.4 多工艺联合训练与优化

*A Mixed-Process Graph Learning Framework for Performance Prediction and Optimization in Analog Circuit*（K. Zhang、N. Xu、B. Jia，EIECC 2025）将关系图卷积网络、强化学习中的评价网络和多工艺数据结合，用代理模型辅助粒子群优化（PSO）。

这项工作的对照价值在于区分几项贡献。多工艺数据本身能带来多少收益？加入器件物理表征、统一预训练和上下文学习后，各自还能带来多少提升？

### 1.5 跨工艺角迁移

*A Transferable GNN-based Multi-Corner Performance Variability Modeling for Analog ICs*（Hongjian Zhou 等，ASP-DAC 2024）用 GNN 提取局部器件失配信息，在工艺角之间迁移时冻结特征提取器，只微调预测层。

原讨论记录，该工作在商业 65 nm 工艺的三个电路上验证，相较从头训练节省了 94.4% 的样本。可借鉴其跨工艺角数据组织和参数冻结方法，并单独检验跨 PDK 迁移。

### 1.6 TabPFN 与上下文学习

*Accurate Predictions on Small Data with a Tabular Foundation Model*（Nature 2025）展示了 TabPFN 如何利用上下文中的示例完成新的表格分类和回归任务。[Exploiting Function-Family Structure in Analog Circuit Optimization](https://arxiv.org/abs/2512.00712)（arXiv 2025）将 TabPFN v2 用于模拟电路优化，并提出 Circuit Prior Network（CPN）。原讨论提到的验证覆盖带隙基准等六种电路。

在目标工艺下，给模型 $K$ 个已知设计及其仿真结果。查询设计只提供拓扑和参数，推理时保持模型权重不变。

```math
\hat{y}_* = F_\theta\!\left(
\{(G_i,x_i,y_i)\}_{i=1}^{K},\,G_*,x_*
\right)
```

### 1.7 其他参考工作

| 工作 | 原讨论标注的时间 | 关注点 |
|---|---|---|
| CktGNN | NeurIPS 2023 | 层次化电路图、子电路表示 |
| AICircuit | 2024 | 射频电路和系统级数据 |
| AnalogGym | 2025 | 多类别模拟电路仿真平台 |
| FALCON | NeurIPS 2025 | 大规模射频建模、以边为中心的 GNN |
| LOADBench | MLCAD 2026 | 晶体管级运放数据集 |
| SLIC | 2026 | 跨工艺优化、仿真反馈 |

## 2. 公开数据集

这些资源提供的材料各不相同。有的包含尺寸与性能配对数据，有的提供网表、结构标注或测试任务。合并性能标签前，需要核对测试台、激励、指标定义和单位。

### 2.1 数据来源概览

| 数据源 | 规模 | 覆盖范围 | 工艺或模型 | 原推荐度 |
|---|---|---|---|---|
| [LOADBench](https://zenodo.org/records/21759759) | 100 多种拓扑，每种约百万条中间记录 | 运放 | SKY130 | ★★★★★ |
| [AnalogGym](https://github.com/CODA-Team/AnalogGym) | 30 种拓扑 | 放大器、LDO、基准源、PLL 等 | 部分为 SKY130 | ★★★★★ |
| Analog Circuits SKY130 | 130,409 条记录 | 49 类拓扑 | SKY130 | ★★★★ |
| AICircuit | 7 种基础电路、2 种系统 | VCO、LNA、PA、混频器等 | 45 nm 器件 | ★★★★ |
| Analog Design Bench | 50 个任务 | 放大器、带隙基准、ADC、射频等 | SKY130 | ★★★★ |
| OCB / CktGNN | 60,000 个电路 | 行为级运放 | 行为级模型 | ★★★ |
| AMPICBench | 小规模参考电路 | 偏置、放大器、OTA | SKY130 | ★★★★ |

### 2.2 LOADBench 的运放数据

*LOADBench: A Large Open Analog Dataset and Benchmark for Machine Learning in IC Design* 覆盖单级、两级和三级晶体管级运放，提供 SKY130 模型环境、ngspice 测试台、尺寸约束和结构标注。差分对、电流镜、偏置、负载及增益级的标注可用于训练层次化 GNN。

按原讨论的估算，每种拓扑约有 1,000 个 Pareto 最优解和 $10^6$ 条优化中间记录，合计约一亿条尺寸与性能配对记录。第一轮预训练曾考虑从中筛选 100 万至 500 万条记录。

| 性能指标 | 单位 |
|---|---|
| 直流增益 | dB |
| 单位增益频率 | Hz |
| 相位裕度 | ° |
| 功耗 | W |
| 共模抑制比（CMRR） | dB |
| 电源抑制比（PSRR） | dB |
| 正向、负向压摆率 | V/s |
| 输入共模范围（ICMR） | V |
| 输出摆幅 | V |
| 失调电压 | V |
| 面积 | μm² |

**复用风险**　NSGA-II 的相邻优化样本可能高度相关，部分瞬态测试也做过简化。应先去重和分层抽样，再用统一测试台抽取一部分设计重新仿真，检查偏差。

### 2.3 AnalogGym 的多类测试台

AnalogGym 覆盖传感前端、电压基准、放大器、LDO 和 PLL。原讨论优先考虑已有 SKY130 和 ngspice 流程的放大器和 LDO。可一起复用网表、参数定义、测试台、性能提取脚本和设计约束，再接入批量仿真程序。其余类别需要逐一确认工艺与仿真器依赖。

### 2.4 Analog Circuits SKY130 的标签核验

原讨论引用的数据卡列出 130,409 条记录，其中 128,226 条收敛，2,183 条失败。数据包含 SPICE 网表、结构化 JSON 和端口类型，覆盖运放、LDO、带隙基准、VCO、混频器、LNA 和 PA 等电路。

部分非运放电路沿用了运放的交流测试台，约 22% 的收敛记录出现接近零的直流增益。应优先复用网表和图结构，为不同类别配置合适的测试台，再生成性能标签。

### 2.5 AICircuit 的早期扩展设想

AICircuit 提供 VCO、LNA、混频器、PA 及无线收发系统。原研究侧重从目标指标反推设计参数。早期方案曾考虑反向使用这些配对数据做性能预测，并研究低频模拟电路到射频电路的迁移。

### 2.6 Analog Design Bench 的混合信号任务

其 50 个 SKY130 设计任务覆盖带隙基准、LDO、SAR ADC 和开关电容电路等。可从中选取测试平台和任务定义，再自行补充参数化网表与批量仿真记录。

## 3. 工艺选择

早期路线先利用开放工艺做预训练，再在获得授权的商业工艺上验证迁移能力。将同节点跨厂迁移和跨节点迁移分开，有助于判断模型学习了哪些工艺特性。

### 3.1 开放工艺与研究模型

| PDK | 工艺节点 | 代表性电压 | 用途 | 优先级 |
|---|---|---|---|---|
| SkyWater SKY130 | 130 nm CMOS | 1.8 V | 首选预训练工艺 | P0 |
| GF180MCU | 180 nm CMOS | 3.3 V | 跨工艺预训练 | P0 |
| IHP SG13G2 | 130 nm BiCMOS | 1.2 V / 3.3 V | 第三种工艺及射频验证 | P1 |
| FreePDK45 | 45 nm | 依模型设置 | 短沟道研究 | P1 |
| PTM Predictive Models | 多种节点 | 依模型设置 | 扩展器件模型多样性 | P2 |

SKY130 和 GF180MCU 提供器件模型及工艺角，IHP SG13G2 还包括 SiGe HBT。原讨论记录的 IHP 开放版本当时处于 Early Access 阶段。表中电压仅为代表值，实际选择取决于器件额定范围和模型版本。

FreePDK45 和 PTM 属于研究型或预测型模型。应分别报告预测模型和真实制造工艺的结果。

### 3.2 商业工艺候选

| 工艺 | 研究用途 |
|---|---|
| SMIC 180 nm | 和 GF180MCU 对比同节点跨厂迁移 |
| SMIC 130 nm | 和 SKY130 对比同节点跨厂迁移 |
| SMIC 65 nm | 成熟工艺向较先进工艺迁移 |
| TSMC 180 nm | 跨代工厂验证 |
| TSMC 65 nm | 跨代工厂、跨节点验证 |
| 28 nm CMOS | 更强的工艺泛化测试 |

商业 PDK、仿真数据和模型权重的保存及发布范围取决于实验室与代工厂的授权协议。

### 3.3 迁移实验组合

| 实验 | 预训练工艺 | 目标工艺 |
|---|---|---|
| Exp. 1 | SKY130 | GF180MCU |
| Exp. 2 | SKY130 + GF180MCU | IHP SG13G2 |
| Exp. 3 | SKY130 + GF180MCU + IHP SG13G2 | SMIC 180 nm |
| Exp. 4 | 开源工艺 + SMIC 180 nm | SMIC 65 nm |
| Exp. 5 | 多种成熟工艺 | 28 nm |

其中，实验 2 可以完全基于开放工艺完成。

## 4. 模型架构

> **当前方案**　Anakim 拟用 GNN 编码电路拓扑，将尺寸与工艺特性绑定到各器件，再由一个共享 Transformer 和一个共享线性层完成预测。详见[现行预测器设计](plan.md#shared-predictor)及[规模实验](plan.md#scaling-experiment)。下图保留早期的多编码器方案，方便对照。

### 4.1 输入、编码器与预测目标

异构 GNN 负责表示器件连接和设计参数。工艺编码器读取单器件特性，条件编码器读取工艺角、电压、温度（PVT）及测试台设置。解码器结合这三组表示、已知仿真实例和待预测的指标，分别输出性能值、功能概率和不确定性。

```mermaid
flowchart TD
    A["SPICE 网表与设计参数"] --> G["异构图编码器"]
    B["PDK 单器件特性"] --> P["工艺编码器"]
    C["PVT 与测试台"] --> T["条件编码器"]
    G --> X["图、工艺与条件序列"]
    P --> X
    T --> X
    S["K 个已知仿真实例"] --> D["Decoder-only Transformer"]
    X --> D
    Q["性能指标查询"] --> D
    D --> R["连续值回归"]
    D --> V["功能分类"]
    D --> U["不确定性估计"]
    R --> Y["增益、UGF、PM、功耗、噪声"]
    V --> F["功能正常的概率"]
    U --> H["预测不确定性"]
```

模型的三个输出可以统一写成下式。

```math
(\hat{\mathbf{y}},\hat{\boldsymbol{\sigma}},\hat{p}_{\mathrm{valid}})
= F_\theta(G,\mathbf{x},\mathbf{p},\mathbf{c},\mathcal{D}_K)
```

| 符号 | 含义 |
|---|---|
| $G$ | 电路拓扑图 |
| $\mathbf x$ | W、L、M、R、C、偏置电流等设计参数 |
| $\mathbf p$ | 工艺物理特性 |
| $\mathbf c$ | PVT、负载、激励和测试条件 |
| $\mathcal D_K$ | 目标电路的 K 个仿真样本 |
| $\hat{\mathbf{y}}$ | 多维性能预测值 |
| $\hat{\boldsymbol{\sigma}}$ | 预测不确定性 |
| $\hat{p}_{\mathrm{valid}}$ | 电路在给定测试条件下功能正常的概率 |

### 4.2 用二部图描述电路

把器件和电气网络分别建成两类节点。器件经端口连接到网络，边上记录端口角色。对 MOSFET，栅极、漏极、源极和衬底必须分开编码，才能区分共源、共栅和源跟随器等结构。

| 节点类型 | 特征示例 |
|---|---|
| NMOS / PMOS | W、L、M、NF、器件模型 |
| BJT | 面积、M、器件类型 |
| Resistor | R、材料类型 |
| Capacitor | C、器件类型 |
| Inductor | L、Q 等已知参数 |
| Voltage Source | DC、AC、波形 |
| Current Source | 偏置电流 |
| Net | 输入、输出、VDD、GND、内部网络 |
| Subcircuit | 功能模块类别、层级 |

首轮可比较 R-GCN 与 GraphGPS，再根据边属性和层级建模需求选择其他网络。

| 网络 | 推荐用途 |
|---|---|
| R-GCN | 首轮基线 |
| GINE | 边属性建模 |
| HGT | 异构器件和连接关系 |
| GraphGPS | 局部消息传递与全局注意力 |
| Hierarchical GNN | PLL、ADC 等复杂电路 |

### 4.3 用单器件特性表示工艺

只给每个 PDK 分配一个可学习的编号嵌入，例如 $\mathrm{Embedding}(\mathrm{SKY130})$，很难直接表示新工艺的行为。早期方案提出为每个 PDK 建立可复用的单器件查找表（LUT）。

以 MOSFET 为例，按工艺、器件类型和工艺角分别做 DC 和 AC 扫描。扫描变量包括沟道长度、宽度、端口偏压和温度。

```math
(L,W,V_{GS},V_{DS},V_{BS},T)
```

| 物理特征 | 含义 |
|---|---|
| $V_{th}$ | 阈值电压 |
| $I_D/W$ | 单位宽度漏电流 |
| $g_m/I_D$ | 跨导效率 |
| $g_m/g_{ds}$ | 本征增益 |
| $g_{ds}/I_D$ | 归一化输出电导 |
| $C_{gs},\,C_{gd},\,C_{gg}$ | 寄生电容 |
| $f_T$ | 特征频率 |
| $V_{DSAT}$ | 饱和电压 |

用多层感知机（MLP）、Transformer 或集合编码器压缩特性曲线，得到工艺向量。

```math
z_{\mathrm{PDK}} = E_{\mathrm{process}}\!\left(
\mathrm{LUT}_{\mathrm{NMOS}},
\mathrm{LUT}_{\mathrm{PMOS}},
\mathrm{LUT}_{R,C,\mathrm{BJT}}
\right)
```

新工艺完成一次单器件表征后，多个电路可以共用这些特性。实验要检验这种表示能否支持零样本或少样本迁移，并单独核算器件扫描成本。

> **防止信息泄漏**　直接预测时，输入可以包含独立器件 LUT 或模型预测的工作点。目标电路实测的跨导 $g_m$、输出电导 $g_{ds}$ 和节点电压只能用于明确允许低成本 DC 仿真的辅助实验，并计入仿真预算。

### 4.4 连续数值与指标解码

对浮点数先做归一化，再将数值表示与字段类型嵌入相加。这样可以保留设计参数的连续性，并将其与图、工艺和测试条件映射到统一的嵌入空间。

```math
e_i=E_{\mathrm{type}}(i)+\mathrm{MLP}(\mathrm{Normalize}(x_i))
```

以下序列展示上下文样本和待预测设计的排列方式。最后一行只指定需要预测的指标。

```text
[PROCESS] [GRAPH TOKENS] [PVT] [LOAD CONDITIONS]

[EXAMPLE 1] [DESIGN 1] [METRICS 1]
[EXAMPLE 2] [DESIGN 2] [METRICS 2]
...
[EXAMPLE K] [DESIGN K] [METRICS K]

[QUERY DESIGN]
[GAIN] [UGF] [PM] [POWER]
```

每个指标对应一个连续值回归输出。可以在同一组设计上比较两种解码方式。

| 方式 | 特点 |
|---|---|
| Autoregressive Decoder | 学习性能指标之间的依赖关系 |
| Parallel Metric Queries | 并行预测，避免自回归误差累积 |

## 5. 数据集设计

### 5.1 拓扑覆盖范围

原讨论建议分阶段建设，第一版选择 20 至 30 种拓扑，长期目标为 240 种。下表保留当时纳入的 VCO、PLL 和射频方向，便于追溯范围变化。现阶段的电路类别见[现行计划第 1.2 节](plan.md#12-curate-topologies-and-balance-the-dataset)。

| 电路类别 | 代表性拓扑 | 目标拓扑数量 |
|---|---|---:|
| Basic Blocks | CS、CG、CD、Current Mirror、Diff Pair | 30 |
| OTA / OPAMP | 5T、Telescopic、Folded Cascode、Miller、Three-stage | 100 |
| Comparator | StrongARM、Double-tail、Preamp Latch | 15 |
| Bandgap | Brokaw、Banba、Current-mode BGR | 15 |
| LDO | PMOS、NMOS、Capless、FVF | 20 |
| VCO | Ring、Current-starved、LC | 15 |
| PLL | CP-PLL、不同环路阶数及子模块 | 10 |
| ADC | SAR、Flash、Pipeline 子模块 | 15 |
| RF | LNA、Mixer、PA | 20 |
| **合计** |  | **240** |

### 5.2 不同电路的指标集合

| 电路 | 候选性能指标 |
|---|---|
| OPAMP | Gain、UGF、BW、PM、SR、CMRR、PSRR、Noise、Power |
| Bandgap | Vref、TC、Line Sensitivity、PSRR、Startup Time、Power |
| LDO | Vout、Dropout、Load Regulation、Line Regulation、PSRR、PM、IQ、Transient |
| Comparator | Delay、Offset、Power、Kickback Noise |
| VCO | 振荡频率、调谐范围、调谐增益 $K_{VCO}$、相位噪声、功耗 |
| PLL | Lock Time、Loop BW、Jitter、Phase Noise、Power |
| ADC | ENOB、SNDR、SFDR、DNL、INL、Power |
| LNA | Gain、NF、S11、IIP3、Power |

用指标查询选择各类电路适用的输出，用掩码排除缺失或未定义的回归目标。带宽（BW）、单位增益频率（UGF）和增益带宽积（GBW）各有独立定义。带隙基准的温度系数、VCO 的调谐范围和 ADC 的动态性能均需保留对应的扫描或激励条件。

### 5.3 PVT 配对数据

以下是原讨论中 SKY130 1.8 V 器件的示例。各 PDK 只能使用其模型和器件支持的条件。

| 参数 | 取值 |
|---|---|
| Process | TT、FF、SS、FS、SF |
| Voltage | 1.62 V、1.8 V、1.98 V |
| Temperature | −40 °C、27 °C、85 °C、125 °C |
| Load Capacitance | 100 fF 至 20 pF，按拓扑确定 |
| Bias Current | 按各拓扑可行范围采样 |

五个工艺角、三个电压和四个温度可组合为 $5 \times 3 \times 4 = 60$ 个 PVT 点。负载和偏置另行选择。为控制成本，早期方案考虑按下列比例分配设计。

| 设计占比 | 仿真设置 |
|---|---|
| 70% | 仅标称 PVT |
| 20% | 随机选取 3 至 5 个 PVT 点 |
| 10% | 覆盖完整的受支持 PVT 网格 |

同一个设计在多个 PVT 点保持参数不变，形成配对记录。这样可以直接观察环境变化对性能的影响。

### 5.4 参数采样与失败样本

- **全局覆盖**　使用拉丁超立方采样和 Sobol 序列探索设计空间。
- **物理与经验引导**　依据 $g_m/I_D$ 选择工作区间，对已有设计做局部扰动，并利用 NSGA-II 优化轨迹补充样本。
- **自适应补充**　通过主动学习和不确定性采样，补足稀疏区域与功能边界。

保留功能正常、接近失效边界、功能失效和仿真不收敛的记录。VCO 不起振、PLL 不锁定、带隙基准启动失败和运放没有单位增益交越点应分别记录原因。仿真未收敛时，如无其他证据，功能状态保持未知。

## 6. 规模与成本

### 6.1 早期规模估算

下表把可复用的公开数据和自行仿真的数据合并估算。这里的一条记录对应一个设计在一个测试条件下的观测。同一设计的多个 PVT 观测共享设计身份。

| 阶段 | 拓扑数 | PDK 数 | 观测记录数 |
|---|---:|---:|---:|
| MVP | 20～30 | 2 | 20 万～50 万 |
| V1 | 50～100 | 3 | 100 万～500 万 |
| V2 | 150～200 | 3～5 | 1,000 万～3,000 万 |
| V3 | 240+ | 5+ | 5,000 万以上 |

以双工艺起步方案为例，20 种拓扑各在 2 种工艺上生成 2,500 个设计，共 100,000 个不同设计。每个设计仿真 3 个 PVT 点，得到 300,000 条记录。

```math
20 \times 2 \times 2{,}500 \times 3 = 300{,}000
```

### 6.2 仿真时间估算

假设每个任务占用一个 CPU 核，共有 128 个并行工作进程，平均有效利用率为 70%。生成 100 万条记录的预计耗时等于总 CPU 时间除以有效并行度 $128 \times 0.7 = 89.6$。

| 单样本平均仿真时间 | 总 CPU 时间 | 预计墙钟时间 |
|---:|---:|---:|
| 0.1 秒 | 27.8 小时 | 0.31 小时 |
| 1 秒 | 278 小时 | 3.1 小时 |
| 10 秒 | 2,778 小时 | 31 小时 |
| 60 秒 | 16,667 小时 | 7.8 天 |
| 300 秒 | 83,333 小时 | 38.8 天 |

实际预算还要计入 PDK 加载、文件读写、失败重试和许可证等待。PLL、ADC、相位噪声和 Monte Carlo 等高成本分析可采用多保真度策略。当前服务器的测量方法见[仿真加速计划](plan.md#14-accelerate-simulation-without-changing-the-benchmark)。

## 7. 预训练与适配

### 7.1 从网表学习电路结构

没有性能标签的 SPICE 网表也能用于结构预训练。可尝试遮蔽器件和连接预测、子电路分类、图对比学习，以及电路端口与功能识别，让 GNN 先学习器件及模块之间的连接关系。

### 7.2 从直流工作点学习器件行为

用低成本 DC 仿真记录训练模型预测节点电压、漏电流、小信号参数、阈值电压和饱和电压。

```math
V_{\mathrm{node}},\ I_D,\ g_m,\ g_{ds},\ V_{th},\ V_{DSAT}
```

若模型同时预测支路电流，可加入基尔霍夫电流定律（KCL）约束。设 $N$ 为参与约束的节点数，用 $\mathcal{E}(n)$ 表示连接节点 $n$ 的支路集合。方向系数 $s_{ne}$ 按统一的电流参考方向取正负号。

```math
\mathcal{L}_{\mathrm{KCL}} =
\frac{1}{N}\sum_{n=1}^{N}
\left|\sum_{e\in\mathcal{E}(n)}s_{ne}\hat{I}_e\right|
```

### 7.3 联合预测工作点、功能和性能

原方案将性能回归、工作点预测、功能分类与 KCL 约束组合成一个加权损失，在多类电路、工艺和 PVT 条件上共同训练。

```math
\mathcal{L} =
\lambda_1\mathcal{L}_{\mathrm{metric}}
+\lambda_2\mathcal{L}_{\mathrm{OP}}
+\lambda_3\mathcal{L}_{\mathrm{valid}}
+\lambda_4\mathcal{L}_{\mathrm{KCL}}
```

- 增益、PSRR 和 CMRR 使用 dB，正值频率、功耗和时间采用对数变换。
- 相位裕度按角度标准化，有符号电压和电流保留符号信息。
- 缺失或未定义的指标通过掩码排除，真实测得的零值仍然参与训练。

### 7.4 上下文学习

每轮训练抽取一个由拓扑、工艺和测试台组成的任务，将其中的设计分为互不重叠的支持集和查询集。支持集提供已知仿真结果，查询集用于预测和计算误差。通过改变支持集大小 $K$，让同一模型适应不同的数据预算。

```math
\tau=(\mathrm{Topology},\mathrm{PDK},\mathrm{Testbench}),
\qquad K\in\{0,1,5,10,20,50,100,200\}
```

以预训练中未见过的 SMIC 65 nm 折叠共源共栅 OTA 为例，下面的数值仅用于说明上下文格式。

| 样本 | 设计参数 | Gain | UGF | PM |
|---|---|---:|---:|---:|
| 样本 1 | $x_1$ | 68 dB | 95 MHz | 62° |
| 样本 2 | $x_2$ | 72 dB | 80 MHz | 67° |
| 样本 3 | $x_3$ | 65 dB | 120 MHz | 55° |
| … | … | … | … | … |
| 待预测设计 | $x_*$ | 待预测 | 待预测 | 待预测 |

### 7.5 比较不同适配方法

| 方法 | 目标仿真样本预算 | 更新参数 |
|---|---:|---|
| Zero-shot | 0 | 无 |
| In-context Learning | 5～100 | 无 |
| Linear Probing | 10～100 | 回归头 |
| Process Adapter | 10～100 | 工艺适配模块 |
| LoRA | 20～200 | 低秩参数 |
| Full Fine-tuning | 100～1,000 | 全部模型 |
| Training from Scratch | 同预算及更大预算 | 全部模型 |

这些预算是早期建议的探索区间。正式比较时应使用相同的查询集，在重叠预算点绘制误差随目标样本数变化的曲线。

## 8. 模型规模与工具

### 8.1 候选规模

原讨论考虑的硬件为 4 张 A100 或单张 RTX PRO 6000。以下是当时给出的三档候选配置，参数量为粗估值。

| 配置 | AnalogFM-S | AnalogFM-B | AnalogFM-L |
|---|---|---|---|
| 隐藏维度 | 256 | 512 | 768 |
| GNN 层数 | 4 | 6 | 8 |
| Transformer 层数 | 6 | 12 | 24 |
| 注意力头数 | 8 | 8 | 12 |
| 参数规模估算 | 约 5～10 M | 约 40～60 M | 约 180～250 M |
| 推荐数据规模 | 20 万+ | 200 万+ | 1,000 万+ |
| GPU | 单卡 | 单卡或多卡 | 多卡优先 |

第一版建议从 1,000 万至 5,000 万参数的数值预测模型开始。原讨论将计算预算优先用于增加工艺与拓扑多样性、改善仿真数据质量，暂缓引入 7B 或 27B 级语言模型。

### 8.2 早期工具候选

| 模块 | 工具 |
|---|---|
| 图学习 | PyTorch Geometric |
| Transformer | PyTorch、FlashAttention |
| 训练 | BF16、DDP |
| SPICE | ngspice、Spectre |
| 并行仿真 | Ray、Slurm |
| 表格存储 | Apache Parquet、Arrow |
| 波形存储 | HDF5、Zarr |
| 实验跟踪 | MLflow、Weights & Biases |
| 超参数搜索 | Optuna |

## 9. 实验设计

### 9.1 泛化能力

| 实验 | 电路拓扑 | 工艺 | PVT | 预估难度 |
|---|---|---|---|---|
| IID Prediction | 已见 | 已见 | 已见 | ★ |
| Cross-PVT | 已见 | 已见 | 未见 | ★★ |
| Cross-Topology | 未见 | 已见 | 已见 | ★★★ |
| Cross-PDK | 已见 | 未见 | 已见范围 | ★★★ |
| Cross-Topology + PDK | 未见 | 未见 | 混合 | ★★★★ |
| Cross-Family | 未见电路类别 | 已见 | 混合 | ★★★★★ |
| Cross-Family + PDK | 未见电路类别 | 未见 | 混合 | ★★★★★ |

**核心实验**同时留出目标拓扑和目标工艺，再测量少样本适配的收益。

1. 用 SKY130 和 GF180MCU 上的多种 OTA、运放和 LDO 预训练。
2. 选择 IHP 或 SMIC 65 nm 上未出现过的运放拓扑作为目标。预训练时分别排除目标拓扑簇和目标工艺族。
3. 分别提供 0、5、10、20、50 和 100 个目标设计的仿真结果，在固定查询集上比较预测误差和成本。

同一设计及其近重复设计的所有 PVT 观测应归入同一数据划分，避免跨集合泄漏。

### 9.2 基线与消融

- **表格模型**　高斯过程（GP）、XGBoost、CatBoost、MLP、ResMLP、TabPFN。固定拓扑且样本很少时，尤其应保留 GP 和 TabPFN。
- **图模型**　GCN、GAT、R-GCN 和预训练 GNN。
- **相关架构**　INSIGHT 和 ACCFormer。
- **AnalogFM 消融**　比较完整模型、去掉工艺编码器的版本和去掉上下文学习的版本。

### 9.3 早期研究目标

下表是第一轮研究拟定的目标值。复杂电路和拓扑、工艺同时未见的场景需单独报告。

| 评价指标 | 目标 |
|---|---:|
| 直流增益平均绝对误差 | &lt; 2 dB |
| UGF 相对误差中位数 | &lt; 10% |
| 功耗相对误差中位数 | &lt; 5% |
| 相位裕度平均绝对误差 | &lt; 5° |
| 压摆率相对误差中位数 | &lt; 10% |
| 功能分类 F1 | &gt; 0.95 |
| 相同精度下的样本效率提升 | 5～10× |

同时记录 $R^2$、Spearman 秩相关系数、最差工艺角误差、预测区间覆盖率、规格达标判断准确率和达到目标精度所需的仿真成本。用于电路优化时还要考察模型能否排对候选设计的顺序。

## 10. 时间表

这份八阶段草案按 3 至 5 人的研究团队估算。阶段编号沿用原讨论，当前里程碑见[现行路线图](plan.md#part-i-research-objective-and-roadmap)。

| 阶段 | 时间 | 主要任务 | 交付成果 |
|---|---|---|---|
| Phase 1 | 第 1～2 周 | 文献复现、PDK 安装、数据集解析 | 统一数据接口 |
| Phase 2 | 第 3～5 周 | 20 种拓扑、双工艺仿真 | 约 30 万条记录 |
| Phase 3 | 第 6～8 周 | GNN、MLP、TabPFN 基线 | 基准实验 |
| Phase 4 | 第 9～12 周 | GNN + Transformer 联合预训练 | AnalogFM-S |
| Phase 5 | 第 13～16 周 | 工艺编码器、器件 LUT | 跨工艺预测 |
| Phase 6 | 第 17～20 周 | ICL、LoRA、少样本实验 | 低成本迁移 |
| Phase 7 | 第 21～24 周 | 商业工艺验证、消融实验 | 第一篇论文 |
| Phase 8 | 第 7～12 个月 | VCO、PLL、ADC 扩展 | AnalogFM-V2 |

## 11. 论文构想

原讨论暂拟的论文题目为 *AnalogFM: A Physics-Aware, Cross-Technology Foundation Model for Few-Shot Analog Circuit Performance Prediction*。

1. **多工艺数据集**　统一跨拓扑、跨工艺、跨 PVT 的电路性能记录，公开许可范围内的数据与标准化评测任务。
2. **工艺物理表征**　利用器件特性扫描和 $g_m/I_D$ 查找表，检验模型能否迁移到未见工艺。
3. **多保真度图预训练**　利用直流工作点、小信号参数和 KCL 约束预训练，再迁移到仿真成本较高的性能预测任务。
4. **模拟电路上下文学习**　给定少量目标工艺和电路的仿真结果，在不更新模型权重的情况下适配新任务，并与参数高效微调比较。

原讨论优先关注工艺物理表征和上下文学习。四项潜在贡献都需要结合文献对照与消融实验验证。
