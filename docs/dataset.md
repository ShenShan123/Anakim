# Anakim datasets

**Phase 1 and Phase 5 contain 1,849,116 designs across 7,101 topologies and seven processes.** Each design has three HSPICE observations. All 42 categories meet the [three quality thresholds](#design-quality). Check [source restrictions](#rights-and-attribution) before use.

[Load data](#load-a-dataset-in-python) · [Measurements](#measured-coverage) · [Splits](#splits-and-holdouts) · [Verification](#verification) · [Model](architecture.md)

## Audited releases

| Release | Categories | Topologies | Designs | Observations | Stored category–metric pairs |
|---|---:|---:|---:|---:|---:|
| [Phase 1 · schematics](../data/releases/phase1/) | 17 | 5,268 | 945,330 | 2,835,990 | 284 |
| [Phase 5 · systems](../data/releases/phase5/) | 25 | 1,833 | 903,786 | 2,711,358 | 314 |
| **Total** | **42** | **7,101** | **1,849,116** | **5,547,348** | **598** |

### Load a dataset in Python

Run from the repository root with pandas and `PYTHONPATH=src`. Omit filters for a whole category. Reuse a `Dataset` to verify a release once.

```python
from anakim.dataset import Dataset

ds = Dataset("phase5")
samples = ds.samples("samplebank", scale="medium", split="train", pdk="sky130")
measured = samples.target_mask["hold_error_v"]
print(samples.inputs.loc[measured].head())
print(samples.targets.loc[measured, "hold_error_v"].head())
print(samples.keys.design_id.nunique(), "designs")
```

Each `<category>.csv.gz` row has a unique (`design_id`, `condition_id`) key. The [loader](../src/anakim/dataset/phases.py) also offers `load_samples` across releases, `ds.rows(category)` for streaming and `ds.table(category)` for stored measurements and optional audit columns.

### Design variables

- `inputs` combines topology, process, corner, temperature, supply and sizing. See `ds.manifest["variables"][category]` for units. `ds.load("graphs")[topology]` maps nets, devices, subcircuits and sizing fields. `models.json` records process revisions.
- Join `device_condition_id` in `conditions.json` to `condition_id` in `device_curves.csv`, then match model and drawn size. Keep multiplicity separate. ASAP7 and FreePDK3 use fins. Other kits use nm.
- The [seven processes](performance/pretraining/technologies.csv) use FF at −40 °C, TT at 25 °C and SS at 125 °C. FreePDK3 uses TT throughout. SKY130, GF180MCU, IHP SG13G2 and ICsprout55 are physical processes. FreePDK45, ASAP7 and FreePDK3 are predictive.
- [Size counts](dataset/scales/candidate-scales.csv) use flattened MOS and bipolar instances, excluding fixtures and multiplicity. The four bands are 1–19, 21–100, 101–999 and ≥1,000. Exactly 20 is `unassigned_20`. The [category inventory](dataset/scales/scale-classes.csv) covers both releases. The two overlapping subsets are [5,760 designs](dataset/scales/candidate-topologies.csv) from `balanced_candidates` and [27,648](dataset/scales/scale-topologies.csv) from `balanced`.

## Measured coverage

**72,502,614 of 74,631,270 eligible final values are measured.** The [audit](dataset/training-audit.csv) counts 72,509,838 of 74,638,494 including seven transmitter tank probes. Excluding their 7,224 readings leaves [591 final category–metric pairs](performance/pretraining/outputs.csv). The standalone VCO retains its frequency outputs.

- `targets` uses physical units. `target_mask` keeps measured zeros and valid readings from failed designs. NaN marks ineligible, undefined or disputed values. Count `gm_span_s`, `ref_span_v` and `tempco_ppm_c` once per design at 25 °C.
- Match the [output names](../src/anakim/dataset/performance.py) to the [testbenches](../circuits/) and [measurement code](../src/anakim/performance/). [Hierarchical systems](../src/anakim/design/modules.py) use ideal controls. Supply power excludes external generators. [RF measurements](../src/anakim/performance/radio.py) describe the specified loads and time windows only.

## Splits and holdouts

| Designs | Train | Validation | Test |
|---|---:|---:|---:|
| Phase 1 | 831,082 | 42,010 | 72,238 |
| Phase 5 | 837,186 | 23,594 | 43,006 |
| **Total** | **1,668,268** | **65,604** | **115,244** |

A cell pairs a topology with a process. **Filtering on `split="train"` alone includes reserved supports.** Use [`split_roster`](../src/anakim/dataset/focus.py) to select eligible cells, then [`training_cells`](../src/anakim/training/paired.py) to select frozen training rows. The [audit](performance/pretraining/audit.json) pins both manifests. Earlier releases serve only for replay.

| Population | Excluded from pretraining | Train designs |
|---|---|---:|
| [Technology](performance/pretraining/technology.csv.gz) | Both target kits | 1,214,292 |
| [Topology](performance/pretraining/topology.csv.gz) | All four target clusters on every kit. See [eligible variants](performance/pretraining/variants.csv). | 1,586,044 |
| [Joint control](performance/pretraining/sources.csv.gz) | Both kits and all four clusters | 1,159,292 |
| Deployment | Only the eight target cells | 1,641,044 |

For example, the [132 training designs](../data/releases/phase1/cells.csv) for `folded_cascode` on ICsprout55 enter technology and deployment only. Use `joint_source=True` for the joint control.

The [reserved panel](performance/pretraining/holdouts.csv.gz) repeats these counts **per kit** on ASAP7 and FreePDK3. Together they provide 27,224 support candidates, 1,848 validation designs and 3,696 tests.

| Category | Held variant | Support pool | Validation | Test |
|---|---|---:|---:|---:|
| ota | `folded_cascode` | 3,328 | 256 | 512 |
| opamp | `nested_miller` | 3,328 | 256 | 512 |
| bandgap | `shunt_trim` | 3,628 | 156 | 312 |
| ldo | `pmos_input` | 3,328 | 256 | 512 |

## Design quality

`ds.design_status(category)` counts a design once across all three points. Every [category](performance/pretraining/categories.csv) clears these minimums across the releases, the combined training partitions and each transfer study. Individual [category–process pairs](performance/pretraining/processes.csv) can fall below them. These checks never filter regression examples.

| Field | Minimum | Pass condition |
|---|---:|---|
| `full_pass` | 10% | Original functionality and all applicable [numerical limits](../configs/performance_limits.csv), with complete measurements |
| `original_working` | 25% | All original functional checks pass |
| `working` | 50% | Basic response under the [operating checks](../src/anakim/dataset/operation.py), relaxed for seven categories |

[677,426 designs pass in full](performance/pretraining/full-performance.csv). The [lowest category rate](performance/pretraining/full-performance.svg) is 13.59% for op-amps. The [limits](../scripts/propose_performance_limits.py) use each design’s worst reading, percentile bounds and engineering floors. The reference includes only complete, functional joint training designs before the latest expansion. Targeted sampling precludes yield estimates.

The [additions](performance/pretraining/additions.csv) preserved earlier splits and support ranks. The [668 repair designs](performance/pretraining/functional.csv) include [regulators and bandgaps](performance/pretraining/operating-ranges.svg). ICsprout55 reached 252,452 designs after adding [39,696 at intermediate widths](performance/pretraining/reliability.csv), [7,011 switch designs](performance/pretraining/switches.csv) and [201,797 across 23 categories](performance/pretraining/balance55.csv). Its width grid spans 200–1,000 nm at 100 nm length. The [sizing audit](performance/pretraining/ranges.csv) found no violations of the [configured bounds](../configs/spaces/).

## Rights and attribution

**Eight Phase 1 `ampic_` adaptations require noncommercial use under [CC BY-NC 4.0](licenses/benchmarks/AMPICBench-CC-BY-NC-4.0.txt).** Credit Vishal Saxena, AMPIC Group, [AMPICBench v0.1.0](https://github.com/AMPICLab/AMPICBench/tree/4ba5fc7a9b082df144225672e33d58a8e162af96). We flattened bias networks and changed device models, sizing and stimuli. To exclude them, apply the same mask to inputs, targets, validity and keys in `opamp` and `biasref`.

```python
from anakim.dataset import Dataset

phase1 = Dataset("phase1")
restricted = {t for t, spec in phase1.imported.items() if spec.get("license") == "CC-BY-NC-4.0"}
assert len(restricted) == 8
rows = phase1.samples("opamp", split="train")
keep = ~rows.inputs.topology.isin(restricted)
x, y, mask, keys = (table.loc[keep] for table in (rows.inputs, rows.targets, rows.target_mask, rows.keys))
```

- [LOADBench](https://doi.org/10.5281/zenodo.21759759) by [M. Leibl et al.](https://doi.org/10.1145/3831599.3840321) uses [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). We adapted circuit definitions to local device models, sizing, loads and benches. HSPICE supplied the measurements. Analog Design Bench solutions and reference results stay outside training.
- Retain the [SKY130 notice](licenses/benchmarks/NOTICE), [Apache license](licenses/benchmarks/LICENSE), [component licenses](licenses/benchmarks/LICENSES/) and terms for [AnalogGym](licenses/benchmarks/AnalogGym-BSD-3-Clause.txt), [AnalogToBi](licenses/benchmarks/AnalogToBi-MIT.txt), [AICircuit](licenses/benchmarks/AICircuit-MIT.txt) and [SkyWater](licenses/benchmarks/SkyWater-HD-Apache-2.0.txt). SkyWater cells © 2020 The SkyWater PDK Authors. Ported cells tie wells to the rails and substitute process devices.
- The [ICsprout55 preview](../pdks/README.md#icsprout55-source-process) excludes commercial mass-production tapeouts. Keep process libraries local.

[Source registers](../scripts/audit_sources.py) cover [original circuits](circuit-sources.csv), [arrays](scale-sources.csv), [benchmarks](benchmark-circuits.csv), [SKY130](sky130-circuits.csv), [blocks](block-sources.csv), [responses including OCB](source-responses.csv) and [interfaces](source-interfaces.csv).

## Verification

```sh
python3 scripts/datasets.py --jobs 8 --audit-training runs/training-audit.csv
cmp docs/dataset/training-audit.csv runs/training-audit.csv
python3 scripts/audit_design_ranges.py --out runs/design-ranges.csv
cmp docs/performance/pretraining/ranges.csv runs/design-ranges.csv
```

Rebuild the [training audit tables](performance/pretraining/) with [report_extension.py](../scripts/report_extension.py). [circuit_scale.py](../scripts/circuit_scale.py) reports categories by default and totals by size with `--populations`.

Use [`scripts/datasets.py`](../scripts/datasets.py) to add columns to each category. Freeze geometry groups before adaptive sampling and keep all operating points together. [Trace](../README.md#trace-a-result) `<category>_audit.csv.gz` through `attempts.csv` by run, batch, bench and row. `outcomes.csv` explains missing values.

Use the [pilot grid](../configs/pilot.json), [qualification](../scripts/qualify.py) and [analytic checks](../scripts/check_measures.py). Compare single runs and both sweep orders with logs, raw measurements and [independent waveforms](dataset/checks/). Check FineSim against HSPICE before accepting accelerated labels.

[Rechecking 400 support designs](dataset/checks/solver/precision.csv) found timestep sensitivity in op-amp steps and near-zero ASAP7 bandgap references. Keep signed values and leave rechecks outside training. [42 disputed temperature coefficients](dataset/checks/repair-disputed.csv) remain masked. For buck converters prefer `steady_v` and `steady_ripple_v` over the original timestep-sensitive readings.
