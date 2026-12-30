# Anakim datasets

**Phase 1 and Phase 5 contain 1,849,116 designs across 7,101 topologies and seven processes.** Each design has three HSPICE observations. All 42 categories meet the [three quality thresholds](#design-quality). Check [source restrictions](#rights-and-attribution) before use.

[Processes](#process-technologies) · [Categories and topologies](#circuit-categories-and-topologies) · [Load data](#load-a-dataset-in-python) · [Measurements](#measured-coverage) · [Transfer tests](#cross-technology-and-cross-topology-tests) · [Netlist references](#netlist-references) · [Verification](#verification) · [Model](architecture.md)

## Audited releases

| Release | Categories | Topologies | Designs | Observations | Stored category–metric pairs |
|---|---:|---:|---:|---:|---:|
| [Phase 1 · schematics](../data/releases/phase1/) | 17 | 5,268 | 945,330 | 2,835,990 | 284 |
| [Phase 5 · systems](../data/releases/phase5/) | 25 | 1,833 | 903,786 | 2,711,358 | 314 |
| **Total** | **42** | **7,101** | **1,849,116** | **5,547,348** | **598** |

A **category** groups circuits by function. A **topology** identifies a schematic, and a **cell** pairs that topology with a process design kit (PDK). A **design** is one sizing in one cell. The counts below include all frozen partitions and count each design once across its three operating points.

## Process technologies

The releases cover **8,263 measured cells**. Of the 7,101 topologies, 6,876 appear on one process and 74 appear on all seven. A topology can appear in several rows of this table. Each design belongs to one row.

| Process | `pdk` | Kit | Node | Nominal VDD | Drawn L | Categories | Topologies | Designs |
|---|---|---|---:|---:|---:|---:|---:|---:|
| [GF180MCU](https://gf180mcu-pdk.readthedocs.io/en/latest/) | `gf180mcu` | Physical | 180 nm | 3.3 V | 500 nm | 24 | 205 | 252,164 |
| [SKY130](https://skywater-pdk.readthedocs.io/en/main/) | `sky130` | Physical | 130 nm | 1.8 V | 500 nm | 42 | 7,080 | 334,844 |
| [IHP SG13G2](https://github.com/IHP-GmbH/IHP-Open-PDK) | `ihp_sg13g2` | Physical | 130 nm | 1.2 V | 500 nm | 24 | 205 | 252,164 |
| [ICsprout55](https://github.com/openecos-projects/icsprout55-pdk) | `icsprout55` | Physical | 55 nm | 1.2 V | 100 nm | 42 | 113 | 252,452 |
| [FreePDK45](https://eda.ncsu.edu/freepdk/freepdk45/) | `freepdk45` | Predictive | 45 nm | 1.0 V | 100 nm | 31 | 214 | 252,452 |
| [ASAP7](https://asap.asu.edu/) | `asap7` | Predictive | 7 nm | 0.7 V | 20 nm | 42 | 223 | 252,520 |
| [FreePDK3](https://github.com/ncsu-eda/FreePDK3/releases) | `freepdk3` | Predictive | 3 nm | 0.8 V | 15 nm | 42 | 223 | 252,520 |

The node identifies the process generation. Drawn L is the MOS channel length specified in the [Phase 1](../data/releases/phase1/models.json) and [Phase 5](../data/releases/phase5/models.json) model mappings. Both releases use nominal VDD at FF/−40 °C, TT/25 °C and SS/125 °C. FreePDK3 uses TT at all three temperatures. See the [PDK revisions](../pdks/README.md) and [design counts by process and split](performance/pretraining/technologies.csv).

## Circuit categories and topologies

The [complete topology inventory](dataset/scales/topologies.csv) gives one row per schematic with its category, cluster, transistor count, scale and design counts. A cluster groups related topologies for transfer holdouts. The three split columns sum to `designs`. The seven process columns sum to the same total. A zero in a process column means the release has no designs for that pairing.

For example, [`folded_cascode`](../circuits/ota/folded_cascode/dut.sp) has 9 transistors and 24,720 designs across seven processes. Six processes contribute 4,096 designs each and ICsprout55 contributes 144. To look up all eight OTA topologies from the repository root, filter the inventory by category.

```python
import pandas as pd

inventory = pd.read_csv("docs/dataset/scales/topologies.csv")
print(inventory.loc[inventory.category == "ota", ["topology", "transistors", "scale", "designs"]])
```

### Topology scales

The [scale calculation](../src/anakim/design/scale.py) counts MOS and bipolar instances in the flattened circuit. It excludes test fixtures and counts each instance once regardless of multiplicity. Topologies with exactly 20 transistors have a separate label.

| `scale` | Transistors per topology | Topologies | Designs |
|---|---:|---:|---:|
| `small` | 1–19 | 4,860 | 1,782,855 |
| `unassigned_20` | 20 | 151 | 2,352 |
| `medium` | 21–100 | 2,015 | 44,867 |
| `large` | 101–999 | 59 | 17,602 |
| `extra_large` | ≥1,000 | 16 | 1,440 |

The [totals by release](dataset/scales/candidate-scales.csv) cover all designs. The [historical category table](dataset/scales/scale-classes.csv) uses `simple` for 1–19, `large` for 101–499 and `very_large` for 500–999. The `balanced_candidates` subset contains [5,760 designs](dataset/scales/candidate-topologies.csv) and `balanced` contains [27,648](dataset/scales/scale-topologies.csv). These subsets overlap.

In the two tables below, **category** links open the circuit files and **topology counts** link to the corresponding inventory rows. Ranges show the smallest and largest values across topologies in that category.

### Phase 1 schematics

| Category | Circuit | Topologies | Transistors | Designs per topology | Total designs |
|---|---|---:|---:|---:|---:|
| [`ota`](../circuits/ota/) | Operational transconductance amplifier | [8](dataset/scales/topologies.csv?plain=1#L2-L9) | 5–24 | 816–29,016 | 170,855 |
| [`opamp`](../circuits/opamp/) | Operational amplifier | [132](dataset/scales/topologies.csv?plain=1#L10-L141) | 6–37 | 12–32,054 | 178,158 |
| [`bandgap`](../circuits/bandgap/) | Bandgap reference | [8](dataset/scales/topologies.csv?plain=1#L142-L149) | 5–30 | 72–28,996 | 170,225 |
| [`ldo`](../circuits/ldo/) | Low-dropout regulator | [17](dataset/scales/topologies.csv?plain=1#L150-L166) | 6–24 | 12–25,629 | 174,081 |
| [`buck`](../circuits/buck/) | Buck converter | [7](dataset/scales/topologies.csv?plain=1#L167-L173) | 2–26 | 72–28,996 | 169,049 |
| [`linearizer`](../circuits/linearizer/) | Linearizer array | [14](dataset/scales/topologies.csv?plain=1#L174-L187) | 28–1,088 | 72–1,697 | 6,769 |
| [`shunt`](../circuits/shunt/) | Shunt array | [14](dataset/scales/topologies.csv?plain=1#L188-L201) | 28–1,080 | 72–1,697 | 6,769 |
| [`biasref`](../circuits/biasref/) | Bias reference | [378](dataset/scales/topologies.csv?plain=1#L202-L579) | 2–36 | 12–2,176 | 6,756 |
| [`gainstage`](../circuits/gainstage/) | Gain stage | [4,100](dataset/scales/topologies.csv?plain=1#L580-L4679) | 2–45 | 12–68 | 49,256 |
| [`passbank`](../circuits/passbank/) | Pass transistor bank | [452](dataset/scales/topologies.csv?plain=1#L4680-L5131) | 13–43 | 12–3,480 | 8,948 |
| [`gainbank`](../circuits/gainbank/) | Gain stage bank | [8](dataset/scales/topologies.csv?plain=1#L5132-L5139) | 140–1,236 | 72–128 | 664 |
| [`powergate`](../circuits/powergate/) | Power gate | [8](dataset/scales/topologies.csv?plain=1#L5140-L5147) | 128–1,176 | 72–128 | 664 |
| [`currentport`](../circuits/currentport/) | Current port | [29](dataset/scales/topologies.csv?plain=1#L5148-L5176) | 2–11 | 12–136 | 528 |
| [`rfstage`](../circuits/rfstage/) | RF stage | [57](dataset/scales/topologies.csv?plain=1#L5177-L5233) | 2–16 | 12–736 | 1,464 |
| [`voltageamp`](../circuits/voltageamp/) | Voltage amplifier | [33](dataset/scales/topologies.csv?plain=1#L5234-L5266) | 1–13 | 12–160 | 648 |
| [`lna`](../circuits/lna/) | Low-noise amplifier | [1](dataset/scales/topologies.csv?plain=1#L5267) | 3 | 160 | 160 |
| [`pa`](../circuits/pa/) | Power amplifier | [2](dataset/scales/topologies.csv?plain=1#L5268-L5269) | 4–8 | 160–176 | 336 |

### Phase 5 systems

| Category | Circuit | Topologies | Transistors | Designs per topology | Total designs |
|---|---|---:|---:|---:|---:|
| [`sensor`](../circuits/sensor/) | Sensor readout | [4](dataset/scales/topologies.csv?plain=1#L5270-L5273) | 2–24 | 72–28,264 | 84,574 |
| [`differential`](../circuits/differential/) | Differential amplifier chain | [4](dataset/scales/topologies.csv?plain=1#L5274-L5277) | 4–24 | 72–28,264 | 84,574 |
| [`filter`](../circuits/filter/) | Analog filter | [4](dataset/scales/topologies.csv?plain=1#L5278-L5281) | 4–24 | 72–28,264 | 84,574 |
| [`adc`](../circuits/adc/) | Analog-to-digital converter | [4](dataset/scales/topologies.csv?plain=1#L5282-L5285) | 8–56 | 72–28,264 | 84,574 |
| [`dac`](../circuits/dac/) | Digital-to-analog converter | [4](dataset/scales/topologies.csv?plain=1#L5286-L5289) | 6–30 | 72–28,263 | 84,574 |
| [`converter`](../circuits/converter/) | Switched-capacitor converter | [4](dataset/scales/topologies.csv?plain=1#L5290-L5293) | 6–28 | 72–28,264 | 84,574 |
| [`sampler`](../circuits/sampler/) | Sample and hold | [4](dataset/scales/topologies.csv?plain=1#L5294-L5297) | 4–22 | 72–28,860 | 85,743 |
| [`mux`](../circuits/mux/) | Analog multiplexer | [4](dataset/scales/topologies.csv?plain=1#L5298-L5301) | 4–28 | 72–29,076 | 82,644 |
| [`comparator`](../circuits/comparator/) | Comparator | [4](dataset/scales/topologies.csv?plain=1#L5302-L5305) | 7–23 | 72–28,264 | 84,574 |
| [`delay`](../circuits/delay/) | Delay chain | [4](dataset/scales/topologies.csv?plain=1#L5306-L5309) | 4–24 | 72–28,264 | 84,574 |
| [`flash`](../circuits/flash/) | Flash ADC array | [12](dataset/scales/topologies.csv?plain=1#L5310-L5321) | 42–1,532 | 72–1,655 | 6,439 |
| [`rdac`](../circuits/rdac/) | Resistive DAC | [13](dataset/scales/topologies.csv?plain=1#L5322-L5334) | 24–1,120 | 72–1,686 | 6,686 |
| [`clockbank`](../circuits/clockbank/) | Clock bank | [32](dataset/scales/topologies.csv?plain=1#L5335-L5366) | 4–43 | 12–448 | 876 |
| [`currentstage`](../circuits/currentstage/) | Current stage | [13](dataset/scales/topologies.csv?plain=1#L5367-L5379) | 2–25 | 12–136 | 336 |
| [`lcstage`](../circuits/lcstage/) | LC stage | [272](dataset/scales/topologies.csv?plain=1#L5380-L5651) | 2–39 | 12–3,200 | 6,508 |
| [`samplebank`](../circuits/samplebank/) | Sampling bank | [1,343](dataset/scales/topologies.csv?plain=1#L5652-L6994) | 2–54 | 12–2,816 | 32,996 |
| [`slicer`](../circuits/slicer/) | Signal slicer | [40](dataset/scales/topologies.csv?plain=1#L6995-L7034) | 5–47 | 12–472 | 996 |
| [`tuning`](../circuits/tuning/) | Tuning circuit | [37](dataset/scales/topologies.csv?plain=1#L7035-L7071) | 2–32 | 12–344 | 832 |
| [`chargepump`](../circuits/chargepump/) | Charge pump | [2](dataset/scales/topologies.csv?plain=1#L7072-L7073) | 41–57 | 72–336 | 408 |
| [`currentdac`](../circuits/currentdac/) | Current DAC | [8](dataset/scales/topologies.csv?plain=1#L7074-L7081) | 145–1,233 | 72–128 | 664 |
| [`sensorhub`](../circuits/sensorhub/) | Sensor hub | [10](dataset/scales/topologies.csv?plain=1#L7082-L7091) | 116–1,124 | 72–170 | 994 |
| [`mixer`](../circuits/mixer/) | RF mixer | [6](dataset/scales/topologies.csv?plain=1#L7092-L7097) | 4–10 | 12–160 | 220 |
| [`receiver`](../circuits/receiver/) | RF receiver | [2](dataset/scales/topologies.csv?plain=1#L7098-L7099) | 16 | 160–188 | 348 |
| [`transmitter`](../circuits/transmitter/) | RF transmitter | [2](dataset/scales/topologies.csv?plain=1#L7100-L7101) | 18 | 160–184 | 344 |
| [`vco`](../circuits/vco/) | Voltage-controlled oscillator | [1](dataset/scales/topologies.csv?plain=1#L7102) | 6 | 160 | 160 |

## Load a dataset in Python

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
- Join `device_condition_id` in `conditions.json` to `condition_id` in `device_curves.csv`, then match model and drawn size. Keep multiplicity separate. The [process mappings](#process-technologies) use integer `NFIN` for ASAP7 and FreePDK3 and widths in nm for the other kits.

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

**Filtering on `split="train"` alone includes reserved supports.** Use [`split_roster`](../src/anakim/dataset/focus.py) with the study's `axis` to select cells, then [`training_cells`](../src/anakim/training/paired.py) to select frozen training rows. The [audit](performance/pretraining/audit.json) pins both manifests. Earlier releases serve only for replay.

| Population | Excluded from pretraining | Source cells | Train designs |
|---|---|---:|---:|
| [Cross-technology](performance/pretraining/technology.csv.gz) | All cells on ASAP7 and FreePDK3 | 7,817 | 1,214,292 |
| [Cross-topology](performance/pretraining/topology.csv.gz) | All four target clusters on every process | 8,235 | 1,586,044 |
| [Joint control](performance/pretraining/sources.csv.gz) | Both target kits and all four clusters | 7,797 | 1,159,292 |
| Deployment | Only the eight target cells | 8,255 | 1,641,044 |

Keep the joint control and deployment separate from the two tests. The loader's `joint_source=True` selects only the joint control.

### Cross-technology and cross-topology tests

**Both studies use the same eight Phase 1 cells.** Four topologies × two processes × five metrics give **40 comparisons per study** at each support budget. All four target topologies are `small` (5–11 transistors). Each study trains the [same model](architecture.md#one-prediction-per-metric) independently from scratch.

- **Cross-technology** (`axis="technology"`) tests a familiar topology on a new process. Each target topology contributes training designs on GF180MCU, SKY130, IHP SG13G2, ICsprout55 and FreePDK45. Neither target kit contributes any training designs.
- **Cross-topology** (`axis="topology"`) tests a new topology on a familiar process. All seven kits contribute training designs from [other topologies](performance/pretraining/variants.csv). The four target cluster IDs match the topology names below. Each contains one topology in these releases.

| Target kit | Category | Target topology | Support pool | Validation | Test |
|---|---|---|---:|---:|---:|
| ASAP7 | ota | `folded_cascode` | 3,328 | 256 | 512 |
| ASAP7 | opamp | `nested_miller` | 3,328 | 256 | 512 |
| ASAP7 | bandgap | `shunt_trim` | 3,628 | 156 | 312 |
| ASAP7 | ldo | `pmos_input` | 3,328 | 256 | 512 |
| FreePDK3 | ota | `folded_cascode` | 3,328 | 256 | 512 |
| FreePDK3 | opamp | `nested_miller` | 3,328 | 256 | 512 |
| FreePDK3 | bandgap | `shunt_trim` | 3,628 | 156 | 312 |
| FreePDK3 | ldo | `pmos_input` | 3,328 | 256 | 512 |
| **Both** | **4 categories** | **4 topologies** | **27,224** | **1,848** | **3,696** |

The [reserved design IDs](performance/pretraining/holdouts.csv.gz) include the support pool, validation and test partitions. Both studies take the first **0, 5, 10, 20, 50 or 100** ranked supports per cell in the [same order](performance/challenge/queries.json). At most 800 designs supply support labels across the eight cells.

The [five metrics per category](../src/anakim/dataset/focus.py) are visible on supports and scored on test designs. For cross-technology, the table counts training designs of the target topology across the five source kits. For cross-topology, it counts training designs of other topologies in that category on **each** target kit.

| Category | Five metrics | Cross-technology designs | Cross-topology designs per kit |
|---|---|---:|---:|
| ota | `gm_s`, `gain_db`, `gbw_hz`, `phase_margin_deg`, `supply_power_w` | 13,444 | 18,524 across 7 topologies |
| opamp | `step_gain`, `gain_db`, `gbw_hz`, `phase_margin_deg`, `supply_power_w` | 13,444 | 19,092 across 41 topologies |
| bandgap | `ref_v`, `tempco_ppm_c`, `line_regulation`, `psrr_1khz_db`, `supply_power_w` | 14,644 | 18,124 across 7 topologies |
| ldo | `load_regulation_v`, `line_regulation`, `dropout_v`, `psrr_1khz_db`, `supply_power_w` | 13,468 | 18,596 across 10 topologies |

For example, a test of `folded_cascode` on ASAP7 uses the same 512 test designs in both studies. Cross-technology pretraining includes [132 designs](../data/releases/phase1/cells.csv) of that topology on ICsprout55. Cross-topology pretraining can use seven other OTA topologies on ASAP7. See [frozen results](architecture.md#frozen-results) and [scores by comparison](performance/full_transfer/metrics.csv.gz).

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

### Netlist references

The original netlist comments still cite these former pages. Use the topology ID to find the corresponding source record.

| Former path | Current section and records |
|---|---|
| `docs/benchmarks.md` | [Rights and attribution](#rights-and-attribution), [benchmark adaptations](benchmark-circuits.csv) and [SKY130 circuits](sky130-circuits.csv) |
| `docs/blocks.md` | [Rights and attribution](#rights-and-attribution) and [SKY130 block register](block-sources.csv) |
| `docs/git-circuits.md` | [Rights and attribution](#rights-and-attribution) and [pinned source revisions](../configs/git_sources.json) |
| `docs/modules.md` | [Design variables](#design-variables), [topology scales](#topology-scales) and [source credits](#rights-and-attribution) |
| `docs/source-audit.md` | [Rights and attribution](#rights-and-attribution), [response records](source-responses.csv) and [interface records](source-interfaces.csv) |

## Verification

```sh
python3 scripts/circuit_scale.py --topologies > runs/topologies.csv
cmp docs/dataset/scales/topologies.csv runs/topologies.csv
python3 scripts/datasets.py --jobs 8 --audit-training runs/training-audit.csv
cmp docs/dataset/training-audit.csv runs/training-audit.csv
python3 scripts/audit_design_ranges.py --out runs/design-ranges.csv
cmp docs/performance/pretraining/ranges.csv runs/design-ranges.csv
```

[`circuit_scale.py`](../scripts/circuit_scale.py) joins the released graphs to [Phase 1 cells](../data/releases/phase1/cells.csv) and [Phase 5 cells](../data/releases/phase5/cells.csv) with `--topologies`. It reports categories by default and totals by size with `--populations`. Rebuild the [training audit tables](performance/pretraining/) with [report_extension.py](../scripts/report_extension.py).

Use [`scripts/datasets.py`](../scripts/datasets.py) to add columns to each category. Freeze geometry groups before adaptive sampling and keep all operating points together. [Trace](../README.md#trace-a-result) `<category>_audit.csv.gz` through `attempts.csv` by run, batch, bench and row. `outcomes.csv` explains missing values.

Use the [pilot grid](../configs/pilot.json), [qualification](../scripts/qualify.py) and [analytic checks](../scripts/check_measures.py). Compare single runs and both sweep orders with logs, raw measurements and [independent waveforms](dataset/checks/). Check FineSim against HSPICE before accepting accelerated labels.

[Rechecking 400 support designs](dataset/checks/solver/precision.csv) found timestep sensitivity in op-amp steps and near-zero ASAP7 bandgap references. Keep signed values and leave rechecks outside training. [42 disputed temperature coefficients](dataset/checks/repair-disputed.csv) remain masked. For buck converters prefer `steady_v` and `steady_ripple_v` over the original timestep-sensitive readings.
