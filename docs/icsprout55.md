# ICsprout55 and analog circuit expansion

**ICsprout55 has 50,655 designs across 70 cells and all 42 categories.** The [pretraining audit](pretraining.md) added 39,696 training designs and then [7,011 switch designs](pretraining.md#sampler-and-multiplexer-measurements) after the [first repair campaign](functional.md). Of 151,965 observations, 146,081 pass the original functionality checks. All 5,884 failures retain their valid measurements. The releases contain 1,997,740 of 2,000,046 eligible final values on this kit. Joint and cross-topology training use 66 cells. Cross-technology and deployment use all 70.

The rest of this report describes the original expansion, including validation before the repairs. It added 7,456 designs, 22,368 observations and 329,221 measured final values across seven processes. The [original eight evaluation cells](plan.md#joint-holdout) stay fixed.

[Dataset usage](dataset.md) · [New measurements by cell and split](performance/extension/additions.csv) · [Qualification](../pdks/README.md#icsprout55-source-process) · [Frozen validation](#frozen-validation) · [Reproduction](#reproduction)

## What was measured?

| Campaign | Cells | Train | Validation | Test | PVT observations |
|---|---:|---:|---:|---:|---:|
| ICsprout55 | 46 | 3,264 | 184 | 264 | 11,136 |
| PMOS-input OTA and LDO extensions | 24 | 2,880 | 0 | 0 | 8,640 |
| Current-mode bandgap | 6 | 792 | 24 | 48 | 2,592 |
| **Total additions** | **76** | **6,936** | **208** | **312** | **22,368** |

All 22,368 observations completed. Of those, 8,395 failed the circuit's functionality check. The release retains independent measurements from those observations.

| Circuit group | Designs | Observations | Functional observations | Measured final values |
|---|---:|---:|---:|---:|
| All ICsprout55 cells | 3,712 | 11,136 | 7,159 | 151,104 |
| Original-kit PMOS-input OTAs | 1,488 | 4,464 | 4,208 | 78,466 |
| Original-kit PMOS-input LDOs | 1,392 | 4,176 | 42 | 72,045 |
| Original-kit current-mode bandgaps | 864 | 2,592 | 2,564 | 27,606 |

**The LDO additions mainly cover failure cases.** Just 1.01% of their observations passed, matching the prior sample. Most missed the output voltage range. The [gate-drive check](performance/extension/ldo-drive.csv) found no clear polarity reversal. More simulations at these same tied widths are unlikely to establish performance on well-regulated designs. The [matched sizing study](functional.md#regulator-design) followed up on this result.

The [new process roster](../configs/spaces/icsprout55.json) includes a target and a different schematic in each of the four transfer categories, plus one schematic in every other category. The 20 larger draws have 132/4/8 train, validation and test designs. The eight array and ten response categories and eight RF categories have 24/4/4. These smaller budgets retain distinct sizing groups and limit the cost of large circuits and long RF traces. The new process contributes **42 cells** to the joint control and topology transfer, and **46** to technology transfer and deployment. All use the train split only.

The [PMOS and bandgap draws](../configs/spaces/analog_extension.json) extend `git_alfio_raffc_deg`, `git_fan_smc_deg`, `ag_basic` and `git_lead_ldo` to 132 training designs per original process. Each can now supply 100 examples and 32 queries in training. This adds 960 train designs across ASAP7 and FreePDK3 and 1,920 on the earlier source processes. The [new current_sum circuit](../circuits/bandgap/current_sum/dut.sp) uses a MOS error amplifier, resistor branches and current mirrors in place of an ideal voltage sum. The PNP pair still uses a shared external model. This limits the process fidelity of the bandgap measurements.

### Temperature checks on the new bandgap

The DC solve and a circuit starting from zero supply can reach different operating points. We checked [startup at 12 temperatures](current-sum.md) for every new bandgap design. The [temperature table](../data/releases/phase1/temperature_checks.csv) retains 10,368 voltages, the DC minimum, maximum and mean, and the run and row links. If any of those statistics differed by more than 0.1% and 1 µV, the nominal `tempco_ppm_c` was masked as `solver_disagreement`.

This affected **42 of 864** temperature coefficients, 24 on ASAP7 and 18 on FreePDK3. No ramp value replaced a DC label. Other measured outputs stayed available. The [30 nominal traces](performance/extension/analog-waveforms.csv) from the analog additions passed 54 comparisons against the primary measurement files.

## ICsprout55 results and limits

**151,104 of 153,408 eligible final values were measured (98.50%).** All 11,136 observations completed. Of them, 3,977 failed the functionality check. Their 54,709 measured values remain available. Missing targets retain their reasons and masks. The seven internal transmitter probes are excluded from these counts.

Seven of 42 categories had no functional observation in the initial draw. The affected cells were `passbank`, `currentport`, `currentstage`, `slicer`, `tuning`, `receiver` and `transmitter`. Each covers one schematic with 32 designs. These results describe the tested sizing and loads. They do not establish that a category cannot work on the process. RF measurements describe the fixed time window. No specification or silicon validation was performed.

The [revised schematics](functional.md#the-seven-icsprout55-categories) keep these original rows and add 410 functional observations in the seven categories.

The [upstream preview kit](https://github.com/openecos-projects/icsprout55-pdk/blob/c8af27462417697b366abfd0d438295e0a8517e6/README.md) is intended for education, academic research and small-batch test tapeouts. It prohibits commercial mass-production tapeouts. The protected model files remain local.

### Simulation checks

- HSPICE W-2024.09-SP1 used the official [pre-layout SVT models](../configs/pdks/icsprout55.json) at 1.2 V. The three operating points were FF at −40 °C, TT at 25 °C and SS at 125 °C. Gate sweeps covered eight drawn widths, both polarities and five gate voltages. The [device checks](performance/extension/ics55-qualification.csv) include single and parallel devices.
- All [18 analytic checks](performance/extension/analytic.csv) passed for the [reference fixtures](../scripts/check_measures.py). The 134 nominal circuit benches required 670 simulator calls for three single designs, a batch and its reverse. The accepted grid used another 990 calls. The [waveform check](performance/extension/ics55-waveforms.csv) reconstructed one primary measurement in each of the 46 cells from 158,339 printed samples. The largest absolute voltage discrepancy was 18.9 µV.
- Matrix reordering affected the PA and charge pump. The [solver settings](../configs/spaces/icsprout55_solvers.json) start these benches with pivoting and split the TT and SS pump sweeps into groups of six. Rechecking isolated rows cleared eight disputed pump results. The transmitter used four-row batches. A finer sweep resolved an order-sensitive transmitter reading. Stimuli, design IDs and tolerances stayed fixed.
- HSPICE suppresses the text of some protected-model warnings. The logs also flag terminations on auxiliary sources, ideal integrator nodes with no DC path and absent threshold crossings. Keep the [measurement definitions and numerical limits](measurements.md#numerical-checks) with the data. The new simulator build differs from earlier collections.

## Audit and training

The release manifest records each additional design count, model revision, source checksum and simulation run. The [publisher](../src/anakim/dataset/extension.py) preserves the exact compressed bytes of each prior measurement and audit table. It appends rows only after replaying their measurements and links. Current totals are in `cells.csv`. Use run, batch and row together, since a later run can reuse a batch name.

The [audit](performance/extension/audit.json) checks the original support prefixes and all held-out split fingerprints. The [sampling check](performance/extension/sampling.csv) replays the planned task indices at both seeds. When the 100-example tasks alone cannot cover a large training cell, they visit designs missed by smaller budgets first. The update count, task frequencies and evaluation distribution stay fixed. A row can be a support or a query. Visiting a row does not supervise every output.

The [joint training split](performance/extension/coverage.csv) has measured examples for every one of the [591 final outputs](performance/extension/outputs.csv). The original eight cells still have 1,848 validation designs with 25,747 measured values and 3,696 test designs with 51,498 measured values for the five requested metrics per category.

The [timings](performance/extension/cost.csv) separate the 1,600 pilot calls from the 3,248 accepted grid calls. Summed HSPICE seconds include license checkout and exclude superseded experiments, [device characterization](../pdks/README.md#icsprout55-source-process), waveform checks, independent temperature ramps and extra LDO diagnostics. No new target support simulations were needed.

## Frozen validation

**With the previous training recipe, median MAPE fell in all four comparisons. Fewer outputs met both accuracy thresholds.** A pass requires MAPE ≤10% and R² ≥0.9 for one metric on one circuit and process. The table uses the same 100 examples per cell and 1,848 validation designs throughout. No test predictions entered this study.

| Study | Seed | Passes out of 40, before → after | Median MAPE, before → after | Median R², before → after |
|---|---:|---:|---:|---:|
| Technology | 20261221 | 13 → 12 | 16.46% → 16.37% | .913 → .922 |
| Technology | 20261222 | 13 → 10 | 17.61% → 16.72% | .918 → .921 |
| Topology | 20261221 | 11 → 10 | 32.37% → 24.56% | .869 → .850 |
| Topology | 20261222 | 10 → 10 | 25.81% → 24.15% | .884 → .847 |

ASAP7 OTA gain-bandwidth product lost its technology pass on both seeds. The first topology run lost the ASAP7 OTA transconductance pass. The largest improvement in first-seed topology median MAPE was in bandgaps, from 69.32% to 36.53%. The [previous validation](transfer-study.md#validation) and [new scores](performance/extension/validation.csv.gz) compare the entire expansion and the resulting sampling order. They cannot isolate the contribution of one kit or circuit.

### Training mix

We retrained the shared 4,776,209-parameter model from scratch for 38,400 joint updates per seed. Every continuation started from its seed's joint model and ran 9,600 more updates. The joint control continued with uniform sampling. The two transfer studies used [device-current attention](architecture.md#transfer-experiments) throughout. Each score comes from a single frozen fit.

For technology transfer, give extra weight to the four target schematics on the five source processes. For topology transfer, give extra weight to the 25 alternative topologies with at least 132 training designs on each target process. The sampling weight for these cells was 12 or 15. Other large cells in the four categories received weight 2 and the rest received 1. Weights of 18 and 24 left some topology training observations unvisited in a schedule check and were excluded before fitting. Small cells received one complete pass at five examples per task.

The second adjustment changed how often the two sampled outputs came from the five requested metrics in a category. We checked that the task sequence was identical within each weight setting. We ranked the four recipes by total passes on seed 20261221 across both studies, using the [existing tie breakers](transfer.md#validation). The repeat seed had no role in ranking.

| Training weight | Requested metrics | Technology passes / median MAPE / median R² | Topology passes / median MAPE / median R² |
|---:|---:|---:|---:|
| 12 | 50% | 12 / 16.37% / .922 | 10 / 24.56% / .850 |
| **12** | **90%** | **13 / 15.71% / .931** | **10 / 26.99% / .861** |
| 15 | 50% | 12 / 16.22% / .928 | 10 / 24.18% / .861 |
| 15 | 90% | 12 / 16.89% / .925 | 10 / 26.82% / .853 |

**The selected recipe uses weight 12 and draws from the requested metrics on 90% of eligible tasks.** On the repeat it passed 12/40 for technology (17.15% median MAPE, .926 median R²) and 10/40 for topology (25.01%, .830). Twelve technology comparisons and ten topology comparisons passed on both seeds. No op-amp comparison passed. Keep the earlier frozen models as the test reference. The new validation scores do not establish a consistent improvement in pass count.

At the same total update count the joint control passed 9/40 on each seed. Its median MAPE was 30.97% and 34.69%, with median R² of .854 and .835. Before the continuation the joint model passed 8/40 on each seed.

The four target categories accounted for 58.2% of the selected technology tasks and 69.3% of the selected topology tasks. All 20 fits together used 1,216.9 summed RTX 4090 training seconds, excluding data preparation and scoring. All 240 checks that predictions ignore hidden query labels passed.

The [fit records](performance/extension/fits.csv) include counts, timings, median scores and pooled MAPE. Pooled MAPE is dominated by [near-zero ASAP7 bandgap voltages](precision.md#numerical-sensitivity). We retained all signed values and excluded only exact zeros from MAPE. The [validation record](performance/extension/validation.json) pins both releases, the original query list, the scores and the selected exports.

## Reproduction

Start with the [parent release](https://github.com/ShenShan123/Anakim/tree/7d96b98fea3594b36e8b616d10ca1d0bbe54247f/data/releases) in a separate work directory under `data/releases/phase1` and `data/releases/phase5` for a rebuild. Use the current code, the [pinned PDK setup](../pdks/README.md) and an HSPICE license. Follow the [device characterization commands](../pdks/README.md#icsprout55-source-process) first. To reproduce this historical expansion use [the corresponding code](https://github.com/ShenShan123/Anakim/tree/4602f4d). For the latest releases, follow the [subsequent collection](functional.md#reproduction) or verify the published data offline.

```sh
export OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 OMP_NUM_THREADS=1
python3 scripts/check_measures.py --run-id ics55-analytic
python3 scripts/collect_benchmarks.py --icsprout55 --run-id ics55-pilot --pilot --jobs 8
python3 scripts/check_extension_waves.py --pilot ics55-pilot --run-id ics55-wave
python3 scripts/collect_benchmarks.py --icsprout55 --run-id ics55-final --jobs 8
```

The commands above use the final solver controls directly. In the original collection, the successful earlier batches were verified and reused. Reuse can change the recorded run IDs and elapsed times. The manifest records the exact attempt history of accepted rows.

Collect the six-process additions and their independent checks. Publish the two campaigns together. The rebuild keeps a backup under `runs/replaced/` and checks both staged releases before installation.

```sh
out="${ANAKIM_WORKDIR:-$PWD}/runs/ics55"
mkdir -p "$out"
python3 scripts/collect_analog_extension.py --pilot --run-id analog-qualify --jobs 8
python3 scripts/collect_analog_extension.py --run-id analog-traces --waveforms analog-qualify --jobs 8
python3 scripts/collect_analog_extension.py --run-id analog-ramps --ramps --jobs 6
python3 scripts/collect_analog_extension.py --run-id analog-grid --jobs 8 \
    --settings configs/spaces/analog_solvers.json
python3 scripts/datasets.py --extension ics55-final ics55-pilot --analog analog-grid analog-qualify \
    --jobs 12 --audit-training "$out/training.csv"
```

### Check the published releases offline

```sh
out="${ANAKIM_WORKDIR:-$PWD}/runs/functional-checks"
mkdir -p "$out"
python3 scripts/datasets.py --audit-training "$out/training.csv" --jobs 12
python3 scripts/audit_design_ranges.py --out "$out/ranges.csv"
python3 scripts/audit_transfer_variants.py > "$out/variants.csv"
python3 scripts/report_extension.py --out "$out"
python3 scripts/audit_focus.py --critical --axis joint --out "$out/joint"
cmp "$out/joint/queries.json" docs/performance/challenge/queries.json
python3 -m unittest discover -s tests
```

### Retrain and score validation

These scores and hashes refer to the [original seven-process tree](https://github.com/ShenShan123/Anakim/tree/4602f4d). A new run on the current releases includes the additional training designs. Use the [training environment](../README.md#workspace-setup). The commands below write checkpoints locally and export a frozen model per study and seed.

```sh
out="${ANAKIM_WORKDIR:-$PWD}/runs/ics55"
for seed in 20261221 20261222; do
    python3 scripts/metric_performance.py --run-id ics55-joint --steps 38400 --interval 4800 \
        --seed "$seed" --device cuda:0
done
python3 scripts/transfer_axes.py --parent-run ics55-joint --out "$out/fits" --axis joint \
    --runs uniform --seeds 20261221 20261222 --device cuda:0
for axis in technology topology; do
    python3 scripts/transfer_axes.py --parent-run ics55-joint --out "$out/fits" --axis "$axis" \
        --runs matched_drive matched_both matched_drive_15 matched_both_15 \
        --seeds 20261221 20261222 --device cuda:0
done
python3 scripts/report_source_validation.py --parent-run ics55-joint --fits "$out/fits" \
    --out "$out/model_report"
```
