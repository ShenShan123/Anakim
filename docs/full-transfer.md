# Transfer after balancing ICsprout55

**At 100 supports per cell, cross-technology fell from 14 to 13 test passes out of 40. Cross-topology stayed at 11.** Median R² improved slightly in both studies, while median percentage error increased. Reaching the [10% full performance minimum](pretraining.md) in every circuit category did not improve the predictors’ pass counts at this budget. Both remain below the goal of 40 passes.

[Previous results](strict-transfer.md) · [Scores by budget](performance/full_transfer/curves.csv) · [Per-metric scores](performance/full_transfer/metrics.csv.gz) · [By category and process](performance/full_transfer/categories.csv) · [Checkpoint hashes](performance/full_transfer/evaluation.json)

## Test results at 100 supports

Each comparison requires MAPE ≤10% and R² ≥0.9 together on one metric and process. The tables compare the [previous fits](performance/strict_transfer/curves.csv) with the new fits. The only change in pass status was **ASAP7 LDO supply power** in cross-technology. Its R² fell from 0.9032 to 0.8874. MAPE rose from 4.15% to 4.57%.

| Study | Test passes | Median MAPE | Median R² | Relative MAE | Validation passes |
|---|---:|---:|---:|---:|---:|
| Cross-technology | 14 → 13 | 19.19% → 22.74% | 0.943 → 0.946 | 0.1225 → 0.1226 | 14 → 14 |
| Cross-topology | 11 → 11 | 26.89% → 32.02% | 0.862 → 0.871 | 0.1680 → 0.1657 | 9 → 12 |

Cross-technology passed 7 of 20 tests on ASAP7 and 6 on FreePDK3. Four metrics passed on both kits. Cross-topology passed 5 on ASAP7 and 6 on FreePDK3, including two metrics on both. MAPE fell on 17 of 40 technology comparisons and 22 of 40 topology comparisons. R² improved on 13 and 25 respectively. [Relative MAE](plan.md#evaluation-and-scaling) compares absolute error with the support mean. All 40 comparisons had a usable reference at this budget.

### Absolute error on the first metric in each category

The table gives test MAE in physical units. Lower is better. For example, the cross-topology model reduced bandgap reference error on both processes, even though neither comparison passed.

| Study | Process | OTA transconductance (µS) | Op-amp step gain | Bandgap reference (mV) | LDO load regulation (mV) |
|---|---|---:|---:|---:|---:|
| Cross-technology | ASAP7 | 1.837 → 1.759 | 0.169 → 0.175 | 16.4 → 14.41 | 13.79 → 15.03 |
| Cross-technology | FreePDK3 | 0.9254 → 0.8732 | 0.05346 → 0.05995 | 12.91 → 14.43 | 13.01 → 16.1 |
| Cross-topology | ASAP7 | 5.085 → 4.164 | 0.1736 → 0.1731 | 77.58 → 51.09 | 17.63 → 15.88 |
| Cross-topology | FreePDK3 | 1.526 → 1.763 | 0.05418 → 0.05415 | 84.36 → 55.24 | 13.94 → 14.59 |

Pooled MAPE was 1.63 × 10²²% for technology transfer and 3.63 × 10²²% for topology transfer. [Very small nonzero ASAP7 bandgap references](precision.md#numerical-sensitivity) dominate both pooled errors. The scores retain those readings.

## Frozen results by support budget

| Supports per cell | Technology passes | Median MAPE | Median R² | Topology passes | Median MAPE | Median R² |
|---:|---:|---:|---:|---:|---:|---:|
| 0 | 0 | 250.94% | 0.032 | 0 | 284.30% | −0.345 |
| 5 | 1 | 74.53% | 0.503 | 3 | 103.00% | 0.176 |
| 10 | 3 | 57.90% | 0.696 | 3 | 78.64% | 0.489 |
| 20 | 5 | 36.10% | 0.821 | 5 | 47.85% | 0.699 |
| 50 | 9 | 27.06% | 0.902 | 7 | 32.66% | 0.833 |
| 100 | 13 | 22.74% | 0.946 | 11 | 32.02% | 0.871 |

At 100 supports, [fixed-topology TabPFN](performance/full_transfer/controls.csv) passed 4 of 40, Gaussian processes passed 3, trees passed 2 and the support mean passed none. These are the previously measured baselines. We verified the original support and query IDs, scores and reference populations before reusing them.

## What changed in pretraining?

[201,797 new training designs](balance55.md) on ICsprout55 entered both studies. They cover 60 circuits in 23 categories, including three new regulators. The [full performance check](performance-limits.md) measures dataset quality. It never removes a regression example. We kept all valid readings from circuits that missed a limit. The single seed and changed sampling order limit how much of any change we can attribute to design quality.

- Cross-technology used 1,214,292 designs on five source processes. Cross-topology used 1,586,044 designs on seven processes. Both used the same 1,159,292 designs in the 7,797 cells common to both. Each pool gained 43 new cells and 17 existing cells gained more training designs.
- The models share the [architecture](architecture.md) and [training recipe](pretraining.md#pretraining). We initialized each independently from scratch with seed 20261221. Each ran for 48,000 updates with 24 tasks per update and 4,776,209 parameters. The [schedules](performance/pretraining/sampling.csv) visit every training design at all three points. We kept the support order, masks and evaluation code fixed.
- The [32,768 reserved designs](plan.md#holdout-designs-for-both-tests) include the same 3,696 tests and 1,848 validation designs. At 100 supports per cell both models use 800 measured designs and 2,400 observations. Each model scores 51,498 test values and leaves 2,694 missing values masked. MAPE uses 50,594 nonzero values. MAE and R² retain measured zeros.
- All 96 hidden-query checks passed. Changing the hidden measurements and masks left predictions unchanged. One technology task and three topology tasks lacked valid training targets and contributed no loss.
- [Training](performance/full_transfer/fits.csv) took 246.6 and 249.7 seconds respectively on an RTX 4090, excluding data preparation. Frozen evaluation took 2.1 and 1.8 seconds respectively.

Use the [verification and training commands](pretraining.md#verification) and [inference example](architecture.md#use-the-frozen-checkpoint). Exported weights stay local in `runs/full-transfer/report/`. The [simulation costs](balance55.md#verification-and-reproduction) are separate. No joint control, fine-tuning or deployment checkpoint contributed to these predictions.
