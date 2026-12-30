# Transfer after adding 7,011 switch designs

**At 100 supports per cell, cross-technology gained one test pass, from 13 to 14 of 40. Cross-topology stayed at 11 of 40.** Both median percentage errors fell. The [25% strict design minimum](pretraining.md) is met, but neither predictor meets the goal of 40 passes. One seed and a changed training order limit what we can attribute to the new designs.

[Latest results](full-transfer.md) · [Earlier results](foundations.md) · [Updated scores](performance/strict_transfer/curves.csv) · [Per-metric errors](performance/strict_transfer/metrics.csv.gz) · [By category and process](performance/strict_transfer/categories.csv) · [Checkpoint hashes](performance/strict_transfer/evaluation.json)

## What changed at 100 supports?

Each comparison passes when MAPE is at most 10% and R² is at least 0.9 on the same output and process. The only test comparison to change pass status was **ASAP7 LDO supply power** in cross-technology. Its R² rose from 0.8871 to 0.9032 and MAPE fell from 4.41% to 4.15%. Five category–metric pairs now pass on both kits for technology transfer and two for topology transfer.

| Study | Test passes before → now | Median MAPE | Median R² | Relative MAE | Validation passes |
|---|---:|---:|---:|---:|---:|
| Cross-technology | 13 → 14 | 19.71% → 19.19% | 0.942 → 0.943 | 0.1215 → 0.1225 | 12 → 14 |
| Cross-topology | 11 → 11 | 30.46% → 26.89% | 0.836 → 0.862 | 0.1669 → 0.1680 | 11 → 9 |

The [previous scores](performance/foundations/curves.csv) use the same queries, masks and reference measurements. Test MAPE fell on 22 of 40 technology comparisons and 19 of 40 topology comparisons. R² improved on 26 and 16 respectively. [Relative MAE](plan.md#evaluation-and-scaling) compares absolute error with the support mean. It rose slightly on both tasks. The changes were uneven across outputs.

Pooled MAPE reached 1.83 × 10²²% for technology and 3.88 × 10²²% for topology. Very small nonzero [ASAP7 bandgap references](precision.md#numerical-sensitivity) dominate the pooled scores. On that output the physical MAEs were 16.40 mV and 77.58 mV respectively. We excluded only exact zeros from MAPE and retained them for MAE and R².

## Frozen test results

| Supports per cell | Technology passes | Median MAPE | Median R² | Topology passes | Median MAPE | Median R² |
|---:|---:|---:|---:|---:|---:|---:|
| 0 | 0 | 264.98% | 0.077 | 0 | 228.72% | −0.389 |
| 5 | 2 | 79.95% | 0.502 | 2 | 132.07% | 0.097 |
| 10 | 3 | 55.26% | 0.768 | 3 | 78.79% | 0.464 |
| 20 | 4 | 31.44% | 0.854 | 3 | 47.18% | 0.692 |
| 50 | 8 | 24.89% | 0.908 | 7 | 32.54% | 0.826 |
| 100 | 14 | 19.19% | 0.943 | 11 | 26.89% | 0.862 |

At 100 supports, technology transfer passed 8 of 20 on ASAP7 and 6 of 20 on FreePDK3. Topology transfer passed 5 and 6 respectively. The [separate baselines](performance/strict_transfer/controls.csv) use the same support and query IDs. We verified and reused the earlier scores of 4/40 for fixed-topology TabPFN, 3/40 for Gaussian processes, 2/40 for trees and 0/40 for the support mean.

## Checks and reproduction

- The [new training cells](performance/pretraining/switches.csv) contain two samplers and a multiplexer on ICsprout55. The earlier training IDs matched in all 7,771 technology and 8,189 topology cells. The updated fits share identical design IDs in 7,754 cells. No test cell supplied training designs.
- Both fits used the [same architecture and recipe](pretraining.md#pretraining) from random initialization with seed 20261221, 48,000 updates and 1,152,000 tasks. Each [schedule](https://github.com/ShenShan123/Anakim/blob/19ddc9e/docs/performance/pretraining/sampling.csv) visited every training design at all three points. Three topology tasks lacked a valid sampled query target and contributed no loss. All technology tasks had a valid target.
- All 32,768 [reserved designs](plan.md#holdout-designs-for-both-tests), including support ranks, were unchanged. Both models scored 51,498 measured values over the same 3,696 test designs. MAPE uses 50,594 nonzero values. The 2,694 missing values remained masked. All 96 checks of hidden query outcomes and masks passed.
- The [fit records](performance/strict_transfer/fits.csv) give 247.1 and 246.3 seconds of training on RTX 4090 GPUs, excluding data preparation. Frozen evaluation took 2.0 and 1.7 seconds. The [simulation costs](pretraining.md#switch-verification) are separate. At 100 supports the target budget stays at 800 designs and 2,400 observations.

Use the [audit and training commands at the original commit](https://github.com/ShenShan123/Anakim/blob/19ddc9e/docs/pretraining.md#verification) for this earlier study. The exported weights are local to `runs/strict-transfer/report/`. This comparison used frozen models throughout. The joint control, deployment and fine-tuning results remain separate.
