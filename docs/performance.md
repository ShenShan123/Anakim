# Multi-metric regression on unseen topologies and processes

This report uses the 202-topology roster and code at `8eae9b0`. The [expanded holdout](paired-targets.md) preserves those queries and adds 18 categories. See the [current four-circuit challenge](challenge.md) for the latest model.

**Follow-up on MAPE ≤ 10% and R² ≥ 0.9.** The [accuracy study](accuracy.md) compares graph models up to 97.19M parameters and evaluates support selection. With 100 support designs chosen by kernel herding per topology and kit, the validation-selected 24.42M model reached test medians of 6.81% and 0.978 on the fixed 21 and 12.66% and 0.946 on the rotating 84. On the latter, 850 of 2,244 topology–PDK–metric triples met both thresholds. [See the process breakdown and full eligible populations](accuracy.md#how-much-support-helps).

## FreePDK3 and ASAP7

[Study and reproduction](paired-scaling.md) · [Curves](performance/paired-curves.csv) · [MAE, MAPE and R² by metric](performance/paired-metrics.csv.gz) · [Coverage](performance/paired-coverage.csv) · [Fit records](performance/paired-fits.csv)

**For ten-example MAE, the clearest gains came from support-scaled asinh and a larger graph model.** Keep the physical sizing and device transforms. The [normalization comparison](paired-scaling.md#normalization) reduced the graph model's ten-example validation MAE ratio from 0.428 to 0.336. At fixed topology coverage, increasing the number of source designs from 33,264 to 677,088 produced small, nonmonotonic changes. At full data, increasing graph capacity from 1.27M to 7.09M parameters cut the ten-example test ratio by 15.0%. Median MAPE and R² did not improve consistently.

### Matched models on 677,088 source designs

These **test** scores use ten simulated support designs in each eligible topology–PDK cell, 9,864 query designs on 66 topologies across both kits and seed 20261221. Each method has the same circuit pretraining episodes. Trainable counts differ by at most 2.41% within a column. TabPFN initialization uses previously trained v2 encoder weights, with new circuit adapters and a joint regression head. Its external synthetic training is additional. The scratch PFN uses the same architecture.

| Model | MAE ratio, ~1.25M | MAE ratio, ~2.44M | MAE ratio, ~7.1M | Median MAPE, ~7.1M | Median R², ~7.1M |
|---|---:|---:|---:|---:|---:|
| Graph + Transformer | 0.3372 | 0.3146 | **0.2867** | 52.40% | 0.072 |
| Scratch PFN | 0.3875 | 0.3403 | 0.3165 | 50.73% | 0.010 |
| TabPFN v2 initialization | 0.4469 | 0.4177 | 0.4086 | 50.36% | 0.033 |
| Token Transformer | 0.6231 | 0.6556 | 0.6549 | 71.31% | −0.247 |

The ratio compares physical MAE with the PVT-specific support mean, then averages on the log scale. Lower is better. MAPE and R² are medians across defined topology–PDK–metric combinations. For example, the largest graph model's FreePDK3 cascode reference prediction has 10.64 mV MAE, 2.04% MAPE and R² of 0.992. The [physical error guide](paired-scaling.md#reading-physical-errors) explains the large MAPE values near zero, the negative R² scores and how coverage changes at different support budgets.

![Paired data and model scaling, ten examples](performance/paired-10.svg)

### All 202 topologies across both predictive processes

The **rotating holdout** covers 33,676 test designs at zero and five examples. Ten examples are available for 129 topologies with 33,384 test designs. This comparison uses the small matched tier, seed 20261221 and one support draw. Each fold uses 450,432–452,208 source designs. The zero-shot and five-example ratios use the five-design reference. Ten uses its own reference. The [full results](performance/paired-curves.csv) also include 20, 50 and 100 examples on their eligible subsets.

| Model | Zero MAE ratio | Five MAE ratio | Five median MAPE | Five median R² | Ten MAE ratio | Ten median MAPE | Ten median R² |
|---|---:|---:|---:|---:|---:|---:|---:|
| Graph + Transformer | 3.741 | **0.526** | 41.45% | 0.054 | **0.345** | **45.84%** | **0.410** |
| Scratch PFN | 4.523 | 0.554 | **40.06%** | **0.077** | 0.406 | 48.83% | 0.356 |
| TabPFN v2 initialization | 4.240 | 0.610 | 44.45% | 0.005 | 0.459 | 54.37% | 0.289 |
| Token Transformer | 4.281 | 0.750 | 54.06% | −0.130 | 0.627 | 68.20% | 0.061 |

Graph had the lowest validation and test MAE ratio at both support budgets. With five examples its test ratio was 0.484 on ASAP7 and 0.572 on FreePDK3. At ten it was 0.319 and 0.373 respectively. Scratch PFN had the best median MAPE and R² at five. The [per-category results](performance/paired-categories.csv) separate the two predictive processes. The [training and resume instructions](paired-scaling.md#reproduction-and-resume) cover both holdouts.

## Earlier ASAP7-only experiment

[Open the interactive ASAP7 report](performance/asap7.html) · [Topology scores](performance/asap7-topologies.csv) · [Category scores](performance/asap7-categories.csv) · [All widths](performance/asap7-curves.csv) · [Errors in physical units](performance/asap7-metrics.csv.gz)

Open the HTML file locally to change the support budget and model width. Select a category and topology to see each metric's MAE or worst-PVT MAE. The page works offline.

**Use the graph encoder plus Transformer for further scaling experiments.** On 129 previously unseen ASAP7 topologies with ten simulated examples each, it improved at every width on both validation and test. Its test MAE ratio fell from 0.423 at width 96 to 0.312 at width 512. The fixed-topology pretrained TabPFN baseline still did better at 0.297.

**With five examples on all 202 ASAP7 topologies, choose scratch TabPFN at width 256.** It had the lowest validation error among the neural models and scored 0.514 on test, close to pretrained TabPFN at 0.523. The graph model leveled off near 0.530. No architecture showed a consistent decreasing power law across budgets and training populations.

![ASAP7 model scaling and errors by category](performance/asap7.svg)

## What the ASAP7 test measures

The [two releases](dataset.md) contain 7,077 topologies in 42 categories. **202 topologies in 24 categories have ASAP7 measurements.** The test covers every one of their 16,838 frozen test designs, all 50,514 design–PVT observations and all 343 registered category–metric combinations available on ASAP7. The remaining 18 categories have no ASAP7 labels. An [independent recount](performance/asap7-coverage.csv) found 675,345 measurements, including 4,454 measured zeros and 294,798 values from 21,619 nonfunctional observations. The [topology table](performance/asap7-topologies.csv) identifies every cluster, fold and query count. The [category table](performance/asap7-categories.csv) gives equal weight to the topologies within a category.

### How accuracy changes with width

Test MAE ratios for all three backbones at 4,800 updates. Bold entries mark the **validation-selected width within each column**. Each column compares the same support and query designs across widths.

| Width | Graph, five | Scratch, five | Tokens, five | Graph, ten | Scratch, ten | Tokens, ten |
|---:|---:|---:|---:|---:|---:|---:|
| 96 | 0.621 | 0.632 | 0.897 | 0.423 | 0.490 | 0.747 |
| 128 | 0.584 | 0.558 | 0.890 | 0.383 | 0.389 | 0.731 |
| 192 | 0.596 | 0.522 | 0.900 | 0.366 | 0.358 | 0.743 |
| 256 | 0.543 | **0.514** | **0.907** | 0.326 | **0.337** | **0.733** |
| 384 | **0.530** | 0.512 | 0.923 | 0.319 | 0.338 | 0.727 |
| 512 | 0.530 | 0.533 | 0.890 | **0.312** | 0.352 | 0.756 |

Scratch TabPFN at width 384 had a slightly smaller five-example test error than at 256. Its validation error was higher, 0.509 versus 0.506. The comparison uses the latter for model selection. Without any examples the lowest validation error was from the width-256 token Transformer. Its test ratio was 3.646 relative to the five-example mean.

The [ASAP7 validation forecasts](performance/asap7-forecasts.csv) test the scaling preference directly. At ten examples the graph fit over the five smaller parameter counts had exponent 0.112 and log R² of 0.976. It predicted 0.276 at the largest scale against 0.290 observed. Repeating the preceding point missed by 2.6%, better than the power law's 4.8%. This supports testing larger graph models, with limited confidence in extrapolating their errors. The six-width ASAP7 comparison has a single support draw and training seed, and uses equal updates. The compute-matched controls below use a different training population.

### Matched comparison at width 192

These are **test MAE ratios** on ASAP7, with lower values indicating better predictions. Zero and five examples use all 202 topologies and a five-example mean reference. Ten uses its own mean reference on 129 topologies.

| Method | Zero | Five | Ten |
|---|---:|---:|---:|
| Graph + Transformer | 4.179 | 0.596 | 0.366 |
| Token Transformer | 3.665 | 0.900 | 0.743 |
| TabPFN from scratch | 3.956 | 0.522 | 0.358 |
| Pretrained TabPFN v2 | — | 0.523 | 0.297 |
| Extra Trees | — | 0.615 | 0.468 |
| Gaussian process | — | 0.690 | 0.500 |
| Support mean | — | 1.000 | 1.000 |

Scratch and pretrained TabPFN are nearly tied at five examples at this width. The comparison uses one training seed and one support draw. The 0.001 difference is too small to support a reliable ranking. The pretrained TabPFN, Gaussian process and trees score 675,010 of 675,345 measured values with five examples and 667,649 of 667,690 with ten. Missing support labels account for their remaining gaps.

Physical errors show how the ordering changes across circuits. These are first-slot test MAEs with five examples at the same width. The [complete table](performance/asap7-metrics.csv.gz) uses the original units, with no display conversion.

| Topology and quantity | Unit | Graph | Tokens | Scratch | Pretrained TabPFN |
|---|---|---:|---:|---:|---:|
| Folded cascode transconductance | µS | 25.55 | 32.01 | 33.73 | 64.62 |
| Nested Miller step gain | V/V | 0.321 | 0.431 | 0.331 | 0.400 |
| NMOS pass load regulation | mV | 34.57 | 35.71 | 36.26 | 34.55 |
| Equalized latch decision margin | mV | 59.03 | 104.54 | 85.63 | 171.71 |
| Four-stage delay, rising output | ns | 0.180 | 0.538 | 0.258 | 1.478 |

### Independent exclusions

The [loader](../src/anakim/dataset/asap7.py) rotates 97 clusters through three folds. It orders clusters by source eligibility, category and name before assigning them round-robin. No measured response enters the assignment. Each target topology contributes predictions from exactly one fit per configuration. **That fit excludes the target cluster across all processes and excludes ASAP7 and FreePDK3 across all clusters.** The collection of predictions therefore measures joint generalization. It combines three independently trained checkpoints.

The training pool starts with the 84 schematics that can supply 100 support and 32 query designs in one episode. Permanently reserving the original and balanced target clusters leaves 63. Each fold trains on 42 of those schematics on SKY130, GF180MCU, IHP SG13G2 and FreePDK45, with the remaining clusters held out. The first three source kits are real processes. FreePDK45 and both test kits are predictive. There is no real-process test error in these experiments.

| Fold | Source train designs | Available source PVT observations | Test topologies | Test designs | Topologies with ten support designs |
|---|---:|---:|---:|---:|---:|
| 0 | 450,432 | 1,351,296 | 52 | 4,864 | 28 |
| 1 | 452,208 | 1,356,624 | 51 | 6,250 | 36 |
| 2 | 451,536 | 1,354,608 | 99 | 5,724 | 65 |

Source sets overlap. Test designs are disjoint across folds. The ASAP7 validation split has 8,582 additional designs. Each query's measurements at every PVT stay hidden. At five examples per topology, 1,010 distinct ASAP7 support designs provide 3,030 measured PVT rows. At ten examples, 129 topologies in 21 categories supply 1,290 designs and 3,870 rows. The other 73 have only eight frozen train designs each. The ten-example evaluation covers 16,692 test designs. Its population and reference differ from the five-example comparison.

### Reading errors

MAE is the mean absolute difference between prediction and simulation in the metric's physical unit. Retain every finite target, including measured zeros and valid responses from nonfunctional designs. Count design-level spreads once, at 25 °C. Pool absolute errors over the measured query observations, then average MAE over draws and training seeds. The worst-PVT column averages each trial's largest defined per-condition MAE. The [ASAP7 physical errors](performance/asap7-metrics.csv.gz) and [benchmark physical errors](performance/joint-metrics.csv.gz) include targets with no valid test value or no usable reference.

For a dimensionless comparison, divide each topology–PDK–metric MAE by the MAE of the mean of the available support measurements at the same PVT. Use a fixed **five-design** reference for the full ASAP7 population, including zero-shot results, and **ten designs** for the ten-example subset. Both historical benchmark reports use the ten-design reference at all budgets. The reference is for scoring only. A ratio of 0.6 means 40% lower error relative to that baseline on the geometric-mean scale. An accuracy percentage would be misleading for signed physical quantities and measured zeros.

The [reporter](../src/anakim/evaluation/regression.py) averages log ratios over metrics within each topology, over topologies within each category–PDK cell and then over cells, and exponentiates. Each split uses a common set across the configurations and budgets sharing its reference. A metric must have a positive reference and positive, fully covered errors for the log comparison. Keep excluded measurements in the physical tables. The curves report the included count and the total number of topology–metric pairs. The scored count is the minimum over repeated trials, so a support gap is visible even when another draw provides a prediction.

At five examples the ASAP7 test has 3,303 topology–metric pairs. The comparison excludes 67 without a measured query, 30 without full PVT coverage by the support mean and one with an exact zero reference error (`git_hd_sensor` offset, 0 V). That leaves 3,205 pairs. At ten examples the corresponding counts are 2,007 total, 58 without a measured query, 12 without full reference coverage and 1,937 compared. These exclusions apply only to the log ratios. Every backbone scores 675,345 measured values at zero and five examples and 667,690 at ten.

## Phase 2 controls

[Fixed-topology regressors](../scripts/baseline_performance.py) fit each metric independently from the same support design IDs. They use the varying global design coordinates and all three PVTs. Inputs and outputs are standardized using only support rows when required. Undefined labels drop out independently. A constant support target gives its constant prediction. With no support observation for a target the local fit abstains. No local learner can fit at zero support.

- The support mean is specific to each metric and PVT.
- The Gaussian process uses a Matérn kernel with ν = 1.5, fixed length scale and diagonal noise 0.01.
- Extra Trees uses 64 trees and seed zero.
- The external TabPFN v2 regressor uses two estimators and the [checksum-pinned local checkpoint](../src/anakim/evaluation/transfer.py).
- The one-output graph control trains on the first registered target with the same architecture, loss, episodes and preprocessing as the joint graph predictor. The first delay target is now `tplh_s`. The earlier scalar study used rise deficit and a different population. The local fits supply the independent single-metric comparisons for additional targets.

## Phase 3 backbones

All three neural models start from random weights and use four Transformer layers with four attention heads. Each training task has one topology, PDK revision, bench and PVT. The model sees only valid measurements of the support prefix. The [episode loss](../src/anakim/training/transfer.py) is smooth L1 with transition 0.05 on support-standardized errors, averaged over queries per observed metric, metrics per task and usable tasks per batch. The trainer records empty tasks. Evaluation freezes the final checkpoint. It replaces finite hidden values with a sentinel and then flips the hidden validity pattern at all three PVTs, requiring bit-identical predictions in both checks.

| Backbone | Numerical representation |
|---|---|
| [Graph + Transformer](../src/anakim/models/circuit.py) | The device–net GNN binds drawn width, multiplicity and five independent drain-current samples to each MOS. A shared decoder attends to the support prefix and the current design. A linear layer emits 24 residuals. |
| [Token Transformer](../src/anakim/models/tabular.py) | One source token per present sizing coordinate and PVT field, a bench token, and one token per distinct MOS binding including the device curve. Four learned attention queries summarize each design and its visible measurements. A masked Transformer contextualizes the rows. Each target slot attends to its own design's contextualized state and uses the same scalar readout. |
| [TabPFN from scratch](../src/anakim/models/tabular.py) | Upstream TabPFN 2.2.1 `PerFeatureEncoderLayer` blocks alternate attention over features and items. Circuit adapters group sizing, process and bench, device curves, and visible outcomes. A learned label-free prior row handles zero examples. Training uses measured circuit episodes and a continuous 24-output head. The upstream pretrained checkpoint is used only for the Phase 2 comparator. |

The [conversion](../src/anakim/dataset/encoding.py) shares work across equal net inputs. Two devices share a message only when their type, terminal-specific neighborhood and sizing binding match. Counts preserve the original sum and square-root normalization. On the balanced source roster, the largest number of distinct device messages is 82, compared with 860 dense device slots. The [tests](../tests/test_joint.py) compare outputs and gradients against dense message passing. The two topology-free models receive the actual width, multiplicity, polarity, size-field identity and device characterization for each instantiated binding, without connectivity.

The [plan](plan.md#model-inputs-and-dimensions) specifies the 86 benchmark inputs. The extended ASAP7 experiment uses the 109-feature full registry and a tenth device type for diodes. Categories absent from source training have no fitted category-specific effect. A category with more metrics than any source category can also use output slots with no source supervision. Interpret these as transfer limits.

### Frozen benchmark and scaling

Use the [balanced roster](scale-topologies.csv) of 24 source schematics on four source kits. At full coverage this gives 12,672 training designs and 38,016 observations. The 16 balanced intersections contribute 64 validation and 128 test designs. The 30 original intersections contribute 4,704 validation and 9,408 test designs. These reports share 32 test designs. They are scored separately using the same weights. Both differ from the rotating ASAP7 experiment above.

Use 96 tasks and 32 queries per update. Cycle the support count through 0, 5, 10, 20, 50 and 100. Train with AdamW, a one-cycle schedule peaking at 0.0008 and gradient norm clipping at 1. Use the final weights after the scheduled updates. The [trainer](../scripts/scale_performance.py) checks both manifests, records ordered split fingerprints, saves the state with the target schema and settings, and checks the contract on reload. Use seeds 20261221 and 20261222 for the balanced graph, token and scalar fits. The more expensive scratch TabPFN sweep uses only 20261221, so its seed sensitivity remains unmeasured. Draws 17, 29 and 43 each give nested support prefixes, with zero support scored once per fit. The ASAP7 extension uses seed 20261221 and draw 17, with three independently trained folds at each width.

There are exactly 132 source train designs per balanced cell. The [data sweep](../src/anakim/training/joint.py) takes nested selections of one, two, three, four and six schematics per size tier, with all four source processes. At width 192 these give 2,112, 4,224, 6,336, 8,448 and 12,672 distinct designs. Both topology diversity and the mix of categories change. The capacity sweep uses widths 96, 128, 192, 256, 384 and 512. Compare 4,800 updates with equal estimated arithmetic within each architecture. Each compute target uses that architecture's width-192 fit, rounded to complete six-update cycles. Estimates count the main linear projections, attention and backward operations. They omit the static graph pass, optimizer and elementwise operations. The graph estimate assumes 82 padded device groups throughout, an upper bound for smaller subsets. The reference budgets are approximately 310 TFLOP for the graph model, 290 TFLOP for tokens and 1,633 TFLOP for scratch TabPFN. Equal updates across architectures therefore have different costs.

| Width | Graph parameters | Matched updates | Token parameters | Matched updates | Scratch parameters | Matched updates |
|---:|---:|---:|---:|---:|---:|---:|
| 96 | 412,152 | 15,126 | 403,041 | 16,704 | 621,624 | 18,426 |
| 128 | 714,616 | 9,642 | 699,585 | 10,092 | 1,090,968 | 10,578 |
| 192 | 1,571,448 | 4,800 | 1,538,433 | 4,800 | 2,422,872 | 4,800 |
| 256 | 2,764,152 | 2,838 | 2,704,961 | 2,790 | 4,279,064 | 2,730 |
| 384 | 6,157,176 | 1,320 | 6,021,057 | 1,278 | 9,564,312 | 1,224 |
| 512 | 10,893,688 | 756 | 10,647,873 | 732 | 16,946,712 | 696 |

These parameter counts apply to the balanced source population. The wider input registry in the [ASAP7 runs](performance/asap7-fits.csv) changes the projections. The ASAP7 sweep uses 4,800 updates at every width.

Fit the power law on log validation error against log scale, holding back the largest point. A positive exponent describes decreasing fitted error. Check the largest-scale forecast against simply repeating the preceding observation. The [validation forecasts](performance/joint-forecasts.csv) include the number of consecutive improvements, goodness of fit, prediction error and an alternative fit with a nonnegative floor. Test curves never determine the fitted coefficients.

### Results on the two benchmark holdouts

![Training design and capacity sweeps with fixed updates and matched arithmetic](performance/joint.svg)

The [benchmark curves](performance/joint-curves.csv) include all support budgets, each PDK and separate circuit-size tiers. The table shows **test MAE relative to the ten-example mean, at ten examples**, pooling both predictive PDKs. Neural models use width 192 and the signed-log transform.

| Method | Balanced, all | Balanced, first | Balanced, additional | Original, all | Original, first | Original, additional |
|---|---:|---:|---:|---:|---:|---:|
| Graph + Transformer | 0.652 | 0.665 | 0.671 | 0.857 | 0.667 | 0.875 |
| Token Transformer | 1.056 | 1.050 | 1.113 | 1.124 | 0.890 | 1.152 |
| TabPFN from scratch | 0.822 | 0.830 | 0.853 | 0.927 | 0.689 | 0.952 |
| One-output graph model | — | 0.761 | — | — | 0.551 | — |
| Pretrained TabPFN v2 | **0.375** | **0.562** | **0.368** | **0.448** | **0.495** | **0.444** |
| Gaussian process | 0.561 | 0.573 | 0.571 | 0.631 | 0.616 | 0.634 |
| Extra Trees | 0.511 | 0.637 | 0.507 | 0.578 | 0.604 | 0.577 |

The joint graph model improved the first target over the scalar fit on the balanced test and regressed on the original test. The pretrained local comparator had the lowest error in both. The full neural predictors covered all 4,882 measured balanced targets and 358,131 original targets. At ten examples the fitted local regressors covered 4,882 and at least 357,926 respectively under the per-metric minimum across draws. The common comparison uses 203 of 208 and 362 of 374 topology–metric pairs, respectively. Some predictions at five support designs lacked a reference or fitting data. Using a common intersection across budgets keeps the comparison stable.

**Increasing model size gave mixed results.** Across the six fixed-update parameter curves at ten support designs, validation error decreased in only two or three of the five width increases. Repeating the preceding validation score predicted the largest width more accurately than a fitted power law in five of six cases. At matched arithmetic, scratch TabPFN on the original holdout improved through width 384 but regressed at 512. Its width-512 forecast was 0.745 against 0.880 observed.

**Coverage helped more consistently.** With 2,112 versus 12,672 train designs, the graph model's ten-example original test ratio fell from 2.47 to 0.857. Its validation error decreased at each data increment on both holdouts. The graph transform control also favored signed-log targets. At width 192 the balanced validation ratio changed from 0.814 to 0.659 and the original ratio from 0.953 to 0.855 when moving from linear to signed-log units.

### Timing and checks

All 81 benchmark fits sampled every selected training design. They used 7,504 summed training seconds and 620 evaluation seconds including checks, with no empty query tasks. The two reports use the same checkpoints. All 59,616 task, budget and draw combinations passed both hidden-label perturbations. Each check covers validation and test queries together at all three PVTs. The 54 ASAP7 fits added 6,221 training seconds, 73 evaluation seconds and 9,594 successful checks. Every fit sampled its full source pool.

The fixed-topology runs made 17,398 estimator fits per method on the two benchmark reports and 10,344 per method on ASAP7. The pretrained TabPFN inverse power transform emitted 176 overflow warnings on the benchmark and 84 on ASAP7. All recorded errors were finite where estimates were available. The comparison keeps the support gaps visible.

| Method | Benchmark fit seconds | Benchmark prediction seconds | ASAP7 fit seconds | ASAP7 prediction seconds |
|---|---:|---:|---:|---:|
| Gaussian process | 44.1 | 37.7 | 16.0 | 3.1 |
| Extra Trees | 773.1 | 108.3 | 390.5 | 52.9 |
| Pretrained TabPFN v2 | 687.9 | 2,842.6 | 398.3 | 2,090.5 |

The local timing columns distinguish estimator fitting from prediction, including preprocessing the estimator performs at prediction time. Both splits use fresh local fits on the same support IDs. Constant predictions and absent support do not count as estimator fits. Timings exclude the initial data and checkpoint loads. Concurrent jobs shared the hardware, so summed process times exceed wall time and do not measure isolated model latency.

### Limits

Only the three released operating conditions are observed. ASAP7 changes temperature and corner together at nominal supply. [Transient sensitivity](measurements.md#numerical-checks), tiny test partitions and shared families limit extrapolation. Multiple support draws on the same queries are repeated measurements. The ASAP7 comparison does not establish transfer to a real foundry kit. The models reused the existing simulations and 1,440 independent device measurements, including 240 for ASAP7. There were no new pilot or SPICE simulations and no neural weight updates on target support.

## Reproduction

Install the [training and TabPFN dependencies](../pyproject.toml) and supply the local v2 regression checkpoint. The measured runs used three shared RTX 4090s with Python 3.10, PyTorch 2.6.0+cu124, pandas 2.3.3, scikit-learn 1.6.1, TabPFN 2.2.1, NumPy 2.2.6 and SciPy 1.15.3. The last two versions come from the local training environment and differ from the project extras. The scripts use the repository root or `ANAKIM_WORKDIR` and save results below `runs/experiments/`. Use fresh run IDs. Independent methods can run on separate GPUs. Replace `cuda` with `cpu` for offline checks.

```sh
export TABPFN_DISABLE_TELEMETRY=1 OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1
checkpoint="$HOME/.cache/tabpfn/tabpfn-v2-regressor.ckpt"
python3 scripts/datasets.py --audit-training runs/verified-training.csv
cmp docs/training-audit.csv runs/verified-training.csv
python3 -m unittest discover -s tests

python3 scripts/baseline_performance.py --run-id joint23 --device cuda \
    --methods mean gp trees tabpfn --tabpfn-checkpoint "$checkpoint"
python3 scripts/scale_performance.py --run-id joint23 --device cuda \
    --method graph --transforms linear signed_log
python3 scripts/scale_performance.py --run-id joint23 --device cuda \
    --method scalar --transforms linear signed_log
for method in graph tokens; do
    python3 scripts/scale_performance.py --run-id joint23 --device cuda --method "$method" --sweep
done
python3 scripts/scale_performance.py --run-id joint23 --device cuda \
    --method scratch --seeds 20261221 --sweep

python3 scripts/baseline_performance.py --run-id asap7-joint --device cuda --asap7 \
    --methods mean gp trees tabpfn --tabpfn-checkpoint "$checkpoint" --budgets 5 10 --draws 17
for method in graph tokens scratch; do
    python3 scripts/scale_performance.py --run-id asap7-joint --device cuda --asap7 \
        --method "$method" --seeds 20261221 --widths 96 128 192 256 384 512 --budgets 0 5 10 --draws 17
done
python3 scripts/report_performance.py --run-id joint23 --export docs/performance
python3 scripts/report_performance.py --run-id asap7-joint --export docs/performance
```

Each model directory contains `schema.json`, `model.pt`, condition-level `scores.csv.gz` and `result.json`. The local methods omit model weights. The [benchmark fits](performance/joint-fits.csv) and [ASAP7 fits](performance/asap7-fits.csv) record training costs, sample counts, checksums and the external fitting costs. The summary CSVs in the run directories include all metrics, slots, tiers, categories and validation splits. The portable reports retain the test errors, each aggregate curve and the detailed first-slot and tier comparisons at width 192.
