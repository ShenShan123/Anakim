# Historical joint holdout on the four challenge circuits

See the [single-pass transfer studies](transfer.md) for current results. This earlier study used two averaged passes for frozen prediction and a separate fit per cell for fine-tuning.

**Frozen in-context prediction passed 10/40 comparisons at 100 examples, up from 5.** Separate support-only fine-tuning passed 14/40, up from 9. The goal is 40 frozen passes. Each requires MAPE ≤10% and R² ≥0.9 together.

The [shared predictor rule](plan.md#shared-predictor) excludes circuit-specific hybrids. Each experiment uses one checkpoint and inference rule across all circuits and kits. No individual prediction comes from a schematic-specific fit.

[Scorecard](performance/precision/scorecard.svg) · [Per-metric errors](performance/precision/metrics.csv.gz) · [First passing budgets](performance/precision/budgets.csv) · [Validation experiments](#validation-experiments) · [Simulator audit](#how-repeatable-are-the-smallest-measurements) · [Reproduction](#reproduction)

## Test results

First seed, **passes / median MAPE / median R²**. The [curves](performance/precision/curves.csv) include both seeds, per-process results and pooled errors.

| Examples per cell | Frozen graph | Fine-tuned graph |
|---:|---:|---:|
| 0 | 0 / 315.50% / −0.273 | 0 / 264.33% / −0.283 |
| 5 | 0 / 101.95% / 0.196 | 1 / 120.40% / 0.211 |
| 10 | 2 / 73.82% / 0.551 | 1 / 77.14% / 0.528 |
| 20 | 4 / 55.11% / 0.701 | 3 / 40.37% / 0.743 |
| 50 | 7 / 39.21% / 0.810 | 10 / 26.79% / 0.881 |
| 100 | **10** / 41.12% / 0.845 | **14** / 13.94% / 0.945 |

![Frozen and fine-tuned test MAPE and R² for all 40 comparisons at 100 support designs](performance/precision/scorecard.svg)

- **Frozen.** At K = 100 relative MAE fell from 0.242 to 0.189 and median R² rose from 0.798 to 0.845. Median MAPE rose from 39.94% to 41.12%. Bandgap power passed on both kits from K = 10 and OTA power at K = 100.
- **Fine-tuned.** Five circuit–metric pairs passed on both kits. They were OTA transconductance, GBW and power, bandgap power and LDO line regulation.
- **[Matched baselines](performance/precision/controls.csv).** At K = 100 the support mean passed 0, trees 2, Gaussian processes 3 and TabPFN v2 4. All 40 comparisons are common from K = 10. At K = 5 the common set has 39.

### Remaining misses

At K = 100 the frozen model missed **30 comparisons**, including all ten op-amp comparisons. Fine-tuning missed **26**. Both seeds gave these [pass counts](performance/precision/categories.csv) out of five per circuit and kit.

| Circuit | Frozen ASAP7 | Frozen FreePDK3 | Fine-tuned ASAP7 | Fine-tuned FreePDK3 |
|---|---:|---:|---:|---:|
| Folded-cascode OTA | 1 | 3 | 3 | 3 |
| Nested-Miller op-amp | 0 | 0 | 0 | 1 |
| Shunt-trimmed bandgap | 1 | 1 | 1 | 1 |
| PMOS-input LDO | 3 | 1 | 3 | 2 |
| **Total out of 20** | **5** | **5** | **7** | **7** |

### Absolute and percentage error

| First circuit output, K = 100 | Frozen MAE, ASAP7 / FreePDK3 | Fine-tuned MAE |
|---|---:|---:|
| OTA transconductance, µS | 3.570 / 1.272 | 1.392 / 1.027 |
| Op-amp step gain, V/V | 0.189 / 0.059 | 0.178 / 0.054 |
| Bandgap reference, mV | 66.38 / 77.48 | 29.98 / 20.30 |
| LDO load regulation, mV | 24.53 / 15.74 | 18.37 / 9.93 |

Unclipped pooled test MAPE at 100 examples was **5.70 × 10²²%** frozen and **1.87 × 10¹⁵%** after fine-tuning. Very small nonzero reference voltages dominate the percentage error. For example, on ASAP7 the fine-tuned bandgap reference had 29.98 mV MAE and R² of 0.951, yet its MAPE was 1.23 × 10¹⁷%. See the [solver checks](#numerical-sensitivity) for the cold reference measurements.

Of 936 ASAP7 reference voltages, 168 were zero and 96 of the remaining 768 were negative. Any nonnegative predictor incurs at least 96/768 = **12.5% MAPE** on this panel. All 113 nonzero magnitudes below 10⁻²⁰ V occurred at −40 °C. Keep the original denominators.

## Decision rule and measurement budget

Use the [fixed splits](performance/challenge/queries.json) and [five metrics](critical.md#frozen-protocol) for both support and scoring. At K = 100 the eight cells require 800 distinct designs or 2,400 PVT observations. The 3,696 test designs supply 51,498 measured values, 2,694 gaps and 50,594 nonzero MAPE denominators. Previous studies scored these queries, so transfer to fresh circuits remains unverified.

1. [Rank](performance/precision/ranking.csv) complete validation panels at K = 100 on seed 20261221 by passes, then pairs passing on both kits.
2. Break ties by the geometric mean of max(1, MAPE% / 10, (1 − R²) / 0.1), then relative MAE and candidate name.
3. Require a second checkpoint and no regression in pass count, median MAPE, median R² or relative MAE against the previous validation control. Fix [one recipe](performance/precision/selection.json) per experiment and repeat on seed 20261222.

Relative MAE uses the same-PVT support mean with five examples at K = 0 or 5 and ten thereafter. The reference covers 39 comparisons at the first two budgets and 40 thereafter. The zero-shot predictor sees no examples.

## Metric-separable graph Transformer

The [4,776,209-parameter model](../src/anakim/models/metric.py) shares a GNN, four width-336 Transformer layers and one scalar readout. Train for 38,400 updates using [the challenge schedule](challenge.md#training), peak AdamW rate 0.0004 and [pooled physical loss](critical.md#target-transforms-and-training-losses).

- **No support.** Add a learned slot embedding, apply SiLU and predict each output. Use this branch for missing support columns.
- **With support.** Sample two observed slots per training task without replacement. Evaluate all five requested slots independently with shared weights. Encode standardized response z, |z|, asinh and sign of the transformed response, validity and a support bit.
- **Attention.** For standardized sizing x clipped at ±5, center x² on supports to give q. Compute a = mean(zx) and b = mean(zq) over valid examples. Project x, q, ax and bq. One head is unrestricted, one uses −2 times ordinary squared distance and two use −2 and −8 times distance weighted by normalized 0.08 + a² + 0.25b². Mask other queries.
- **Decode.** With support, average [two passes of the same model](architecture.md#one-prediction-per-metric) before inverting [signed asinh scaling](../src/anakim/training/normalization.py). Restore physical units.

## Validation experiments

The [14 checkpoints](performance/precision/pretraining.csv.gz) include two previous controls. The [validation sweep](performance/precision/validation.csv.gz) covers 124 frozen settings and 129 adaptation checkpoints, with eight repeated settings. The selected frozen run added a sizing-only pass. Using the nearest 20 examples reduced passes. Kernel variants had up to 31.21% relative changes in per-output MAE with different batch grouping.

| Frozen model or change | Passes / 40 | Pairs / 20 | MAPE | R² | Relative MAE |
|---|---:|---:|---:|---:|---:|
| Joint, 9,600 updates, direct | 5 | 1 | 40.89% | 0.801 | 0.273 |
| Joint, 38,400 updates, direct | 6 | 1 | 30.17% | 0.805 | 0.222 |
| Scalar, 9,600 updates, profile scale | 5 | 1 | 34.64% | 0.784 | 0.243 |
| Scalar, signed scale | 5 | 1 | 29.32% | 0.828 | 0.230 |
| Signed scale, 38,400 updates, direct | 7 | 1 | 37.40% | 0.850 | 0.207 |
| Add sizing-only pass | **10** | **2** | **30.29%** | **0.864** | **0.188** |
| Add nearest 20 to direct only | 9 | 2 | 38.38% | 0.841 | 0.199 |
| Combine sizing and nearest 20 | 9 | 2 | 32.74% | 0.850 | 0.191 |
| Then restrict extrapolation | 8 | 1 | 32.60% | 0.831 | 0.195 |

### Separate fine-tuning

[Reset the joint model](../src/anakim/evaluation/refinement.py) for each target and budget. Shuffle support designs four times per update, keeping PVT siblings together. For four successive updates use context sizes floor(K/4), floor(K/2), K − floor(K/4) and K − floor(K/4). Repeat this cycle. Fit on the remainder and infer with all K. Never update on validation or test queries.

The selected 24,415,224-parameter checkpoint used sparse contexts and 38,400 pretraining updates. Tune all weights with pooled loss, AdamW at 10⁻⁵, zero weight decay and gradient norm limit 1. The six budgets use 0, 6, 16, 46, 181 and 512 updates. Profile scaling won the tie on mean violation, 8.56 versus 11.40.

| Model and adaptation at K = 100 | Passes | Pairs | MAPE | R² | Relative MAE |
|---|---:|---:|---:|---:|---:|
| Joint, 9,600 pretrained updates, fixed prefix, 512 steps at 10⁻⁵ | 11 | 2 | 17.95% | 0.911 | 0.148 |
| Joint, mixed prefixes, 256 steps at 2 × 10⁻⁵ | 11 | 3 | 16.20% | 0.924 | 0.154 |
| Scalar, 38,400 pretrained updates, mixed prefixes, 256 steps at 2 × 10⁻⁵ | 15 | 5 | 15.78% | 0.944 | 0.125 |
| Joint, 38,400 pretrained updates, same tuning | 16 | 6 | 14.58% | 0.935 | 0.118 |
| Extend to 512 steps | 14 | 5 | 12.73% | 0.947 | 0.113 |
| Extend to 1,024 steps | 14 | 5 | 12.16% | 0.946 | 0.110 |
| Reduce to 10⁻⁵, 512 steps, profile scale | **16** | **6** | **12.98%** | **0.944** | **0.116** |
| Same with signed scale | 16 | 6 | 12.00% | 0.946 | 0.116 |

## Follow-up experiments

Neither [follow-up](../scripts/extend_precision.py) improved validation passes enough to advance to test. [Doubling pretraining](performance/precision/extra/length.json) to 76,800 updates gave 10 and 9 passes versus 10 on each seed. [Averaging fine-tuned seeds](performance/precision/extra/ensemble.json) kept 16 validation passes. [Duration scores](performance/precision/extra/length-validation.csv.gz) · [Two-seed scores](performance/precision/extra/ensemble-validation.csv.gz)

## Numerical sensitivity

### How repeatable are the smallest measurements?

The [HSPICE replay](../scripts/audit_precision.py) used 400 existing bandgap and op-amp supports, 1,200 PVT rows and no queries. N-2017.12-SP2 replayed transients originally measured on V-2023.12-SP1. All 78 reversed sweeps and 78 first-row singletons matched forward readings and masks. The 244 jobs took 482.2 summed simulator seconds.

- **ASAP7 bandgap.** All 34 nonzero support magnitudes below 10⁻²⁰ V occurred at −40 °C. The default replay differed by 16.52 µV MAE and 417.70% MAPE. The [solver bound](../src/anakim/evaluation/precision.py) implies at least 14.43% MAPE against one of the default and 1 ns settings for a common prediction on these supports.
- **Op-amp.** With a 0.25 ns step limit, step-gain MAPE against the release was 15.80% on ASAP7 and 13.35% on FreePDK3. Comparing the two finest settings gave 2.46% and 1.84%.
- **Stable controls.** FreePDK3 reference MAPE stayed below 0.01%. PSRR masks matched on both kits. Rechecks stay outside training.

![Measured HSPICE traces on two reused support designs](performance/precision/solver/waveforms.svg)

The dotted 0.49 V line marks the final op-amp follower input. Inspect the [waveform samples](performance/precision/solver/waveforms.csv.gz), [raw measurements](performance/precision/solver/readings.csv), [precision comparison](performance/precision/solver/precision.csv) and [run hashes and versions](performance/precision/solver/checks.csv) together.

## Cost and verification

The [12 primary fits](performance/precision/fits.csv) took 1,198.2 summed GPU seconds and three follow-ups took 894.3. The 153 validation trajectories passed 2,024 hidden-label checks. The [final evaluation](performance/precision/evaluation.json) passed 192 more. On the first seed frozen scoring took 3.75 seconds. Tuning 40 copies took 74.04 seconds plus 1.50 for scoring. All fits reused 1,440 independent device samples.

## Reproduction

Follow the [workspace setup](../README.md#workspace-setup) and [source audit](critical.md#reproduction). The [reporter](../scripts/report_precision.py) checks manifests, split IDs, support order, checkpoints, score hashes and masks. Omit `--test` for validation only. The exported frozen weights inherit the [input restrictions](source-audit.md#rights-and-attribution).

```bash
export OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 OMP_NUM_THREADS=1 TABPFN_DISABLE_TELEMETRY=1
root="${ANAKIM_WORKDIR:-$PWD}"
out="$root/runs/precision-replay"
r="$root/runs/experiments"
mkdir -p "$out"
metric_fit() {
    python3 scripts/metric_performance.py --run-id precision-metric --device cuda:0 \
        --objective pooled --metrics 2 --depth 8 "$@"
}
metric_fit
metric_fit --seed 20261222
metric_fit --mode asinh_profile
metric_fit --mode asinh_min
metric_fit --steps 38400 --interval 4800
metric_fit --steps 38400 --interval 4800 --seed 20261222
for variant in ratio kernel ratio_kernel homogeneous
do
    metric_fit --backbone "$variant"
done
joint_fit() {
    python3 scripts/paired_performance.py --device cuda:0 --critical --herding --validation-only \
        --methods distance_physical --depths 41 --modes asinh_profile --contexts sparse \
        --objectives pooled --seeds 20261221 20261222 "$@"
}
joint_fit --run-id critical-stack --steps 9600 --interval 2400
joint_fit --run-id precision-duration --steps 38400 --interval 4800
fits=("$r/critical-stack" "$r/precision-metric" "$r/precision-duration")
python3 scripts/refine_performance.py --fits "${fits[@]}" --device cuda:0 --out "$out/sweep" \
    --groups views joint metric duration extended frozen prefixes long plateau
python3 scripts/report_precision.py --fits "${fits[@]}" --sweep "$out/sweep" \
    --out "$out/report" --device cuda:0 --test
```

Run the two optional validation comparisons after the primary report.

```bash
for seed in 20261221 20261222
do
    python3 scripts/metric_performance.py --run-id precision-length --device cuda:0 \
        --steps 76800 --interval 9600 --seed "$seed"
done
python3 scripts/metric_performance.py --run-id precision-length --device cuda:0 \
    --backbone homogeneous --steps 38400 --interval 4800
for group in length ensemble
do
    python3 scripts/extend_precision.py --group "$group" --device cuda:0 --out "$out/extra" --test
done
python3 -m unittest discover -s tests
```

The first command below requires licensed HSPICE and local models. The second verifies existing output offline.

```bash
META_QUEUE=1 python3 scripts/audit_precision.py --out "$out/solver" --jobs 8 --plot
python3 scripts/audit_precision.py --out "$out/solver" --jobs 8 --plot --verify
```
