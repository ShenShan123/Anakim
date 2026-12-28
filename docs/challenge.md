# Joint transfer on four challenging circuits

The [current five-metric study](precision.md) keeps these eight topology–process cells and the original support and query IDs. It restricts both support and scoring and uses the [updated measurements](measurements.md#source-training-measurements-for-the-critical-metric-study). The 144 comparisons below describe the earlier full-output study at commit `6636d55`. Use that commit and its release manifests for exact reproduction.

**At 100 simulated designs per topology and kit, median test MAPE fell from 146.28% to 59.31% on the same four circuits. Median R² fell from 0.754 to 0.564.** The validation-selected model passed both thresholds on 14 of 144 comparisons, up from 11. TabPFN passed 19. The target remains open at every tested budget.

Pretraining now includes 7,073 topologies in all 42 categories. Two seeds and six model sizes favor a simple graph Transformer around 24M parameters for further study. A power law fitted on the smaller models overpredicted the benefit of growing to 97M parameters.

[Variant ranking](performance/challenge/difficulty.csv) · [Source roster](performance/challenge/sources.csv.gz) · [Coverage](performance/challenge/coverage.csv) · [Training records](performance/challenge/fits.csv) · [Physical errors](performance/challenge/metrics.csv.gz) · [Reproduction](#reproduction)

## Choosing the variants

We chose one topology each for OTA, op-amp, bandgap and LDO. Both ASAP7 and FreePDK3 are unseen throughout pretraining. Each selected cluster is absent on every source process. Each of these four clusters contains one released topology. All other topologies can contribute to the same fit. The [fixed assignment](../src/anakim/dataset/phases.py) leaves the historical benchmark fields in the release manifests unchanged.

We used **prior validation** to define difficulty. Among 66 paired topologies in these categories, 24 have enough distinct support designs on both kits for every budget. The other 42 have only eight or 24 train designs per kit. They enter the new source pool on their available source processes.

1. Use the frozen graph rows of the [previous study](systems.md#test-results) on validation. For each metric with both scores defined, take the larger of MAPE in percent divided by 10 and (1 − R²) divided by 0.1. A value of one or less meets both goals.
2. Take the median across metrics for each topology, kit and budget. Take the geometric mean of the 12 medians over the two kits and K = 0, 5, 10, 20, 50 and 100. This gives equal weight to each kit and budget. The median limits the influence of isolated near-zero measurements.
3. Within each category, choose the highest score, breaking exact ties by topology name. Freeze that choice before training. The [ranking code](../src/anakim/evaluation/focus.py) discards test rows. Its regression test changes the historical test errors and requires the same ranking.

| Category | Selected topology | Score | Runner-up | Score | Metrics | Validation / test designs per kit |
|---|---|---:|---|---:|---:|---:|
| OTA | `folded_cascode` | 82.66 | `ota_5t` | 33.63 | 20 | 256 / 512 |
| Op-amp | `nested_miller` | 27.97 | `push_pull` | 18.04 | 21 | 256 / 512 |
| Bandgap | `shunt_trim` | 36.33 | `cascode_reference` | 6.50 | 12 | 156 / 312 |
| LDO | `pmos_input` | 10.19 | `buffered_pass` | 10.05 | 19 | 256 / 512 |

This measures difficulty for one historical graph ensemble. The LDO margin is narrow. A different model or budget weighting could change the ordering. The validation designs were used to choose both the cases and the model. The queries were scored in previous studies, so this is a challenge benchmark, with no independent confirmation on fresh topologies or real target processes.

## Pretraining coverage

The [loader](../src/anakim/dataset/focus.py) uses all 7,073 remaining topologies in 120 clusters, including 6,857 without paired observations. SKY130 has all 7,073. FreePDK45 has 207, and GF180MCU and IHP SG13G2 each have 198. Use only train rows in these 7,676 topology–process cells. Both predictive kits remain withheld even for circuits outside the four categories.

| Release | Topologies | Train designs | PVT rows | Measured final values | Missing | Nonfunctional rows |
|---|---:|---:|---:|---:|---:|---:|
| Phase 1 | 5,253 | 429,800 | 1,289,400 | 19,396,479 | 712,097 | 512,389 |
| Phase 5 | 1,820 | 475,304 | 1,425,912 | 14,814,197 | 195,091 | 597,208 |
| Total | 7,073 | 905,104 | 2,715,312 | 34,210,676 | 907,188 | 1,109,597 |

Compared with the [union of three historical folds](performance/systems/sources.csv), 179 source topologies remain. Two previous sources, `shunt_trim` and `pmos_input`, are now held out. **6,894 topologies contribute for the first time in this comparison**, adding 249,440 train designs. Previous reservations such as `nmos_pass` and `cascode_reference` return to pretraining. The [source table](performance/challenge/sources.csv.gz) identifies each new topology, category and process cell.

The 18 newly represented categories add 54,616 designs across 6,782 schematics.

- Phase 1 adds `biasref`, `currentport`, `gainstage`, `lna`, `pa`, `passbank`, `rfstage` and `voltageamp`.
- Phase 5 adds `clockbank`, `currentstage`, `lcstage`, `mixer`, `receiver`, `samplebank`, `slicer`, `transmitter`, `tuning` and `vco`.

All [588 final category–metric pairs](performance/challenge/outputs.csv) have measurements on the source side. The seven internal transmitter quantities stay excluded. The eight `ampic_` sources carry [noncommercial research terms](source-audit.md#rights-and-attribution). Treat these fits accordingly. The [RF fixture limitations](paired-targets.md#rf-checks-and-limitations) and [transient sensitivity](measurements.md#numerical-checks) still apply.

The offline [training audit](training-audit.csv) and [paired additions](paired-coverage.csv) matched byte for byte. They cover 1,592,488 designs, 1,485,728 geometry groups and 4,777,464 observations. All final simulations completed. No simulations, pilot attempts or device characterizations were added. These fits reuse 1,440 independent device samples. Specification compliance remains unevaluated.

## Training

The [backbone](architecture.md) stays fixed in structure. A device–net GNN binds sizing and independent device curves to their instances. Four shared Transformer layers process each task, with one linear readout for all 24 metric slots. The model receives the actual PVT. It sees measured outcomes and validity only on support designs. All predictions in this study use frozen weights and a single forward pass. No target fine-tuning or kernel fit enters the neural result.

The [sampler](../src/anakim/training/paired.py) cycles through all six budgets with 24 tasks per update. The 320 cells with at least 132 train designs use 32 queries. The 7,356 shorter cells have eight, 16 or 24 train designs. Give each short cell and PVT one, two or three shuffled tasks of five examples and three queries. This takes 23,160 tasks, or 965 updates spread over K = 5. Each task uses eight distinct designs. The earlier one-in-four schedule could supply only 9,600 such tasks.

A 9,600-update run processes 230,400 tasks and 13,805,160 design–PVT visits including repetitions. A 38,400-update run keeps one pass over the short cells and processes 57,235,560 visits. The fraction of short tasks therefore falls with duration. The [fit records](performance/challenge/fits.csv) count sampled PVTs without repetitions. The trainer pins release hashes, input and output schemas, ordered split IDs, train subsets, support prefixes and episode order. AdamW uses a 5% warm-up, peak learning rate 0.0002 and cosine decay.

The control uses [distance-biased attention and shuffled target slots](geometry.md#model-and-selection). The plain graph uses neither. To address small responses we changed two parts of training.

- **Support scale.** Divide by the [physical reference](plan.md#output-labels) and apply asinh after dividing by a per-output scale. Compare 0.2, 0.05, 0.001 and 0.00001 times the arithmetic mean magnitude against 0.05 times the geometric mean or 0.2 times the minimum nonzero magnitude. Geometric and minimum scales use only nonzero, observed support magnitudes. Zeros still enter context and loss. Use a floor of 10⁻¹² and a fallback of one without any nonzero support.
- **Physical loss.** The [optional loss](../src/anakim/training/transfer.py) adds two terms to masked smooth L1 on standardized transformed residuals. After undoing asinh, let e denote error, y the target and σ the support standard deviation with the usual 0.001 floor in quadrature. Add 0.1 log(1 + |e| / max(|y|, 0.001)) and 0.1 log(1 + (e / σ)²). Use σ = 1 without observations. Clamp the inverse-transform argument to ±32 only in this auxiliary loss to avoid overflow. The reported MAPE uses every nonzero measured denominator without clipping.

For model selection, minimize the geometric mean of the same median error ratios across the eight cells and six budgets. Compare full-data fits with seed 20261221. Reserve seed 20261222 for replication. The [validation rows](performance/challenge/validation-metrics.csv.gz) and [curves](performance/challenge/validation.csv) include the unsuccessful trials.

The validation choice was **24,415,224 parameters, width 768, 9,600 updates, minimum-magnitude scaling and the physical loss**. It scored 15.31 on the joint criterion. At 38,400 updates the score rose to 15.92, even though the 100-example medians improved. We report both durations on test and keep the same primary model at every budget.

| Width 768, seed 20261221 | Validation MAPE at 100 | Median R² | Both goals | Joint criterion, all budgets ↓ |
|---|---:|---:|---:|---:|
| Plain graph, arithmetic × 0.2 | 221.91% | 0.550 | 7 | 38.46 |
| Distance and permutations, arithmetic × 0.2 | 144.57% | 0.738 | 14 | 29.91 |
| Geometric × 0.05 | 74.72% | 0.686 | 12 | 18.39 |
| Minimum × 0.2 | 60.91% | 0.574 | 12 | 20.46 |
| Geometric × 0.05 with physical loss | 68.71% | 0.681 | 12 | 16.28 |
| Minimum × 0.2 with physical loss | 56.68% | 0.595 | 13 | 15.31 |
| Same, 38,400 updates | 50.78% | 0.650 | 17 | 15.92 |

All rows after the plain graph include distance attention and metric permutations. The criterion measures how far typical errors are from the thresholds. It can favor a different model from the integer pass count. The physical loss improved both medians at minimum-magnitude scaling. The second seed reversed the duration ranking, with 14.83 at 38,400 updates versus 17.37 at 9,600. The first-seed choice stays fixed. Relative to the arithmetic control, the lower percentage error still comes with lower R².

## Scaling

**A wider Transformer helped through 24.42M parameters. The next size did not reliably improve transfer.** We held the GNN and four-layer depth fixed, varied width from 172 to 1,536 and used the same source episodes within a seed. The separate data sweep fixed width at 412 and increased the cap per cell from 132 to the full train partition. All short cells appear at every scale. These sweeps use the arithmetic-mean control with multiplier 0.2 and 9,600 updates. They match updates, while larger models use more arithmetic.

![Validation MAE ratios for two seeds over six model sizes and six training set sizes, with forecasts for the last point](performance/challenge/scaling.svg)

At K = 100 the reference is the PVT-specific mean from the same first ten support designs. Compute physical MAE relative to that reference within each metric, then average logs within circuit and kit and equally across the eight cells. Four FreePDK3 nested Miller quantities lack a complete ten-example reference. These are settling time, overshoot and the two slew rates. The ratio compares 140 metrics across the eight cells. The physical tables retain all 144, including those four. At K = 0 and 5 the reference uses five support designs, with 139 complete comparisons.

| Parameters | Width | Validation MAE ratio, seeds 21 / 22 | Median MAPE (%), seeds 21 / 22 | Median R², seeds 21 / 22 |
|---:|---:|---:|---:|---:|
| 1.27M | 172 | 0.379 / 0.377 | 217.57 / 199.58 | 0.657 / 0.616 |
| 2.44M | 240 | 0.352 / 0.352 | 203.24 / 191.47 | 0.694 / 0.684 |
| 4.74M | 336 | 0.333 / 0.320 | 194.51 / 159.26 | 0.728 / 0.711 |
| 7.09M | 412 | 0.316 / 0.315 | 162.74 / 177.56 | 0.740 / 0.729 |
| 24.42M | 768 | 0.300 / 0.296 | 144.57 / 156.05 | 0.738 / 0.742 |
| 97.19M | 1,536 | 0.299 / 0.300 | 157.05 / 171.07 | 0.778 / 0.773 |

At 7.09M parameters, the six training sets contain 104,000, 133,568, 192,704, 310,976, 547,520 and 905,104 designs. Moving between the endpoints reduced the 100-example MAE ratio from 0.320 to 0.316 and 0.318 to 0.315. Neither seed improved monotonically. This comparison varies designs within an unchanged collection of schematics. It cannot estimate the value of adding new topologies.

**Forecast check.** For each axis fit E(x) = A (x / x₀)⁻ᵅ on the first five validation points in log space, then predict the sixth. Compare against carrying forward the fifth observation. At 100 examples the MAE exponents for model size were 0.080 and 0.083. The two forecasts missed the 97.19M result by 12.00% and 14.21%. The flat forecasts missed by 0.22% and 1.44%. The data exponents were −0.004 and +0.009.

Across both seeds and six budgets on the combined kits, the model-size power law beat the flat forecast in **0/12** cases for MAE ratio, 0/12 for median MAPE and 3/12 for 1 − median R². The data-size counts were 4/12, 4/12 and 7/12. The [forecast table](performance/challenge/forecasts.csv) includes each process and a separate power law with a fitted floor. These curves do not justify predicting how many parameters or simulations will meet the two targets.

## Test results

The [support and query fingerprints](performance/challenge/queries.json) matched the historical comparison and local controls. We used nested [kernel herding](accuracy.md#support-selection-and-local-baselines) on the target train inputs alone. Each example costs one design measured at all three PVTs. At 100 examples the eight cells require 800 support designs or 2,400 PVT observations. Each budget predicts the same 3,696 test designs. Of 11,088 test observations, 6,868 are nonfunctional. Their 112,173 measured values remain among the 185,934 valid measurements. There are 16,306 missing eligible values and 2,192 measured zeros.

Score absolute errors and R² in physical units. Pool observations across PVTs within each topology, kit and metric. Count design spreads once. MAPE omits only exact zero denominators. Constant or singleton targets have undefined R². The two medians can describe different comparisons. A pass requires MAPE ≤ 10% and R² ≥ 0.9 on the same comparison.

The entries below show **median MAPE (%) / median R² · passes out of 144**. The previous graph is the four-pass, two-seed ensemble from the [rotating study](systems.md), restricted to these same queries. Both new columns show a single frozen model with seed 20261221. The training pool, schedule, loss, scaling and number of forward passes differ from the earlier ensemble.

| Examples per cell | Previous graph | Selected, 9,600 updates | Duration comparison, 38,400 updates |
|---:|---:|---:|---:|
| 0 | 485.05 / −0.265 · 0 | 444.21 / −0.175 · 0 | 407.25 / −0.253 · 0 |
| 5 | 294.86 / 0.144 · 2 | 171.18 / 0.072 · 0 | 159.33 / 0.058 · 2 |
| 10 | 229.67 / 0.435 · 2 | 113.14 / 0.268 · 1 | 111.62 / 0.296 · 5 |
| 20 | 250.62 / 0.602 · 9 | 85.04 / 0.387 · 5 | 81.75 / 0.457 · 10 |
| 50 | 186.96 / 0.709 · 11 | 65.47 / 0.502 · 13 | 56.24 / 0.572 · 13 |
| 100 | 146.28 / 0.754 · 11 | 59.31 / 0.564 · 14 | 53.93 / 0.623 · 15 |

At 100 examples, the selected model reached 53.34% / 0.606 with 10 of 72 passes on ASAP7 and 63.94% / 0.510 with four passes on FreePDK3. Only **two of 72 topology–metric pairs** passed on both kits, folded-cascode gain margin and PMOS-input LDO ground current. The first long fit also passed bandgap supply power on both kits, but its repeat did not. The [second seed](performance/challenge/curves.csv) reached 60.56% / 0.608 with 12 passes at 9,600 updates and 48.57% / 0.620 with 17 passes at 38,400.

### Where accuracy changed

| Test at 100 examples | Previous MAPE / R² | Selected MAPE / R² | Selected passes | Longer MAPE / R² |
|---|---:|---:|---:|---:|
| OTA | 523.97% / 0.857 | 42.13% / 0.795 | 3 / 40 | 28.51% / 0.837 |
| Op-amp | 146.28% / 0.416 | 93.22% / 0.309 | 1 / 42 | 88.70% / 0.328 |
| Bandgap | 260.89% / 0.121 | 212.52% / 0.017 | 0 / 24 | 251.57% / 0.186 |
| LDO | 30.77% / 0.832 | 26.64% / 0.730 | 10 / 38 | 32.44% / 0.784 |

**The percentage improvement comes with a physical accuracy cost.** Against the previous graph the selected model reduced MAPE on 97 comparisons, reduced MAE on 40 and improved R² on 27. Only two of eight first-slot MAEs improved, both LDO load regulation. On ASAP7 the bandgap reference MAE rose from 103.35 to 269.13 mV. Its worst-PVT MAE reached 591.50 mV. The longer fit reduced MAE on 62 comparisons and five first-slot cases relative to the previous graph. See the [per-category curves](performance/challenge/categories.csv) and [per-metric errors with units](performance/challenge/metrics.csv.gz).

At 100 examples the selected model's **pooled MAPE was 9.36 × 10²²%** across 183,742 nonzero measurements. Near-zero ASAP7 `shunt_trim` reference voltages alone account for 99.54% of total absolute percentage error. Keep that result alongside the median. Neither measure reached the target.

### Matched controls and cost

At 100 examples every method scored the same 185,934 measurements. The arithmetic-scale control uses the same training episodes, architecture and seed as the selected model. Its comparison tests the combined effect of scaling and loss. The [local controls](performance/challenge/controls.csv) have no circuit pretraining and use exactly the same support and query designs.

| Method | Median MAPE | Median R² | Passes / 144 |
|---|---:|---:|---:|
| PVT-specific support mean | 962.08% | 0.016 | 0 |
| Matérn GP | 572.70% | 0.620 | 12 |
| Extra Trees | 268.21% | 0.620 | 9 |
| TabPFN v2 | 140.68% | 0.774 | 19 |
| Graph control | 143.76% | 0.720 | 14 |
| Selected graph | 59.31% | 0.564 | 14 |

TabPFN had the most joint passes at 100. At lower budgets missing support can leave individual local fits without labels. Report the common fully scored comparisons per budget, respectively 139, 140, 143, 143 and 144. The neural curves above retain all 144 independently. TabPFN emitted inverse-transform overflow warnings. At 100 every eligible measured value still received a finite prediction.

The [validation fits](performance/challenge/fits.csv) took 2,839.6 summed training seconds across 36 runs. The selected fit took 63.2 seconds. These times exclude data preparation, validation, discarded partial updates after interruptions and earlier runs on a superseded split. None of the earlier split's checkpoints contributed. TabPFN took 48.0 seconds to fit and 170.2 seconds to predict over 1,434 fits across all supported budgets and both splits. The [final evaluation](performance/challenge/evaluation.json) records device and timing details. All 1,728 validation and 240 final task–budget checks passed independent changes to hidden query values and masks across every PVT. No training tasks were empty.

Keep the 24.42M model as a reference for further experiments. Test improvements on new validation designs before making a sizing recommendation. Prioritize the reference-voltage and op-amp failures and require improvements in physical MAE and R² alongside MAPE. No tested budget establishes the accuracy goal.

## Reproduction

Use the [training dependencies](../pyproject.toml) and the pinned [TabPFN v2 checkpoint](../src/anakim/evaluation/transfer.py). Measured runs used Python 3.10, PyTorch 2.6.0+cu124, NumPy 2.2.6, pandas 2.3.3, SciPy 1.15.3, TabPFN 2.2.1 and RTX 4090 GPUs. Run from the repository root. Use a fresh working directory for reports and fresh run IDs when retraining. Reusing a run ID verifies completed fits or resumes the saved optimizer, model, step and RNG states. The commands below run sequentially on one GPU.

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

Omit `--controls` on the last command to export validation and scaling evidence alone. Historical rotation remains available through [explicit fold arguments](systems.md#reproduction). The [shared datasets](dataset.md) and the 220-topology historical results are unchanged.
