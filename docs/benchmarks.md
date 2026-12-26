# Imported benchmark circuits

The initial import added 1,530 topologies and 25,020 distinct designs to the [two releases](dataset.md). This report includes the DC confirmations. The later [Git adaptations](git-circuits.md) are counted separately. Their 75,060 observations use the same three [operating conditions per process](dataset.md#processes-and-operating-conditions) as the other tables. Each category has one performance table and one aligned audit table. The original test intersections and the 32-topology balanced benchmark remain fixed.

HSPICE measured **988,995 of 1,057,392 eligible values (93.53%)**. The [import audit](benchmark-coverage.csv) counts designs, observations, missing values, nonfunctional responses and rejected production attempts by category and process. Every observation has measurements. [Point-by-point DC confirmation](#confirmed-input-ranges) recovered 123 input ranges. The 68,397 remaining blanks are measurements whose criteria were unmet.

Only 17,799 observations passed the circuit functionality checks, including five of the 1,152 regulator observations. The width and bias draws give broad coverage of adapted topologies. Treat these data as measurements over that design space. They do not estimate the yield of the source designs. Specification compliance was not evaluated.

| Process group | Distinct designs | Observations | Eligible values | Measured | Missing | Nonfunctional observations | Rejected attempts |
|---|---:|---:|---:|---:|---:|---:|---:|
| Real | 21,468 | 64,404 | 838,224 | 800,757 | 37,467 | 49,902 | 530 |
| Predictive | 3,552 | 10,656 | 219,168 | 188,238 | 30,930 | 7,359 | 22 |
| **Total** | **25,020** | **75,060** | **1,057,392** | **988,995** | **68,397** | **57,261** | **552** |

HSPICE N-2017.12-SP2 produced 1,060 qualification runs and 27,644 accepted production runs. A run may cover multiple designs. Forward and reverse runs check the same observations. The 552 rejected attempts appear in the production evidence alongside retries. The count excludes exploratory trials outside the published campaigns.

## Inputs and selection

[Source pins](../configs/benchmark_sources.json) identify the files and checksums. The downloaded originals live under `data/sources/benchmarks` in the workspace. All five collections are verified before selection. Use [the source register](benchmark-circuits.csv) and [the SKY130 register](sky130-circuits.csv) to trace individual decisions.

| Source | Download and selection |
|---|---|
| [LOADBench](https://zenodo.org/records/21759759) | All 101 combined circuit and testbench files, reduced models and 707 circuit sidecars. The ZIP reader skips simulation-history CSVs and nested archives. Seventeen amplifiers meet the size rule. |
| [AnalogGym](https://github.com/CODA-Team/AnalogGym/tree/0a9d1390ade361e2b4a2d33181e22367edbb8afc) | Complete repository. Keep 17 amplifiers, two regulators and the PLL charge pump. Use the Spectre definition for Qu_LEC because its SPICE file is empty. The second regulator is under design variables. The PLL library requires Cadence. Three voltage references are available through the SKY130 collection. |
| [Analog Circuits SKY130](https://huggingface.co/datasets/pphilip/analog-circuits-sky130) | Both configurations, including failed cases. Group 130,409 observations into 63,354 base circuits. Of 3,210 large bases, 1,681 repeat connectivity, 18 have direct AnalogGym implementations and 18 lack a supported port or device mapping. Keep 1,493. |
| [AICircuit](https://github.com/AvestimehrResearchGroup/AICircuit/tree/eaf803a6b17151bd44b7ec1bbcc36a8a8897d751) | Complete repository. All 11 Spectre netlist views across nine circuits contain at most 18 transistors. |
| [Analog Design Bench](https://huggingface.co/datasets/Arcadia-2026/analog-design-bench) | Complete [repository](https://github.com/Arcadia-1/analog-design-bench) and task metadata. Twenty-nine of 50 reference DUTs meet the size rule. The authors reserve this benchmark for evaluation. Keep its CC BY-NC 4.0 solutions and 275 reference metrics in the local source area only. |

Count instantiated MOS and bipolar devices after expanding the DUT hierarchy, excluding fixtures, unused cells, fingers and multipliers. Exclude circuits with fewer than 20 transistors. Exactly 20 qualifies for this import and remains outside the four scale tiers. The canonical graph compares device polarity, named terminals and net incidence, ignoring instance names, internal net names and sizes. Recheck portable connectivity across both phases after substitution. For SKY130, model names override inconsistent MOS type labels. Use the source base ID to recover every sweep sibling.

The local `sky130/source_measurements.csv.gz` preserves native units, masks and upstream splits for all 30,786 large-case source observations, including 589 failures. The local `adb/evaluation.csv` preserves authors, units, task IDs and upstream reference values. Neither file supplies HSPICE labels. In particular a generic amplifier fixture cannot establish the regulation, switching or oscillation performance of unrelated circuits.

## Simulation scope

| Source and category | Topologies | Processes | Designs per cell | Train / validation / test |
|---|---:|---:|---:|---:|
| LOADBench and AnalogGym op-amps | 34 | 6 | 32 | 24 / 4 / 4 |
| AnalogGym LDOs | 2 | 6 | 32 | 24 / 4 / 4 |
| AnalogGym charge pump | 1 | 6 | 32 | 24 / 4 / 4 |
| SKY130 response measurements | 1,493 | SKY130 only | 12 | 8 / 2 / 2 |

The initial sample budgets favor topology coverage. A family shares the random draw of characterized widths and the partition of every geometry. Use `family_group_id` and the graph cluster when constructing new holdouts. Imported designs are outside the historical benchmark. The schedules and sources are in [benchmarks.json](../configs/spaces/benchmarks.json) and [sky_circuits.json](../configs/spaces/sky_circuits.json).

These are new characterizations of adapted circuits. The DUTs preserve transistor connections while substituting the release's model bindings, lengths and sizing grids. Widths use the process size unit. Op-amp and LDO sizes share input, mirror, drive, tail and where applicable sink controls. Bias currents scale with the bias fraction of VDD and compensation capacitors use the swept pF value. The basic regulator uses the release's 100 kΩ and 400 kΩ divider. Probe the active regulator at its feedback input gate. Use the existing [21 op-amp and 19 regulator targets](dataset.md#multi-metric-performance-targets) with all associated DC, AC, noise, loop and transient analyses. Each pump size controls a switch or current branch. The pump drives a midrail meter with independent and simultaneous 10 ns pulses. Report signed source and sink currents, mismatch, idle and overlap currents, recovery error, mean currents and supply power. Both steady steering directions must exceed 1 nA.

For the SKY130 adaptations, `width` and `mir` set the NMOS and PMOS widths. `vb` is a fraction of VDD for exposed bias pins and a scale for bias currents. Some circuits have no adjustable bias input. Regularize fixed resistors, capacitors and inductors to 10 kΩ, 1 pF and 1 µH. Bipolar and diode elements use the simple models printed in the DUT. They have no process-specific device curves. A 10 kΩ base resistor limits the directly biased PNP junction in `sky_at_0753`. Ninety circuits that encountered operating-point failures in the first sweep use [zero stored energy](../configs/spaces/startup.json) for all PVTs. Inspect `initialization` and `base_resistance_ohm` on the condition.

### SKY130 response targets

Each 500 ns transient provides initial, early and final output voltage, minimum and maximum output voltage, late ripple, output change, initial and final supply current and average supply power. A step begins at 100 ns. Voltage averages cover 70–95, 200–240 and 450–500 ns. Peak excursions cover 100–500 ns and late ripple covers the final 50 ns. Positive current denotes draw from the metered supply. Ideal external controls are outside that meter. These finite-window tests characterize circuit response. They do not establish RF, steady-state converter or full specification performance.

| Category | DUTs | Additional measurements |
|---|---:|---|
| `gainstage` | 185 | First-output step gain for a 0.1 VDD input change |
| `passbank` | 394 | Regulation and droop under a load conductance change from 5 to 15 µS |
| `biasref` | 244 | Line regulation from 95 to 100 percent of nominal supply |
| `samplebank` | 378 | Step gain and hold error after a 0.25 to 0.75 VDD input transition |
| `clockbank` | 29 | Peak absolute feedthrough during complementary clock reversal |
| `lcstage` | 249 | Gain from the first control input with all other controls fixed |
| `slicer` | 9 | Decision margin at the first output across a polarity reversal |
| `tuning` | 4 | Output peak-to-peak swing after a control step |
| `currentstage` | 1 | Output current and change into a 10 kΩ load |

The [conversion functions](../src/anakim/performance/benchmarks.py) define signs, thresholds and functionality checks. Keep every measured response, including nonfunctional outcomes. No tuning or clockbank observation met its functional check and only 12 samplebank observations did. Avoid using these sets for functional-only comparisons. Missing crossings have explicit reason codes. Historical optimization and confirmation records apply only to their original designs.

## Reproduction

Start with the two collections through the [array expansion](measurements.md#reproduce-the-expansion), the [pinned PDKs](../pdks/README.md), HSPICE and its license. Install the `benchmarks` extra for source regeneration. Omit `--download` to use the verified snapshots. Continue with the [point confirmations and Git circuits](git-circuits.md#reproduction). On an expanded checkout, run the last command alone to audit the published data.

```sh
python3 scripts/import_circuits.py --download
python3 scripts/collect_benchmarks.py --run-id imported-pilot --pilot --jobs 6
python3 scripts/collect_benchmarks.py --run-id imported-grid --jobs 12 --settings configs/spaces/benchmark_retries.json
python3 scripts/collect_benchmarks.py --run-id sky-pilot --sky --pilot --jobs 6
python3 scripts/collect_benchmarks.py --run-id sky-grid --sky --jobs 12
python3 scripts/datasets.py --benchmarks sky-grid sky-pilot --jobs 6
python3 scripts/datasets.py --benchmarks imported-grid imported-pilot --jobs 6
python3 scripts/datasets.py --audit-training runs/training-audit.csv --jobs 6
```

For an interrupted collection, supply a fresh run ID and list the previous IDs after `--reuse`. A saved attempt must match the rendered deck, exact row mapping and raw output. Qualification compares three singletons and both batch orders per representative fixture at nominal temperature. Production checks both orders across the full draw. See `benchmark_pilot.csv`, `attempts.csv`, `corrections.csv` and the `benchmarks` manifest entry for the retained evidence. Original input snapshots live under `data/sources/<run>` and simulator listings under `runs/hspice/<run>`.

### Solver retries and missing measurements

The [retry settings](../configs/spaces/benchmark_retries.json) apply only to the named test, circuit, process, corner and temperature. Offsets are zero-based positions in the original draw. `batch` limits the number of designs per job. `isolate` splits a block into singletons and `overrides` selects individual solver controls. All settings preserve the parameter draw and stimulus levels. Two-design batches let HSPICE complete the full 25 µs step test on oscillating amplifiers. Some FreePDK3 workers outlasted the original launcher timeout. The workspace retains the preliminary timeout records. Use the worker results only after a clean HSPICE conclusion, complete raw measurements and row-by-row replay. New runs allow up to six hours per step sweep.

For DC tracking, use tighter voltage tolerances or an initial output-voltage estimate. For DC range, vary Newton controls or take smaller steps between the same 21 sample points. The endpoint fixture uses two independent open-loop copies at the two measured input extremes. The original common mode is 0.65 VDD with input voltages 0.60 and 0.70 VDD in opposite orders. All copies share only ideal voltage sources.

Discard a sweep if the solver raises its minimum conductance. After repeated failures, isolate each design. If the follower still needs extra conductance or HSPICE explicitly aborts for DC nonconvergence, record both rejected attempts and run the independent output-swing measurement in both orders. If direct endpoint solves still raise the conductance, sweep the supply from zero to the requested value with the input and bias ratios fixed. Record only the two limits at the requested supply. The listing is the raw evidence when the aborted job emits no measurement file. An `unconfirmed_operating_point` mask preserves the missing input range alongside valid output swing and other measurements. A timeout alone never triggers this fallback.

## Confirmed input ranges

The first campaign measured 988,872 values and left 68,520 eligible blanks. The last 123 unconfirmed input ranges came from three amplifiers. For each original design and condition, disconnect the independent open-loop copy. Solve the same unity-gain follower at each input from 0 to VDD in increments of 0.05 VDD. Use an independent DC operating point at exactly that voltage. A sweep beyond the requested input can fail even when the requested point converges.

| Topology | SKY130 | GF180MCU | FreePDK45 |
|---|---:|---:|---:|
| `ag_peng_iac` | 62 | 14 | 4 |
| `ag_peng_tcfc` | 36 | 0 | 0 |
| `lb_threestagea_a1_1_6` | 0 | 0 | 7 |
| **Total** | **98** | **14** | **11** |

Require two [solver settings](../src/anakim/simulation/followers.py) per input, with agreement within 0.1% relative or 1 µV absolute. Reject any raised minimum conductance. The [point register](../data/releases/phase1/follower_points.csv.gz) records 5,166 accepted readings and 411 rejected attempts, comprising 368 license checkout failures and 43 raised-conductance solves. These are follow-up attempts, separate from the original 552 production rejections. Join `design_id` and `condition_id` to the op-amp table and use `sample` for the input index. The [verifier](../src/anakim/dataset/followers.py) reconstructs the longest contiguous interval within 2% of VDD of the applied input, interpolating the edges. Three confirmed widths were zero. All independent output swings and functionality labels stayed fixed.

## Training grid alternatives

The remaining 65,755 op-amp blanks and 2,642 LDO blanks have physical reasons. The most frequent were small steps (19,436), missing rise or fall crossings within the window (24,733 combined) and missing loop-unity crossings (9,077). These criteria depend on the original design, stimulus and observation window. Increasing a deadline or changing the bias would answer a different measurement question.

The [training grid search](measurements.md#retuning-designs) evaluated 4,366 affected training designs. It found a setting with all eligible values for 1,175 designs and partial improvement for 2,465. For 726 designs no setting met the constraints. Each alternative has the same topology and PDK, retains every available metric and preserves every functional PVT. Across the 51,198 training gaps, these links lead to 12,657 measured op-amp values and 709 measured LDO values at other settings. Multiple sources may refer to one setting. No link changes a source label or uses a validation or test design.

Run `python3 scripts/audit_imports.py` for the [initial coverage report](benchmark-coverage.csv). Use `python3 scripts/audit_retunes.py --imports --csv runs/imported-retunes.csv` and exclude `git_` topologies to reproduce the initial training counts.

## Source attribution

The LOADBench adaptations are based on [the Zenodo record](https://doi.org/10.5281/zenodo.21759759) by M. Leibl et al., [publication](https://doi.org/10.1145/3831599.3840321), under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Retain the [AnalogGym license](licenses/benchmarks/AnalogGym-BSD-3-Clause.txt), [SKY130 notice](licenses/benchmarks/NOTICE), [Apache license](licenses/benchmarks/LICENSE) and [component licenses](licenses/benchmarks/LICENSES/). The sizing, models, stimulus and measurements described here are Anakim adaptations.
