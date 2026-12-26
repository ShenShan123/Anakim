# Git circuit adaptations

This campaign adds **34 distinct schematics across the 29 categories available at the time**. Each addition is medium (31 circuits) or large (three). The smallest has 22 transistors and the largest has 186. The [roster](../configs/spaces/git_circuits.json) identifies each source member, topology cluster, device count and scale. Including the subsequent array power and port measurements, this cohort has 70,013 of 73,944 eligible values. The counts below describe the original collection. [Current audit by class and process](git-coverage.csv)

The [two datasets](dataset.md) contain 1,908 new designs at 159 topology–process combinations. Three operating conditions per design give 5,724 HSPICE observations. Phase 1 gained 14 topologies and 828 designs. Phase 5 gained 20 topologies and 1,080 designs.

The original HSPICE campaign yielded **60,941 of 64,872 eligible values (93.94%)**. All 326 category–metric pairs in this campaign have measurements. Twenty categories have complete coverage. The 3,931 remaining blanks have explicit reasons, including 714 small steps, 584 missing loop-unity crossings and 372 responses without 1 dB compression. Every scheduled observation completed. Specification compliance was not assessed.

| Process group | Designs | Observations | Eligible | Measured | Missing | Functional | Nonfunctional |
|---|---:|---:|---:|---:|---:|---:|---:|
| Real | 1,008 | 3,024 | 34,272 | 31,929 | 2,343 | 1,417 | 1,607 |
| Predictive | 900 | 2,700 | 30,600 | 29,012 | 1,588 | 1,728 | 972 |
| **Total** | **1,908** | **5,724** | **64,872** | **60,941** | **3,931** | **3,145** | **2,579** |

No new differential-chain, gain-stage or slicer observation passed the functionality checks. Only three of 216 LDO observations passed. Use the valid measurements in those rows with their masks. These draws cannot support functional-only comparisons in the first three categories. All 36 clock-bank and all 36 tuning observations passed their finite-window checks. Those tests do not establish steady-state operation.

HSPICE N-2017.12-SP2 passed 543 nominal qualification tests with 2,715 single and batch runs. Production covered 1,617 test and condition combinations. The 3,569 accepted runs include 3,234 forward and reverse sweeps, 333 isolated repeats after matrix rebuilds and two finer sweeps to reconcile a FreePDK3 comparator result at 25 °C. The earlier pilot failed 31 license checkouts and 17 IHP compilation attempts. Reducing concurrency and supplying the compiler paths resolved them. Only the 995 verified pilot runs reused in qualification enter the release.

The [training grid search](measurements.md#retuning-designs) found alternative settings with measurements for 1,167 of the 2,598 training gaps in this campaign. The original settings retain their masks. The remaining 666 validation and 667 test gaps were outside the search.

The [hierarchical expansion](modules.md) reuses the pinned SkyWater cells. Its measurements and qualification runs are counted separately.

## Sources and changes

The [generator](../src/anakim/design/git_circuits.py) adapts complete analog cores and composes new circuits from transistor-level cells. The surrounding feedback networks, sizing, controls, loads and test fixtures are Anakim choices. Upstream circuit performance cannot be inferred from these measurements.

| Upstream Git revision | Adaptation |
|---|---|
| [AnalogGym](https://github.com/CODA-Team/AnalogGym/tree/0a9d1390ade361e2b4a2d33181e22367edbb8afc) | Reuse the [ported cores](benchmarks.md#simulation-scope). Add series nulling to two compensated op-amps and use their source-degenerated, uncompensated versions as OTAs. Connect the Fan SMC core as a gain stage, current stage, LC stage and slicer. Add lead compensation to the LDO and a second RC network for the pass bank. Buffer the four charge-pump controls. |
| [AnalogToBi](https://github.com/Seungmin0825/AnalogToBi/tree/89446afdcbe4c5601c83855b61e8bbfffebf81d7/Dataset/950) | Preserve the devices of reference 950. Add a resistive startup path and a trim current for the bias reference. For the hybrid bandgap, drive a 1:8 PNP pair and combine the emitter voltages with a weighted ideal summer. The simple diode and PNP models are printed in the DUTs. |
| [SkyWater high-density library](https://github.com/google/skywater-pdk-libs-sky130_fd_sc_hd/tree/ac7fb61f06e6470b94e8afdf7c25268f62fbd7b1) | Flatten the inverter, buffer, delay buffer, NAND and inverting mux into four-terminal MOS devices. Replace device models and dimensions for each process. Tie well pins to the corresponding supplies. A ported cell uses the release process models, including for the PMOS devices originally marked high threshold. |

Use the [Git pins](../configs/git_sources.json) for file URLs and SHA-256 digests and the [initial pins](../configs/benchmark_sources.json) for AnalogGym. Retain the [AnalogGym BSD license](licenses/benchmarks/AnalogGym-BSD-3-Clause.txt), [AnalogToBi MIT license](licenses/benchmarks/AnalogToBi-MIT.txt) and [SkyWater Apache license](licenses/benchmarks/SkyWater-HD-Apache-2.0.txt). SkyWater cell netlists are copyright 2020 The SkyWater PDK Authors.

### Circuit families using SkyWater cells

| Categories | Circuit connections |
|---|---|
| `linearizer`, `shunt`, `flash` | Seven or 31 parallel branches with individual reference taps. The linearizer uses inverter feedback, the shunt uses NAND gates and the flash bank uses smooth comparators with buffered decisions. |
| `sensor`, `differential`, `filter` | Two chains of resistively biased inverters. The sensor includes a bridge and limited readout. The differential chain has distributed capacitive loads. The filter adds a behavioral differential gm-C biquad. |
| `buck`, `converter` | Insert complementary drive chains in the [synchronous PWM circuit](../circuits/buck/synchronous_pwm/dut.sp). Drive the flying capacitor divider with two delayed clock phases. |
| `sampler`, `mux`, `samplebank`, `clockbank` | Series sampling gates, grounded off-state T switches, two storage nodes or bottom-plate injection with physical clock drivers. |
| `adc`, `dac`, `rdac` | Buffered three-bit flash ADC, three-bit R-2R DAC with inverting drivers and six-bit R-2R DAC with normalized code input. |
| `comparator`, `delay`, `tuning` | Buffered clocked latch, tapped RC delay chain and selectable ring with fast and slow return paths. The tuning experiment starts with zero stored energy. |

The transistor count includes each MOS and bipolar instance in the flattened DUT once. It excludes multipliers, ideal controls, passives and the testbench. Check [terminal and net connectivity](../src/anakim/dataset/quality.py) against both releases before adding a schematic. A source can supply several subcircuits. The `members` list records all reused files.

## Sizing and measurements

The [sampling code](../src/anakim/simulation/git_circuits.py) draws 12 distinct designs per supported cell, allocating eight to training and two each to validation and test. It uses seed 20261229 and the existing width, resistance, bias and system grids. The op-amp, LDO and pump variants take the first eight, two and two designs from their respective [parent partitions](../configs/spaces/benchmarks.json), preserving seed 20261227 and family membership. Related array sizes share the draw and partition. Keep an entire cluster together for topology transfer. These small samples are outside the historical and balanced benchmarks.

Use [category variables](dataset.md#design-variables) and each graph instance's `size` and `multiplicity` fields. For the new sensor and differential circuits, `rtk` and `rlk` specify input and feedback resistance in kΩ. OTA instance multipliers are one. Bias fractions apply only where a corresponding control is connected. Ideal stimulus sources, smooth comparators, weighted sums and simple junction models remain explicit in the templates.

Run the full [metric list](dataset.md#multi-metric-performance-targets) for each category. The two PVT spans and bandgap temperature coefficient count once per design. Nine [response categories](benchmarks.md#sky130-response-targets) use SKY130 only. The other 25 schematics use all six pinned PDKs. Preserve the actual corner, supply and temperature recorded under `condition_id`. Each qualifying test uses three individual training designs at 25 °C and compares both orders of the three-row batch. Production compares both orders of each full sweep. Discard affected matrix-rebuild readings and isolate rows when neither order is usable. The [numerical limits](measurements.md#numerical-checks) still apply.

## Reproduction

For a checkout with published data, run the offline verifier. Regenerate the reports with the following commands.

```sh
python3 scripts/datasets.py --jobs 8 --audit-training runs/training-audit.csv
python3 scripts/audit_imports.py --git > runs/git-coverage.csv
python3 scripts/audit_imports.py > runs/benchmark-coverage.csv
python3 scripts/audit_retunes.py --imports --csv runs/imported-retunes.csv
python3 scripts/circuit_scale.py > runs/scale-classes.csv
```

For source verification, run `python3 scripts/import_git.py --download --check`. Omit `--download` when the pinned files are under `data/sources/git-circuits/` in the workspace. The generator reads the ported AnalogGym DUTs in this repository. Omit `--check` to regenerate the 34 DUTs and their sizing roster.

To reproduce the addition, begin with the [initial imports](benchmarks.md#reproduction) before point recovery and use fresh run IDs. Configure the [PDKs and HSPICE environment](measurements.md#add-or-reproduce-metrics) and choose a worker count within the license allocation.

```sh
python3 scripts/collect_followers.py --run-id input-isolated --jobs 6
python3 scripts/collect_benchmarks.py --git --pilot --run-id git-qualified --jobs 6
python3 scripts/collect_benchmarks.py --git --run-id git-grid --jobs 12
python3 scripts/datasets.py --benchmarks git-grid git-qualified --followers input-isolated --jobs 8
```

The published qualification reused compatible attempts from `git-pilot`. Use `--reuse` with a previous benchmark run only when resuming work. The collector checks deck, row mapping and raw output before reuse. For follower point retries, use `--resume` with the original run ID. The publisher checks the two full campaign records, replays the isolated DC points, verifies both staged releases, then installs the tables. The original [test intersections](dataset.md#splits-and-holdouts) remain fixed.
