# Critical metrics on the four transfer circuits

The [follow-up comparison](precision.md) keeps this population, source audit and measurement budget. It evaluates a shared scalar readout, longer pretraining, support-only adaptation and circuit-specific controls. The original five-metric comparison below is pinned to `1d027d3`.

**Bandgap supply power met MAPE ≤ 10% and R² ≥ 0.9 on both unseen kits with 50 examples per kit.** This was the first passing budget for that metric on both seeds, with weights frozen. At 100 examples the selected frozen model passed 5 of 40 comparisons. The same checkpoint with separate support-only fine-tuning passed 9. Op-amp performance remains the largest gap.

[Measured test results](#test-results) · [Source coverage](#measurements-and-coverage) · [Validation decisions](#what-worked-on-validation) · [First passing budgets](performance/critical/budgets.csv) · [Reproduction](#reproduction)

## Frozen protocol

Use the [original challenge split](challenge.md#choosing-the-variants). The specified metric set was fixed before fitting. The five columns per circuit apply to **both the outcomes supplied as examples and the outcomes scored**. Every other target-kit measurement is hidden even for support designs. Keep the original readout slots, units, masks and design IDs.

| Circuit | First output | Other critical metrics | Validation / test designs per kit |
|---|---|---|---:|
| OTA · `folded_cascode` | Transconductance (S) | Gain (dB), GBW (Hz), phase margin (°), power (W) | 256 / 512 |
| Op-amp · `nested_miller` | Step gain (V/V) | Gain (dB), GBW (Hz), phase margin (°), power (W) | 256 / 512 |
| Bandgap · `shunt_trim` | Reference voltage (V) | Temperature coefficient (ppm/°C), line regulation (V/V), PSRR at 1 kHz (dB), power (W) | 156 / 312 |
| LDO · `pmos_input` | Load regulation (V) | Line regulation (V/V), dropout (V), PSRR at 1 kHz (dB), power (W) | 256 / 512 |

The [target registry](../src/anakim/dataset/focus.py) gives 20 circuit–metric pairs and 40 comparisons across ASAP7 and FreePDK3. Keep both kits and all four topology clusters out of pretraining. The [same nested prefixes](performance/challenge/queries.json) use kernel herding on the corresponding target train inputs. Each example is one distinct design observed at all three operating points. At 100 examples the cost across eight cells is 800 designs or 2,400 observations. The queries are unchanged at every budget. These circuits and queries have been scored in previous studies. They do not establish generalization to a new real process.

Score every measured value on functional and nonfunctional designs. Pool errors across conditions within each comparison. Temperature coefficient counts once at 25 °C. Keep measured zeros in MAE and R² and omit them only from MAPE. Use unclipped denominators. A pass requires **MAPE ≤ 10% and R² ≥ 0.9 on the same circuit, process and metric**. A cross-kit pass requires this on both processes. Individual medians can come from different comparisons.

## Measurements and coverage

The [source audit](measurements.md#source-training-measurements-for-the-critical-metric-study) found 907,188 gaps before this round. HSPICE rechecks recovered 121 OTA offset values from previously unresolved DC sweeps. The archived transient windows also yield 219,864 signed LDO output errors and 146,904 RMS code errors each for the ADC and DAC. These three columns add 513,672 measured final targets. There are **34,724,469 source values**, up by 513,793 (1.50%) on the same 905,104 train designs. The [remaining 907,067 gaps](target-recovery.csv) stay masked. No original test value changed. The eight AMPICBench adaptations retain their [noncommercial research terms](source-audit.md#rights-and-attribution).

| Population | Designs | PVT observations | Measured | Missing | Nonfunctional observations |
|---|---:|---:|---:|---:|---:|
| Phase 1 source | 429,800 | 1,289,400 | 19,616,464 | 711,976 | 512,389 |
| Phase 5 source | 475,304 | 1,425,912 | 15,108,005 | 195,091 | 597,208 |
| Critical validation | 1,848 | 5,544 | 25,747 | 1,349 | 3,463 |
| Critical test | 3,696 | 11,088 | 51,498 | 2,694 | 6,868 |

The [counts by category and process](performance/critical/coverage.csv) include 31,142 measured test values from nonfunctional observations. There are 904 measured test zeros. The [training audit](training-audit.csv) checked sizing, graph bindings, missingness and split membership across the two datasets. All 591 [source outputs](performance/critical/outputs.csv) have measurements. The 7,073 source schematics occupy [the same 7,676 topology–process cells](performance/challenge/sources.csv.gz). No additional device characterization, pilot designs or target simulations entered these fits.

## Model selection

Use [the challenge validation criterion](challenge.md#training) at K = 0, 5, 10, 20, 50 and 100. For each comparison take the larger of MAPE in percent divided by 10 and (1 − R²) divided by 0.1. Take the median over the five metrics, then the geometric mean across the eight cells and six budgets. Lower is better. To guard against the [previous loss of physical accuracy](challenge.md#where-accuracy-changed), a frozen replacement must also match or improve the control's median MAPE, median R² and relative MAE at K = 100. Compute relative MAE as the geometric mean of physical MAE divided by the corresponding PVT-specific mean predictor's MAE on common comparisons, weighting the eight cells equally. Use the first five examples for the reference at K = 0 and 5, the first ten otherwise. These reference examples are excluded from the zero-shot predictor.

Rank full-data fits on validation with seed 20261221. Use one model and inference rule for all budgets. Reserve 20261222 for replication. Rank support-only fine-tunes of the chosen checkpoint separately. Compare the best fine-tune with that frozen checkpoint even if adaptation regresses. Record the choice before scoring test queries.

## Training comparisons

Use the 24.42M-parameter graph Transformer with distance bias, support minimum scaling, physical loss and a 25% chance of metric permutations as the control. Every fit uses width 768, four layers, a single 24-slot readout and 9,600 AdamW updates with the [same learning-rate schedule and task counts](challenge.md#training). Source training sees all final metrics in all 42 classes. The new variants share each seed's episode order and the same graph-to-device bindings. They are experiments on these circuits. The linked papers motivate individual choices.

### Graph Transformer variants

All variants share the graph and per-instance device inputs, decoder width and depth, and linear readout. At width 768 the largest parameter difference from the 24,415,224-parameter control is 0.57%. These are adaptations of attention and embedding ideas for circuit regression. The cited papers did not evaluate these circuits.

- **Piecewise-linear sizing** (`spline`, 24,553,464 parameters) adds six ramps per sizing coordinate. Standardize on the support prefix, split [−2.4, 2.4] into bins of width 0.8, and encode the clipped fraction through each bin minus its value at zero. A linear projection adds these features to every row. Varying the basis can capture slope changes with bias or device size. See [Gorishniy et al.](https://papers.nips.cc/paper_files/paper/2022/hash/9e9f0ffc3d836836ca96cbf8fe14b105-Abstract-Conference.html).
- **Local support statistics** (`retrieval`, 24,525,816) tests whether nearby measured examples help the network correct the global support mean. Weight them by softmax of −2 or −8 times mean squared standardized sizing distance. For each output and scale, project the valid weight mass, weighted mean and standard deviation of standardized support labels into the query token. The divisor for moments has a 10⁻⁷ floor. Unobserved columns give zeros. [TabR](https://proceedings.iclr.cc/paper_files/paper/2024/hash/4ef594af0d9a519db8fb292452c461fa-Abstract-Conference.html) motivated using neighbors' labels.
- **Linear attention** (`linear_attention`, 24,452,088) tests whether the decoder benefits from local linear trends in transformed responses. Let X be the standardized support coordinates, Y the standardized visible measurements and M their mask. Start C at zero. Add Xᵀ[M ⊙ (Y − XC)] / max(1, ‖XᵀX‖∞) to C four times. This step size uses the maximum absolute row sum. Project query coordinates times C after steps one and four into the query tokens. C is an intermediate tensor computed within a forward pass. The model weights stay frozen for evaluation. See [von Oswald et al.](https://proceedings.mlr.press/v202/von-oswald23a/von-oswald23a.pdf).
- **Nearest support anchor** (`anchored`, 24,415,224) subtracts the closest support distance from each query's distances before applying the attention prior. The nearest example and the query itself get zero penalty. This changes competition against self-attention while preserving all relative logits between examples.
- **Gated cosine attention** (`gated`, 24,427,544) replaces the content logits with normalized query–key dot products multiplied by a learned positive scale per layer and head, initialized at √192. Before the output projection, multiply each head's update by twice a sigmoid of a linear projection of the normalized input row. Zero initialization gives unit gain. Both operations are row-local. See [Henry et al.](https://aclanthology.org/2020.findings-emnlp.379/) and [Qiu et al.](https://papers.nips.cc/paper_files/paper/2025/hash/904e89bb4e632e75fb47f093b620b257-Abstract-Conference.html).

With no examples, the first four alternatives use the same operations as the control. All new input projections operate on support-centered features and ignore tied coordinates. No projection directly produces a final prediction.

### Target transforms and training losses

Each treatment keeps the same features, graph, context masks and linear readout. The [TabPFN study](https://www.nature.com/articles/s41586-024-08328-6) explored transformations of regression labels. We keep the reversible [inverse hyperbolic sine](https://doi.org/10.1080/01621459.1988.10478575) for signed measurements and vary how a support task sets its scale. The specific rules and coefficients below are experiments on this benchmark.

Divide the measured quantity by its physical reference to obtain x. Set z = asinh(x/s), then use support centering and standardization as in the [challenge](challenge.md#training). Compute each s from finite support alone, per output and PVT. Let m and g be the minimum and geometric mean of nonzero magnitudes. Let a be mean magnitude including zeros. Every choice has a 10⁻¹² floor and uses one when no nonzero value is observed.

- **Minimum** uses 0.2m. For **lower quantile** (`asinh_q05`), replace m with the nonzero magnitude at zero-based rank ⌊0.05(n − 1)⌋ among n such observations.
- **Signed** (`asinh_signed`) adds a − |mean x| and a times the fraction of zeros to 0.2m. This widens the approximately linear region for responses that change sign or have many exact zeros, while retaining the minimum scale for strictly one-sided measurements.
- **Profile likelihood** (`asinh_profile`) compares a, 0.2a, 0.05g and 0.2m, with an additional floor of 10⁻⁸ max |x|. Choose the s minimizing log(var(z) + 10⁻⁶) + mean log(x² + s²). The second term accounts for the [change of variables](https://okonomi.foi.dk/workingpapers/WPpdf/WP2019/IFRO_WP_2019_10.pdf#page=9). Treat the Gaussian approximation as a rule for choosing a transform.

Each loss varies one part of the [physical control](challenge.md#training). Let δ be the standardized residual in z. The control combines smooth L1 with β = 0.05 on δ, 0.1 log(1 + |error| / max(|target|, 0.001)) and 0.1 log(1 + (error/σ)²). The last two terms use sinh(z) units, σ from the support in those units, and z clamped at ±32 for numerical safety in training. Evaluation reverses asinh without clipping.

- **Pooled** averages each physical penalty's argument before log(1 + ·), per task and output. The [relative weighting](https://arxiv.org/abs/1605.02541) omits exact zeros for this term alone. The same target and support floors apply.
- **Multiscale** replaces the squared-error term with 0.25 smooth L1 (β = 0.05) comparing asinh(estimate/σ) to asinh(target/σ). This tests a second resolution at the scale of the physical support spread.
- **Cauchy** replaces smooth L1 on δ with 0.5 log(1 + 4δ²), which [reduces the influence of large residuals](https://arxiv.org/abs/1701.03077). All other terms and the averaging order stay fixed.

### Actual pretraining supervision

The [replay](../scripts/audit_supervision.py) reconstructs the same two 9,600-update decks and records each query's topology, process, PVT and design position before counting finite metric slots. Support-only rows and padding contribute no direct targets. Metric permutations preserve this count. This audit applies to `--contexts all`. A repeated design at a new PVT contributes one additional observation. Repeated visits to the same design and PVT contribute no additional distinct measurements.

Across 6,701,160 query visits including repeats, the [first seed](performance/critical/supervision.csv) used 888,708 distinct designs and 2,323,798 distinct PVT observations as queries. Its 29,793,943 distinct supervised labels include **450,107 additions**, comprising 450,007 transient errors and 100 recovered offsets. The second seed used 888,638 designs, 2,324,286 PVT observations and 29,800,753 distinct labels, including 450,042 additions. The other measurements appear only in support positions. Availability and exposure do not by themselves establish an accuracy gain.

For the [sparse model](performance/critical/sparse-supervision.csv), replay the same 24 slots, random draws, order and masks, then hide just the added labels in memory and repeat the selection. The final CUDA generator states match the original checkpoints. Selecting up to five slots can displace a previously supervised label.

| Seed | Distinct supervised values with earlier masks | With current masks | New labels used | Net increase |
|---|---:|---:|---:|---:|
| 20261221 | 26,148,948 | 26,510,136 | 395,172 | **361,188** |
| 20261222 | 26,122,083 | 26,482,514 | 394,519 | **360,431** |

Both schedules visit all 905,104 source designs at every condition. Sparse training directly supervises fewer distinct outputs than the full-context control. The gain above compares the **same sparse policy** before and after adding the measurements. One SKY130 OTA observation in the second seed had no active query targets after masking. No whole task was empty.

### Which examples and outputs to show

The default source context supplies all observed metrics. Two [training ablations](../src/anakim/training/paired.py) reduce the output set with probability one half per supported episode. The random rule takes up to five slots observed in support, keeping all slots if none are measured. The critical rule keeps the five fixed slots in the four relevant categories and leaves the other categories unchanged. Apply each mask to support and query before scaling and permutation. No query validity is used to choose a slot.

The [inference strategies](../src/anakim/evaluation/critical.py) use one frozen set of weights. The direct control gives the network all K examples once. The following operations run in the order listed when combined. They have no effect at K = 0.

- **Permutation** averages the direct transformed prediction with three more passes using fixed random slot orders. Undo each order before averaging.
- **Sizing** averages the current prediction with a pass that zeros everything after the 30 size and bias coordinates in the design projection. It uses the original output order. Distance attention and support normalization still use the same coordinates and observed values.
- **Neighbors** tests local context, motivated by [TabDPT](https://arxiv.org/abs/2410.18164). Above 20 examples, select the 20 nearest designs to each query after standardizing sizing on the K examples. Run the unchanged model on this subset. Map its predictions to the full prefix's transformed units and average them with the current prediction.
- **Bounded** restricts predictions to the range seen in that output and PVT if there are at least three valid support values. Apply the bound before the monotonic inverse transform. No true query measurement or metric denominator is clipped. This option can underpredict extremes outside the support.

### Adaptation

The [TabPFN fine-tuning study](https://arxiv.org/abs/2506.08982) motivates comparing full updates with a smaller trainable subset. Here a fresh model per circuit, kit and positive K receives only the K examples. Compare updating the last linear map, adapting all weights and training the same architecture from random initialization. Use 16 AdamW steps without weight decay, gradient norm limit one and constant learning rates 0.0002, 0.00001 and 0.0002, respectively. This is a matched short run for the scratch control. At zero examples it gives the untrained prediction.

Draw four random partitions of the K designs per update with seed 20261228 + K. Hold out max(1, ⌊K/4⌋) of them as temporary queries. All three conditions of a design stay together. Fit normalization on the remaining examples for each condition. Optimize the same masked objective as in pretraining, with stochastic source augmentation disabled. Reset the optimizer and weights between cells and budgets. Predict the real queries only after the updates, with the complete K prefix. Report adaptation cost apart from simulation and inference.

We also tested 64 full-model updates, and a single schedule that scales the number of updates with the support budget. The proportional schedule rounds 64K/100 to the nearest integer, giving 3, 6, 13, 32 and 64 updates for 5, 10, 20, 50 and 100 designs. It uses the same learning rate as the 16-step full-model run. The 64-step run on the signed, sparse model improved K = 100 validation MAPE from 27.47% to 22.47% but worsened the all-budget score from 10.18 to 11.61. This motivated spending fewer updates on smaller sets.

## What worked on validation

[All fits](performance/critical/fits.csv) · [Ranking](performance/critical/ranking.csv) · [Curves](performance/critical/validation.csv) · [Errors by metric](performance/critical/validation-metrics.csv.gz)

The following comparisons use seed 20261221. The first column of numbers combines all six budgets. The other four describe the 40 comparisons at 100 examples. Lower values are better for the joint score, MAPE and relative MAE. The test results had no role in these choices.

### Individual changes

| Change from control | Joint score | MAPE | R² | Relative MAE | Passes |
|---|---:|---:|---:|---:|---:|
| Control | 15.39 | 53.24% | 0.398 | 0.443 | 1 |
| Piecewise-linear sizing | 16.90 | 53.67% | 0.448 | 0.454 | 1 |
| Local support statistics | 15.54 | 61.76% | 0.482 | 0.469 | 0 |
| Linear attention | 14.74 | 63.76% | 0.439 | 0.493 | 0 |
| Nearest support anchor | 14.64 | 50.84% | 0.298 | 0.489 | 0 |
| Gated cosine attention | 16.98 | 48.52% | 0.446 | 0.465 | 2 |
| Lower quantile scale | 15.89 | 54.82% | 0.528 | 0.395 | 0 |
| Signed scale | 13.78 | 46.40% | 0.644 | 0.352 | 1 |
| Profile likelihood scale | 11.70 | 53.86% | 0.634 | 0.362 | 1 |
| Pooled loss | 13.01 | 53.17% | 0.445 | 0.424 | 1 |
| Multiscale loss | 15.59 | 50.64% | 0.500 | 0.479 | 1 |
| Cauchy loss | 13.75 | 57.46% | 0.410 | 0.439 | 1 |
| Critical outputs on related source tasks | 13.32 | 47.30% | 0.674 | 0.328 | 3 |
| Random sparse outputs | 11.53 | 43.72% | 0.610 | 0.323 | 5 |

**Training with sparse outcomes helped most.** It reduced K = 100 physical MAE for 36 of 40 comparisons. None of the five architecture changes passed the replacement rule. For example, gated attention improved the pass count but its ASAP7 reference voltage MAE reached 1.291 V, compared with 0.149 V for the control. The nominal ASAP7 supply is 0.7 V. Keep the original graph Transformer.

### Adding changes one at a time

| Cumulative recipe | Joint score | MAPE | R² | Relative MAE | Passes |
|---|---:|---:|---:|---:|---:|
| Sparse context | 11.531 | 43.72% | 0.610 | 0.323 | 5 |
| Sparse + signed scale | 10.942 | 42.51% | 0.764 | 0.271 | 5 |
| Sparse + signed + anchored attention | 11.053 | 39.17% | 0.765 | 0.281 | 5 |
| Sparse + signed + pooled loss | 10.661 | 45.49% | 0.775 | 0.278 | 5 |
| Sparse + signed + pooled + permutations + neighbors | 10.303 | 33.05% | 0.804 | 0.247 | 5 |
| Sparse + profile scale | 10.946 | 38.40% | 0.813 | 0.272 | 4 |
| Sparse + profile + pooled loss | 10.255 | 40.89% | 0.801 | 0.273 | 5 |
| Sparse + profile + pooled + permutations | 10.169 | 36.46% | 0.793 | 0.271 | 5 |
| Sparse + profile + pooled + permutations + neighbors | 10.127 | 32.55% | 0.811 | 0.243 | 5 |
| Same plus prediction bounds | 10.543 | 32.55% | 0.805 | 0.242 | 3 |
| **Sparse + profile + pooled + neighbors** | **10.121** | **35.19%** | **0.813** | **0.245** | **5** |

The support anchor had the strongest architecture score in isolation. Adding it to the signed sparse model reduced MAPE but worsened the all-budget score and relative MAE. We dropped the anchor. Pooling the loss lowered the all-budget score with either normalization, with worse K = 100 MAPE than the corresponding unpooled fit. The extra local pass improved both measures with the profile scale. Permutations helped the global view, then gave almost the same score as neighbors alone when combined. The 0.006 gap between the two best scores offers little evidence for a stable ranking. The recipe with the lower score needs fewer passes and stays fixed across budgets.

For the second seed the direct profile, pooled, sparse model scored 9.90 versus 16.43 for its matched control. K = 100 MAPE fell from 51.10% to 37.76%, median R² rose from 0.425 to 0.818 and relative MAE fell from 0.414 to 0.269. Both seeds used the updated data. Their differences from the control measure the training and inference changes. A label count alone cannot isolate the effect of the dataset expansion.

### Fine-tuning the selected checkpoint

Use the checkpoint chosen by frozen validation throughout. Each row updates its own copy independently at each positive K. The last row also measures the value of starting from a random model with the same architecture. The rightmost columns report relative MAE and passes at K = 100.

| Validation strategy | Joint score | MAPE | R² | Relative MAE | Passes |
|---|---:|---:|---:|---:|---:|
| Frozen with neighbors | 10.121 | 35.19% | 0.813 | 0.245 | 5 |
| Linear readout, 16 updates | 10.447 | 37.45% | 0.811 | 0.251 | 5 |
| All weights, 16 updates | 9.961 | 33.18% | 0.842 | 0.220 | 5 |
| All weights, 16 updates + neighbors | 9.932 | 28.92% | 0.837 | 0.219 | 5 |
| All weights, 64 updates | 10.765 | 23.89% | 0.881 | 0.188 | 9 |
| All weights, proportional + neighbors | 9.299 | 21.90% | 0.878 | 0.193 | 6 |
| **All weights, proportional** | **9.126** | **23.89%** | **0.881** | **0.188** | **9** |
| Random initialization, 16 updates | 41.087 | 129.48% | −0.012 | 0.683 | 0 |

The local pass helped the frozen model. After proportional adaptation it cost three joint passes and raised the all-budget score, so we use the full context alone for fine-tuning. The readout-only variant updates 18,456 parameters per cell and budget. The full update trains all 24,415,224 parameters. No updates cross between target tasks.

## Test results

![Median MAPE, median R² and counts meeting both goals on the fixed test set](performance/critical/transfer.svg)

The dotted lines mark 10% MAPE and R² = 0.9. The MAPE axis is logarithmic. The [test curves](performance/critical/curves.csv) contain all 40 comparisons and the [per-metric scores](performance/critical/metrics.csv.gz) include physical units, measurement counts and worst-PVT MAEs. Each entry below gives **median MAPE / median R² · passes out of 40** for the first seed. The control uses the updated source data and only the five approved measurements on each target. The [earlier 144-comparison results](challenge.md#test-results) used a different output set and richer support.

| Examples per cell | Graph control | Selected frozen | Fine-tuned separately |
|---:|---:|---:|---:|
| 0 | 370.91% / −0.149 · 0 | 393.02% / −0.149 · 0 | No update |
| 5 | 177.76% / 0.013 · 0 | 108.70% / 0.215 · 0 | 112.32% / 0.236 · 0 |
| 10 | 94.15% / 0.149 · 0 | 88.99% / 0.439 · 0 | 86.89% / 0.475 · 0 |
| 20 | 77.72% / 0.286 · 0 | 63.74% / 0.642 · 0 | 54.83% / 0.667 · 0 |
| 50 | 57.49% / 0.407 · 1 | 44.11% / 0.780 · 3 | 36.01% / 0.805 · 4 |
| 100 | 56.15% / 0.448 · 2 | 39.94% / 0.798 · 5 | 29.56% / 0.870 · 9 |

**Bandgap supply power first passed on both kits at 50 examples per kit.** It passed again at 100 and replicated on both seeds under both strategies. The [budget table](performance/critical/budgets.csv) distinguishes the first observed pass from success sustained through every larger tested budget. No other circuit–metric pair passed on both kits in the first seed. At 100 the frozen model also passed ASAP7 LDO line regulation and 1 kHz PSRR, and FreePDK3 LDO power. Fine-tuning added ASAP7 dropout and FreePDK3 OTA transconductance, GBW and power. No op-amp comparison passed.

**Replication.** At K = 100 the second frozen seed reached 37.38% / 0.809 with the same five passes. Its separate fine-tune reached 27.56% / 0.865 with ten passes, adding ASAP7 OTA power. The extra cross-kit OTA power success did not replicate in the first seed. The matched second-seed control reached 58.38% / 0.484 with two passes. No budget established the overall goal.

### Physical accuracy

At K = 100, the frozen model reduced MAE in 37 of 40 comparisons, improved R² in 38 and reduced MAPE in 32 versus the control. Relative MAE fell from 0.436 to 0.242. Fine-tuning reached 0.187, with lower MAE than the frozen model in 37 comparisons. The [category results](performance/critical/categories.csv) show the largest remaining deficits in op-amps and bandgaps. The first-slot MAEs below show the error magnitude separately for each circuit and process.

| First metric at K = 100 | Process | Control | Frozen | Fine-tuned |
|---|---|---:|---:|---:|
| OTA transconductance (µS) | ASAP7 | 9.152 | 6.904 | 3.446 |
| | FreePDK3 | 3.599 | 2.076 | 1.287 |
| Op-amp step gain (V/V) | ASAP7 | 0.4432 | 0.2108 | 0.1995 |
| | FreePDK3 | 0.0885 | 0.0651 | 0.0687 |
| Bandgap reference (mV) | ASAP7 | 153.74 | 110.91 | 85.35 |
| | FreePDK3 | 142.69 | 92.28 | 52.79 |
| LDO load regulation (mV) | ASAP7 | 28.05 | 26.46 | 23.67 |
| | FreePDK3 | 21.90 | 18.22 | 18.11 |

On ASAP7 the frozen model reached 32.82% / 0.827 with 3 of 20 passes. On FreePDK3 it reached 44.72% / 0.759 with 2 of 20. Fine-tuning gave 23.99% / 0.883 with four passes on ASAP7 and 35.14% / 0.869 with five on FreePDK3.

**Pooled MAPE worsened.** Across 50,594 nonzero test measurements at K = 100, the control scored 5.45 × 10²⁰%, the frozen model 1.02 × 10²¹% and the fine-tuned model 8.74 × 10²¹%. Near-zero ASAP7 reference voltages contributed more than 99.99% of total absolute percentage error in all three. That reference's worst-PVT MAE fell from 188.05 to 157.59 to 129.75 mV. Retain those designs, their signed voltages and their original denominators. Large improvements in typical performance do not make the predictions reliable near zero.

### Matched baselines and cost

| Test at 100 examples | Median MAPE | Median R² | Passes / 40 |
|---|---:|---:|---:|
| PVT-specific support mean | 799.53% | 0.033 | 0 |
| Matérn GP | 216.42% | 0.746 | 3 |
| Extra Trees | 117.18% | 0.767 | 2 |
| TabPFN v2 | 88.46% | 0.827 | 4 |
| Random initialization, 16 updates | 149.64% | −0.012 | 0 |
| Graph control | 56.15% | 0.448 | 2 |
| Selected frozen | 39.94% | 0.798 | 5 |
| Fine-tuned separately | 29.56% | 0.870 | 9 |

The [local baselines](performance/critical/local-metrics.csv.gz) use identical support budgets and query IDs. The [matched comparison](performance/critical/controls.csv) includes 39 common comparisons at K = 5. The PVT-specific mean lacks support for 117 FreePDK3 LDO dropout measurements on test. TabPFN and the neural curves score all 40. From K = 10 all methods score the complete set. The MAE ratio has 39 common references at K = 0 and 5, then 40. TabPFN has higher median R² than the frozen model at 100 and lower R² than the fine-tune.

The 25 source fits took 1,724.4 summed training seconds, including 65.9 seconds for the selected checkpoint. These are elapsed training times per fit on shared GPUs. They exclude dataset preparation and evaluation. The archived 1,440 independent device samples were reused. The additional [source simulations](measurements.md#source-training-measurements-for-the-critical-metric-study) were diagnostic checks and offset remeasurements on existing designs. Target adaptation added no simulations.

The [evaluation record](performance/critical/evaluation.json) separates updates from prediction and checks. Across both splits and all budgets, the first selected frozen run took 4.8 seconds including repeated hidden-label checks. Proportional adaptation took 13.8 seconds over 40 independent fits, plus 1.3 seconds for evaluation. TabPFN took 16.6 seconds to fit and 67.3 seconds to predict across 400 fits. These timings include different verification overheads. All 3,984 validation and 336 final task–budget checks kept predictions unchanged after mutating hidden labels and masks. All pretraining tasks had usable targets.

## Reproduction

The measurement update is already in the two releases. See [the HSPICE checks and publication commands](measurements.md#source-training-measurements-for-the-critical-metric-study) for its evidence. The following Bash commands run from the repository root with the [training and benchmark dependencies](../pyproject.toml), a local [pinned TabPFN v2 regressor](../src/anakim/evaluation/transfer.py) and CUDA. The recorded runs used Python 3.10, PyTorch 2.6.0+cu124, pandas 2.3.3, NumPy 2.2.6, SciPy 1.15.3, scikit-learn 1.6.1 and TabPFN 2.2.1 on RTX 4090 GPUs. Use a fresh output directory. Reusing a fit ID verifies or resumes the saved model and optimizer. The sparse replay checks the original CUDA random stream and requires a compatible build and device.

```bash
export OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 OMP_NUM_THREADS=1 TABPFN_DISABLE_TELEMETRY=1
r="${ANAKIM_WORKDIR:-$PWD}/runs/experiments"
out="${ANAKIM_WORKDIR:-$PWD}/runs/critical-replay"
mkdir -p "$out"
python3 scripts/datasets.py --jobs 12 --audit-training "$out/training-audit.csv"
python3 scripts/audit_recovery.py --out "$out/target-recovery.csv"
python3 scripts/audit_imports.py --paired-targets > "$out/paired-coverage.csv"
python3 scripts/audit_focus.py --critical --out "$out"
cmp docs/training-audit.csv "$out/training-audit.csv"
cmp docs/target-recovery.csv "$out/target-recovery.csv"
cmp docs/paired-coverage.csv "$out/paired-coverage.csv"
for table in queries.json difficulty.csv sources.csv.gz
do
    cmp "docs/performance/challenge/$table" "$out/$table"
done
python3 -m unittest discover -s tests

critical_fit() {
    name="$1"
    shift
    python3 scripts/paired_performance.py --run-id "critical-$name" --device cuda:0 \
        --herding --critical --validation-only --methods distance_physical --depths 41 \
        --interval 2400 "$@"
}
critical_fit reference --modes asinh_min --contexts all sparse critical
critical_fit architecture --modes asinh_min --backbones spline retrieval linear_attention anchored gated
critical_fit normalization --modes asinh_q05 asinh_signed asinh_profile
critical_fit objective --modes asinh_min --objectives pooled multiscale cauchy
critical_fit stack --contexts sparse --modes asinh_signed asinh_profile --objectives default pooled
critical_fit stack --contexts sparse --modes asinh_signed --backbones anchored
critical_fit replication --modes asinh_min --contexts all sparse --seeds 20261222
critical_fit scale-repeat --modes asinh_signed asinh_profile --contexts sparse --seeds 20261222
critical_fit stack --contexts sparse --modes asinh_signed asinh_profile --objectives pooled --seeds 20261222
python3 scripts/audit_supervision.py --out "$out/supervision.csv"
python3 scripts/audit_supervision.py --sparse "$r/critical-reference" "$r/critical-replication" \
    --device cuda:0 --out "$out/sparse-supervision.csv"
python3 scripts/transfer_controls.py --critical --device cuda:0 --out "$out/local" \
    --tabpfn-checkpoint "$HOME/.cache/tabpfn/tabpfn-v2-regressor.ckpt"
python3 scripts/report_critical.py --device cuda:0 --out "$out" --controls "$out/local" \
    --runs "$r"/critical-{reference,architecture,normalization,objective,stack,replication,scale-repeat} \
    --probes docs/performance/critical/probes.json
```

Omit `--controls` on the last command to inspect validation only. The [probe list](performance/critical/probes.json) names the inference and adaptation trials for each pretrained fit. The [selection record](performance/critical/selection.json) gives the exact fit and inference rule for the test. The report saves `frozen.pt` locally with the architecture settings, release hashes, ordered source and support IDs as fingerprints, fitted calibration statistics, model state and inference rule. Training directories retain resumable checkpoints. The per-target updates are discarded after each evaluation.
