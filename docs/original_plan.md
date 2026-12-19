一、最值得参考的论文
按照与你们研究方向的相关程度排序。
1. INSIGHT — 最接近你提出的 Decoder-only 架构
INSIGHT: A Universal Neural Simulator Framework for Analog Circuits with Autoregressive Transformers
- 会议：DAC 2025
- 作者：Souradip Poddar et al., David Z. Pan
- 论文 ｜ GitHub
这篇是我最推荐你们首先阅读的论文。

它将模拟电路性能预测建模为一个自回归序列预测问题，使用 Decoder-only Transformer 学习不同性能指标之间的依赖关系。

例如：
\[
P(\mathbf y\mid\mathbf x)
=\prod_{i=1}^{M}P(y_i\mid\mathbf x,y_{<i})
\]
可以按照以下顺序预测性能指标：
\[
\text{DC Gain}\rightarrow\text{UGF}\rightarrow
\text{PM}\rightarrow\text{Slew Rate}
\]
论文涉及：
- 两级 Miller 补偿运放
- 两级和三级 TIA
- Comparator
- Level Shifter
涉及 BSIM 45nm、SkyWater 130nm、BSIM 180nm 和 FreePDK 45nm。部分性能预测的 \(R^2\) 达到 0.99。arxiv.org

我们可以借鉴的部分
- Decoder-only 数值预测架构
- Performance metric sequencing
- 低成本仿真指标辅助预测高成本指标
- 跨工艺迁移学习
- 连续数值 embedding
可以进一步突破的部分

其公开代码仍然按照给定电路、给定工艺收集训练数据，并且部分指标排序代码尚未公开。它还没有充分解决任意网表输入下的统一跨拓扑预训练问题。UTDA-group/INSIGHT-FRAMEWORK: DAC'25 · GitHub

这正好可以加入你提出的 GNN Encoder。
2. ACCFormer — 最值得参考的跨工艺预测模型
ACCFormer: Predicting Analog Circuit Performance Metrics via Topology-Aware Transformers
- 会议：IJCAI 2026
- 作者：Bowen Liao et al.
- 论文及全文
这篇论文与我们的研究目标非常接近。

其核心设计包括：
- Device Parameter Embedding
- Topology-Aware Attention
- Performance-Oriented Cross-Attention
- Learnable Metric Queries
尤其值得注意的是，每一个性能指标都有独立的 Query，通过 Cross-Attention 从电路器件中提取相关信息。

例如：
Metric Query	可能关注的器件或结构
DC Gain	输入差分对、有源负载、输出电阻相关器件
UGF	输入级跨导、补偿电容
Phase Margin	补偿网络、非主极点相关节点
Slew Rate	尾电流源、补偿电容
Power	各级偏置支路
论文采用 SMIC 180nm 作为源工艺，SMIC 65nm 作为目标工艺，对 5T-OTA 和两级运放进行研究。每种拓扑在源工艺保留 10,000 个样本，目标工艺保留 1,000 个样本。IJCAI

建议重点借鉴 Metric Query 和拓扑感知注意力机制。

我们可以进一步将目标工艺所需的数据量从 1,000 降低到 100、50 甚至 10 个样本，并扩展到不同电路类别。
3. Pretraining GNNs for Few-Shot Analog Circuit Modeling and Design
Pretraining Graph Neural Networks for Few-Shot Analog Circuit Modeling and Design
- 期刊：IEEE TCAD 2023
- 作者：Kourosh Hakhamaneshi, Pieter Abbeel, Vladimir Stojanović et al.
- 论文
这篇论文奠定了模拟电路 GNN 预训练的基本思路。

研究者利用成本较低的 DC 仿真进行预训练，让 GNN 学习节点电压，再将模型迁移到计算成本更高的电路性能预测任务。

论文报告，在部分新拓扑和新性能预测任务上，预训练可以实现最高约 10 倍的样本效率提升。IEEE Xplore

我认为它对我们最大的启发是 Multi-fidelity Pretraining（多保真度预训练）。

可以将预训练任务扩展到：
预训练任务	仿真成本	学习目标
Device type masking	极低	器件与连接关系
DC Operating Point	低	节点电压、电流
MOS Operating Region	低	截止区、线性区、饱和区
Small-signal Parameters	低	\(g_m,g_{ds},g_{mb}\)
AC Analysis	中	增益、带宽、相位
Transient Analysis	高	SR、建立时间
Noise Analysis	中高	输入参考噪声
Monte Carlo	很高	失配、性能分布
这个思路可以大幅降低预训练数据的生成成本。
4. A Mixed-Process Graph Learning Framework
A Mixed-Process Graph Learning Framework for Performance Prediction and Optimization in Analog Circuit
- 会议：EIECC 2025
- 作者：K. Zhang, N. Xu, B. Jia
- IEEE 论文
这篇论文已经直接涉及多工艺、多电路类型的联合训练。

其方法采用：
- Relational GCN Encoder
- Reinforcement Learning Critic
- Mixed-process Dataset
- Surrogate-based Optimization
作者报告了跨拓扑、跨工艺的泛化能力，并将预测器用于 PSO 优化。IEEE Xplore

这篇论文对我们判断研究创新性非常重要。

仅仅提出多工艺 GNN 联合训练，创新性可能已经不够。需要进一步突出工艺物理表征、统一预训练以及 In-context Learning。
5. A Transferable GNN-based Multi-Corner Performance Variability Modeling for Analog ICs
- 会议：ASP-DAC 2024
- 作者：Hongjian Zhou et al.
- 论文 PDF
重点解决不同 PVT Corner 下的模拟电路性能变化预测。

采用的方法包括：
- GNN 提取局部器件失配信息
- 不同 PVT Corner 之间迁移
- 冻结 GNN Feature Extractor
- 微调最终预测层
在商业 65nm 工艺的三个电路上进行验证，论文报告相对于从头训练节省了 94.4% 的样本。faculty.sist.shanghaitech.edu.cn

适合参考其多 Corner 数据组织和参数冻结策略。
6. TabPFN 与 Circuit Prior Network — ICL 的重要参考
Accurate Predictions on Small Data with a Tabular Foundation Model
- 期刊：Nature 2025
- 论文
TabPFN 的核心是通过预训练，使 Transformer 可以直接利用上下文中的训练样本完成新的表格分类和回归任务。nature.com
Exploiting Function-Family Structure in Analog Circuit Optimization
- arXiv 2025
- 论文
这篇已经将 TabPFN v2 应用于模拟电路优化，提出 Circuit Prior Network（CPN），在包括 Bandgap 在内的六个电路上验证了小样本代理模型的潜力。arxiv.org

我非常建议你们研究这一方向。

因为你们最终需要的是：
\[
\hat y_*=
F_\theta
\left(
\{(G_i,x_i,y_i)\}_{i=1}^{K},
G_*,x_*
\right)
\]
给模型提供目标工艺上的少量已知仿真样本，就能够预测新设计参数对应的性能，推理过程中无需更新模型权重。
7. 其他值得参考的论文
论文	时间	推荐借鉴内容
CktGNN	NeurIPS 2023	层次化电路图、子电路表示
AICircuit	2024	RF 电路和系统级数据集
AnalogGym	2025	多类别模拟电路仿真平台
FALCON	NeurIPS 2025	大规模 RF 电路性能建模、Edge-centric GNN
LOADBench	MLCAD 2026	大规模晶体管级运放数据集
SLIC	2026	跨工艺模拟电路优化、仿真反馈
二、现有开源数据集
这部分有一个非常值得关注的新进展。2026 年发布的 LOADBench 可以显著降低你们前期的数据生成工作量。
2.1 推荐数据集汇总
数据集	数据规模	电路类型	工艺	推荐程度
LOADBench	100+ 拓扑，每种约百万中间样本	Op-AMP	SKY130	★★★★★
AnalogGym	30 种拓扑	AMP、LDO、VREF、PLL 等	部分 SKY130	★★★★★
Analog Circuits SKY130	130,409 条记录	49 类拓扑	SKY130	★★★★
AICircuit	7 种基础电路、2 种系统	VCO、LNA、PA、Mixer 等	45nm 器件设计	★★★★
Analog Design Bench	50 个设计任务	AMP、BGR、ADC、RF 等	SKY130	★★★★
OCB / CktGNN	60,000 个电路	行为级 Op-AMP	行为级模型	★★★
AMPICBench	小规模参考电路	Bias、AMP、OTA	SKY130	★★★★
这些资源分别提供性能数据、网表、结构标注或测试任务，不能全部直接合并作为监督训练集。
2.2 LOADBench — 建议作为第一阶段主数据集
LOADBench: A Large Open Analog Dataset and Benchmark for Machine Learning in IC Design
- 数据下载 Zenodo
- GitHub
- 论文
该数据集包含：
- 100 种以上真实晶体管级运放拓扑
- 单级、两级、三级运放
- SKY130 PDK
- Ngspice Testbench
- 电路结构和功能模块标注
- 器件尺寸约束
- 每种拓扑约 1,000 个 Pareto 最优解
- 每种拓扑约 \(10^6\) 个优化过程中的中间样本
从原始记录数量来看，已经达到 一亿量级的 sizing-performance pairs。Sony Group Portal

包含的性能指标非常丰富：
指标	单位
DC Gain	dB
Unity-gain Frequency	Hz
Phase Margin	degree
Power	W
CMRR	dB
PSRR	dB
Positive/Negative Slew Rate	V/s
ICMR	V
Output Swing	V
Offset Voltage	V
Area	μm²
另外还提供差分对、电流镜、偏置、负载、增益级等结构信息，非常适合做 Hierarchical GNN。

注意，这些样本来自 NSGA-II 优化过程，存在样本相关性和分布偏差。作者也明确说明，部分瞬态测试为了提高执行速度而进行了简化。建议先去重、分层采样，并抽取一部分重新仿真验证。arxiv.org

我建议第一阶段从中选取 100 万～500 万条高质量样本，足够进行第一轮预训练实验。
2.3 AnalogGym — 多类别电路的主要来源
- GitHub
包含以下五类电路：
- Sensing Front Ends
- Voltage References
- Amplifiers
- LDOs
- PLLs
共 30 种拓扑。

其中 AMP 和 LDO 已经明确支持 SKY130 和 Ngspice，具备设计参数配置、仿真脚本和性能提取流程。其他类别需要逐项检查工艺和仿真器依赖。CODA-Team/AnalogGym · GitHub

建议直接复用其：
- Circuit netlists
- Parameter definition
- Testbench
- Performance extraction
- Design constraints
然后接入你们自己的大规模并行仿真框架。
2.4 Analog Circuits SKY130 — 可快速启动多类型实验
- Hugging Face 数据集
数据卡报告：
- 130,409 条记录
- 128,226 条收敛记录
- 2,183 条失败记录
- 49 类电路拓扑
- SPICE 网表和结构化 JSON
- 可用于 GNN 的端口类型信息
覆盖 Op-AMP、LDO、Bandgap、VCO、Mixer、LNA、PA 等。Datasets at Hugging Face

不过，这个数据集存在明显的质量问题。作者指出，部分非运放电路使用了不适合其功能的运放 AC 测试台，约 22% 的收敛记录出现接近零的 DC Gain。Datasets at Hugging Face

建议主要利用它的网表和电路图结构，并对非运放电路重新生成性能标签。
2.5 AICircuit — 射频电路扩展
- GitHub
- 论文
包含 VCO、LNA、Mixer、PA 等基础电路，以及无线收发系统。其原始研究侧重从指标反推设计参数，可以利用配对数据开展正向性能预测研究。GitHub

适合用来验证从低频模拟电路向 RF 电路迁移的能力。
2.6 Analog Design Bench — ADC 等复杂电路扩展
- GitHub
- Hugging Face
包含 50 个 SKY130 模拟和混合信号设计任务，包括 Bandgap、LDO、SAR ADC、开关电容等电路。Datasets at Hugging Face

建议将其作为测试平台和复杂电路任务定义的来源，自行补充参数化电路和批量仿真数据。
三、工艺库 PDK 选择
建议采用 开源工艺预训练 + 商业工艺迁移验证 的路线。
3.1 开源及研究型工艺库
PDK	工艺节点	代表性电压	用途	优先级
SkyWater SKY130	130nm CMOS	1.8V	第一主力预训练工艺	P0
GF180MCU	180nm CMOS	3.3V	跨工艺预训练	P0
IHP SG13G2	130nm BiCMOS	1.2V / 3.3V	第三工艺及 RF 验证	P1
FreePDK45	45nm	依模型设置	短沟道研究实验	P1
PTM Predictive Models	多种节点	依模型设置	扩展器件模型多样性	P2
前三个工艺可以作为主要的开放研究平台。SKY130 与 GF180MCU 均提供器件模型和工艺角支持，IHP SG13G2 还包括 SiGe HBT，适合进一步开展 RF 研究。IHP 的开放版本目前仍标记为 Early Access。SkyWater SKY130 PDK documentation

FreePDK45 和 PTM 属于研究型或预测型模型，应与真实代工厂工艺的验证结果分开报告。
3.2 商业工艺库
如果学校或者实验室已有相关授权，建议优先选择：
工艺	研究用途
SMIC 180nm	和 GF180MCU 对比同节点跨厂迁移
SMIC 130nm	和 SKY130 对比同节点跨厂迁移
SMIC 65nm	成熟工艺向较先进工艺迁移
TSMC 180nm	跨 Foundry 验证
TSMC 65nm	跨 Foundry、跨节点验证
28nm CMOS	更强的工艺泛化测试
商业 PDK、仿真数据和模型权重的保存及发布范围，需要依据学校与 Foundry 的授权协议确定。
3.3 推荐训练和测试组合
实验	预训练工艺	目标工艺
Exp. 1	SKY130	GF180MCU
Exp. 2	SKY130 + GF180MCU	IHP SG13G2
Exp. 3	SKY130 + GF180MCU + IHP	SMIC 180nm
Exp. 4	开源工艺 + SMIC 180nm	SMIC 65nm
Exp. 5	多种成熟工艺	28nm
其中 Exp. 2 就可以形成一套完全基于开放工艺的跨 PDK 实验。
四、建议的模型架构
我建议保留你提出的 GNN Encoder + Decoder-only Transformer，进一步增加独立的工艺编码器、性能指标 Query 和上下文学习模块。
4.1 整体架构
#chatgpt-mermaid-_r_hl_{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;fill:rgb(13, 13, 13);}@keyframes edge-animation-frame{from{stroke-dashoffset:0;}}@keyframes dash{to{stroke-dashoffset:0;}}#chatgpt-mermaid-_r_hl_ .edge-animation-slow{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 50s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-_r_hl_ .edge-animation-fast{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 20s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-_r_hl_ .error-icon{fill:rgb(243, 243, 243);}#chatgpt-mermaid-_r_hl_ .error-text{fill:rgb(13, 13, 13);stroke:rgb(13, 13, 13);}#chatgpt-mermaid-_r_hl_ .edge-thickness-normal{stroke-width:1px;}#chatgpt-mermaid-_r_hl_ .edge-thickness-thick{stroke-width:3.5px;}#chatgpt-mermaid-_r_hl_ .edge-pattern-solid{stroke-dasharray:0;}#chatgpt-mermaid-_r_hl_ .edge-thickness-invisible{stroke-width:0;fill:none;}#chatgpt-mermaid-_r_hl_ .edge-pattern-dashed{stroke-dasharray:3;}#chatgpt-mermaid-_r_hl_ .edge-pattern-dotted{stroke-dasharray:2;}#chatgpt-mermaid-_r_hl_ .marker{fill:rgb(143, 143, 143);stroke:rgb(143, 143, 143);}#chatgpt-mermaid-_r_hl_ .marker.cross{stroke:rgb(143, 143, 143);}#chatgpt-mermaid-_r_hl_ svg{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;}#chatgpt-mermaid-_r_hl_ p{margin:0;}#chatgpt-mermaid-_r_hl_ .label{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";color:rgb(13, 13, 13);}#chatgpt-mermaid-_r_hl_ .cluster-label text{fill:rgb(13, 13, 13);}#chatgpt-mermaid-_r_hl_ .cluster-label span{color:rgb(13, 13, 13);}#chatgpt-mermaid-_r_hl_ .cluster-label span p{background-color:transparent;}#chatgpt-mermaid-_r_hl_ .label text,#chatgpt-mermaid-_r_hl_ span{fill:rgb(13, 13, 13);color:rgb(13, 13, 13);}#chatgpt-mermaid-_r_hl_ .node rect,#chatgpt-mermaid-_r_hl_ .node circle,#chatgpt-mermaid-_r_hl_ .node ellipse,#chatgpt-mermaid-_r_hl_ .node polygon,#chatgpt-mermaid-_r_hl_ .node path{fill:rgb(222, 234, 251);stroke:rgb(83, 154, 248);stroke-width:1px;}#chatgpt-mermaid-_r_hl_ .rough-node .label text,#chatgpt-mermaid-_r_hl_ .node .label text,#chatgpt-mermaid-_r_hl_ .image-shape .label,#chatgpt-mermaid-_r_hl_ .icon-shape .label{text-anchor:middle;}#chatgpt-mermaid-_r_hl_ .node .katex path{fill:#000;stroke:#000;stroke-width:1px;}#chatgpt-mermaid-_r_hl_ .rough-node .label,#chatgpt-mermaid-_r_hl_ .node .label,#chatgpt-mermaid-_r_hl_ .image-shape .label,#chatgpt-mermaid-_r_hl_ .icon-shape .label{text-align:center;}#chatgpt-mermaid-_r_hl_ .node.clickable{cursor:pointer;}#chatgpt-mermaid-_r_hl_ .root .anchor path{fill:rgb(143, 143, 143)!important;stroke-width:0;stroke:rgb(143, 143, 143);}#chatgpt-mermaid-_r_hl_ .arrowheadPath{fill:rgb(143, 143, 143);}#chatgpt-mermaid-_r_hl_ .edgePath .path{stroke:rgb(143, 143, 143);stroke-width:1px;}#chatgpt-mermaid-_r_hl_ .flowchart-link{stroke:rgb(143, 143, 143);fill:none;}#chatgpt-mermaid-_r_hl_ .edgeLabel{background-color:rgb(252, 252, 252);text-align:center;}#chatgpt-mermaid-_r_hl_ .edgeLabel p{background-color:rgb(252, 252, 252);}#chatgpt-mermaid-_r_hl_ .edgeLabel rect{opacity:0.5;background-color:rgb(252, 252, 252);fill:rgb(252, 252, 252);}#chatgpt-mermaid-_r_hl_ .labelBkg{background-color:rgba(252, 252, 252, 0.5);}#chatgpt-mermaid-_r_hl_ .cluster rect{fill:rgb(243, 243, 243);stroke:rgba(0, 0, 0, 0.1);stroke-width:1px;}#chatgpt-mermaid-_r_hl_ .cluster text{fill:rgb(13, 13, 13);}#chatgpt-mermaid-_r_hl_ .cluster span{color:rgb(13, 13, 13);}#chatgpt-mermaid-_r_hl_ div.mermaidTooltip{position:absolute;text-align:center;max-width:200px;padding:2px;font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:12px;background:rgb(243, 243, 243);border:1px solid rgba(0, 0, 0, 0.1);border-radius:2px;pointer-events:none;z-index:100;}#chatgpt-mermaid-_r_hl_ .flowchartTitleText{text-anchor:middle;font-size:18px;fill:rgb(13, 13, 13);}#chatgpt-mermaid-_r_hl_ rect.text{fill:none;stroke-width:0;}#chatgpt-mermaid-_r_hl_ .icon-shape,#chatgpt-mermaid-_r_hl_ .image-shape{background-color:rgb(252, 252, 252);text-align:center;}#chatgpt-mermaid-_r_hl_ .icon-shape p,#chatgpt-mermaid-_r_hl_ .image-shape p{background-color:rgb(252, 252, 252);padding:2px;}#chatgpt-mermaid-_r_hl_ .icon-shape .label rect,#chatgpt-mermaid-_r_hl_ .image-shape .label rect{opacity:0.5;background-color:rgb(252, 252, 252);fill:rgb(252, 252, 252);}#chatgpt-mermaid-_r_hl_ .label-icon{display:inline-block;height:1em;overflow:visible;vertical-align:-0.125em;}#chatgpt-mermaid-_r_hl_ .node .label-icon path{fill:currentColor;stroke:revert;stroke-width:revert;}#chatgpt-mermaid-_r_hl_ .node .neo-node{stroke:rgb(83, 154, 248);}#chatgpt-mermaid-_r_hl_ [data-look="neo"].node rect,#chatgpt-mermaid-_r_hl_ [data-look="neo"].cluster rect,#chatgpt-mermaid-_r_hl_ [data-look="neo"].node polygon{stroke:url(#chatgpt-mermaid-_r_hl_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-_r_hl_ [data-look="neo"].swimlane.cluster rect{filter:none;}#chatgpt-mermaid-_r_hl_ [data-look="neo"].node path{stroke:url(#chatgpt-mermaid-_r_hl_-gradient);stroke-width:1px;}#chatgpt-mermaid-_r_hl_ [data-look="neo"].node .outer-path{filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-_r_hl_ [data-look="neo"].node .neo-line path{stroke:rgb(83, 154, 248);filter:none;}#chatgpt-mermaid-_r_hl_ [data-look="neo"].node circle{stroke:url(#chatgpt-mermaid-_r_hl_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-_r_hl_ [data-look="neo"].node circle .state-start{fill:#000000;}#chatgpt-mermaid-_r_hl_ [data-look="neo"].icon-shape .icon{fill:url(#chatgpt-mermaid-_r_hl_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-_r_hl_ [data-look="neo"].icon-shape .icon-neo path{stroke:url(#chatgpt-mermaid-_r_hl_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-_r_hl_ .node text{font-size:14px;font-weight:600;letter-spacing:normal;fill:rgb(65, 65, 65);}#chatgpt-mermaid-_r_hl_ .edgeLabels text{font-size:13px;font-weight:600;letter-spacing:-0.08px;fill:rgb(65, 65, 65);}#chatgpt-mermaid-_r_hl_ .node tspan[font-weight="normal"],#chatgpt-mermaid-_r_hl_ .edgeLabels tspan[font-weight="normal"]{font-weight:600;}#chatgpt-mermaid-_r_hl_ .edgeLabel .label rect{opacity:1;rx:13px;ry:13px;fill:rgb(252, 252, 252);stroke:rgb(219, 219, 219);stroke-width:1px;}#chatgpt-mermaid-_r_hl_ .node rect,#chatgpt-mermaid-_r_hl_ .node circle,#chatgpt-mermaid-_r_hl_ .node ellipse,#chatgpt-mermaid-_r_hl_ .node polygon,#chatgpt-mermaid-_r_hl_ .node path{fill:rgb(243, 243, 243);stroke:rgba(0, 0, 0, 0.1);stroke-width:1px;}#chatgpt-mermaid-_r_hl_ .node rect{rx:16px;ry:16px;}#chatgpt-mermaid-_r_hl_ .mermaid-decision .label-container{fill:rgb(249, 249, 249);stroke:rgb(219, 219, 219);stroke-dasharray:2,2;}#chatgpt-mermaid-_r_hl_ .edgePaths .flowchart-link{stroke:rgb(143, 143, 143);stroke-width:1px;stroke-linecap:round;stroke-linejoin:round;}#chatgpt-mermaid-_r_hl_ .marker{fill:rgb(143, 143, 143);stroke:rgb(143, 143, 143);}#chatgpt-mermaid-_r_hl_ :root{--mermaid-font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";}SPICE NetlistHeterogeneous GraphEncoderDevice ParametersPDK Device CharacterizationProcess EncoderPVT and TestbenchCondition EncoderGraph TokensProcess TokensCondition TokensDecoder-only TransformerK-shot Simulation ExamplesMetric QueriesContinuous Regression HeadValidity HeadUncertainty HeadGain / UGF / PM / Power /NoiseFunctional / FailedPrediction Confidence




模型可以形式化为：
\[
(\hat{\mathbf y},\hat{\boldsymbol\sigma},\hat p_{\mathrm{valid}})
=
F_\theta(G,\mathbf x,\mathbf p,\mathbf c,\mathcal D_K)
\]
其中：
输入	含义
\(G\)	电路拓扑图
\(\mathbf x\)	W、L、M、R、C、偏置电流等设计参数
\(\mathbf p\)	工艺物理特性
\(\mathbf c\)	PVT、负载、激励和测试条件
\(\mathcal D_K\)	目标电路的 K 个仿真样本
\(\mathbf y\)	多维性能指标
\(\boldsymbol\sigma\)	预测不确定性
4.2 GNN Encoder
建议采用 Device-Net Bipartite Graph，即器件与电气节点构成的二部图。
节点类型
Node Type	Features
NMOS / PMOS	W、L、M、NF、Device model
BJT	Area、M、Device type
Resistor	R、材料类型
Capacitor	C、器件类型
Inductor	L、Q 等已知参数
Voltage Source	DC、AC、Waveform
Current Source	Bias current
Net	Input、Output、VDD、GND、Internal
Subcircuit	功能模块类别、层级
边类型
MOSFET 必须明确区分：
- Gate
- Drain
- Source
- Bulk
否则 GNN 很难区分共源、共栅、源跟随器等不同连接关系。
推荐候选网络
网络	推荐用途
R-GCN	第一版 Baseline
GINE	边属性建模
HGT	异构器件和连接关系
GraphGPS	局部消息传递与全局注意力
Hierarchical GNN	PLL、ADC 等复杂电路
第一版建议使用 R-GCN 和 GraphGPS 做对照实验。
4.3 Process Encoder — 我认为最有潜力的创新点
如果仅使用：
\[
\mathrm{PDK}=\mathrm{Embedding}(\text{SKY130})
\]
模型很容易记住不同 PDK 的编号，却很难直接理解一个从未见过的工艺。

我建议为每一个 PDK 建立独立的 Device Characterization Database，通过批量 DC、AC 器件扫描提取工艺的物理特征。
MOSFET Characterization
对每个工艺、每种器件类型、每个 Corner 进行扫描：
\[
(L,W,V_{GS},V_{DS},V_{BS},T)
\]
提取以下特征：
物理特征	含义
\(V_{th}\)	阈值电压
\(I_D/W\)	电流密度
\(g_m/I_D\)	跨导效率
\(g_m/g_{ds}\)	本征增益
\(g_{ds}/I_D\)	归一化输出电导
\(C_{gs},C_{gd},C_{gg}\)	寄生电容
\(f_T\)	特征频率
\(V_{DSAT}\)	饱和电压
再使用 MLP、Transformer 或 Set Encoder 将器件特性曲线压缩为工艺向量。
\[
z_{\mathrm{PDK}}=
E_{\mathrm{process}}
\left(
\mathrm{LUT}_{NMOS},
\mathrm{LUT}_{PMOS},
\mathrm{LUT}_{R,C,BJT}
\right)
\]
这样，当出现一个新的 PDK 时，只需要先完成单器件 Characterization，就有机会进行零样本或少样本电路性能预测。

单器件扫描可以跨大量电路复用，成本也容易摊薄。

这里需要特别注意，推理时不能直接使用待预测电路真实仿真得到的 \(g_m\)、\(g_{ds}\) 和节点电压，否则会引入信息泄漏。可以使用独立器件 LUT、预测的工作点，或者明确设置允许低成本 DC 仿真的辅助预测模式。
4.4 Decoder-only Transformer
不建议直接使用普通自然语言 Tokenizer 对浮点数进行字符串编码。

建议使用 Continuous Numerical Embedding。

例如：
\[
e_i=E_{\mathrm{type}}(i)+
\mathrm{MLP}(\mathrm{Normalize}(x_i))
\]
将图结构、工艺特征、PVT 和上下文样本全部映射到统一的 Embedding Space。

模型输入可以概念化为：
[PROCESS]
[GRAPH TOKENS]
[PVT]
[LOAD CONDITIONS]

[EXAMPLE 1] [DESIGN 1] [METRICS 1]
[EXAMPLE 2] [DESIGN 2] [METRICS 2]
...
[EXAMPLE K] [DESIGN K] [METRICS K]

[QUERY DESIGN]
[GAIN] [UGF] [PM] [POWER]

每个 Metric Token 对应一个连续值回归输出。

建议同时比较两种解码方式：
方式	特点
Autoregressive Decoder	学习性能指标之间的依赖关系
Parallel Metric Queries	并行预测，避免自回归误差累积
最终通过实验确定哪一种适合不同类型的电路。
五、预训练数据集设计
5.1 电路拓扑规划
建议分三个阶段覆盖主流模拟和混合信号电路。
电路类别	代表性拓扑	目标拓扑数量
Basic Blocks	CS、CG、CD、Current Mirror、Diff Pair	30
OTA / OPAMP	5T、Telescopic、Folded Cascode、Miller、Three-stage	100
Comparator	StrongARM、Double-tail、Preamp Latch	15
Bandgap	Brokaw、Banba、Current-mode BGR	15
LDO	PMOS、NMOS、Capless、FVF	20
VCO	Ring、Current-starved、LC	15
PLL	CP-PLL、不同环路阶数及子模块	10
ADC	SAR、Flash、Pipeline 子模块	15
RF	LNA、Mixer、PA	20
合计		240
以上是建议的长期建设目标。第一版可以仅选择其中 20～30 种拓扑。
5.2 各类别性能指标
电路	预测性能
OPAMP	Gain、UGF、BW、PM、SR、CMRR、PSRR、Noise、Power
Bandgap	Vref、TC、Line Sensitivity、PSRR、Startup Time、Power
LDO	Vout、Dropout、Load Regulation、Line Regulation、PSRR、PM、IQ、Transient
Comparator	Delay、Offset、Power、Kickback Noise
VCO	Frequency、Tuning Range、\(K_{VCO}\)、Phase Noise、Power
PLL	Lock Time、Loop BW、Jitter、Phase Noise、Power
ADC	ENOB、SNDR、SFDR、DNL、INL、Power
LNA	Gain、NF、S11、IIP3、Power
模型需要支持 不同电路具有不同的输出指标集合，使用 Metric Query 和 Masked Loss 实现统一训练。

此外，带宽、UGF、GBW 必须保留各自的定义。Bandgap 的 TC、VCO 的调谐范围及 ADC 的动态性能还需要相应的扫描或激励条件。
5.3 PVT 数据设计
以 SKY130 的 1.8V 器件为例，建议初始实验使用：
参数	取值
Process	TT、FF、SS、FS、SF
Voltage	1.62V、1.8V、1.98V
Temperature	-40℃、27℃、85℃、125℃
Load Capacitance	100fF～20pF，按拓扑确定
Bias Current	按各拓扑可行范围采样
完整 PVT 组合为：
\[
5\times3\times4=60
\]
不同 PDK 应采用各自支持的工艺角、器件电压和模型有效范围。

考虑成本，我建议使用非均匀分配：
数据比例	仿真设置
70%	Nominal PVT
20%	随机选择 3～5 个 PVT Corner
10%	全 Corner 仿真
并且将部分设计参数固定，专门生成跨 PVT 的配对数据，有利于模型学习性能随工艺角变化的规律。
5.4 设计参数采样
不建议完全依赖均匀随机采样。

建议组合使用：
- Latin Hypercube Sampling
- Sobol Sequence
- \(g_m/I_D\) Based Sampling
- 基于已有设计的局部扰动
- NSGA-II 优化轨迹
- Active Learning
- Uncertainty Sampling
建议同时保留正常工作、接近失效边界、功能失效和仿真不收敛的样本，并区分这些状态。

特别是 VCO 不起振、PLL 无法锁定、Bandgap 启动失败以及运放没有单位增益交越点，都应有独立的有效性标签。
六、数据规模和计算成本
6.1 建议数据规模
阶段	电路拓扑	PDK	数据规模
MVP	20～30	2	20万～50万
V1	50～100	3	100万～500万
V2	150～200	3～5	1,000万～3,000万
V3	240+	5+	5,000万以上
这里的数据量包含复用的公开数据和自行生成的数据，按设计参数与测试条件对应的样本计算。

第一阶段例如：
\[
20\text{ topologies}
\times2\text{ PDKs}
\times2500\text{ designs}
\times3\text{ PVT}
=300,000
\]
这个规模适合快速验证跨工艺预训练的可行性。
6.2 仿真成本估算
假设使用 128 个并行 CPU Worker，平均有效利用率为 70%，生成 100 万条样本。
单样本平均仿真时间	总 CPU 时间	预计实际时间
0.1 秒	27.8 小时	0.31 小时
1 秒	278 小时	3.1 小时
10 秒	2,778 小时	31 小时
60 秒	16,667 小时	7.8 天
300 秒	83,333 小时	38.8 天
这是基于假设的容量估算，实际需要先运行小规模 Profiling，计算 PDK 加载、文件读写、重试以及商业仿真许可证带来的开销。

对于 PLL、ADC、相位噪声和 Monte Carlo 仿真，建议采用多保真度策略，避免对所有样本执行完整的高成本仿真。
七、预训练与微调策略
Stage 1：电路结构预训练
利用所有可获得的 SPICE Netlist，包括没有性能标签的电路。

训练任务：
- Masked Device Prediction
- Masked Connection Prediction
- Subcircuit Classification
- Graph Contrastive Learning
- 电路端口与功能识别
让 GNN 首先掌握晶体管及电路模块的连接关系。
Stage 2：器件物理与工作点预训练
使用大规模低成本 DC Operating Point 数据。

预测：
\[
V_{\mathrm{node}}, I_D,g_m,g_{ds},
V_{th},V_{DSAT}
\]
加入物理约束，例如节点 KCL：
\[
\mathcal L_{\mathrm{KCL}}=
\frac{1}{N}\sum_{n=1}^{N}
\left|
\sum_{e\in\mathcal E(n)}s_{ne}\hat I_e
\right|
\]
这需要模型同时输出支路电流，并统一电流方向。

这一阶段非常适合结合你们已有的电路方程和仿真研究。
Stage 3：多任务性能预测预训练
联合训练多种电路、多种工艺和不同 PVT。

总损失函数可以设计为：
\[
\mathcal L=
\lambda_1\mathcal L_{\mathrm{metric}}
+\lambda_2\mathcal L_{\mathrm{OP}}
+\lambda_3\mathcal L_{\mathrm{valid}}
+\lambda_4\mathcal L_{\mathrm{KCL}}
\]
其中性能指标按照实际物理量进行归一化。
- Gain、PSRR、CMRR 使用 dB
- 正值频率、功耗、时间使用 Log Scale
- Phase Margin 使用标准化角度
- 有符号电压、电流使用相应的有符号变换
- 缺失或未定义的指标使用 Mask
Stage 4：In-context Learning 预训练
这是整个项目中我最建议重点投入的阶段。

训练时每次随机抽取一个任务：
\[
\tau=(\text{Topology},\text{PDK},\text{Testbench})
\]
然后从中划分：
- Support Set，提供已知仿真结果
- Query Set，预测未知设计参数的性能
随机设置：
\[
K\in\{0,1,5,10,20,50,100,200\}
\]
让模型在预训练阶段就学会利用少量新数据进行适配。

例如，在一个完全没有参与训练的 SMIC 65nm Folded Cascode OTA 上：
样本	Design Parameters	Gain	UGF	PM
Example 1	\(x_1\)	68 dB	95 MHz	62°
Example 2	\(x_2\)	72 dB	80 MHz	67°
Example 3	\(x_3\)	65 dB	120 MHz	55°
...	...	...	...	...
Query	\(x_*\)	?	?	?
以上是说明 ICL 输入格式的示例数据。

模型直接通过上下文推断新参数的性能。
Stage 5：低成本 Fine-tuning
建议比较以下方法：
方法	目标仿真样本预算	更新参数
Zero-shot	0	无
In-context Learning	5～100	无
Linear Probing	10～100	Regression Head
Process Adapter	10～100	工艺适配模块
LoRA	20～200	低秩参数
Full Fine-tuning	100～1,000	全部模型
Training from Scratch	同预算及更大预算	全部模型
目标是获得完整的 Sample Efficiency Curve，明确在不同仿真预算下哪种适配方式最有效。
八、模型规模和 GPU 配置
结合你之前提到的 4×A100 或者单张 RTX PRO 6000 的计算资源，我建议第一阶段直接训练一个专用的数值预测模型。
配置	AnalogFM-S	AnalogFM-B	AnalogFM-L
Hidden Dimension	256	512	768
GNN Layers	4	6	8
Transformer Layers	6	12	24
Attention Heads	8	8	12
参数规模估算	约 5～10M	约 40～60M	约 180～250M
推荐数据规模	20万+	200万+	1,000万+
GPU	单卡	单卡或多卡	多卡优先
第一版建议从 10M～50M 参数开始。

模拟电路性能预测主体是结构化连续数值回归，目前没有充分理由一开始就引入 7B、27B 级别的语言模型。

建议优先将计算预算用于增加工艺多样性、电路拓扑多样性和仿真数据质量。

技术栈可以选择：
模块	工具
Graph Learning	PyTorch Geometric
Transformer	PyTorch、FlashAttention
Training	BF16、DDP
SPICE	Ngspice、Spectre
Parallel Simulation	Ray、Slurm
Data Storage	Apache Parquet、Arrow
Waveform Storage	HDF5、Zarr
Experiment Tracking	MLflow、Weights & Biases
Hyperparameter Search	Optuna
九、实验设计与论文创新性
这是决定最终论文质量的关键环节。
9.1 泛化能力实验
实验	电路拓扑	工艺	PVT	难度
IID Prediction	已见	已见	已见	★
Cross-PVT	已见	已见	未见	★★
Cross-Topology	未见	已见	已见	★★★
Cross-PDK	已见	未见	已见范围	★★★
Cross-Topology + PDK	未见	未见	混合	★★★★
Cross-Family	未见电路类别	已见	混合	★★★★★
Cross-Family + PDK	未见电路类别	未见	混合	★★★★★
最重要的主实验是 Cross-Topology + Cross-PDK Few-shot Learning。

例如：
- 预训练采用 SKY130、GF180MCU 上的多个 OTA、OPAMP 和 LDO。
- 测试采用 IHP 或 SMIC 65nm 上从未出现的运放拓扑。
- 分别提供 0、5、10、20、50、100 个仿真样本。
- 比较不同模型的预测精度和成本。
数据集必须按照拓扑、工艺、参数设计组进行严格划分，避免同一设计参数在不同 PVT 条件下同时进入训练集和测试集。
9.2 Baseline
建议至少比较：
1. Gaussian Process
2. XGBoost / CatBoost
3. MLP / ResMLP
4. TabPFN
5. GCN / GAT / R-GCN
6. Pretrained GNN
7. INSIGHT
8. ACCFormer
9. AnalogFM without Process Encoder
10. AnalogFM without ICL
11. AnalogFM Full Model
特别需要保留 TabPFN 和传统 GP，因为在固定拓扑、极少样本条件下，它们可能非常有竞争力。
9.3 评价指标
建议将以下数值作为第一轮研究目标。
Metric	目标
DC Gain MAE	< 2 dB
UGF Median Relative Error	< 10%
Power Median Relative Error	< 5%
Phase Margin MAE	< 5°
Slew Rate Median Relative Error	< 10%
Functional Prediction F1	> 0.95
相同精度下目标仿真样本减少	5～10×
这些是建议的验收目标，并非已有实验结果。复杂电路和跨工艺双重泛化需要单独报告。

另外建议增加：
- \(R^2\)
- Spearman Rank Correlation
- Worst Corner Error
- Prediction Interval Coverage
- Specification Pass/Fail Accuracy
- Simulation Cost to Target Accuracy
如果模型最终用于电路优化，设计方案的排序准确率和规格达标判断也非常重要。
十、建议的项目时间计划
按照一个 3～5 人的研究团队进行初步规划。
阶段	时间	主要任务	交付成果
Phase 1	第1～2周	文献复现、PDK 安装、数据集解析	统一数据接口
Phase 2	第3～5周	20 种拓扑、双工艺仿真	30万级数据
Phase 3	第6～8周	GNN、MLP、TabPFN Baseline	基准实验
Phase 4	第9～12周	GNN + Transformer 联合预训练	AnalogFM-S
Phase 5	第13～16周	Process Encoder、器件 LUT	跨工艺预测
Phase 6	第17～20周	ICL、LoRA、Few-shot 实验	低成本迁移
Phase 7	第21～24周	商业工艺验证、消融实验	第一篇论文
Phase 8	第7～12个月	VCO、PLL、ADC 扩展	AnalogFM-V2
十一、我建议凝练的论文创新点
建议将第一篇论文的题目暂定为：

AnalogFM: A Physics-Aware, Cross-Technology Foundation Model for Few-Shot Analog Circuit Performance Prediction

可以重点围绕四个贡献展开。
Contribution 1. Large-scale Multi-PDK Dataset
建立统一的跨拓扑、跨工艺、跨 PVT 模拟电路性能预测数据集，并公开能够发布的部分及标准化 Benchmark。
Contribution 2. Physics-aware Process Representation
利用器件 Characterization 和 \(g_m/I_D\) LUT 学习工艺物理表征，使模型具备适配未见工艺的能力。
Contribution 3. Multi-fidelity Graph Pretraining
利用大规模低成本 DC 工作点、器件小信号参数和 KCL 约束进行预训练，再迁移到高成本的性能预测任务。
Contribution 4. In-context Analog Circuit Learning
利用少量目标工艺、目标电路仿真数据，在无需更新权重的情况下完成快速适配，并与参数高效微调方法比较。

这四个方向需要通过后续系统文献调研和实验进一步确认创新性，其中我最看好第二和第四个。