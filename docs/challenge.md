# How the four challenge circuits were chosen

**The [current benchmark](precision.md) keeps these four circuits and scores five metrics each.** This earlier study at `6636d55` scored 144 comparisons. At 100 examples, the selected graph passed 14/144 versus 11 for the previous graph. Median MAPE fell from 146.28% to 59.31%, but median R² fell from 0.754 to 0.564.

[Variant ranking](performance/challenge/difficulty.csv) · [Source roster](performance/challenge/sources.csv.gz) · [Coverage](performance/challenge/coverage.csv) · [Training records](performance/challenge/fits.csv) · [Physical errors](performance/challenge/metrics.csv.gz) · [Reproduction](#reproduction)

## Choosing the variants

Of 66 paired topologies in these four classes, 24 supported every budget on both kits. The [ranking](../src/anakim/evaluation/focus.py) used only the [previous frozen graph's validation scores](systems.md#test-results).

1. Per metric take max(MAPE% / 10, (1 − R²) / 0.1) where both scores exist.
2. Take the median over metrics, then the geometric mean over the two kits and six budgets.
3. Choose the highest score per class, breaking ties by topology name. Freeze before test.

| Category | Selected topology | Score | Runner-up | Score | Metrics | Validation / test designs per kit |
|---|---|---:|---|---:|---:|---:|
| OTA | `folded_cascode` | 82.66 | `ota_5t` | 33.63 | 20 | 256 / 512 |
| Op-amp | `nested_miller` | 27.97 | `push_pull` | 18.04 | 21 | 256 / 512 |
| Bandgap | `shunt_trim` | 36.33 | `cascode_reference` | 6.50 | 12 | 156 / 312 |
| LDO | `pmos_input` | 10.19 | `buffered_pass` | 10.05 | 19 | 256 / 512 |

The LDO margin was narrow. The ranking depends on the earlier graph and these budgets. Repeated use of the same panel limits claims about fresh topologies.

## Pretraining coverage

The [loader](../src/anakim/dataset/focus.py) excludes each selected cluster everywhere and both target processes entirely. It uses all 7,073 other topologies, including 6,857 without paired observations. This historical table predates the [measurement recovery](critical.md#measurements-and-coverage).

| Release | Topologies | Train designs | PVT rows | Measured final values | Missing | Nonfunctional rows |
|---|---:|---:|---:|---:|---:|---:|
| Phase 1 | 5,253 | 429,800 | 1,289,400 | 19,396,479 | 712,097 | 512,389 |
| Phase 5 | 1,820 | 475,304 | 1,425,912 | 14,814,197 | 195,091 | 597,208 |
| Total | 7,073 | 905,104 | 2,715,312 | 34,210,676 | 907,188 | 1,109,597 |

Of the [previous 181 sources](performance/systems/sources.csv), 179 remain. The new pool adds 6,894 topologies and 249,440 designs. All [588 historical final outputs](performance/challenge/outputs.csv) have measurements. The [noncommercial restrictions](source-audit.md#rights-and-attribution) apply.

## Training

Train a [joint graph Transformer](architecture.md#joint-graph-attention) with 24 tasks per update. Cycle K through 0, 5, 10, 20, 50 and 100. The 320 long cells use 32 queries. Cover all 7,356 short cells with 965 five-support updates of three queries each. Use AdamW, 5% warm-up, peak 0.0002 and cosine decay.

- **Scale.** Divide by the [physical reference](plan.md#output-labels), then apply asinh(x/s). The selected s is 0.2 times the smallest nonzero support magnitude per metric and PVT. Floor at 10⁻¹² and fall back to 1.
- **Loss.** Add [physical penalties](../src/anakim/training/transfer.py) to standardized smooth L1. For error e, target y and support deviation σ, add 0.1 log(1 + |e| / max(|y|, 0.001)) and 0.1 log(1 + (e/σ)²). Limit inverse-transform arguments to ±32 only during training.
- **Selection.** Minimize the same geometric mean over eight cells and six budgets on seed 20261221. Reserve 20261222 for replication. [Validation curves](performance/challenge/validation.csv) and [per-metric errors](performance/challenge/validation-metrics.csv.gz) selected width 768, 9,600 updates, minimum scaling and physical loss.

## Scaling

**Width helped through 24.42M parameters.** At K = 100, the power law fitted to five sizes missed the sixth by 12.00% and 14.21%. Carrying forward the fifth point missed by 0.22% and 1.44%. The [power law](performance/challenge/forecasts.csv) beat the flat MAE forecast in zero of 12 seed–budget comparisons.

![Validation MAE ratios for two seeds over six model sizes and six training set sizes, with forecasts for the last point](performance/challenge/scaling.svg)

At 7.09M parameters, increasing training designs from 104,000 to 905,104 on fixed schematics reduced relative MAE from 0.320 to 0.316 and 0.318 to 0.315. Neither seed improved monotonically. At K = 100 the ten-example support mean covers 140 of 144 comparisons. Four FreePDK3 op-amp metrics lack a complete reference.

## Test results

The [same queries](performance/challenge/queries.json) cover 3,696 designs, 185,934 measured values and 16,306 gaps. The [test curves](performance/challenge/curves.csv) give **median MAPE (%) / median R² · passes out of 144**. The previous graph used two seeds. Each new graph used one.

| Examples per cell | Previous graph | Selected, 9,600 updates | Duration comparison, 38,400 updates |
|---:|---:|---:|---:|
| 0 | 485.05 / −0.265 · 0 | 444.21 / −0.175 · 0 | 407.25 / −0.253 · 0 |
| 5 | 294.86 / 0.144 · 2 | 171.18 / 0.072 · 0 | 159.33 / 0.058 · 2 |
| 10 | 229.67 / 0.435 · 2 | 113.14 / 0.268 · 1 | 111.62 / 0.296 · 5 |
| 20 | 250.62 / 0.602 · 9 | 85.04 / 0.387 · 5 | 81.75 / 0.457 · 10 |
| 50 | 186.96 / 0.709 · 11 | 65.47 / 0.502 · 13 | 56.24 / 0.572 · 13 |
| 100 | 146.28 / 0.754 · 11 | 59.31 / 0.564 · 14 | 53.93 / 0.623 · 15 |

### Where accuracy changed

| Test at 100 examples | Previous MAPE / R² | Selected MAPE / R² | Selected passes | Longer MAPE / R² |
|---|---:|---:|---:|---:|
| OTA | 523.97% / 0.857 | 42.13% / 0.795 | 3 / 40 | 28.51% / 0.837 |
| Op-amp | 146.28% / 0.416 | 93.22% / 0.309 | 1 / 42 | 88.70% / 0.328 |
| Bandgap | 260.89% / 0.121 | 212.52% / 0.017 | 0 / 24 | 251.57% / 0.186 |
| LDO | 30.77% / 0.832 | 26.64% / 0.730 | 10 / 38 | 32.44% / 0.784 |

The selected model improved MAPE on 97 comparisons, MAE on 40 and R² on 27. ASAP7 bandgap reference MAE rose from 103.35 to 269.13 mV. Pooled MAPE reached 9.36 × 10²²% across 183,742 nonzero measurements. [Category curves](performance/challenge/categories.csv)

### Matched controls and cost

| Method | Median MAPE | Median R² | Passes / 144 |
|---|---:|---:|---:|
| PVT-specific support mean | 962.08% | 0.016 | 0 |
| Matérn GP | 572.70% | 0.620 | 12 |
| Extra Trees | 268.21% | 0.620 | 9 |
| TabPFN v2 | 140.68% | 0.774 | 19 |
| Graph control | 143.76% | 0.720 | 14 |
| Selected graph | 59.31% | 0.564 | 14 |

The [common set](performance/challenge/controls.csv) covered 139, 140, 143, 143 and 144 comparisons at positive budgets. The 36 runs took 2,839.6 summed training seconds. The [evaluation](performance/challenge/evaluation.json) passed 1,728 validation and 240 final checks after changing hidden query values and masks.

## Reproduction

Use commit `6636d55`, its manifests, the [training dependencies](../pyproject.toml) and the [pinned TabPFN v2 checkpoint](../src/anakim/evaluation/transfer.py). Use fresh IDs for new fits. Reusing an ID resumes or verifies the existing fit. Omit `--controls` for validation only.

```sh
export OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 OMP_NUM_THREADS=1 TABPFN_DISABLE_TELEMETRY=1
out="${ANAKIM_WORKDIR:-$PWD}/runs/challenge-replay"
r="${ANAKIM_WORKDIR:-$PWD}/runs/experiments"
mkdir -p "$out"
python3 scripts/datasets.py --jobs 12 --audit-training "$out/training-audit.csv"
python3 scripts/audit_imports.py --paired-targets > "$out/paired-coverage.csv"
cmp docs/training-audit.csv "$out/training-audit.csv"
cmp docs/paired-coverage.csv "$out/paired-coverage.csv"
python3 scripts/audit_focus.py --out "$out"
python3 -m unittest discover -s tests

challenge_fit() {
    name="$1"
    shift
    python3 scripts/paired_performance.py --run-id "challenge-$name" --device cuda:0 \
        --interval 2400 --herding --validation-only "$@"
}
for suffix in "" "-repeat"
do
    seed=20261221
    if [ -n "$suffix" ]; then seed=20261222; fi
    challenge_fit "widths$suffix" --methods distance_permuted --modes asinh_mid \
        --depths 2 4 8 12 41 165 --seeds "$seed"
    challenge_fit "data$suffix" --methods distance_permuted --modes asinh_mid \
        --depths 12 --caps 132 264 528 1056 2112 --seeds "$seed"
done
challenge_fit scales --depths 41 --pair-modes \
    --methods graph distance_permuted distance_permuted distance_permuted \
    --modes asinh_mid asinh_small asinh_geo asinh_min
challenge_fit range --depths 41 --methods distance_permuted --modes asinh_1e-3 asinh_1e-5
challenge_fit loss --depths 41 --methods distance_physical --modes asinh_mid asinh_geo asinh_min
challenge_fit loss-repeat --depths 41 --methods distance_physical --modes asinh_min --seeds 20261222
challenge_fit duration --depths 41 --methods distance_permuted --modes asinh_geo \
    --steps 38400 --seeds 20261221 20261222
challenge_fit physical-long --depths 41 --methods distance_physical --modes asinh_min \
    --steps 38400 --seeds 20261221
challenge_fit physical-repeat --depths 41 --methods distance_physical --modes asinh_min \
    --steps 38400 --seeds 20261222
python3 scripts/transfer_controls.py --focus --device cuda:0 --out "$out/local" \
    --tabpfn-checkpoint "$HOME/.cache/tabpfn/tabpfn-v2-regressor.ckpt"
python3 scripts/report_focus.py --out "$out" --controls "$out/local" --device cuda:0 \
    --runs "$r"/challenge-widths "$r"/challenge-widths-repeat "$r"/challenge-data \
    "$r"/challenge-data-repeat "$r"/challenge-scales "$r"/challenge-range \
    "$r"/challenge-loss "$r"/challenge-loss-repeat "$r"/challenge-duration \
    "$r"/challenge-physical-long "$r"/challenge-physical-repeat
```
