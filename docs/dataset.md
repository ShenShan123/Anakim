# Anakim datasets

Anakim contains **7,077 topologies, 1,592,488 distinct designs and 4,777,464 HSPICE observations**. A design fixes a topology, process and sizing. Its three observations differ in process corner, voltage or temperature (PVT). Each category has one performance table and one row-aligned audit table. The tables below count all stored measurements, including seven transmitter diagnostics.

| Release | Categories | Topologies | Designs | Observations | Stored category–measurement pairs |
|---|---:|---:|---:|---:|---:|
| [Phase 1 · schematics](../data/releases/phase1/) | 17 | 5,257 | 819,908 | 2,459,724 | 284 |
| [Phase 5 · systems](../data/releases/phase5/) | 25 | 1,820 | 772,580 | 2,317,740 | 314 |
| **Total** | **42** | **7,077** | **1,592,488** | **4,777,464** | **598** |

**License scope.** The eight `ampic_` topologies and their adaptations in Phase 1 are for noncommercial research under CC BY-NC 4.0. The [attribution and filtering example](source-audit.md#rights-and-attribution) identifies them from the manifest.

## Read the complete collections

### Load a dataset in Python

Run from the repository root with `PYTHONPATH=src` and pandas installed. The [loader](../src/anakim/dataset/phases.py) finds the category in either release, verifies the files and returns aligned DataFrames. Set `ANAKIM_WORKDIR` to the workspace or pass `root=` pointing to the directory containing `phase1/` and `phase5/`.

```python
from anakim.dataset import Dataset, load_samples

samples = load_samples("samplebank", scale="medium", split="train", pdk="sky130")
x, y = samples.inputs, samples.targets
measured = samples.target_mask["hold_error_v"]
print(x.loc[measured].head(), y.loc[measured, "hold_error_v"].head())
print(samples.keys.design_id.nunique(), "designs")

# Verify a release once when reading multiple categories.
ds = Dataset("phase1")
train = ds.samples("gainstage", scale="small", split="train", pdk="sky130")
print(ds.categories, ds.variables("gainstage"), ds.targets("gainstage"))
blocks = train.inputs.topology.str.startswith("blk_")
assert train.keys.loc[blocks, "design_id"].nunique() == 853 * 8
```

Omit filters to read all observations for a category. `ds.table(category)` includes functionality. Request audit columns by name, for example `ds.table("gainstage", ["design_id", "condition_id", "group_id", "status"])`. For a standard-library iterator over string fields, use `ds.rows(category)`.

### Design variables

| Field | Meaning and lookup |
|---|---|
| `inputs` | `topology`, `pdk`, `corner`, `temperature_c`, `vdd_v` and category-specific design variables. See `ds.manifest["variables"][category]` for units. |
| `keys` | `design_id` and `condition_id` together identify an observation. `split` belongs to the design. |
| Circuit graph | `ds.load("graphs")[topology]` gives the cluster, nets, instances and sizing bindings. `ds.load("models")[pdk]` supplies the revision and width unit, nm or fins. |
| Device curves | Match `ds.load("conditions")[condition_id]["device_condition_id"]` to `condition_id` in `device_curves.csv`, then match device model and drawn size. Keep multiplicity separate. |

### Multi-metric performance targets

`load_samples` and `Dataset.samples` return **591 final category–metric pairs**. The [transmitter bench](../circuits/transmitter/shared/tb_tran.sp) observes the oscillator tank before the power amplifier. The early and late tank RMS voltages, frequencies at both biases and the tuning slope remain diagnostic. The ten transmitter outputs cover supply current and power, loaded RMS voltage, peak-to-peak voltage and load power at each bias. The [standalone VCO](../circuits/vco/shared/tb_tran.sp) measures oscillation at its output, so its frequency and slope remain targets.

`Dataset.targets` lists the stored columns and `Dataset.table` retains all readings for audit. Across 384 transmitter observations, the seven diagnostic columns contain 2,688 values. This leaves **62,192,215 measured final values out of 64,207,152 eligible**. The [critical-metric study](critical.md) uses all final outputs for source pretraining and five per category for target support and scoring. The [recovery audit](measurements.md#source-training-measurements-for-the-critical-metric-study) covers confirmed OTA offsets, LDO transient error and ADC and DAC RMS error. The [architecture guide](architecture.md) shows a complete input and output example.

`targets` follows the [category's metric order](../src/anakim/dataset/performance.py) in physical units. `target_mask` is true for measured entries, including zeros and valid measurements from nonfunctional circuits. A NaN means ineligible, undefined or unconfirmed. Score `gm_span_s`, `ref_span_v` and `tempco_ppm_c` only on the 25 °C row. Keep query targets, masks, functionality and audit fields out of predictor inputs.

## Circuit taxonomy

| Phase | Circuit group | Category names |
|---|---|---|
| 1 | Amplification, regulation and power | `ota`, `opamp`, `bandgap`, `ldo`, `buck` |
| 1 | Building blocks and arrays | `gainstage`, `biasref`, `passbank`, `linearizer`, `shunt`, `gainbank`, `powergate` |
| 1 | Loaded stages and RF amplifiers | `currentport`, `voltageamp`, `rfstage`, `lna`, `pa` |
| 5 | Signal paths and conversion | `sensor`, `differential`, `filter`, `adc`, `dac`, `converter` |
| 5 | Sampling, switching and timing | `sampler`, `mux`, `comparator`, `delay`, `samplebank`, `clockbank`, `slicer`, `chargepump` |
| 5 | Controlled stages and systems | `currentstage`, `lcstage`, `tuning`, `flash`, `rdac`, `currentdac`, `sensorhub` |
| 5 | Frequency conversion and oscillation | `mixer`, `receiver`, `vco`, `transmitter` |

The [seven-source audit](source-audit.md) covers 3,244 additional topologies. Read its [fixtures and thresholds](source-audit.md#voltage-rf-and-system-targets) before using RF measurements. On SKY130 and FreePDK45 the receiver had zero functional responses in 192 trials and the transmitter had five. The [new predictive-kit fixtures](paired-targets.md) have their own counts and loads. All retain measured targets.

The [building block expansion](blocks.md) adds 1,540 small cores and 589 medium variants on SKY130. Their names start with `blk_`. Each has eight training, two validation and two test designs. See [topology counts by class](scale-classes.csv), [source selections](block-sources.csv) and [block coverage](block-coverage.csv).

### Four-size design candidates

Count flattened MOS and bipolar instances, excluding fixtures and parallel multiplicity. The historical 20-transistor boundary remains separate.

| `scale` | Transistors | All topologies | All designs | Selected topologies | Selected designs |
|---|---:|---:|---:|---:|---:|
| `small` | 1–19 | 4,836 | 1,533,052 | 16 | 1,440 |
| `medium` | 21–100 | 2,015 | 38,436 | 16 | 1,440 |
| `large` | 101–999 | 59 | 17,208 | 16 | 1,440 |
| `extra_large` | ≥1,000 | 16 | 1,440 | 16 | 1,440 |
| `unassigned_20` | 20 | 151 | 2,352 | 0 | 0 |

`ds.balanced_candidates(category)` selects the [frozen six-process roster](candidate-topologies.csv) with 5,760 designs across both releases. Each size contributes 80 train, 20 validation and 20 test designs per phase and process. With `joint_source=True`, the four source kits contribute 576 small designs and 640 at each other size. The challenge holdout `shunt_trim` removes 16 small train designs per source kit from this subset. The full candidate roster is unchanged. See [counts by phase](candidate-scales.csv).

### Balanced circuit scales

`ds.balanced(category)` selects the [historical benchmark](measurements.md#balanced-circuit-scales) with 32 topologies and 27,648 designs. It separates 101–499 from 500–999 transistors. Each topology has 132 train, four validation and eight test designs per process. The two selections overlap.

### Processes and operating conditions

Real kits are `sky130`, `gf180mcu` and `ihp_sg13g2`. Predictive kits are `freepdk45`, `asap7` and `freepdk3`. Use nominal VDD and FF/−40 °C, TT/25 °C and SS/125 °C. FreePDK3 uses TT at all three temperatures. See [supply voltages and device dimensions](measurements.md#processes-and-operating-conditions).

| Process group | Designs | Observations | Measured values | Eligible values |
|---|---:|---:|---:|---:|
| Real | 837,084 | 2,511,252 | 32,419,246 | 33,512,052 |
| Predictive | 755,404 | 2,266,212 | 29,775,657 | 30,697,788 |

## Splits and holdouts

| Designs | Train | Validation | Test |
|---|---:|---:|---:|
| Phase 1 | 705,936 | 41,902 | 72,070 |
| Phase 5 | 706,224 | 23,494 | 42,862 |
| **Total** | **1,412,160** | **65,396** | **114,932** |

The [current joint holdout](challenge.md#choosing-the-variants) tests one variant each of OTA, op-amp, bandgap and LDO on both predictive kits. Pass `joint_source=True` to `load_samples` or `Dataset.samples` to retrieve the eligible train rows. The [training roster](performance/challenge/sources.csv.gz) includes all 7,073 other topologies on their available source kits. It includes the [eight noncommercial adaptations](source-audit.md#rights-and-attribution). The four-size candidate helper still returns its own smaller frozen population.

The [historical paired study](paired-targets.md) tested 220 topologies across 42 categories. Use the [fold selector](../src/anakim/dataset/asap7.py) to reproduce its exclusions. The original, balanced and paired holdout fields in the manifests remain unchanged. Those historical reservations do not exclude additional sources from the current experiment.

Keep PVT siblings and related geometries together. The audit records `group_id` and, for shared geometries, `family_group_id`. For [joint transfer](plan.md#joint-holdout), `joint_source=True` restricts training to source clusters and removes ASAP7 and FreePDK3 everywhere. Evaluate on the held-out cluster and process intersection. Fit preprocessing on training rows only. Keep support and query design IDs disjoint.

## Measured coverage

**62,194,903 of 64,209,840 eligible values are measured (96.86%).** Of 598 category–metric pairs, 346 cover six processes, 117 cover SKY130, FreePDK45 and both target kits, and 135 cover SKY130 and both target kits. All observations completed. Of those, 1,957,979 failed a functionality check. Specification compliance was not evaluated.

Run `python3 scripts/datasets.py --audit-training runs/training-audit.csv` for offline verification. See the [audit by category and process](training-audit.csv), [Phase 1 coverage](../data/releases/phase1/coverage.csv), [Phase 5 coverage](../data/releases/phase5/coverage.csv), [measurement procedures](measurements.md) and [timestep limitations](measurements.md#numerical-checks).
