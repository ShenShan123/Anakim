# Anakim dataset

**One [dataset](../data/releases/unified/) contains 2,337,388 designs across all 7,109 topologies and 42 categories.** The default includes the eight transfer cells and all earlier partitions. The [qualified subset](#seven-process-screen) contains one verified design on each of seven processes per qualifying topology. Failed originals remain available.

[Load](#load-a-dataset-in-python) · [Seven-process screen](#seven-process-screen) · [Transfer IDs](#splits-and-holdouts) · [Original releases](#audited-releases) · [Terms](#rights-and-attribution) · [Verification](#verification)

## Load a dataset in Python

Run from the project root with `PYTHONPATH=src`. A cell pairs a schematic with a process. Each design fixes one sizing in one cell across −40, 25 and 125 °C.

```python
from anakim.dataset import Dataset

ds = Dataset()
all_ota = ds.samples("ota")
panel = ds.samples("gainstage", qualified=True)
print(ds.topologies.loc[~ds.topologies.qualified, ["topology", "gaps", "full_pass"]])
print(panel.targets.loc[panel.target_mask.step_gain, "step_gain"].head())
```

For direct file access, [export Parquet](../scripts/export_unified.py) with `python3 scripts/export_unified.py` and a pandas Parquet engine. The local export stores one table per category in `data/unified/observations/`. Join by `design_id` to either `splits/technology.parquet` or `splits/topology.parquet`. The export includes the catalogs and device curves.

### Design variables

`inputs` contains topology, process, operating point and sizing. Widths are in nm or integer fins on ASAP7 and FreePDK3. Use `ds.load("graphs")` for wiring and `ds.load("conditions")` to link each condition to its device curves. The [model mappings](../data/releases/phase1/models.json) are shared. For the [alternate SKY130 sizes](dataset/ports/finalists/waves.csv.gz), match `ds.device_curves()` by device condition, model, width, length and copies. The [manifest](../data/releases/unified/manifest.json) gives the input units.

### Measured coverage

`keys` contains only design and condition IDs. `target_mask` preserves measured zeros and usable readings on failed designs. Missing, disputed and inapplicable values stay empty. Of [591 final outputs](performance/pretraining/outputs.csv), three design-wide quantities are stored at 25 °C only. Seven transmitter tank probes remain diagnostic.

## Seven-process screen

**3,657 topologies qualify, giving 25,599 candidates.** Of 3,989 topologies with confirmed operation on all seven kits, 2,416 passed every limit on every kit. The [topology audit](../data/releases/unified/topologies.csv.gz) lists missing kits and all three pass counts. The [cell table](../data/releases/unified/cells.csv.gz) gives each selected size or gap.

The qualified subset covers [38 categories](../data/releases/unified/coverage.csv). Gain stages account for 3,223 qualifying topologies. No power amplifier, RF stage, receiver or transmitter cleared the seven-kit requirements.

| Process | Originally missing | Now confirmed in those gaps | Full passes in those gaps | Working cells overall | Unconfirmed overall |
|---|---:|---:|---:|---:|---:|
| GF180MCU | 6,896 | 4,564 | 3,278 | 4,761 | 2,348 |
| SKY130 | 21 | 21 | 4 | 4,400 | 2,709 |
| IHP SG13G2 | 6,896 | 4,596 | 3,432 | 4,790 | 2,319 |
| ICsprout55 | 6,988 | 4,449 | 3,685 | 4,560 | 2,549 |
| FreePDK45 | 6,887 | 4,434 | 3,200 | 4,631 | 2,478 |
| ASAP7 | 6,878 | 4,509 | 3,873 | 4,719 | 2,390 |
| FreePDK3 | 6,878 | 4,471 | 3,193 | 4,678 | 2,431 |
| Total | 41,444 | 27,044 | 20,665 | 32,539 | 17,224 |

### Design quality

**Qualification requires seven working candidates, at least four passing the original functional checks and at least three full passes.** These are the [70%, 45% and 30% thresholds](../src/anakim/dataset/operation.py) applied to seven candidates, with operation required on every kit. A full pass needs original functionality and complete measurements within every [applicable limit](../configs/performance_limits.csv). Each kit may use its own sizing. These selected results cannot estimate production yield.

### Results for every pairing

**27,044 of the 41,444 original gaps now have confirmed candidates.** Of these, 1,081 had no passing size in the preliminary screen. The 17,224 unresolved cells include 14,400 original gaps and 2,824 previously measured cells. The 8,922 HSPICE attempts used 62.47 summed hours including license checkout and failed runs. Workers ran concurrently.

The main sweep retested the strongest broad setting in each missing cell, then varied device sizes, bias and applicable passive values. The [second search](dataset/ports/ratios/trials.csv.gz) tested 24 combinations of width ratio and bias per cell in 1,810 promising cases. The [isolation runs](dataset/ports/isolation/trials.csv.gz) revisited 136 cells with incomplete sweeps. The [four SKY130 recoveries](dataset/ports/finalists/trials.csv.gz) use [previously characterized geometries](dataset/ports/finalists/devices.csv.gz). Each new candidate had to pass in both sweep orders and as a single design at each operating point. The replay checked each active circuit, sizing and measurement against the log, then reconstructed a reading from each independent trace. The [100 ps rechecks](dataset/ports/fine/waves.csv.gz) recovered two disputed cold responses. Separate HSPICE analyses shared license checkouts.

[Missing cells](dataset/ports/missing/trials.csv.gz) · [Reverse and standalone checks](dataset/ports/missing/waves.csv.gz) · [AC measurements](dataset/ports/missing/ac.csv.gz) · [Revisited cells](dataset/ports/revisit/trials.csv.gz) · [Their checks](dataset/ports/revisit/waves.csv.gz) · [Evidence hashes](dataset/ports/tuning.json)

`full`, `original` and `basic` give the strongest confirmed result. `unconfirmed` identifies a promising size without complete agreement. `incomplete` flags a failed or missing solve. `no_pass` means the tested settings missed basic operation. A finite search cannot rule out every legal size. For example, [gap_at_0239](../circuits/currentstage/gap_at_0239/dut.sp) has no pull-up for its grounded load. The separate [gap_pullup](../circuits/currentstage/gap_pullup/dut.sp) earns no credit for its parent.

## Splits and holdouts

**Choose an axis only for a transfer test.** Every design ID keeps all three observations together. Technology transfer withholds ASAP7 and FreePDK3, leaving 1,815,158 source designs. Topology transfer withholds the four target clusters across every process, leaving 2,238,482. Each uses the same [support ranks and query IDs](../data/releases/unified/test_ids.csv.gz). The remaining withheld designs are excluded from the source on that axis. Start with the whole catalog for transfer. Qualification uses measured outcomes on all seven kits and would bias the test population.

```python
from anakim.dataset import Dataset

ds = Dataset()
rows = ds.samples("opamp")
ids = ds.split_ids("opamp", axis="technology")  # or "topology"
role = rows.keys.design_id.map(ids.set_index("design_id").split_id)
source = rows.inputs[role.eq("source")]
queries = rows.inputs[role.eq("query")]
```

Use `support_rank` for the 0, 5, 10, 20, 50 or 100 support prefix per cell. The [published frozen predictions](architecture.md#frozen-results) used the original rosters. The unified source includes previously partitioned designs, so the earlier scores apply only to the original study.

### Cross-technology and cross-topology tests

Four topologies × two kits × [five metrics](../src/anakim/dataset/focus.py) give 40 comparisons. The two studies share 800 ranked supports at the largest budget and 3,696 queries. A pass needs MAPE ≤10% and R² ≥0.9 together. Joint control and deployment have separate [historical rosters](performance/pretraining/).

## Audited releases

The [unified manifest](../data/releases/unified/manifest.json) combines the two verified sources with 27,204 additional designs for 7,012,164 observations. The original files remain intact for historical replay. Their [measurement audit](dataset/training-audit.csv) counts 93,219,436 measured final values out of 95,349,234 eligible values after excluding transmitter diagnostics.

| Release | Categories | Topologies | Designs | Observations | Stored category–metric pairs |
|---|---:|---:|---:|---:|---:|
| [Phase 1 · schematics](../data/releases/phase1/) | 17 | 5,276 | 1,229,306 | 3,687,918 | 284 |
| [Phase 5 · systems](../data/releases/phase5/) | 25 | 1,833 | 1,080,878 | 3,242,634 | 314 |
| **Total** | **42** | **7,109** | **2,310,184** | **6,930,552** | **598** |

<details>
<summary>Original partitions and transfer pools for reproducing published scores</summary>

| Designs | Train | Validation | Test |
|---|---:|---:|---:|
| Phase 1 | 1,115,058 | 42,010 | 72,238 |
| Phase 5 | 1,014,278 | 23,594 | 43,006 |
| **Total** | **2,129,336** | **65,604** | **115,244** |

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

The [original support pool](performance/pretraining/holdouts.csv.gz) includes unranked designs. The [query hashes](performance/challenge/queries.json) pin evaluation membership and order.

</details>

### Process technologies

The [seven kits](../pdks/README.md) use FF, TT and SS respectively at −40, 25 and 125 °C, except FreePDK3 which uses TT throughout. See [released design counts](performance/pretraining/technologies.csv) and the [original cell audit](dataset/ports/coverage.csv.gz).

<details>
<summary>Source coverage before tuning, including all historical partitions</summary>

| Process | Released cells | Cells missing | At least one basic pass | At least one strict pass | Designs with a strict pass |
|---|---:|---:|---:|---:|---:|
| GF180MCU | 213 | 6,896 | 197 | 144 | 90,839 |
| SKY130 | 7,088 | 21 | 4,348 | 3,808 | 112,745 |
| IHP SG13G2 | 213 | 6,896 | 194 | 154 | 96,633 |
| ICsprout55 | 121 | 6,988 | 110 | 96 | 599,618 |
| FreePDK45 | 222 | 6,887 | 197 | 159 | 85,168 |
| ASAP7 | 231 | 6,878 | 204 | 133 | 72,100 |
| FreePDK3 | 231 | 6,878 | 199 | 134 | 46,823 |

</details>

### Circuit categories and topologies

The [inventory](dataset/scales/topologies.csv) lists every schematic, category, cluster, device count and original population. A count of exactly 20 transistors has its own label. See [the circuit files](../circuits/) for the corresponding netlists and fixtures.

### ASAP7 and FreePDK3 tuning

All eight transfer cells have operating candidates. Across all seven processes, `folded_cascode` and `shunt_trim` qualify. `nested_miller` operates on seven but has just one full pass. `pmos_input` lacks a SKY130 candidate. At −40 °C the smallest late output error in its [4,096 original SKY130 designs](../data/releases/phase1/) was 0.477 V, above the 0.216 V [operating limit](../src/anakim/dataset/operation.py).

The [first independent checks](dataset/ports/checks.csv) confirmed 417 of 462 previously measured cells across these two kits, including the eight panel cells. The [earlier screen](dataset/ports/status.csv.gz) also included preliminary measurements. Use the unified cell table above for current coverage.

### Additional bandgap references

The [eight added references](performance/pretraining/references.csv) contributed 28,672 functional designs across seven kits. Of these, 19,121 passed all limits. The [startup review](../data/releases/phase1/temperature_checks.csv) masked 79 disputed temperature coefficients.

### Cold bandgap headroom

All [19,584 legal settings](dataset/ports/cold.csv) on the two target kits exceeded the 0.822 VDD minimum-supply ceiling at −40 °C. The best results were 0.931545 VDD on ASAP7 and 0.829241 VDD on FreePDK3.

### Why four categories have so many variants

The [source audit](dataset/variants/sources.csv) traces 6,273 bias references, gain stages, pass banks and sampling banks. Of those, [6,261](dataset/variants/schematics.csv.gz) originally had just twelve SKY130 designs each. The shared benches describe measured behavior. Imported source labels can describe a different function.

#### Transfer accuracy of the variants

**Keep the full population.** Reducing those variants lowered mean technology validation passes from 14.67 to 13.67 and tied topology validation at 10.00 in [12 matched fits](dataset/variants/current/fits.csv). See [paired results](dataset/variants/current/paired.csv), the [decision](dataset/variants/current/audit.json) and [historical comparisons](dataset/variants/effects.csv).

## Rights and attribution

**Eight Phase 1 `ampic_` adaptations require noncommercial use under [CC BY-NC 4.0](licenses/benchmarks/AMPICBench-CC-BY-NC-4.0.txt).** Credit Vishal Saxena, AMPIC Group, [AMPICBench v0.1.0](https://github.com/AMPICLab/AMPICBench/tree/4ba5fc7a9b082df144225672e33d58a8e162af96). We flattened bias networks and changed device models, sizing and stimuli. To exclude them, apply the same mask to inputs, targets, validity and keys in `opamp` and `biasref`.

```python
from anakim.dataset import Dataset

ds = Dataset()
restricted = {t for t, spec in ds.imported.items() if spec.get("license") == "CC-BY-NC-4.0"}
assert len(restricted) == 8
rows = ds.samples("opamp")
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
| `docs/modules.md` | [Design variables](#design-variables), [topology scales](#circuit-categories-and-topologies) and [source credits](#rights-and-attribution) |
| `docs/source-audit.md` | [Rights and attribution](#rights-and-attribution), [response records](source-responses.csv) and [interface records](source-interfaces.csv) |

## Verification

Run `python3 scripts/datasets.py --jobs 8` for the sealed inputs. Run `python3 scripts/audit_unified.py --jobs 8` to check all merged IDs, measurements and [candidate thresholds](../tests/test_unified.py). The [study checks](../tests/test_study_contract.py) replay the original panel. Retain [solver diagnostics](dataset/checks/solver/precision.csv), particularly timestep-sensitive follower responses and tiny bandgap voltages.

<details>
<summary>Repeat the tuning and rebuild the catalog with HSPICE and the pinned kits</summary>

```sh
out=runs/ports-new
python3 scripts/audit_processes.py --out "$out/audit"
collect_ports() {
    name=$1
    run=$2
    shift 2
    python3 scripts/tune_ports.py --run-id "$run" "$@"
    python3 scripts/report_tuning.py --run-id "$run" --out "$out/$name" "$@"
}
collect_ports missing sizing31
collect_ports revisit revisit31 --existing
collect_ports ratios ratios31 --focus
collect_ports isolation isolate31 --unresolved
collect_ports finalists finalist31 --finalists
collect_ports fine step31 --fine
python3 scripts/check_port_ac.py --run-id sizing31 --out "$out/missing"
python3 scripts/unify_dataset.py --out "$out/unified" --evidence \
    "$out/missing" "$out/revisit" "$out/ratios" "$out/isolation" "$out/finalists" "$out/fine"
```

Use fresh run IDs on a new machine. The [isolation roster](dataset/ports/unresolved.csv) comes from incomplete first sweeps. Use `--verify` on the replay and AC commands to inspect stored runs offline. The [prior collection and replay instructions](https://github.com/ShenShan123/Anakim/blob/d7479b7e09160346f36e32db9b3571fd24f04ed7/docs/dataset.md#reproduce-the-engineering-checks) cover the original broad draw and source checks.

</details>
