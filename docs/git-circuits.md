# Git circuit adaptations

**34 schematics across 29 categories added 1,908 designs and 5,724 observations.** The [roster](../configs/spaces/git_circuits.json) contains 31 medium and three large circuits with 22–186 transistors. The [current audit](git-coverage.csv) includes later port and power measurements, bringing measured values to 70,013 of 73,944.

The original HSPICE run measured 60,941 of 64,872 eligible values (93.94%).

| Process group | Designs | Observations | Eligible | Measured | Missing | Functional | Nonfunctional |
|---|---:|---:|---:|---:|---:|---:|---:|
| Real | 1,008 | 3,024 | 34,272 | 31,929 | 2,343 | 1,417 | 1,607 |
| Predictive | 900 | 2,700 | 30,600 | 29,012 | 1,588 | 1,728 | 972 |
| **Total** | **1,908** | **5,724** | **64,872** | **60,941** | **3,931** | **3,145** | **2,579** |

No new differential-chain, gain-stage or slicer observation passed functionality. Only three of 216 LDO observations passed. Keep valid readings with their masks. The [training search](measurements.md#retuning-designs) covered 1,167 of 2,598 training gaps at other settings. Original labels stayed fixed.

## Sources and changes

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

Count flattened MOS and bipolar instances once, excluding fixture devices and multiplicity. The [generator](../src/anakim/design/git_circuits.py) records the changes. See [hierarchical systems](modules.md) for later compositions.

## Sizing and measurements

- The [sampler](../src/anakim/simulation/git_circuits.py) uses 8/2/2 train/validation/test settings per cell, seed 20261229. Op-amp, LDO and pump variants reuse [parent partitions](../configs/spaces/benchmarks.json) and seed 20261227. Keep related sizes and clusters together.
- Use graph `size` and `multiplicity`. For sensor and differential circuits `rtk` and `rlk` give input and feedback resistance in kΩ. OTA multipliers are one.
- Nine [response categories](benchmarks.md#sky130-response-targets) use SKY130 only. The other 25 schematics use all six processes. Count spans and temperature coefficient once per design.
- HSPICE N-2017.12-SP2 ran 543 qualification tests with three individual nominal designs and both batch orders. Compare production in both orders and isolate affected rows after matrix rebuilds.

## Reproduction

Verify the existing checkout offline.

```sh
python3 scripts/datasets.py --jobs 8 --audit-training runs/training-audit.csv
python3 scripts/audit_imports.py --git > runs/git-coverage.csv
python3 scripts/audit_imports.py > runs/benchmark-coverage.csv
python3 scripts/audit_retunes.py --imports --csv runs/imported-retunes.csv
python3 scripts/circuit_scale.py > runs/scale-classes.csv
```

Check sources with `python3 scripts/import_git.py --download --check`. Omit `--download` for cached files. To replay the addition, start from the [initial imports](benchmarks.md#reproduction) before point recovery. Use [licensed HSPICE](measurements.md#add-or-reproduce-metrics) and fresh IDs.

```sh
python3 scripts/collect_followers.py --run-id input-isolated --jobs 6
python3 scripts/collect_benchmarks.py --git --pilot --run-id git-qualified --jobs 6
python3 scripts/collect_benchmarks.py --git --run-id git-grid --jobs 12
python3 scripts/datasets.py --benchmarks git-grid git-qualified --followers input-isolated --jobs 8
```

Use `--reuse` only after checking decks, row maps and raw output. Resume follower points with `--resume` and the original ID. The publisher validates both staged releases.
