# Larger Phase 5 systems in circuit pretraining

This report describes the historical 220-topology experiment. The [current challenge](challenge.md) tests four variants and uses all other topologies for pretraining on the source processes. The released measurements and design splits are unchanged.

**Short training episodes improved five-example transfer on large circuits.** On the eight extra-large Phase 5 topologies, median MAPE fell from 36.25% to 10.20% with the same inference procedure. The new four-pass graph predictor reached 10.08% and R² of 0.849 on those eight. Across all 220 topologies it reached 20.52% and 0.572, leaving the five-example goal open.

At 100 examples, the separate hybrid reached 6.71% and 0.966 on the 84 eligible topologies. It passed 39 more comparisons than the previous ensemble and lost accuracy on op-amps. None of the extra-large circuits qualifies for this budget.

[Source designs by fold](performance/systems/sources.csv) · [Model diagrams](architecture.md) · [Training records](performance/systems/transfer-fits.csv) · [Matched comparisons](performance/systems/comparison.csv) · [Physical errors](performance/systems/blend-metrics.csv.gz) · [Reproduction](#reproduction)

## Data audit

The offline audit reproduced the [205 category–process rows](training-audit.csv) and [36 added target cells](paired-coverage.csv) byte for byte. It verified both manifests, circuit and device bindings, the PVT joins, target order and units, missing measurements, measurement derivations covered by the audit, and split membership of 1,485,728 geometry groups. All 4,777,464 observations of 1,592,488 distinct designs completed. Of these, 1,957,979 observations failed functionality checks. Their finite measurements remain available. Specification compliance was not evaluated.

| Collection | Distinct designs | Stored measurements | Missing eligible values | Nonfunctional rows | Failed final simulations |
|---|---:|---:|---:|---:|---:|
| Phase 1 | 819,908 | 37,266,619 | 1,714,541 | 1,044,448 | 0 |
| Phase 5 | 772,580 | 24,041,519 | 300,517 | 913,531 | 0 |

**Seven transmitter measurements describe the internal oscillator.** The [transmitter bench](../circuits/transmitter/shared/tb_tran.sp) measures early and late tank voltages and cycle times at both control settings before the power amplifier. Its two frequencies and tuning slope use those internal cycle times. We kept all 2,688 readings in the release files for audit and excluded these seven quantities from the model's examples and predictions. The [standalone VCO](../circuits/vco/shared/tb_tran.sp) measures the output itself. We retained its frequency and tuning slope. No measurements were relabeled or simulated again.

This leaves **588 final category–metric pairs** across 42 categories, with 61,305,450 of 63,320,508 eligible values measured. The [two-kit test](performance/systems/transfer-coverage.csv) has 33,776 designs, 101,328 PVT rows, 1,347,354 measured values, 59,218 missing values and 9,440 measured zeros. Of the measured values, 588,976 come from nonfunctional observations. The transmitter still lacks a qualified loaded-output frequency and tuning-slope measurement. These counts establish internal consistency. The [time-step limitations](measurements.md#numerical-checks) and [predictive RF fixture assumptions](paired-targets.md#rf-checks-and-limitations) still apply.

## Which designs reached the model

The previous training pool (`4a7f72e`) required 100 support designs plus 32 queries per topology and process. It already included Phase 5 circuits up to 642 transistors. It skipped every system with 1,000 or more because those cells have only 8 or 16 training designs.

The [paired loader](../src/anakim/dataset/asap7.py) now keeps the previously assigned folds and adds every eligible six-process schematic with 8, 16 or 24 source training designs per cell. The original, balanced and additional reserved clusters stay excluded. Within each fold, the full target clusters are held out on every process, and ASAP7 and FreePDK3 are held out across all topologies. This is stricter than excluding only the exact schematic. A topology can supply training data in another fold. Predictions always come from its own held-out fold.

| Fold | Source topologies | Source designs | Source PVT rows | Phase 5 designs | Phase 5 large topologies / designs | Phase 5 extra-large topologies / designs |
|---|---:|---:|---:|---:|---:|---:|
| 0 | 132 | 455,744 | 1,367,232 | 201,504 | 24 / 2,816 | 8 / 320 |
| 1 | 142 | 457,904 | 1,373,712 | 204,288 | 15 / 2,496 | 4 / 160 |
| 2 | 88 | 453,328 | 1,359,984 | 211,616 | 15 / 2,496 | 4 / 160 |
| Distinct union | 181 | 683,488 | 2,050,464 | 308,704 | 27 / 3,904 | 8 / 320 |

The union adds 118 schematics and 6,400 source designs to the earlier 63-schematic pool. Its 24 categories cover all 24 ordinal output positions. Eighteen categories have no direct training examples in this experiment. The [output inventory](performance/systems/outputs.csv) shows 310, 320 and 295 category–metric pairs with source measurements in folds 0, 1 and 2. Its counts describe available source values before permutations or repeated sampling.

The eight extra-large Phase 5 schematics span flash, resistor DAC, current DAC and sensor hub circuits with up to 1,532 transistors. They contribute 960 source PVT rows with 18,432 measured targets. The [source inventory](performance/systems/sources.csv) distinguishes 101–999 transistors from 1,000 or more. Count each topology–process cell once when combining folds.

### Training schedule

We trained six [graph Transformers](architecture.md) with 24,415,224 parameters, two seeds per fold, 9,600 updates per fit and 24 tasks per update. We kept the [distance penalties and metric permutations](architecture.md#joint-graph-attention), AdamW and an asinh scale of 0.2 times the mean absolute support value for each metric. Every fourth five-support update uses **five examples and three distinct queries** on the short source cells. These 400 updates per fit replace 32-query batches. The other 9,200 updates use the original pool and 32 queries. No training episode borrows a validation or test design. The fixed scaling holdout still reserves these short cells for evaluation.

The [episode audit](../scripts/audit_paired_sources.py) found that both seeds visited every source design at every PVT as support or query. Each fit saw 230,400 tasks and 14,198,400 design–PVT visits including repeats, down from 14,476,800. The comparison holds update count fixed. It changes both the source distribution and the number of query labels per short task. It cannot isolate the effect of transistor count alone.

### Matched five-example results

We compared the [earlier ensemble](performance/ensemble.json) with the [same 18-pass procedure](performance/systems/ensemble.json) on the expanded sources. Both assigned 25% total weight to eight shuffled metric orders. The historical transmitter used internal tank readings as support. To compare identical inputs, the following rows exclude that entire topology. The full current evaluation includes its ten final outputs.

| Matched test population | Topologies | Prior median MAPE / R² | New median MAPE / R² | Prior → new passing both |
|---|---:|---:|---:|---:|
| All except transmitter | 219 | 26.70% / 0.434 | 20.04% / 0.577 | 725 → 1,042 of 6,886 |
| Phase 5 except transmitter | 94 | 15.88% / 0.713 | 11.10% / 0.825 | 454 → 601 of 2,554 |
| Phase 5 large | 29 | 10.09% / 0.775 | 8.06% / 0.869 | 237 → 332 of 1,014 |
| Phase 5 extra-large | 8 | 36.25% / 0.088 | 10.20% / 0.822 | 1 → 60 of 308 |

At five designs the matched joint pass rate rose by 4.60 percentage points. Resampling 114 whole clusters with both kits and all metrics together 5,000 times gave a 95% interval of +0.83 to +9.62 points. This measures uncertainty from the cluster mix. The small query sets and two predictive kits still limit generalization. At 100 examples on the same 84 eligible topologies the 18-pass result **regressed** from 7.39% / 0.968 and 1,094 passes to 7.52% / 0.967 and 1,082 passes. [All matched differences](performance/systems/comparison.csv)

The four-pass graph below passed 62 of 308 defined extra-large Phase 5 triples, with lower MAE on 277 of 312 registered triples compared with the prior ensemble. The eight systems have only 40 test designs across both kits, two or four per cell. All 2,304 applicable observations of individual metrics were measured. Of the four categories, only the two extra-large resistor DACs reached both category medians at five examples, with 8.26% MAPE and 0.942 R².

## Prediction with fewer forward passes

**Use the four-pass graph ensemble as the frozen neural model. Report the graph plus local regression as a separate hybrid.** Both reuse the same two seeds in the query's own fold. Both see identical nested [support sets selected by kernel herding](plan.md#support-selection). Each example costs one distinct design measured at all three PVTs. No target example updates a neural weight.

1. **Direct.** Average the two graph predictions in transformed units in the usual metric order.
2. **Graph.** For K > 0 each seed also predicts with only the 30 sizing coordinates and the visible support context. This repeats the [context dropout](../src/anakim/models/circuit.py) used during pretraining. It removes the other 79 global features and 32 pooled graph features in that pass. Combine this view with the direct one. The design distances and measured support remain available.
3. **Hybrid.** At each PVT fit a kernel ridge regressor to the same support. Combine it with the graph predictions in transformed units. Where any support measurement for a slot is missing, use the neural result for that slot and PVT. At K = 0 all three methods use the two direct predictions. At K = 5 and 10 the selected hybrid also uses only neural predictions.

The [kernel implementation](../src/anakim/evaluation/paired.py) standardizes sizing on the support alone. Drop coordinates with support variance at most 10⁻⁸. Let r be Euclidean distance divided by the square root of the number of retained coordinates, with divisor one when none vary. Use a [Matérn-5/2 kernel](https://gaussianprocess.org/gpml/chapters/RW4.pdf#page=7) with length scale 1.5, plus 0.01 times the standardized dot product. Center each transformed output on its support mean, [solve the support system](https://gaussianprocess.org/gpml/chapters/RW2.pdf#page=10) with a 10⁻⁴ diagonal penalty and restore the mean. These are experimental settings. This local regression differs from the earlier GP control, which pooled all three PVTs and worked in physical units.

We explored the masked view and kernel settings on earlier validation predictions, then [selected weights](performance/systems/blend-validation.csv) on the expanded model's validation queries. For each budget, maximize joint passes over all eligible triples on both kits together. Test masked weights 0, 0.25, 0.5 and 0.75, and local weights 0, 0.25 and 0.5. Break ties by lower local weight, then lower masked weight. The graph-only comparison fixes local weight at zero. The [selected policy](performance/systems/blend-policy.csv) first mixes the two graph views, then mixes that result with the local prediction. GPU and CPU validation selected the same weights.

### Test results

Each cell in the two rightmost columns gives median MAPE in percent, median R² and the count of triples meeting both targets. A triple is a topology, a process and a named metric. We keep nonfunctional responses and measured zeros. Only exact zero denominators are excluded from MAPE. Constant or singleton truths have undefined R². The medians can describe different triples. [All scores by budget and kit](performance/systems/blend-curves.csv) · [Per-metric errors](performance/systems/blend-metrics.csv.gz)

| Support | Eligible topologies | Defined triples | Frozen graph | Hybrid |
|---:|---:|---:|---:|---:|
| 0 | 220 | 6,906 | 100.00 / −4.934 · 8 | 100.00 / −4.934 · 8 |
| 5 | 220 | 6,906 | 20.52 / 0.572 · 1,047 | 20.52 / 0.572 · 1,047 |
| 10 | 136 | 4,095 | 24.73 / 0.697 · 954 | 24.73 / 0.697 · 954 |
| 20 | 128 | 3,847 | 22.82 / 0.761 · 974 | 21.55 / 0.787 · 987 |
| 50 | 84 | 2,244 | 8.54 / 0.958 · 1,012 | 8.13 / 0.957 · 1,046 |
| 100 | 84 | 2,244 | 7.54 / 0.967 · 1,066 | **6.71 / 0.966 · 1,133** |

**Keep coverage fixed to compare budgets.** The 84 topologies eligible at every budget have 33,024 test designs. For the hybrid their median MAPE and R² were 24.56% / 0.705 at five, 14.03% / 0.890 at ten and 10.94% / 0.920 at twenty. At 50, FreePDK3 still missed 10% on both validation and test. The first tested budget meeting both medians on each process remains 100. This costs 16,800 support designs or 50,400 observations on the paired roster. None of the eight extra-large Phase 5 systems can supply 100 examples.

| K = 100 | Graph test MAPE / R² | Hybrid validation MAPE / R² | Hybrid test MAPE / R² | Hybrid test passes |
|---|---:|---:|---:|---:|
| ASAP7 | 5.98% / 0.973 | 4.99% / 0.975 | 5.23% / 0.972 | 617 / 1,122 |
| FreePDK3 | 9.68% / 0.959 | 8.79% / 0.958 | 8.81% / 0.956 | 516 / 1,122 |

At 100, **482 of 1,122 topology–metric pairs** passed both thresholds on both processes, up from 449 with the previous ensemble. The 39 extra passing triples represent +1.74 percentage points, with a cluster bootstrap interval from −0.14 to +3.83. The hybrid improved physical MAE on 1,244 of 2,244 triples and 80 of 168 first-slot comparisons. Median R² fell from 0.968 to 0.966. This benchmark reuses the historical test cases. It provides no independent confirmation or real-process transfer result.

### Where the model still fails

The [receiver and transmitter](paired-targets.md#rf-checks-and-limitations) remain especially uncertain. At five examples, the graph passed zero of 28 registered receiver comparisons and three of 20 transmitter comparisons. These finite-window responses include nonfunctional designs and cannot establish RF yield.

At K = 100, OTA, op-amp and LDO passes changed from 6, 19 and 57 to 8, 13 and 57 respectively. Their hybrid median MAPEs were 138.74%, 90.90% and 26.56%. On ASAP7, nested-Miller gain MAE rose from 13.66 to 21.10 dB, with 30.22 dB worst-PVT MAE. Check the [individual errors](performance/systems/blend-metrics.csv.gz) before using predictions for sizing. The hybrid's **pooled MAPE was 6.14 × 10²¹%** over 1,299,815 nonzero observations. Two ASAP7 `shunt_trim` triples with near-zero reference values and spans dominate it. None of the median results establishes a 10% pooled error.

The [single graph fits](performance/systems/transfer-curves.csv) passed 1,038 and 1,032 test triples at K = 100. The earlier single fits passed 1,047 and 1,042. The [matched validation controls](performance/systems/transfer-controls.csv) reuse the original TabPFN v2, GP and PVT-specific mean results after checking the support and query fingerprints. On 2,241 common K = 100 triples their median MAPEs were 8.90%, 13.84% and 149.90%. The two new single models reached 8.17% and 8.22% on that intersection. No new TabPFN fits, pilot runs or device characterization were needed. All runs reused the same 1,440 independent device points.

## Reproduction

Use the code, release manifests and report tables at commit `e4d3e5c` for exact replay. The [later measurement update](measurements.md#source-training-measurements-for-the-critical-metric-study) changed both release hashes. Run the commands from the repository root with the [training dependencies](../pyproject.toml). The measured runs used Python 3.10, PyTorch 2.6.0+cu124, pandas 2.3.3, NumPy 2.2.6 and SciPy 1.15.3. Two RTX 4090s ran one seed each. Summed training time was 377.4 seconds, excluding input preparation and evaluation. There were no empty tasks. The 3,488 single-fit checks and the [1,744 validation and 1,744 test checks](performance/systems/blend.json) for the blend passed independent perturbations of hidden values and masks. These counts describe tasks checked across budgets, not additional simulations.

Use fresh run IDs to retrain, or reuse a matching ID to resume. Reusing a completed fit verifies the recorded evidence. For the optional local comparison, use the existing control folder or run [the control script](../scripts/transfer_controls.py) with the pinned TabPFN checkpoint. If the checkpoint and control folder are unavailable, omit `--controls` in the training commands below.

```sh
python3 scripts/transfer_controls.py --device cuda:0 --out "${ANAKIM_WORKDIR:-$PWD}/runs/experiments/all42-controls" \
    --tabpfn-checkpoint "$HOME/.cache/tabpfn/tabpfn-v2-regressor.ckpt"
```

The archived scores use GPU inference. Repeating `support_blend.py` with `--device cpu` in a separate output directory matched the support digest, policy, score coverage and all 161,400 validation and test pass flags across the three methods. Across the summary rows the maximum absolute difference was below 0.0004 percentage points for median MAPE and 0.00003 for median R². The CPU replay verifies numerical agreement on the same designs, without adding independent test evidence.

```sh
export OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 OMP_NUM_THREADS=1 TABPFN_DISABLE_TELEMETRY=1
r="${ANAKIM_WORKDIR:-$PWD}/runs/experiments"
out="${ANAKIM_WORKDIR:-$PWD}/runs/source-round"
mkdir -p "$out"
python3 scripts/datasets.py --jobs 12 --audit-training "$out/training-audit.csv"
python3 scripts/audit_imports.py --paired-targets > "$out/paired-coverage.csv"
cmp docs/training-audit.csv "$out/training-audit.csv"
cmp docs/paired-coverage.csv "$out/paired-coverage.csv"
python3 scripts/audit_paired_sources.py --out "$out/sources.csv" --outputs "$out/outputs.csv"
python3 -m unittest discover -s tests
for seed in 21 22
do
    python3 scripts/paired_performance.py --run-id "systems-$seed" --device cuda:0 \
        --methods distance_permuted --modes asinh_mid --depths 41 --folds 0 1 2 \
        --interval 2400 --seeds "202612$seed" --herding
done
python3 scripts/report_geometry.py --out "$out/singles" --controls "$r/all42-controls" \
    --runs "$r/systems-21" "$r/systems-22"
python3 scripts/ensemble_performance.py --device cuda:0 --out "$out/permutations" \
    --fits "$r"/systems-2[12]/distance_permuted-asinh_mid-*
python3 scripts/support_blend.py --device cuda:0 --out "$out/blend-gpu" \
    --fits "$r"/systems-2[12]/distance_permuted-asinh_mid-*
python3 scripts/compare_systems.py --systems "$out/permutations" --blend "$out/blend-gpu" \
    --out "$out/comparison.csv"
```

The [matched comparison](../scripts/compare_systems.py) also runs directly from the portable tables. Set both `--systems` and `--blend` to `docs/performance/systems`. The default prior is `docs/performance`. The names `prior` and `extended` denote the previous and current 18-pass ensembles, `direct` the two-seed average, `graph` the four-pass graph and `hybrid` the graph with optional local regression.
