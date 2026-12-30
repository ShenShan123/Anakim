# Anakim datasets

**Two releases contain 1,849,116 designs and 5,547,348 HSPICE observations.** Each design has three operating points. The loader exposes 591 final category–metric pairs across 42 categories. The [pretraining audit](pretraining.md) requires at least 10% of designs in each category to pass [all performance limits](performance-limits.md), at least 25% to pass every original functional check and at least 50% to operate at all three points.

**License scope.** The eight `ampic_` topologies and their adaptations in Phase 1 are for noncommercial research under CC BY-NC 4.0. The [attribution and filtering example](source-audit.md#rights-and-attribution) identifies them from the manifest.

The [ICsprout55 preview kit](../pdks/README.md#icsprout55-source-process) is intended for education, academic research and small-batch test tapeouts. Its upstream project prohibits commercial mass-production tapeouts. Model libraries stay local.

## Read the complete collections

| Release | Categories | Topologies | Designs | Observations | Stored category–measurement pairs |
|---|---:|---:|---:|---:|---:|
| [Phase 1 · schematics](../data/releases/phase1/) | 17 | 5,268 | 945,330 | 2,835,990 | 284 |
| [Phase 5 · systems](../data/releases/phase5/) | 25 | 1,833 | 903,786 | 2,711,358 | 314 |
| **Total** | **42** | **7,101** | **1,849,116** | **5,547,348** | **598** |

### Load a dataset in Python

Run from the repository root with pandas and `PYTHONPATH=src`. Omit filters for a full category or pass `joint_source=True` for the separate joint control.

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

# The joint holdout excludes the folded cascode on all source processes.
ota = ds.samples("ota", pdk="icsprout55", joint_source=True)
assert "folded_cascode" not in set(ota.inputs.topology)
assert ota.inputs.topology.nunique() == 5
assert ota.keys.design_id.nunique() == 21_611 and len(ota.keys) == 64_833
```

Use `ds.design_status("opamp")` for one row per distinct design. The `working` field requires [basic operation](pretraining.md#operating-checks) at all three points. The `original_working` field requires three passes of the original per-point flag. The `full_pass` field additionally requires a complete set of final measurements within the numerical limits. The audit checks design-wide outputs at nominal temperature only. These fields do not affect the regression mask or support order.

Use `ds.rows(category)` for a standard-library iterator. `ds.table(category)` includes functionality and accepts named audit columns.

### Design variables

| Field | Meaning and lookup |
|---|---|
| `inputs` | `topology`, `pdk`, `corner`, `temperature_c`, `vdd_v` and category-specific design variables. See `ds.manifest["variables"][category]` for units. |
| `keys` | `design_id` and `condition_id` together identify an observation. `split` belongs to the design. |
| Circuit graph | `ds.load("graphs")[topology]` gives the cluster, nets, instances and sizing bindings. `ds.load("models")[pdk]` supplies the revision and width unit, nm or fins. |
| Device curves | Match `ds.load("conditions")[condition_id]["device_condition_id"]` to `condition_id` in `device_curves.csv`, then match device model and drawn size. Keep multiplicity separate. |

See the [design variable dictionary](measurements.md#design-variables) and [encoded example](architecture.md#from-an-example-to-a-prediction).

### Multi-metric performance targets

- `targets` follows the [registry](../src/anakim/dataset/performance.py) in physical units. `target_mask` includes measured zeros and valid outputs from nonfunctional designs. NaN marks ineligible, undefined or unconfirmed values. [Prediction tests](../tests/test_metric.py) check that query labels and validity masks stay hidden.
- The [slot registry](performance/pretraining/outputs.csv) identifies three design-wide outputs scored once at 25 °C.
- `Dataset.targets` and `Dataset.table` preserve all stored fields. Seven [transmitter tank probes](../circuits/transmitter/shared/tb_tran.sp) contribute 7,224 diagnostic readings. Removing them leaves **72,502,614 measured final values out of 74,631,270 eligible**. The standalone VCO measures its own output.

## Splits and holdouts

| Designs | Train | Validation | Test |
|---|---:|---:|---:|
| Phase 1 | 831,082 | 42,010 | 72,238 |
| Phase 5 | 837,186 | 23,594 | 43,006 |
| **Total** | **1,668,268** | **65,604** | **115,244** |

[The study selector](../src/anakim/dataset/focus.py) maps each [transfer study](plan.md#transfer-studies) to eligible cells. It checks the [two manifest hashes](../src/anakim/dataset/joint.py) before loading data. Use only `phase1` and `phase5` for training. Historical snapshots support replay.

The [reserved designs](performance/pretraining/holdouts.csv.gz) cover the same four variants on ASAP7 and FreePDK3. The table shows distinct designs **per kit**. [The study tests](../tests/test_study_contract.py) check each split and every ranked support prefix against the [original fingerprints](performance/challenge/queries.json).

| Category | Held variant | Support pool | Validation | Test |
|---|---|---:|---:|---:|
| ota | `folded_cascode` | 3,328 | 256 | 512 |
| opamp | `nested_miller` | 3,328 | 256 | 512 |
| bandgap | `shunt_trim` | 3,628 | 156 | 312 |
| ldo | `pmos_input` | 3,328 | 256 | 512 |

For example, `folded_cascode` on ICsprout55 contributes training rows to technology transfer and deployment. It belongs to a reserved cluster for topology transfer and the joint control.

```python
from pathlib import Path
from anakim.dataset import Dataset
from anakim.dataset.focus import inventory

# Use "technology", "topology", "deployment" or the default "joint".
_, _, _, sources, targets = inventory(Path("data/releases"), axis="topology")
assert sources.train.sum() == 1_586_044 and targets.test.sum() == 3_696
keys = ["topology", "pdk"]
ota = Dataset("phase1").table("ota")
train = ota[ota.split.eq("train")].merge(sources[keys], on=keys, validate="many_to_one")
```

All targeted additions belong to train. The [668 repairs](functional.md), [39,696 designs on intermediate widths](pretraining.md#additional-measurements) and [7,011 switch designs](pretraining.md#sampler-and-multiplexer-measurements) preceded the [201,797-design ICsprout55 expansion](balance55.md). The latter added 43 topology–process cells and expanded 17 existing cells. [Split tests](../tests/test_phases.py) check design groups and operating points. [Preprocessing](../src/anakim/training/normalization.py) fits on training rows. The [historical folds](paired-targets.md) apply only to replay.

The [sizing audit](design-ranges.md) checks the eligible training designs against configured limits and counts unusual combinations separately. The [updated variant roster](performance/pretraining/variants.csv) lists training coverage and input transistor polarity in the four transfer categories.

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

[Building blocks](blocks.md) · [Hierarchical systems](modules.md) · [Source selection and RF limits](source-audit.md)

### Four-size design candidates

Count flattened MOS and bipolar instances, excluding test fixtures and multiplicity. The 20-device boundary is separate.

| `scale` | Transistors | All topologies | All designs | Selected topologies | Selected designs |
|---|---:|---:|---:|---:|---:|
| `small` | 1–19 | 4,860 | 1,782,855 | 16 | 1,440 |
| `medium` | 21–100 | 2,015 | 44,867 | 16 | 1,440 |
| `large` | 101–999 | 59 | 17,602 | 16 | 1,440 |
| `extra_large` | ≥1,000 | 16 | 1,440 | 16 | 1,440 |
| `unassigned_20` | 20 | 151 | 2,352 | 0 | 0 |

`ds.balanced_candidates(category)` retains the [5,760 original designs](candidate-topologies.csv) across six processes. Per phase, size and process the train/validation/test counts are 80/20/20. With `joint_source=True` the original four source kits supply 576 small designs and 640 per other size after holding out `shunt_trim`. [Counts by phase](candidate-scales.csv)

### Balanced circuit scales

`ds.balanced(category)` selects the [historical 32-topology benchmark](measurements.md#balanced-circuit-scales) with 27,648 designs. Each topology has 132/4/8 train/validation/test designs per kit. The two selections overlap.

### Processes and operating conditions

The [pilot](../configs/pilot.json) offers 75 combinations of process corner, supply voltage and temperature (PVT). [Workspace tests](../tests/test_workspace.py) check each grid axis. SKY130, GF180MCU, IHP SG13G2 and ICsprout55 are real kits. FreePDK45, ASAP7 and FreePDK3 are predictive. The [three operating points](measurements.md#processes-and-operating-conditions) couple temperature and corner except on FreePDK3.

| Process group | Designs | Observations | Measured values | Eligible values |
|---|---:|---:|---:|---:|
| Real | 1,091,624 | 3,274,872 | 42,633,548 | 43,831,026 |
| Predictive | 757,492 | 2,272,476 | 29,876,290 | 30,807,468 |

## Changes and verification

Add measurements as columns through [the dataset builder](../scripts/datasets.py), one table per category. Record units, masks and provenance here. [Release checks](../tests/test_study_contract.py) verify the counts above, output order, units and nominal-only flags. The guidance audit changed no rows, thresholds, splits or release hashes.

- [Sampling and sizing](design-ranges.md) · [Training quality](pretraining.md) · [Process balance](balance55.md)
- [Bench definitions and recovery](measurements.md) · [Numerical limits](performance-limits.md) · [Source rights](source-audit.md#rights-and-attribution)

## Measured coverage

**72,509,838 of 74,638,494 eligible values are measured (97.15%).** Of 598 category–metric pairs, 346 cover seven processes, 117 cover SKY130, FreePDK45, ICsprout55 and both target kits, and 135 cover SKY130, ICsprout55 and both target kits. All observations completed. Of those, 1,995,681 failed an original observation-level check. The [numerical audit](performance-limits.md) is separate from simulator-time flags. Application-specific qualification remains open.

Recheck with `python3 scripts/datasets.py --audit-training runs/training-audit.csv`. See [the audit](training-audit.csv), [Phase 1](../data/releases/phase1/coverage.csv), [Phase 5](../data/releases/phase5/coverage.csv) and [numerical limits](measurements.md#numerical-checks).
