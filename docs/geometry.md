# Joint transfer with distance-based attention and shuffled metrics

The [next experiment](systems.md) adds short source episodes and scores final circuit outputs. This historical study includes the seven internal transmitter diagnostics. Use `--historical` to replay its paired fits.

**With 100 simulated designs per target cell, the frozen ensemble reached both test medians on each predictive kit for the first time on the rotating 84.** ASAP7 reached 5.94% MAPE and 0.976 R². FreePDK3 reached 9.29% and 0.960. Only **449 of 1,122 topology–metric pairs** met both thresholds on both kits. At five designs, the [expanded test](paired-targets.md) covers 220 topologies and every category. Its medians of 26.68% and 0.438 leave the broader goal open.

[Ensemble curves](performance/ensemble-curves.csv) · [Named errors](performance/ensemble-metrics.csv.gz) · [Single-model curves](performance/transfer-curves.csv) · [Single-model errors](performance/transfer-metrics.csv.gz) · [Matched local controls](performance/transfer-controls.csv) · [Fit records](performance/transfer-fits.csv)

## What changed at the same support budget

A cell is one topology and one process. We selected nested support prefixes by [kernel herding](accuracy.md#support-selection-and-local-baselines) using only the frozen train sizing coordinates. Each design supplies three PVT observations. The following rows all use the same 33,024 test designs in 68 topology clusters. Each entry gives the median MAPE in percent and median R² across 2,244 topology–process–metric triples. The pass count requires **MAPE ≤ 10% and R² ≥ 0.9 on the same triple**.

| Support per cell | Single control, seed 20261221 | Selected single model, seed 20261221 | Selected single model, seed 20261222 | Frozen ensemble | Ensemble passes |
|---:|---:|---:|---:|---:|---:|
| 0 | 113.01 / −0.507 | 114.87 / −0.618 | 112.38 / −0.403 | 106.93 / −0.401 | 7 |
| 5 | 28.26 / 0.707 | 25.28 / 0.688 | 24.56 / 0.684 | 23.78 / 0.724 | 370 |
| 10 | 17.96 / 0.879 | 14.75 / 0.879 | 14.89 / 0.874 | 14.11 / 0.890 | 728 |
| 20 | 15.23 / 0.919 | 11.72 / 0.919 | 11.91 / 0.919 | 10.81 / 0.929 | 884 |
| 50 | 12.67 / 0.942 | 9.25 / 0.950 | 9.23 / 0.952 | 8.17 / 0.959 | 1,035 |
| 100 | 11.84 / 0.948 | 8.22 / 0.961 | 8.48 / 0.961 | **7.39 / 0.968** | **1,094** |

The [prior study](accuracy.md) found 12.66% / 0.946 and 850 passes at 100. We refit the control with the current graph inputs. On the two training seeds its results were 11.84% / 0.948 and 12.50% / 0.947, with 855 and 846 passes. The selected single models raised those counts to 1,047 and 1,042. Their FreePDK3 median MAPEs were still 10.36% and 10.21%.

### Frozen ensemble

The ensemble was an exploratory follow-up after inspecting the single-model results. For each fold, use its two selected fits, never a model trained on another fold’s held-out circuits. Average predictions in transformed units before the inverse transform. Give the original metric order 75% weight. Divide the remaining 25% equally among eight [fixed permutations](performance/ensemble.json), restoring metric order after each pass. At zero support use only the original order. This costs 18 forward passes per supported prediction and two at zero support. Weights stay fixed. There are no additional simulated designs.

We selected the mix using validation passes at 20 and 100 on the common roster. Giving the shuffled orders 0%, 25%, 50% or 100% weight produced 1,964, 2,006, 1,992 and 1,717 combined passes respectively across the two budgets. The selected setting had the following process-specific results.

| K | Process | Validation MAPE / R² | Test MAPE / R² | Test passes |
|---:|---|---:|---:|---:|
| 50 | ASAP7 | 6.67% / 0.968 | 6.72% / 0.968 | 564 / 1,122 |
| 50 | FreePDK3 | 10.69% / 0.951 | 10.59% / 0.950 | 471 / 1,122 |
| 100 | ASAP7 | 5.80% / 0.976 | 5.94% / 0.976 | 592 / 1,122 |
| 100 | FreePDK3 | 9.52% / 0.963 | 9.29% / 0.960 | 502 / 1,122 |

For simultaneous process medians use 100, the first tested passing budget. This costs 16,800 designs and 50,400 support observations across 168 cells. The single-model option reaches the combined medians at 50 with one forward pass. The minimum between measured budgets is unknown. The previous and current studies share test designs, so independent confirmation is still needed.

## Model and selection

The [24,415,224-parameter model](../src/anakim/models/circuit.py) has one device–net GNN, four width-768 Transformer blocks, four heads and one linear readout with 24 slots. An additional device channel for magnetic coupling accounts for 192 more parameters than the previous control. Both arms of the current comparison have the same architecture and training budget.

1. **Distance in sizing space.** Center and scale each varying sizing coordinate on the support designs alone. Ignore support variances at or below 10⁻⁸. Compute the mean squared standardized distance to each support design. Subtract 0, 0.5, 2 or 8 times this distance from attention logits in the four heads. Keep self-attention unbiased and all other queries masked. The model still sees the original PVT, device curves and topology. Zero support bypasses the distance calculation.
2. **Metric order.** For 25% of supported training tasks apply one random permutation of all 24 slots to the entire task, including missing entries. This teaches the shared readout to use measured examples in positions that previously had no source labels. Keep the canonical order at zero support. No query values or masks enter the predictor.
3. **Target scale.** Use the [support-only asinh transform](paired-scaling.md#normalization) with 0.2 times the mean absolute support value per metric. Keep the 10⁻¹² floor and unit fallback for empty or all-zero support. This narrows the nearly linear region around zero. Training still uses masked standardized smooth L1. Scoring restores physical units without clipping.

### Validation experiment

The nine variants ran on the audited 202-topology roster before the new target rows were installed. Each used seed 20261221, 9,600 updates, 24 tasks per update and 32 queries per task. Test queries were excluded from these runs. The criterion was the sum of joint passes at K = 20 and 100 on the rotating 84. Each budget had 2,242 defined validation pairs of scores. The selected setting also led joint passes at K = 5 on the original 202.

| Distance bias | Shuffled training tasks with support | Asinh multiplier | K = 20 passes | K = 100 passes | K = 100 median MAPE / R² |
|---|---:|---:|---:|---:|---:|
| Off | 0% | 1 | 712 | 850 | 12.06% / 0.946 |
| Off | 0% | 0.05 | 758 | 849 | 12.43% / 0.917 |
| On | 0% | 1 | 752 | 904 | 11.86% / 0.954 |
| Off | 25% | 1 | 821 | 1,007 | 9.36% / 0.968 |
| On | 25% | 1 | 814 | 1,019 | 9.27% / 0.967 |
| On | 25% | 0.05 | 827 | 1,037 | 8.42% / 0.950 |
| **On** | **25%** | **0.2** | **865** | **1,048** | **8.19% / 0.963** |
| On | 100% | 1 | 689 | 989 | 9.89% / 0.963 |
| On | 100% | 0.2 | 764 | 1,056 | 8.29% / 0.960 |

Final fits used the [expanded releases](dataset.md) and both seeds. The original 202 retained their folds. All runs kept the same source IDs and episode order within a seed and fold. Each fold excludes its target clusters on all processes and both predictive kits on all clusters. The three fits use 450,432, 452,208 and 451,536 source designs on 42 schematics each. The source sets overlap. Repeated training with the same seed gave small numerical differences. Compare `stage=development` and `stage=evaluation` separately.

### Local controls

[TabPFN v2, a Matérn GP and the PVT-specific support mean](performance/transfer-local.csv.gz) used the identical prefixes and validation queries. At 100, on the 2,241 triples fully covered by all methods, the support mean reached 149.90% / −0.003, GP 13.84% / 0.930, local TabPFN 8.90% / 0.951 and the selected single graph model with the first seed 8.25% / 0.962. At 20, on 2,240 common triples, TabPFN reached 19.18% / 0.842 and the selected graph 11.62% / 0.927. The support mean lacked 13 measured values at 20 and two at 100. TabPFN emitted inverse-transform overflow warnings but scored all 654,514 measured values per budget. Its [4,488 local fits](performance/transfer-local.json) took 143.1 seconds for fitting and 487.4 for prediction.

## Limits on transfer

[All 220 test topologies](performance/transfer-coverage.csv) have 33,776 query designs, 101,328 PVT observations and 1,347,522 measured values. The [new categories](paired-targets.md) contribute 100 of the query designs. With five examples the new 18 alone reached 25.78% / 0.369 and 44 of 494 simultaneous passes for the first single-model seed. Many categories have only two test designs per kit. Extra PVTs do not substitute for new geometries.

| Support | Eligible topologies | Query designs | Ensemble median MAPE / R² | Ensemble passes | Additional support designs needed for 220 |
|---:|---:|---:|---:|---:|---:|
| 0 | 220 | 33,776 | 103.25% / −5.188 | 13 / 6,920 | 0 |
| 5 | 220 | 33,776 | 26.68% / 0.438 | 732 / 6,920 | 0 |
| 10 | 136 | 33,440 | 26.78% / 0.674 | 874 / 4,109 | 336 |
| 20 | 128 | 33,376 | 23.12% / 0.773 | 995 / 3,861 | 2,080 |
| 50 | 84 | 33,024 | 8.17% / 0.959 | 1,035 / 2,244 | 9,888 |
| 100 | 84 | 33,024 | 7.39% / 0.968 | 1,094 / 2,244 | 23,488 |

The last column is a lower bound obtained by summing max(0, K − train count) over both kits. Legal size grids may be exhausted before reaching it. It excludes additional queries, retries, pilots and independent device characterization. The changes in eligible population confound comparisons down this table.

At 100 the ensemble passes only 6/240 OTA, 19/252 op-amp and 57/228 LDO triples. Worst-PVT MAE still matters. On FreePDK3 the cascode reference voltage has 4.43 mV MAE and 4.88 mV worst-PVT MAE. On ASAP7 nested-Miller gain has 13.66 dB and 17.02 dB respectively, with R² of 0.343. For the second single-model seed that gain's MAE rose from 16.85 dB in the control to 28.94 dB, with R² dropping to −47.55. Across all triples the two selected fits reduced MAE on 1,409 and 1,504 cases respectively, including 96 and 112 of 168 first-slot cases. Check individual metrics before using predictions to guide sizing.

The [physical scoring rules](accuracy.md#what-counts-as-success) preserve zeros, omit only zero denominators for MAPE and leave constant or singleton R² undefined. Medians can describe different triples. At 100 the ensemble's pooled MAPE over 1,299,815 nonzero observations is **1.58 × 10²²%**. Two ASAP7 `shunt_trim` reference and span measurements grouped by metric account for over 99.99% of percentage error. The 10% result applies to the median across triples. No real-process transfer claim follows.

## Reproduction

Run from the repository root with the [training and TabPFN dependencies](../pyproject.toml), pinned TabPFN v2 checkpoint and fresh run IDs. The 39 graph fits used RTX 4090 GPUs, Python 3.10, PyTorch 2.6.0+cu124, NumPy 2.2.6, SciPy 1.15.3 and pandas 2.3.3. The [fits](performance/transfer-fits.csv) total 2,827.8 training seconds across concurrent jobs. All 17,938 single-model task checks passed both hidden-value and hidden-mask perturbations. The ensemble reran the same checks for the four mixtures. Its three evaluation loops took 33.8, 43.4 and 41.7 seconds including the checks. Checkpoints remain under `runs/experiments/`.

The commands below use the current releases. Development originally ran with the pre-extension manifests at `8eae9b0`. On the current releases, filter development curves to `roster=original` or `common100` to reproduce those comparisons. Training cells, held-out IDs and prefixes for these rosters are unchanged.

```sh
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 TABPFN_DISABLE_TELEMETRY=1
r="${ANAKIM_WORKDIR:-$PWD}/runs/experiments"
python3 scripts/transfer_controls.py --device cuda:0 --out "$r/all42-controls" \
    --tabpfn-checkpoint "$HOME/.cache/tabpfn/tabpfn-v2-regressor.ckpt"
run_geometry_validation() {
    name="$1"
    shift
    python3 scripts/paired_performance.py --historical --run-id "paired42-dev-$name" --device cuda:0 \
        --depths 41 --validation-only --herding --budgets 0 5 20 100 --interval 2400 --folds 0 1 2 "$@"
}
run_geometry_validation a --methods graph distance --modes asinh
run_geometry_validation b --methods graph distance_permuted --modes asinh_small
run_geometry_validation c --methods permuted distance_permuted --modes asinh
run_geometry_validation d --methods distance_permuted --modes asinh_mid
run_geometry_validation e --methods distance_shuffled --modes asinh_mid
run_geometry_validation f --methods distance_shuffled --modes asinh

for fold in 0 1 2
do
    python3 scripts/paired_performance.py --historical --run-id "paired42-final-$fold" --device cuda:0 \
        --depths 41 --herding --interval 2400 --methods graph distance_permuted \
        --modes asinh asinh_mid --pair-modes --folds "$fold" --seeds 20261221 20261222
done
python3 scripts/report_geometry.py --controls "$r/all42-controls" --out runs/report \
    --runs "$r"/paired42-dev-* "$r"/paired42-final-*
python3 scripts/ensemble_performance.py --device cuda:0 --out runs/report \
    --fits "$r"/paired42-final-*/distance_permuted-asinh_mid-*
```
