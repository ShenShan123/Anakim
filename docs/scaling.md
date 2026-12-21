# Scaling within familiar circuit classes

**Scaling helped under specific conditions.** With 4,800 updates, increasing model size from 185k to 4.25M parameters reduced ten-example current error on new processes from 8.19 to 6.99 µA on real PDKs and from 4.77 to 3.74 µA on predictive PDKs. With fixed estimated training compute, the largest model received only 852 updates and lost that advantage. Increasing the number of designs per schematic gave little benefit for this task.

**Where to invest next.** Prioritize more source schematics within each class over denser simulation of the same schematics. At a budget near 138 TFLOP per fit, the 185k–399k models were competitive. For a larger model, budget additional training steps and verify held-out circuit performance before scaling further. These curves do not establish a universal law.

![Validation error for real and predictive PDKs across dataset size, network size at fixed updates and network size at matched compute](assets/scaling.svg)

**Reading the results.** Tables show real / predictive process MAE in µA at ten support designs. See [all budgets and metrics](phase1-scaling-curves.csv), [held-out forecasts](phase1-scaling-forecasts.csv) and [run-level evidence](phase1-scaling-fits.csv). The 114 fits took 2,159.6 summed training seconds plus 53.5 validation seconds on shared RTX 5090s. Jobs overlapped. All fits sampled every eligible training design at least once.

## Experimental design

We varied the number of distinct source designs and Transformer width separately, then varied schematic coverage at a fixed design count. The [revised pretraining method](pretraining.md) stayed fixed. The main measure is validation supply-current mean absolute error (MAE) in µA. We compare the same ten support designs per target across scales and also score 0, 5, 20, 50 and 100. Each support design costs three circuit observations. Known cells use zero support because their training designs can already occur in pretraining.

These validation curves use **two excluded processes per fit**. They answer a different question from the [single-process test comparisons](pretraining.md#matched-results). The three excluded pairs are SKY130 with ASAP7, GF180MCU with FreePDK3, and IHP SG13G2 with FreePDK45. The ten newer schematics are excluded on every process. This leaves the original 20 schematics on four processes for training. Each source and target population contains all five circuit classes.

| Validation group | Schematics | Processes | Cells per fit | Validation designs per fit |
|---|---|---|---:|---:|
| Known | Original 20 | Source four | 80 | 9,680 |
| New process | Original 20 | Excluded pair | 40 | 4,840 |
| New schematic | New ten | Source four | 40 | 10,240 |
| Both new | New ten | Excluded pair | 20 | 5,120 |

Each main configuration runs six times across three process splits and seeds 20261221 and 20261222. Runs with the same seed share initialization at the same width and use paired episode draws across widths. We average conditions within a cell, cells within a process pool, then six fit means. The standard deviation describes variation across those fits. Folds share source data and some validation designs. The six means are correlated. No validation or test label is available to the predictor. Every curve uses the final checkpoint, with no selection by validation error.

### Data density

The 697,508-parameter network uses 4,800 updates. Within every source cell the training order is a seeded permutation independent of outcome. Larger datasets extend each smaller prefix. The first five levels use 144, 288, 576, 1,152 and 2,304 designs per cell. The sixth uses all training designs. We count a design once across its three PVTs. The table reports **real / predictive** current MAE in µA.

| Distinct designs | New process | New schematic | Both new |
|---:|---:|---:|---:|
| 11,520 | 7.53 / 4.31 | 11.04 / 6.48 | 11.70 / 8.03 |
| 23,040 | 7.38 / 4.34 | 10.51 / 6.54 | 11.77 / 7.66 |
| 46,080 | 7.47 / 4.30 | 10.24 / 6.33 | 11.27 / 7.11 |
| 92,160 | 7.50 / 4.33 | 10.40 / 6.17 | 11.31 / 7.45 |
| 184,320 | 7.49 / 4.44 | 10.41 / 6.16 | 11.12 / 7.02 |
| 298,640 | 7.39 / 4.34 | 10.29 / 6.16 | 11.50 / 6.86 |

### Schematic diversity

These fits use **46,080 designs** and the same 4,800 updates at width 128. For each seed we select nested sets of one through four original schematics per class. All four source processes remain represented. We use only the ten new schematics for scoring so every comparison has identical targets.

| Training schematics | Designs per source cell | New schematic | Both new |
|---:|---:|---:|---:|
| 5 | 2,304 | 12.71 / 7.62 | 13.79 / 7.84 |
| 10 | 1,152 | 11.59 / 6.25 | 13.44 / 7.65 |
| 15 | 768 | 11.18 / 6.12 | 12.07 / 7.80 |
| 20 | 576 | 10.24 / 6.33 | 11.27 / 7.11 |

The improvement from five to 20 source schematics held for each seed in both pools. Intermediate changes were uneven. This comparison samples two schematic orderings and cannot separate every individual topology's contribution.

### Model width and compute

All width comparisons use 298,640 eligible designs. The 8,352-parameter graph encoder and four decoder layers stay fixed. Each update samples 96 tasks with 32 distinct queries each. Support sizes rotate through the six budgets. Holding updates at 4,800 fixes exposure at 14,745,600 query appearances. The compute control changes the number of updates in multiples of six to match the width-128 training estimate to within 0.5%.

We estimate six floating-point operations per multiply-accumulate for forward and backward combined. The [estimator](../src/anakim/training/scaling.py) counts dense attention and the main decoder, device, input and readout projections, averaging the six sequence lengths. It omits the small static graph pass, elementwise operations and optimizer overhead. These are approximate arithmetic budgets. GPU time varies with kernel efficiency and concurrent workloads.

| Parameters | Width | TFLOP at 4,800 updates | New process, 4,800 updates | New schematic, 4,800 updates | Both new, 4,800 updates | Updates at ≈138 TFLOP | New process, ≈138 TFLOP |
|---:|---:|---:|---:|---:|---:|---:|---:|
| 184,996 | 64 | 42.3 | 8.19 / 4.77 | 11.95 / 6.64 | 12.13 / 6.81 | 15,666 | 7.28 / 4.14 |
| 399,268 | 96 | 82.9 | 7.80 / 4.54 | 10.75 / 6.09 | 11.61 / 6.76 | 7,998 | 7.39 / 4.13 |
| 697,508 | 128 | 138.0 | 7.39 / 4.34 | 10.29 / 6.16 | 11.50 / 6.86 | 4,800 | 7.39 / 4.34 |
| 1,545,892 | 192 | 292.1 | 7.33 / 4.12 | 10.27 / 6.38 | 11.14 / 7.62 | 2,268 | 7.89 / 4.91 |
| 2,730,148 | 256 | 504.5 | 7.22 / 3.79 | 10.65 / 6.03 | 10.79 / 7.36 | 1,314 | 8.65 / 5.27 |
| 4,250,276 | 320 | 775.3 | 6.99 / 3.74 | 10.13 / 6.60 | 11.36 / 8.58 | 852 | 9.27 / 6.16 |

The largest fixed-update fit used 18.3 times the estimated compute of the smallest. Its predictive joint error was especially sensitive to the FreePDK3 push-pull op-amp, with 121.34 and 85.54 µA MAE in the two seeds. Those errors remain in the averages. The dataset and width sweeps share the 697,508-parameter full-data reference. They do not measure every combination of model size and dataset size.

## How we test a scaling law

For each process pool, transfer task and support budget we fit the mean validation current error over the **first five** scales. We reserve the sixth, largest scale to test the forecast. We do this separately for training designs at fixed model size, parameters at fixed updates and parameters at fixed estimated compute. We use the four-point diversity control descriptively.

- The simple model is `E(x) = A (x/x_min)^(-α)` with least squares on log error versus log scale. A positive α means error decreases. A negative α means it increases.
- The alternative is `E(x) = C + A (x/x_min)^(-α)` with nonnegative coefficients, fitted by nonlinear least squares on log error. Five observations give little information about an irreducible floor.
- The reference forecast copies the fifth error. We compare absolute percentage error (APE) at the sixth scale. The [forecast table](phase1-scaling-forecasts.csv) includes the observed and predicted MAEs in amperes, in-sample log R² and the smallest and largest slopes from the six individual fits. APE fields are fractions. The sign and magnitude of the slope, its consistency across fits and its ability to improve out-of-sample predictions all matter.

### Measured exponents

The clearest result is for **new processes at ten examples and fixed updates**. With N parameters, the fitted MAE in µA is `8.082 × (N / 184996)^−0.0467` for real processes and `4.817 × (N / 184996)^−0.0822` for predictive processes. Within this range the fits imply around 3.2% and 5.5% lower error per doubling. All six individual exponents were positive in each pool. Their ranges were 0.021–0.076 and 0.032–0.165.

| New-process sweep | α | Log R² on first five points | Forecast at largest scale (µA) | Measured (µA) | Forecast APE | Previous-scale APE |
|---|---:|---:|---:|---:|---:|---:|
| Training designs | −0.0008 / −0.0079 | 0.012 / 0.477 | 7.483 / 4.409 | 7.387 / 4.339 | 1.30% / 1.62% | 1.37% / 2.33% |
| Parameters, fixed updates | 0.0467 / 0.0822 | 0.898 / 0.973 | 6.981 / 3.723 | 6.994 / 3.745 | 0.19% / 0.59% | 3.19% / 1.17% |
| Parameters, fixed compute | −0.0606 / −0.0969 | 0.806 / 0.895 | 8.567 / 5.375 | 9.273 / 6.156 | 7.61% / 12.70% | 6.70% / 14.44% |

**Limits of the law.** Data exponents for new processes straddled zero across individual fits in both pools. At fixed compute every individual new-process exponent was negative. For the combined holdout, the fixed-update exponents were 0.041 / −0.041 with 6.4% / 11.4% forecast error. For new schematics alone they were 0.042 / 0.021 with 1.3% / 8.8% forecast error.

Across the 38 pool, task and budget combinations per sweep, the simple power law beat the previous-scale forecast in 17 cases for training designs, 22 for fixed-update width and 11 for fixed-compute width. Adding a floor produced median forecast errors of 1.53%, 2.60% and 15.66%, compared with 1.56%, 2.34% and 10.39% for the simple model. The benchmark supports only a local estimate for the stated task, schedule and range.

## Reproduction

Use the [training environment](transfer.md#reproduction) and fresh run IDs. Each pair can run on a separate GPU. The [runner](../scripts/scale_transfer.py) loads the three pinned Phase 1 releases and masks validation and test outcomes in the model's data tensors. It saves a checkpoint, training history, SHA-256 hashes and validation scores per fit in `runs/experiments/<run-id>/`. The [reporter](../scripts/report_scaling.py) checks the schedules, file hashes, partition sizes and validation keys.

```sh
for pair in 0 1 2; do
    python3 scripts/scale_transfer.py --run-id part3-scaling --pair "$pair"
    python3 scripts/scale_transfer.py --run-id part3-diversity --pair "$pair" --diversity
done
python3 scripts/report_scaling.py --run-id part3-scaling --diversity part3-diversity
```

[Training runs](phase1-scaling-fits.csv) · [Validation curves](phase1-scaling-curves.csv) · [Forecasts](phase1-scaling-forecasts.csv)

The curves include all regression outputs in original units and mean worst-PVT MAE. Functionality F1 is averaged over fits and appears on the current rows. `core` means real processes and `expansion` means predictive. `technology` holds out a process, `variants` holds out schematics, and `variants_technology` holds out both. Use `validation.csv` in the local scaling run for the individual split and seed means. The grid reuses earlier simulations with their [solver limitations](collections.md#phase-1-candidates). The validation pilots informed the revised recipe, so this exercise tests prediction across scale on the same benchmark. An independent dataset would be needed for broader claims.
