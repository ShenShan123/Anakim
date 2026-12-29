# Five critical metrics per circuit

**Use the protocol below for the [current comparison](precision.md).** The first five-metric study (`1d027d3`) passed 5/40 with frozen weights and 9/40 after separate fine-tuning at K = 100. Bandgap supply power first passed on both kits at 50 examples, replicated on both seeds.

[Measured test results](#test-results) · [Source coverage](#measurements-and-coverage) · [Validation decisions](#what-worked-on-validation) · [First passing budgets](performance/critical/budgets.csv) · [Reproduction](#reproduction)

## Frozen protocol

Give the [four held-out circuits](challenge.md#choosing-the-variants) the same five metrics for support and scoring. Hide all other target measurements, even on supports. Exclude both predictive kits and all four topology clusters from pretraining. Follow the [shared predictor rule](plan.md#shared-predictor).

| Circuit | First output | Other critical metrics | Validation / test designs per kit |
|---|---|---|---:|
| OTA · `folded_cascode` | Transconductance (S) | Gain (dB), GBW (Hz), phase margin (°), power (W) | 256 / 512 |
| Op-amp · `nested_miller` | Step gain (V/V) | Gain (dB), GBW (Hz), phase margin (°), power (W) | 256 / 512 |
| Bandgap · `shunt_trim` | Reference voltage (V) | Temperature coefficient (ppm/°C), line regulation (V/V), PSRR at 1 kHz (dB), power (W) | 156 / 312 |
| LDO · `pmos_input` | Load regulation (V) | Line regulation (V/V), dropout (V), PSRR at 1 kHz (dB), power (W) | 256 / 512 |

Use [fixed support prefixes](performance/challenge/queries.json) and queries. Every design contributes three PVT observations. Count temperature coefficient once at 25 °C. Keep valid measurements from nonfunctional designs. Include zeros in MAE and R² and omit them only from MAPE. Require MAPE ≤10% and R² ≥0.9 together on each circuit–metric–kit comparison.

## Measurements and coverage

The [measurement audit](measurements.md#source-training-measurements-for-the-critical-metric-study) recovered 121 training offsets and added 513,672 transient errors on existing designs. All [591 final outputs](performance/critical/outputs.csv) have supervision available. The [907,067 remaining training gaps](target-recovery.csv) stay masked.

| Population | Designs | PVT observations | Measured | Missing | Nonfunctional observations |
|---|---:|---:|---:|---:|---:|
| Phase 1 source | 429,800 | 1,289,400 | 19,616,464 | 711,976 | 512,389 |
| Phase 5 source | 475,304 | 1,425,912 | 15,108,005 | 195,091 | 597,208 |
| Critical validation | 1,848 | 5,544 | 25,747 | 1,349 | 3,463 |
| Critical test | 3,696 | 11,088 | 51,498 | 2,694 | 6,868 |

The [test counts](performance/critical/coverage.csv) include 31,142 valid values from nonfunctional observations and 904 measured zeros. See [the training audit](training-audit.csv) for sizing, masks, units and splits.

## Test results

Each entry gives **median MAPE (%) / median R² · passes out of 40**. The [curves](performance/critical/curves.csv) separate processes and seeds.

| Examples per cell | Graph control | Selected frozen | Fine-tuned separately |
|---:|---:|---:|---:|
| 0 | 370.91% / −0.149 · 0 | 393.02% / −0.149 · 0 | No update |
| 5 | 177.76% / 0.013 · 0 | 108.70% / 0.215 · 0 | 112.32% / 0.236 · 0 |
| 10 | 94.15% / 0.149 · 0 | 88.99% / 0.439 · 0 | 86.89% / 0.475 · 0 |
| 20 | 77.72% / 0.286 · 0 | 63.74% / 0.642 · 0 | 54.83% / 0.667 · 0 |
| 50 | 57.49% / 0.407 · 1 | 44.11% / 0.780 · 3 | 36.01% / 0.805 · 4 |
| 100 | 56.15% / 0.448 · 2 | 39.94% / 0.798 · 5 | 29.56% / 0.870 · 9 |

![Median MAPE, median R² and counts meeting both goals on the fixed test set](performance/critical/transfer.svg)

At K = 100 the frozen model improved MAE on 37 comparisons and R² on 38. The second seed reached 37.38% and 0.809 with the same five passes. Near-zero ASAP7 references dominate pooled MAPE. See [category scores](performance/critical/categories.csv) and [physical errors](performance/critical/metrics.csv.gz).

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

[Baseline scores](performance/critical/local-metrics.csv.gz) use the same IDs and budgets. The [common set](performance/critical/controls.csv) excludes comparisons where any method lacked predictions. The 25 source fits took 1,724.4 summed training seconds. [Evaluation costs](performance/critical/evaluation.json) separate adaptation and scoring.

## Model selection

Use the [challenge criterion](challenge.md#training) on the eight cells across all six budgets. A frozen replacement must also match or improve median MAPE, median R² and relative MAE at K = 100. Select one rule on validation seed 20261221 and check seed 20261222. The [current study](precision.md#decision-rule-and-measurement-budget) ranks by passes at K = 100.

### Graph Transformer variants

The [control](architecture.md#joint-graph-attention) used width 768, four layers, 24 slots, distance bias and shuffled slots on 25% of supported tasks. All fits used 9,600 updates and matched episode orders. Tests of spline features, local statistics, linear attention, nearest-neighbor anchoring and gated cosine attention gave no consistent improvement across criteria.

### Target transforms and training losses

For physically scaled x, standardize z = asinh(x/s) per output and PVT using finite supports. Let a be mean magnitude, m the minimum nonzero magnitude and g the geometric mean of nonzero magnitudes. Use s ≥10⁻¹² and fall back to 1 without nonzero measurements.

- Minimum uses 0.2m. The signed scale adds a − |mean x| and a times the fraction of zeros.
- Profile likelihood compares a, 0.2a, 0.05g and 0.2m, with a further floor of 10⁻⁸ max |x|. Minimize log(var(z) + 10⁻⁶) + mean log(x² + s²) using the [change of variables](https://okonomi.foi.dk/workingpapers/WPpdf/WP2019/IFRO_WP_2019_10.pdf#page=9).
- Pooled loss averages each physical penalty's argument per task and output before log(1 + ·). Exclude exact zeros only from relative error. Preserve smooth L1 on standardized residuals. [Implementation](../src/anakim/training/transfer.py)

### Actual pretraining supervision

The [episode replay](../scripts/audit_supervision.py) counts distinct measured query labels. Repeated visits, padding and support-only rows add none. Full-context training used [29,793,943 and 29,800,753 labels](performance/critical/supervision.csv). The [sparse replay](performance/critical/sparse-supervision.csv) repeats the same draws with and without new labels. A new label can displace an older one.

| Seed | Distinct supervised values with earlier masks | With current masks | New labels used | Net increase |
|---|---:|---:|---:|---:|
| 20261221 | 26,148,948 | 26,510,136 | 395,172 | **361,188** |
| 20261222 | 26,122,083 | 26,482,514 | 394,519 | **360,431** |

Both schedules visit every training design at all PVTs. More labels alone do not establish better accuracy.

### Adaptation

Start each target and budget from a fresh copy. Each update draws four partitions seeded with 20261228 + K. Hold back max(1, floor(K/4)) temporary query designs with all their PVTs. Normalize on remaining examples. Apply AdamW at 10⁻⁵ with gradient norm limit 1 and no weight decay. Use 3, 6, 13, 32 and 64 steps at positive budgets. Predict with all K supports.

## What worked on validation

[All fits](performance/critical/fits.csv) · [Ranking](performance/critical/ranking.csv) · [Curves](performance/critical/validation.csv) · [Errors by metric](performance/critical/validation-metrics.csv.gz)

### Adding changes one at a time

Sparse training hides all but five randomly selected outputs on half the supported tasks. The [selected recipe](performance/critical/selection.json) adds profile scaling and pooled loss. Above 20 examples, average the full prediction with a nearest-20 pass in the full support transform. For adaptation, use the full support only.

| Cumulative recipe | Joint score | MAPE | R² | Relative MAE | Passes |
|---|---:|---:|---:|---:|---:|
| Sparse context | 11.531 | 43.72% | 0.610 | 0.323 | 5 |
| Sparse + profile scale | 10.946 | 38.40% | 0.813 | 0.272 | 4 |
| Sparse + profile + pooled loss | 10.255 | 40.89% | 0.801 | 0.273 | 5 |
| Sparse + profile + pooled + permutations | 10.169 | 36.46% | 0.793 | 0.271 | 5 |
| Sparse + profile + pooled + permutations + neighbors | 10.127 | 32.55% | 0.811 | 0.243 | 5 |
| Same plus prediction bounds | 10.543 | 32.55% | 0.805 | 0.242 | 3 |
| **Sparse + profile + pooled + neighbors** | **10.121** | **35.19%** | **0.813** | **0.245** | **5** |

## Reproduction

Use the [training dependencies](../pyproject.toml), [pinned TabPFN v2 checkpoint](../src/anakim/evaluation/transfer.py) and CUDA. Reuse an ID only to verify or resume. Sparse replay requires compatible CUDA random streams. The [probes](performance/critical/probes.json) list inference and adaptation trials. Omit `--controls` for validation only.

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
