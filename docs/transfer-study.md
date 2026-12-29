# Improving transfer with limited circuit examples

**With 100 examples per cell, the frozen model passed 12/40 unseen-technology comparisons and 11/40 unseen-topology comparisons on both seeds.** Previously, ten passed consistently in each study. More frequent training on related circuits and an attention head using measured device currents improved the pass count. The technology gains were clearer. Topology median MAPE worsened on one seed. The goal remains 40/40.

[Previous transfer study](transfer.md) · [Circuit search](transfer-variants.md) · [Sizing audit](design-ranges.md) · [Reproduction](#reproduction)

These results predate the [ICsprout55 and analog additions](icsprout55.md). The [original code and manifests](https://github.com/ShenShan123/Anakim/tree/7d96b98fea3594b36e8b616d10ca1d0bbe54247f) reproduce the six-process experiment. Its exported weights remain available for inference. See [frozen validation](icsprout55.md#frozen-validation) for fresh fits on the expanded training pool.

## Test results

Each entry gives **passes / median MAPE (%) / median R²** for the same 3,696 test designs. A pass requires MAPE ≤10% and R² ≥0.9 on the same metric, circuit and process. The seeds are independent. No previous pass was lost at this budget.

| Transfer and seed | Previous frozen | New frozen | Two-stage baseline | Pooled fine-tuning |
|---|---:|---:|---:|---:|
| Technology · 20261221 | 10 / 26.04 / .890 | **13 / 22.87 / .929** | 13 / 22.69 / .928 | 14 / 14.73 / .965 |
| Technology · 20261222 | 11 / 26.47 / .905 | **12 / 21.52 / .922** | 11 / 21.53 / .923 | 14 / 14.27 / .956 |
| Topology · 20261221 | 11 / 34.06 / .853 | **12 / 35.33 / .855** | 10 / 35.60 / .856 | 14 / 15.74 / .957 |
| Topology · 20261222 | 10 / 34.61 / .860 | **11 / 32.00 / .857** | 10 / 31.90 / .857 | 14 / 13.61 / .967 |

- **Technology.** Physical MAE fell on 36 and 33 of 40 comparisons. ASAP7 OTA transconductance and gain-bandwidth product now pass on both seeds. The first seed also passed FreePDK3 op-amp power.
- **Topology.** Physical MAE fell on 27 and 21 comparisons. FreePDK3 op-amp power now passes on both seeds. The extra first-seed pass was ASAP7 OTA transconductance. On the repeat, median R² and relative MAE worsened.
- **Adaptation.** The [two-stage model](#calibration) matched or lost passes compared with frozen inference. Prefer pooled fine-tuning when support-based weight updates are allowed. It reached 14 passes on every run. Only ten frozen comparisons passed on both seeds across both transfer studies.

The [unchanged joint control](transfer.md#test-results) passed 8 and 10. Deployment passed 13 and 10 with both axes familiar. Both references use the previous training recipe. These test designs have been evaluated before. Fresh topologies and production accuracy remain unverified.

### First requested outputs

Frozen physical MAE on seed 20261221. Each pair lists ASAP7 / FreePDK3.

| Output | Unseen technology | Unseen topology |
|---|---:|---:|
| OTA transconductance | 2.12 / 1.18 µS | 3.18 / 1.33 µS |
| Op-amp step gain | 0.178 / 0.053 V/V | 0.180 / 0.055 V/V |
| Bandgap reference | 22.52 / 20.71 mV | 66.97 / 75.74 mV |
| LDO load regulation | 16.54 / 12.13 mV | 19.07 / 13.59 mV |

The [per-metric table](performance/transfer_study/metrics.csv.gz) includes worst-PVT errors, 51,498 measured test values and 2,694 gaps per method and budget. Only MAPE excludes the 904 exact zeros. Near-zero bandgap references still dominate pooled MAPE, reaching 2.12 × 10²²% for technology and 8.69 × 10²²% for topology on the first frozen seed. See the [numerical checks](precision.md#numerical-sensitivity) and [scores at all six budgets](performance/transfer_study/curves.csv).

## What changed in training?

The [eight target cells](plan.md#transfer-studies), metric definitions and design IDs stayed fixed. All comparisons used the same two audited releases. Each continuation started from the same 38,400-update joint checkpoint for its seed and ran another 9,600 updates of 24 tasks each. All used one scalar graph Transformer with 4,776,209 parameters. No inference results were averaged.

The previous [focused recipe](transfer.md#validation) gave each large OTA, op-amp, bandgap and LDO cell four times the sampling weight of other categories. **Matching** gives a cell weight 12 if it shares the available axis with a target. Other cells in those four categories get 2 and all other categories get 1.

- For unseen technology, the 16 matched cells are the four target schematics on the four source processes. Neither target process is in training.
- For unseen topology, the 40 matched large cells are 20 alternative schematics on each target process. None of the four held-out clusters appears anywhere in training.
- A large cell can supply 100 examples and 32 queries. Smaller cells use five examples and three queries. One pass covers their training designs at all three operating points.

All fits visited every eligible design and operating point as an example or query. The four categories accounted for 54.20% of tasks for unseen technology and 66.22% for unseen topology with matching. The [counts by category](performance/transfer_study/fits.csv) include the short tasks. Sampling two outputs per supported task limits supervision.

## Validation

Rank one recipe across the two single-axis studies at 100 examples on seed 20261221. Use the [previous ranking rule](transfer.md#validation) with both panels weighted equally. First count passes, then pairs passing on both kits, then the size of the remaining threshold violations and relative MAE. The joint control and deployment results are separate. Seed 20261222 has no role in selection.

Entries show **passes out of 40 / median MAPE (%) / median R²**. Each [row](performance/transfer_study/validation.csv.gz) uses the same 1,848 validation designs.

| Continuation | Unseen technology | Unseen topology |
|---|---:|---:|
| Previous focused model | 11 / 21.24 / .894 | 10 / 31.45 / .867 |
| Change category weights to 3, 5, 5, 3 | 11 / 20.67 / .897 | 10 / 30.42 / .873 |
| Double passes over short cells of the four categories | 11 / 20.63 / .897 | 10 / 32.01 / .867 |
| Causal attention among examples | 10 / 26.01 / .876 | 10 / 35.43 / .841 |
| Device-current attention | 12 / 21.80 / .886 | 10 / 30.62 / .869 |
| Matching | 13 / 17.31 / .914 | 10 / 32.14 / .878 |
| Matching and 90% requested outputs | 13 / 17.30 / .917 | 10 / 31.92 / .864 |
| Matching and device-current attention | 13 / 16.46 / .913 | 11 / 32.37 / .869 |
| Matching, device-current attention and 90% requested outputs | 13 / 17.60 / .912 | 10 / 29.33 / .866 |
| Matching and 32 passes over four short PMOS-input variants | 13 / 16.41 / .917 | 10 / 29.59 / .872 |

**Matching with device-current attention won on passes.** It added ASAP7 OTA transconductance and gain-bandwidth product in technology transfer and transconductance in topology transfer. On topology transfer, 26 of 40 physical MAEs improved but median MAPE increased. Repeating the four short [PMOS-input OTA and LDO variants](transfer-variants.md) reduced both median MAPEs compared with matching alone. These repeats reshuffle existing examples. They cannot show the value of collecting new designs.

On the [independent repeat](performance/transfer_study/repeat.csv), the selected model passed 13 and 10 validation comparisons. The [repeat measurements](performance/transfer_study/repeat-validation.csv.gz) show a smaller MAPE in both studies compared with the previous model, but the extra topology pass did not repeat.

The category weights follow OTA, op-amp, bandgap and LDO order. Causal attention restricts each example to itself and earlier examples, with the same support-set preprocessing. [Device-current attention](architecture.md#transfer-experiments) changes one distance calculation. The 90% variants restrict two sampled slots to the five requested metrics in 90% of supported tasks from these categories, up from 50%.

A [single TabPFN v2 estimator](performance/transfer_study/tabpfn/controls.csv.gz) per cell and metric passed **0/40**, with median MAPE 77.18% and R² .788. It used the same support and validation IDs and pooled all three operating points. It has no circuit pretraining split. Its [CPU timings](performance/transfer_study/tabpfn/controls.json) cover 40 fits and eight checks for hidden labels. The previous two-estimator control is separate.

## Do unusual designs hurt?

**No consistent gain from reducing their weight.** The [input audit](design-ranges.md) found zero violations of the configured grids. It cannot estimate the prevalence of unusual designs in production. All three sensitivity experiments kept the previous focused model's training sequence. They gave selected training queries one quarter of the loss weight within each metric. Supports, measured values and evaluation weights stayed fixed. These comparisons cover continuation only and were excluded from model selection.

| Training queries given less weight | Unseen technology | Unseen topology |
|---|---:|---:|
| Outer group by sizing distance | 11 / 21.87 / .891 | 10 / 32.27 / .869 |
| Random designs, same count per cell as the outer group | 11 / 21.76 / .888 | 10 / 32.06 / .872 |
| Bandgap `kptat` from 24 to 200 | 11 / 21.44 / .896 | 10 / 31.85 / .871 |

Across the ten bandgap comparisons alone, reducing the weight of high `kptat` improved median MAPE from 31.74% to 30.99% and from 55.72% to 53.40%. Median R² and relative MAE worsened in both studies. Retain the measured outputs from these designs.

## Calibration

The [two-stage baseline](../src/anakim/evaluation/calibration.py) freezes the shared predictor. For each of five folds, hold out one fifth of the supports within every cell, including all three operating points. Predict the held-out designs from the other four fifths. Fit one 11,201-parameter neural network to the resulting standardized residuals across all eight cells. The network sees the first prediction, sizing, process, operating point, category, metric and support statistics. At inference the first model uses all K supports. Outputs with fewer than two valid examples keep the original estimate. No test or validation labels enter either fit.

[Calibration validation](performance/transfer_study/calibration.csv) selected 128 updates from 32, 128 and 512 using batches of 512 residuals and AdamW at 0.002. At smaller budgets scale updates by (K/100)¹·⁵, round and use at least one for positive K. At zero support use the frozen model. [Pooled fine-tuning](transfer.md#pooled-fine-tuning) updates the first model directly using the previous schedule. Both adaptation methods can see all 800 supports at K = 100. Frozen predictions use only the 100 examples of their own cell.

## Cost and checks

The 26 new continuations used 1,273.5 summed RTX 4090 seconds, excluding shared pretraining and data preparation. At K = 100, [adaptation](performance/transfer_study/cost.csv) took 0.23–0.29 seconds for calibration and 30.20–32.62 seconds for pooled fine-tuning. Scoring with checks took 0.36–0.41 seconds. All methods reused 1,440 device samples and the same 800 support designs at three operating points. No new pilots or circuit simulations were run.

The [evaluation record](performance/transfer_study/evaluation.json) pins the decision, reference, measurements and four exported weight files. All 576 final checks passed when replacing hidden labels and reversing their validity masks. The offline training audit reproduced the [published counts](training-audit.csv) and verified that geometry groups stayed in one split.

## Reproduction

Start with the [previous reproduction](transfer.md#reproduction) through the focused continuations for both seeds. The new runs used Python 3.10, PyTorch 2.6.0+cu124, pandas 2.3.3, NumPy 2.2.6, SciPy 1.15.3, scikit-learn 1.6.1 and TabPFN 2.2.1. The [input restrictions](source-audit.md#rights-and-attribution) apply to the checkpoints. The published reference tables include the original joint control and deployment results.

```bash
export OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 OMP_NUM_THREADS=1 TABPFN_DISABLE_TELEMETRY=1
base="${ANAKIM_WORKDIR:-$PWD}/runs"
out="$base/transfer_study"
mkdir -p "$out"
python3 scripts/audit_design_ranges.py --out "$out/ranges.csv"
python3 scripts/audit_transfer_variants.py > "$out/variants.csv"
python3 scripts/transfer_controls.py --device cpu --out "$out/tabpfn" --single-tabpfn-validation \
    --tabpfn-checkpoint "$HOME/.cache/tabpfn/tabpfn-v2-regressor.ckpt"
for axis in technology topology
do
    python3 scripts/transfer_axes.py --axis "$axis" --device cuda:0 --out "$out/fits" \
        --seeds 20261221 --runs rebalance short matched causal drive matched_outputs \
        matched_drive matched_both matched_pmos outer random kptat
done
python3 scripts/report_transfer_study.py --device cuda:0 --fits "$out/fits" \
    --control "$base/axes/fits" --out "$out/report"
```

Read the [validation decision](performance/transfer_study/selection.json) before the repeat. The selected recipe was `matched_drive`. The test command repeats the selection on first-seed validation data before evaluating both seeds. See the [load example](architecture.md#use-the-frozen-checkpoint).

```bash
for axis in technology topology
do
    python3 scripts/transfer_axes.py --axis "$axis" --device cuda:0 --out "$out/fits" \
        --seeds 20261222 --runs matched_drive
done
python3 scripts/report_transfer_study.py --device cuda:0 --fits "$out/fits" \
    --control "$base/axes/fits" --out "$out/report" --test
python3 -m unittest discover -s tests
```
