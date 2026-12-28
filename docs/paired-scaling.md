# Joint transfer to FreePDK3 and ASAP7

This report uses the 202-topology roster and code at `8eae9b0`. The [expanded holdout](paired-targets.md) preserves those queries and adds 18 categories. See the [original ensemble](geometry.md), [expanded source folds](systems.md) and [current challenge](challenge.md) for subsequent experiments.

[Results](performance.md) · [Curves and counts](performance/paired-curves.csv) · [Physical errors by metric](performance/paired-metrics.csv.gz) · [Categories](performance/paired-categories.csv) · [Fits](performance/paired-fits.csv) · [Validation forecasts](performance/paired-forecasts.csv) · [Paired changes](performance/paired-changes.csv)

**Use support-scaled asinh for the regression targets.** Keep log sizing ratios and the independent asinh drain-current features. At 104,544 training designs the target transform reduced the graph model's combined five- and ten-example validation error by 18.3%. Changing the input normalization had a much smaller effect.

**On a fixed roster, adding designs had little effect at the tested training budget.** Increasing the number of designs by 20.4× changed the ten-example graph test MAE ratio from 0.342 to 0.337. Increasing the parameter count from 1.27M to 7.09M at full data reduced it to 0.287. Median MAPE and R² varied with capacity. The MAE trend alone cannot establish a general accuracy law.

![Test error, MAPE and R² with ten support designs](performance/paired-10.svg)

## Two joint holdouts

Both use only the [two pinned releases](dataset.md). Exclude FreePDK3 and ASAP7 across every source topology. Exclude each query's topology cluster across every source process, including related sizes. Keep the historical balanced and original target clusters permanently excluded from training. Use no evaluation-only solutions. The source processes are SKY130, GF180MCU, IHP SG13G2 and FreePDK45. Both target kits are predictive. There is no real-process test result here.

- **Rotating holdout.** The [loader](../src/anakim/dataset/asap7.py) assigns the same 97 clusters on both kits to three folds without looking at outcomes. Each fold trains on 42 eligible schematics. Each target topology contributes its complete frozen queries to exactly one fit per method. The combined report covers 202 topologies, 24 categories, 17,164 validation designs and 33,676 test designs. Source designs overlap across folds.
- **Fixed holdout.** For the scaling curves, train on all 63 eligible source schematics and evaluate on the other 139 topologies in 46 clusters. This allows 677,088 training designs while retaining 5,404 validation and 10,156 test designs, all included in the rotating evaluation. Compare points within this population only. The two evaluations overlap and have different source and query distributions.

| Partition | Source designs | Available source PVT rows | Test topologies | Test designs, both kits |
|---|---:|---:|---:|---:|
| Fold 0 | 450,432 | 1,351,296 | 52 | 9,728 |
| Fold 1 | 452,208 | 1,356,624 | 51 | 12,500 |
| Fold 2 | 451,536 | 1,354,608 | 99 | 11,448 |
| Fixed, largest pool | 677,088 | 2,031,264 | 139 | 10,156 |

The [independent recount](performance/paired-coverage.csv) found **1,343,094 measured values** on the 101,028 rotating test PVT rows. These include 9,361 zeros and 586,998 measurements from 43,017 nonfunctional observations. ASAP7 contributes 675,345 finite targets and FreePDK3 667,749. Retain all finite values. Of the 42 categories in the releases, 18 have no data on either target process.

Support is a nested random prefix of each target topology–PDK cell's train designs, draw 17. All three conditions of a design stay together. The following counts show why support curves at different budgets cannot be read as improvements on a constant population.

| Support per cell | Fixed topologies | Fixed test designs | Rotating topologies | Rotating test designs |
|---:|---:|---:|---:|---:|
| 0 or 5 | 139 | 10,156 | 202 | 33,676 |
| 10 | 66 | 9,864 | 129 | 33,384 |
| 20 | 58 | 9,800 | 121 | 33,320 |
| 50 or 100 | 21 | 9,504 | 84 | 33,024 |

At five examples the rotating evaluation uses 2,020 simulated support designs and 6,060 PVT observations. At ten it uses 2,580 designs and 7,740 observations. The fixed holdout uses 1,390 and 1,320 designs respectively. There are no new SPICE runs, pilot observations, device characterizations or parameter updates on the targets. All methods reuse the same 1,440 independent device measurements.

## Normalization

The [TabPFN paper](https://www.nature.com/articles/s41586-024-08328-6) motivates regression from examples. For the numerical inputs we tested a variant of the [RealMLP robust scaling and smooth clipping procedure](https://arxiv.org/pdf/2407.04491#page=4). An empirical quantile map sends [out-of-range values to its fitted bounds](https://scikit-learn.org/stable/modules/generated/sklearn.preprocessing.QuantileTransformer.html). That can erase differences between unseen process lengths. We tested a smooth map with no fitted hard endpoints. For outputs, the [inverse hyperbolic sine](https://robjhyndman.com/hyndsight/transformations/) accepts signed measurements and zeros and compresses long tails. The support-dependent scale below is an Anakim experiment.

**Physical inputs.** Use the [existing coordinates and device bindings](plan.md#model-inputs-and-dimensions). These include log ratios for positive dimensions and components, a linear bias fraction, explicit presence flags, log drawn width and multiplicity, and five samples of asinh(ID / 1 pA) / 20 per bound MOS. Use the actual PVT and distinguish fins from nanometers.

**Robust input trial.** Using only the first 132 shuffled train designs in each selected source cell, fit a median and IQR / 1.349 per present continuous coordinate. Fall back to the population standard deviation for tied quartiles and to one for constant features. Include supply, temperature and log channel length. Deduplicate the eight-channel MOS vectors before estimating device statistics. Preserve category, polarity, fin, corner, presence and MOS flags. After standardization, map z to z / √(1 + (z / 4)²). Restore zeros in absent fields and padding. This calibration prefix is identical across data scales, and is refit independently in each fold.

**Selected target transform.** Divide the target by its [physical reference](plan.md#output-labels) to obtain x. Per episode, PVT and metric, compute s as the mean absolute x among finite support labels. Floor positive s at 10⁻¹² and use one if no support value is observed or all are zero. Use asinh(x / s), then the existing support mean and population standard deviation with a 0.001 floor in quadrature. Learn the residual under masked smooth L1 loss. Undo standardization and multiply sinh of the transformed prediction by s and the physical reference. The [implementation](../src/anakim/training/normalization.py) sees no query statistics. The signed-log control uses sign(x) log(1 + |x|).

The table reports **validation** MAE ratios at 104,544 training designs, seed 20261221. The selection criterion was the geometric mean of the graph model's five- and ten-example ratios. Only the transform varied. The two single-input-group checks were run after selecting the common transform.

| Mode | Inputs | Targets | Graph at 5 | Graph at 10 | Graph combined |
|---|---|---|---:|---:|---:|
| `signed_log` | Physical | Signed log | 0.6353 | 0.4282 | 0.5216 |
| `robust` | Robust design and PDK | Signed log | 0.6326 | 0.4332 | 0.5235 |
| `asinh` | Physical | Support asinh | 0.5410 | 0.3358 | **0.4262** |
| `adaptive` | Robust design and PDK | Support asinh | **0.5314** | 0.3423 | 0.4265 |
| `design` | Robust global sizing only | Support asinh | 0.5364 | 0.3412 | 0.4278 |
| `pdk` | Robust PVT and bound MOS inputs only | Support asinh | 0.5355 | 0.3422 | 0.4281 |

The combined 0.0003 difference between the two leading graph settings is too small to claim an input-scaling winner. Keep the simpler physical inputs for all comparisons. With those inputs, replacing signed log with support asinh also reduced the combined validation ratios for scratch PFN (0.5574 to 0.4600), TabPFN initialization (0.6442 to 0.5176) and tokens (0.8980 to 0.7124). The zero-shot scale has no support information. Improvements at nonzero support need not carry over to zero shots.

## Matching the models

The [paired trainer](../src/anakim/training/paired.py) measures parameters with gradients enabled before training. The largest spread within any shared capacity tier is 2.41%. Each column uses the same source design IDs, PVT rows, ordered training episodes, number of updates, support prefixes and queries. Parameter matching does not equalize training FLOPs or wall time.

| Model | Small | Medium | Large |
|---|---:|---:|---:|
| Graph + Transformer | 1,271,756 | 2,440,200 | 7,088,156 |
| Token Transformer | 1,241,829 | 2,462,013 | 7,190,605 |
| Scratch PFN | 1,247,640 | 2,427,288 | 7,145,880 |
| TabPFN v2 initialization | 1,247,640 | 2,427,288 | 7,145,880 |

- Graph and token models have four Transformer blocks with four heads. Their widths are 172/240/412 and 172/244/420, respectively. Three additional graph fits at widths 208, 292 and 336 test curvature. Those points have no cross-model ranking.
- Both PFNs use the [same circuit adapters and joint readout](../src/anakim/models/tabular.py), width 192, six heads and 2, 4 or 12 feature-and-item attention blocks. Scratch PFN initializes all parameters randomly. The other arm loads the first 2, first 4 or all 12 encoder blocks from the checksum-pinned v2 regression checkpoint. All layers are trainable on circuit episodes. At a given seed and depth both PFNs start with identical random adapters.
- **External training is a separate resource.** The initialized arm has previous synthetic pretraining outside Anakim. Matching circuit pretraining cannot equalize this prior exposure. Use the three random initializations to compare training from scratch. The historical [frozen single-output TabPFN estimator](performance.md#phase-2-controls) has no trainable circuit parameters. It is outside this comparison.

Each fit runs 9,600 AdamW updates of 24 tasks, 32 queries per task and a repeating support cycle of 0, 5, 10, 20, 50 and 100. Use 480 warm-up steps, a peak learning rate of 0.0002, cosine decay to 0.00001 and gradient norm clipping at one. The earlier study used 4,800 updates, batch 96 and peak 0.0008. These experiments have different task counts. The new schedule draws 230,400 episodes and 14,476,800 design–PVT rows including repeats. At full size this averages 7.13 visits per available row. Episodes balance cells and conditions, so smaller cells repeat more often. There is no conventional full-pass epoch. Use the final checkpoint throughout.

## Scaling the data

Test MAE ratios at **ten examples**, fixed holdout, small matched tier, seed 20261221. Lower is better. Each cap applies independently to each topology–source-process cell. Cells with fewer designs contribute all their train designs. Each row contains all 63 source topologies and four source kits.

| Cap | Phase 1 | Phase 5 | Total designs | Graph | Scratch PFN | TabPFN init. | Tokens |
|---:|---:|---:|---:|---:|---:|---:|---:|
| 132 | 17,952 | 15,312 | 33,264 | 0.342 | 0.386 | 0.438 | 0.618 |
| 264 | 31,152 | 25,872 | 57,024 | 0.343 | 0.385 | 0.416 | 0.626 |
| 528 | 57,552 | 46,992 | 104,544 | 0.340 | 0.379 | 0.428 | 0.621 |
| 1,056 | 110,352 | 89,232 | 199,584 | 0.337 | 0.381 | 0.430 | 0.630 |
| 2,112 | 215,952 | 173,712 | 389,664 | 0.342 | 0.380 | 0.433 | 0.620 |
| All | 369,952 | 307,136 | 677,088 | 0.337 | 0.387 | 0.447 | 0.623 |

Fit E(N) = A (N / N₀)⁻ᵅ in log space to the first five **validation** points. Reserve the sixth for forecasting. At ten examples the validation exponents were 0.0024 for graph, 0.0047 for scratch, 0.0088 for TabPFN initialization and −0.0023 for tokens. Their log-fit R² values ranged from 0.044 to 0.405. Repeating the fifth score beat the power law for both PFNs. Both forecasts were close for the graph and token models. These curves do not justify extrapolating a large accuracy gain from additional designs on the same schematics.

The first-seed graph test change between endpoints was −1.28% at ten examples. Resampling the 21 eligible categories 5,000 times gave a 95% percentile interval from −3.37% to +0.70%. The [paired estimates](performance/paired-changes.csv) keep both PDKs and both scales together within each resampled category. They describe sensitivity to the category mix. They exclude uncertainty from training, support selection and new silicon processes.

### How stable were the changes?

Each entry gives the ten-example test MAE ratio for seeds 20261221 and 20261222, in that order. The first two columns change only data coverage. The last two change only the parameter tier. Seed changes affect both initialization and episode order. The support draw stays fixed.

| Model | 33,264 designs, small | 677,088 designs, small | 677,088 designs, medium |
|---|---:|---:|---:|
| Graph + Transformer | 0.342 / 0.356 | 0.337 / 0.350 | 0.315 / 0.315 |
| Scratch PFN | 0.386 / 0.366 | 0.387 / 0.368 | 0.340 / 0.331 |
| TabPFN v2 initialization | 0.438 / 0.393 | 0.447 / 0.383 | 0.418 / 0.428 |
| Token Transformer | 0.618 / 0.607 | 0.623 / 0.575 | 0.656 / 0.566 |

Increasing data reduced the graph ratio by 1.28% and 1.75% in the two runs. Both scratch PFN changes were below 0.5% in magnitude. For tokens and TabPFN initialization the direction reversed across seeds. Increasing capacity from small to medium helped graph and scratch PFN in both runs. Two seeds are insufficient to estimate a population variance reliably.

![Test error, MAPE and R² with five support designs](performance/paired-5.svg)

## Scaling the graph model

All six sizes use all 677,088 designs. The following are validation and test MAE ratios and medians of the ten-example test metrics. The five- and ten-example columns cover different populations.

| Trainable parameters | Five, val. | Five, test | Ten, val. | Ten, test | Ten, median MAPE | Ten, median R² |
|---:|---:|---:|---:|---:|---:|---:|
| 1,271,756 | 0.5340 | 0.5366 | 0.3346 | 0.3372 | 51.98% | 0.063 |
| 1,843,112 | 0.5298 | 0.5292 | 0.3320 | 0.3327 | 53.23% | 0.073 |
| 2,440,200 | 0.5169 | 0.5167 | 0.3152 | 0.3146 | 49.52% | 0.142 |
| 3,589,556 | 0.5041 | 0.5024 | 0.3094 | 0.3068 | 51.51% | 0.095 |
| 4,735,272 | 0.5087 | 0.5061 | 0.2930 | 0.2958 | 48.92% | 0.123 |
| 7,088,156 | 0.5016 | 0.5036 | 0.2877 | 0.2867 | 52.40% | 0.072 |

At ten examples, 18 of 21 categories improved from the smallest to the largest graph model. The test error decreased by 14.98% with a category bootstrap interval of 10.65% to 18.98% improvement. The five smaller validation errors gave α = 0.101 and log-fit R² = 0.928. The 7.09M forecast of 0.2849 missed the observed 0.2877 by 0.96%, compared with 1.84% for repeating the 4.74M score. This is one forecast on one support draw. The five-example curve was less consistent and the 7.09M model did not improve median percentage error. The [full curves](performance/paired-curves.csv) report each kit, split, seed and support budget, including zero-shot.

## Reading physical errors

Score each named metric separately by topology, kit and split after inversion into physical units. Pool valid observations over the three PVTs, counting design spreads only on 25 °C rows. Also report the worst per-PVT MAE. Do not mix seconds and volts in one absolute error.

- **MAE** is the mean absolute prediction error, including measured zeros.
- **MAPE** is 100 times the mean of |prediction − observation| / |observation| over nonzero observations. The table gives the exact denominator count as `mape_n`. Keep small nonzero values without clipping. The [near-zero sensitivity](https://scikit-learn.org/stable/modules/generated/sklearn.metrics.mean_absolute_percentage_error.html) matters here. The ASAP7 `shunt_trim` test includes a nonzero reference span of about 1.07 × 10⁻²⁶ V. For the small graph model at five examples this drives pooled rotating MAPE to 1.80 × 10²²%. Use the reported per-metric MAPEs alongside the median, with particular care for dB and signed offsets.
- **R²** is 1 − SSE / SST against the query mean for that topology, PDK and metric. Keep negative scores and [leave R² undefined](https://scikit-learn.org/stable/modules/generated/sklearn.metrics.r2_score.html) when the measured target is constant or fewer than two values are available. Query statistics are used only for scoring. A negative R² means higher squared error than the query-mean reference. This differs from the validation power law's log-fit R².
- **Cross-metric summaries** report median MAPE and median R² across defined topology–PDK–metric triples. The [curves](performance/paired-curves.csv) also give count-weighted pooled MAPE. For the MAE ratio, divide each triple's MAE by the error of a PVT-specific support mean, using five designs at budgets 0 and 5, and ten at larger budgets. Average log ratios within topologies, across topologies within categories, and across categories and kits, then exponentiate. Compare only fully covered positive errors with positive references on the common set across configurations sharing a reference. Keep all available values in the [physical table](performance/paired-metrics.csv.gz). The log summaries and medians differ in weighting and coverage.

At five examples on all 202 topologies there are 6,606 triples. Of these, 6,418 enter the MAE ratio and 6,426 have a defined R². Of 1,343,094 measured values, 1,333,733 enter MAPE. At ten examples on the fixed population, 2,167 of 2,300 triples enter the ratio, 2,161 have a defined R² and 377,868 of 380,544 measurements enter MAPE.

Here are examples for the **7.09M graph model, ten support designs, fixed test**. They illustrate the range of physical outcomes behind the same aggregate score.

| Topology and metric | PDK | Observed | MAE | MAPE | R² |
|---|---|---:|---:|---:|---:|
| Cascode reference, reference voltage | ASAP7 | 1,536 | 33.31 mV | 7.59% | 0.902 |
| Cascode reference, reference voltage | FreePDK3 | 1,536 | 10.64 mV | 2.04% | 0.992 |
| Equalized latch, decision margin | ASAP7 | 1,536 | 34.81 mV | 16.52% | 0.955 |
| Equalized latch, decision margin | FreePDK3 | 1,536 | 46.80 mV | 26.02% | 0.920 |
| Four-stage delay, rising output | ASAP7 | 1,433 | 0.256 ns | 30.67% | 0.960 |
| Four-stage delay, rising output | FreePDK3 | 1,378 | 0.414 ns | 26.32% | 0.827 |
| NMOS pass, load regulation | FreePDK3 | 1,536 | 39.83 mV | 129.58% | −0.368 |

The compressed table has 1,028,876 rows, including undefined targets, repeated seeds and separate fits. The `depth` field indexes the matched tier by PFN block count. The graph and token models use four blocks throughout. The `cap` field is the per-cell design limit, with zero denoting all available designs. For example, read the underlying SI-unit results for the two delay rows above with pandas.

```python
import pandas as pd

data = pd.read_csv("docs/performance/paired-metrics.csv.gz")
delay = data.query(
    "population == 'fixed' and method == 'graph' and mode == 'asinh' and "
    "depth == 12 and cap == 0 and support == 10 and seed == 20261221 and "
    "topology == 'delay_four' and metric == 'tplh_s'"
)
print(delay[["pdk", "unit", "scored", "mae", "mape_n", "mape", "r2"]])
```

## Reproduction and resume

Install the [training and TabPFN dependencies](../pyproject.toml) and supply the pinned `tabpfn-v2-regressor.ckpt`. The measured environment used Python 3.10, PyTorch 2.6.0+cu124, NumPy 2.2.6, pandas 2.3.3, SciPy 1.15.3, scikit-learn 1.6.1 and TabPFN 2.2.1. The NumPy and SciPy versions differ from the training extras. Three shared RTX 4090s ran independent fits. Commands below serialize them. The [fit table](performance/paired-fits.csv) records actual train and evaluation times, counts, episode digests and checkpoint hashes. Wall time includes overlapping work on shared devices.

```sh
export TABPFN_DISABLE_TELEMETRY=1 OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1
python3 scripts/datasets.py --audit-training runs/paired-audit.csv
cmp docs/training-audit.csv runs/paired-audit.csv
python3 -m unittest discover -s tests

paired_fit() {
    python3 scripts/paired_performance.py --run-id paired27 --device cuda "$@"
}
paired_fit --methods graph tokens scratch tabpfn_init --caps 528 \
    --modes signed_log robust asinh adaptive
paired_fit --methods graph --caps 528 --modes design pdk
paired_fit --methods graph tokens scratch tabpfn_init --modes asinh --sweep \
    --caps 132 264 1056 2112 0 --depths 2 4 12 --folds -1 0 1 2 --seeds 20261221 20261222
paired_fit --methods graph --modes asinh --depths 3 6 8
paired_fit --methods graph tokens scratch tabpfn_init --modes asinh --caps 132 --seeds 20261222
paired_fit --methods graph tokens scratch tabpfn_init --modes asinh --depths 4 --seeds 20261222
python3 scripts/report_paired.py --run-id paired27 --export docs/performance
```

Use the same run ID and arguments to resume. Each directory below `runs/experiments/paired27/` contains `contract.json`, `resume.pt`, `scores.csv.gz` and `result.json`. Every 600 steps and at completion the trainer atomically replaces the checkpoint. It contains weights, AdamW state, step, loss history, CPU and CUDA RNG states, normalization settings and the data contract. Recompute the learning rate from the step and seek directly into the deterministic episode plan. The trainer rejects a changed contract and verifies checksums before skipping completed fits. A crash can lose up to one checkpoint interval. Checkpoints are local execution evidence.

The [offline tests](../tests/test_paired.py) cover support-only transforms, masks, metric edge cases, holdouts, capacity matching, nested design selection, matched episode ordering, validation-only forecasts and interrupted training. All 73 fits reached 9,600 updates and sampled all their selected source designs at all three conditions. There were no empty query tasks. Summed training and evaluation times were 4,361.3 and 252.9 seconds respectively. The [evaluation](../src/anakim/evaluation/paired.py) perturbed hidden outcomes and flipped their finite-value masks across all three PVTs. All 60,744 task–budget checks returned identical predictions for both perturbations. The CPU and CUDA graph fixtures resumed with bit-identical final weights.

Training seed 20261221 covers the sweeps. Seed 20261222 repeats the smallest and largest data pools at the small tier and the largest pool at the medium tier. The largest model tier and the rotating folds have one training seed. All comparisons use one support draw. Only three operating conditions are measured and [transient sensitivity](measurements.md#numerical-checks) remains a limitation.
