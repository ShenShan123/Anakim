# Anakim dataset

**One [dataset](../data/releases/unified/) contains 2,338,094 designs across all 7,109 topologies and 42 categories.** This round added 706 designs. The [change table](dataset/ports/changes.csv.gz) identifies 491 newly confirmed cells and 119 newly qualified topologies. All earlier designs, including failures and the eight transfer cells, remain available.

[Load](#load-a-dataset-in-python) · [Categories](#circuit-categories-and-topologies) · [Seven-process screen](#seven-process-screen) · [Transfer IDs](#splits-and-holdouts) · [Original releases](#audited-releases) · [Terms](#rights-and-attribution) · [Verification](#verification)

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

**94,170,237 of 96,301,493 applicable final values are measured.** Of the 332,023 designs with gaps, 331,653 belong to the sealed sources and 370 are process ports. A partial design can still pass basic operation. Only complete measurements can support a full pass.

**HSPICE supplied 26,081 of the 27,539 missing values on process ports.** The reruns covered [623 earlier designs](dataset/ports/companion/designs.csv), [18 new designs](dataset/ports/additional/designs.csv) and [one further regulator](dataset/ports/last/designs.csv). Of 642 partial ports tested, 272 now have complete measurements.

The [paired checks](dataset/ports/companion/cases.csv.gz) include a reading reconstructed from the printed response. The [finer checks](dataset/ports/companion/fine-cases.csv.gz) revisited inconsistent results, including follower timing. On FreePDK3, [separate measurements](dataset/ports/companion/fine-cases.csv.gz) recovered 24 output swings while the corresponding input ranges remained unresolved.

The [historical reruns](dataset/ports/source/coverage.csv.gz) targeted all 2,129,798 missing values on 331,653 designs. HSPICE completed every requested check for 331,465 designs and some checks for another 172. Sixteen op-amp designs had no verified repeat. The [case records](dataset/ports/source/cases.csv.gz) distinguish clean runs with undefined measurements from excluded runs.

| Historical outcome | Values |
|---|---:|
| Still undefined in the registered window | 2,127,223 |
| Finite on one repeat, awaiting independent confirmation | 2,032 |
| No verified result after retries | 543 |

The 543 unverified values include 404 from timed-out op-amp transients, 65 from solves with raised conductance and 74 from OTA sweeps with matrix rebuilds. See the [attempt records](dataset/ports/source/attempts.csv.gz).

The source masks stay fixed for historical replay. See the [Phase 1](../data/releases/phase1/outcomes.csv) and [Phase 5](../data/releases/phase5/outcomes.csv) reasons for absent crossings, insufficient signal and solver disagreements.

`target_mask` preserves measured zeros and usable readings on failed designs. Three of the [591 final outputs](performance/pretraining/outputs.csv) apply only at 25 °C. Seven transmitter tank probes remain diagnostic.

## Circuit categories and topologies

These [counts](../data/releases/unified/coverage.csv) cover all seven processes and include failed designs. A design with a missing applicable measurement counts once under **Partial designs**. An unresolved cell lacks a confirmed operating design. A working cell can also contain partial designs.

| ID | Circuit category | Designs | Topologies | Qualified topologies | Unresolved cells | Partial designs |
|---|---|---:|---:|---:|---:|---:|
| `adc` | Analog-to-digital converters | 84,575 | 4 | 4 | 0 | 17,140 |
| `bandgap` | Bandgap references | 219,798 | 16 | 14 | 3 | 6,298 |
| `biasref` | Bias and voltage references | 12,466 | 378 | 116 | 1,183 | 0 |
| `buck` | Buck converters | 212,251 | 7 | 6 | 0 | 0 |
| `chargepump` | Charge pumps | 409 | 2 | 2 | 0 | 0 |
| `clockbank` | Clocked banks | 1,392 | 32 | 1 | 204 | 0 |
| `comparator` | Comparators | 106,777 | 4 | 3 | 1 | 43,271 |
| `converter` | Switched-capacitor converters | 89,914 | 4 | 3 | 6 | 0 |
| `currentdac` | Current-output DACs | 670 | 8 | 8 | 0 | 0 |
| `currentport` | Current-input stages | 957 | 29 | 15 | 79 | 0 |
| `currentstage` | Current-output stages | 578 | 13 | 4 | 43 | 0 |
| `dac` | Digital-to-analog converters | 116,377 | 4 | 4 | 0 | 0 |
| `delay` | Delay chains | 84,575 | 4 | 4 | 0 | 11,323 |
| `differential` | Differential amplifiers | 112,475 | 4 | 3 | 6 | 5,675 |
| `filter` | Analog filters | 84,575 | 4 | 3 | 6 | 0 |
| `flash` | Flash converter arrays | 6,449 | 12 | 12 | 0 | 0 |
| `gainbank` | Gain banks | 670 | 8 | 8 | 0 | 0 |
| `gainstage` | Single-ended gain stages | 71,521 | 4,100 | 3,285 | 2,995 | 0 |
| `lcstage` | LC control stages | 11,310 | 272 | 1 | 1,273 | 0 |
| `ldo` | Low-dropout regulators | 227,215 | 17 | 4 | 29 | 38,693 |
| `linearizer` | Linearizer arrays | 6,787 | 14 | 11 | 2 | 0 |
| `lna` | Low-noise amplifiers | 162 | 1 | 1 | 0 | 0 |
| `mixer` | Mixers | 246 | 6 | 2 | 8 | 0 |
| `mux` | Analog multiplexers | 112,446 | 4 | 3 | 0 | 0 |
| `opamp` | Operational amplifiers | 266,248 | 132 | 6 | 256 | 99,130 |
| `ota` | Operational transconductance amplifiers | 209,258 | 8 | 4 | 1 | 109,134 |
| `pa` | Power amplifiers | 543 | 2 | 0 | 4 | 0 |
| `passbank` | Pass-device banks | 17,301 | 452 | 175 | 658 | 0 |
| `powergate` | Power gates | 670 | 8 | 8 | 0 | 0 |
| `rdac` | Resistive DACs | 6,697 | 13 | 13 | 0 | 0 |
| `receiver` | Receivers | 593 | 2 | 0 | 8 | 0 |
| `rfstage` | RF stages | 2,447 | 57 | 0 | 320 | 0 |
| `samplebank` | Sampling banks | 54,268 | 1,343 | 5 | 9,237 | 0 |
| `sampler` | Sample-and-hold circuits | 118,144 | 4 | 4 | 0 | 128 |
| `sensor` | Sensor readouts | 84,578 | 4 | 3 | 0 | 804 |
| `sensorhub` | Sensor arrays and readouts | 1,002 | 10 | 10 | 0 | 0 |
| `shunt` | Shunt arrays | 6,781 | 14 | 14 | 0 | 0 |
| `slicer` | Signal slicers | 1,703 | 40 | 3 | 202 | 0 |
| `transmitter` | Transmitters | 590 | 2 | 1 | 7 | 0 |
| `tuning` | Tuning circuits | 1,447 | 37 | 9 | 146 | 0 |
| `vco` | Voltage-controlled oscillators | 162 | 1 | 1 | 0 | 0 |
| `voltageamp` | Voltage amplifiers | 1,067 | 33 | 3 | 56 | 427 |
| **Total** | **42 categories** | **2,338,094** | **7,109** | **3,776** | **16,733** | **332,023** |

The [original inventory](dataset/scales/topologies.csv) lists schematic clusters, transistor counts and original design populations. The [circuit files](../circuits/) include netlists and fixtures. Category names describe the tested response. Some imported circuits were originally labeled for other functions.

## Seven-process screen

**3,776 topologies qualify, giving 26,432 selected designs.** Of 4,081 topologies with confirmed operation on all seven kits, 2,419 passed every limit on every kit. Among the 3,333 unqualified topologies, 3,028 lack a confirmed candidate on at least one kit and 305 operate everywhere but have fewer than three full passes. See the [topology audit](../data/releases/unified/topologies.csv.gz) and [cell selections](../data/releases/unified/cells.csv.gz).

The [qualified subset](../data/releases/unified/coverage.csv) covers 39 categories. Power amplifiers, RF stages and receivers still have no qualifying topology. Gain stages account for 3,285 qualifying topologies. Sampling banks account for 9,237 of the 16,733 unresolved cells.

| Process | Originally missing | Now confirmed in those gaps | Full passes in those gaps | Working cells overall | Unresolved overall |
|---|---:|---:|---:|---:|---:|
| GF180MCU | 6,896 | 4,648 | 3,287 | 4,845 | 2,264 |
| SKY130 | 21 | 21 | 6 | 4,457 | 2,652 |
| IHP SG13G2 | 6,896 | 4,675 | 3,496 | 4,870 | 2,239 |
| ICsprout55 | 6,988 | 4,486 | 3,739 | 4,597 | 2,512 |
| FreePDK45 | 6,887 | 4,485 | 3,225 | 4,683 | 2,426 |
| ASAP7 | 6,878 | 4,590 | 3,919 | 4,800 | 2,309 |
| FreePDK3 | 6,878 | 4,571 | 3,223 | 4,778 | 2,331 |
| Total | 41,444 | 27,476 | 20,895 | 33,030 | 16,733 |

### Design quality

**Qualification requires seven working candidates, at least four passing the original functional checks and at least three full passes.** These are the [70%, 45% and 30% thresholds](../src/anakim/dataset/operation.py) applied to seven candidates, with operation required on every kit. A full pass needs original functionality and complete measurements within every [applicable limit](../configs/performance_limits.csv). Each kit may use its own sizing. These selected results cannot estimate production yield.

### Results for every pairing

**27,476 of the 41,444 original gaps now have confirmed candidates.** The remaining 16,733 unresolved cells comprise 13,968 original gaps and 2,765 cells that already had measurements. Of those unresolved cells, 16,494 missed basic operation, 235 had incomplete solves and four lacked agreement on a promising setting.

The [first search](dataset/ports/search/trials.csv.gz) tested 191,352 settings across all 17,224 previously unresolved cells and 2,766 working cells on topologies short of full passes. The [follow-up](dataset/ports/near/trials.csv.gz) tested 20,156 more settings in 784 cells. We retained the old design whenever a new sizing improved a candidate. The [first](dataset/ports/search/waves.csv.gz) and [follow-up](dataset/ports/near/waves.csv.gz) checks required both sweep orders and an independent trace at all three operating points.

Finer timesteps confirmed six of the [11 disputed cells](dataset/ports/disputed.csv.gz). At 1 ps, [the IHP measurement](dataset/ports/disputed/waves.csv.gz) gave `ai_tx_match` its third full pass and made it the first qualifying transmitter. The [two-size sweeps](dataset/ports/pairs/trials.csv.gz) separated difficult solves in 69 cells. They recovered three more, including [port_at_0944](dataset/ports/pairs/waves.csv.gz) on GF180MCU.

Among previously working cells, 245 advanced to a full pass. In 212 of them a new size passed. The other 33 passed after completing the original candidate’s measurements.

The [HSPICE audit](dataset/ports/tuning.json) sums elapsed time across concurrent workers, including license waits and failed attempts. The totals below cover this round and exclude compilation and exploratory checks.

| Simulation | Attempts | Summed hours |
|---|---:|---:|
| Cell searches | 5,335 | 39.25 |
| Companion measurements | 2,654 | 17.48 |
| Historical repeats | 6,269 | 145.58 |
| Total | 14,258 | 202.31 |

<details>
<summary>Earlier searches and independent waveform checks</summary>

The first unified catalog covered 27,044 original gaps, including 1,081 that had no preliminary passing size. Its 8,922 HSPICE attempts used 62.47 summed hours. The main sweep retested the strongest broad setting in each missing cell, then varied device sizes, bias and applicable passive values. The [second search](dataset/ports/ratios/trials.csv.gz) tested 24 combinations of width ratio and bias per cell in 1,810 promising cases. The [isolation runs](dataset/ports/isolation/trials.csv.gz) revisited 136 cells with incomplete sweeps. The [four SKY130 recoveries](dataset/ports/finalists/trials.csv.gz) use [previously characterized geometries](dataset/ports/finalists/devices.csv.gz). Each new candidate had to pass in both sweep orders and as a single design at each operating point. The replay checked each active circuit, sizing and measurement against the log, then reconstructed a reading from each independent trace. The [100 ps rechecks](dataset/ports/fine/waves.csv.gz) recovered two disputed cold responses. Separate HSPICE analyses shared license checkouts.

[Missing cells](dataset/ports/missing/trials.csv.gz) · [Reverse and standalone checks](dataset/ports/missing/waves.csv.gz) · [AC measurements](dataset/ports/missing/ac.csv.gz) · [Revisited cells](dataset/ports/revisit/trials.csv.gz) · [Their checks](dataset/ports/revisit/waves.csv.gz) · [Evidence hashes](dataset/ports/tuning.json)

</details>

`full`, `original` and `basic` give the strongest confirmed result. `unconfirmed` identifies a promising size without complete agreement. `incomplete` flags a failed or missing solve. `no_pass` means the tested settings missed basic operation. A finite search cannot rule out every legal size. For example, [gap_at_0239](../circuits/currentstage/gap_at_0239/dut.sp) has no pull-up for its grounded load. The separate [gap_pullup](../circuits/currentstage/gap_pullup/dut.sp) earns no credit for its parent.

## Splits and holdouts

**Choose an axis only for a transfer test.** Every design ID keeps all three observations together. Technology transfer withholds ASAP7 and FreePDK3, leaving 1,815,637 source designs. Topology transfer withholds the four target clusters across every process, leaving 2,239,188. Each uses the same [support ranks and query IDs](../data/releases/unified/test_ids.csv.gz). The remaining withheld designs are excluded from the source on that axis. Start with the whole catalog for transfer. Qualification uses measured outcomes on all seven kits and would bias the test population.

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

The [unified manifest](../data/releases/unified/manifest.json) combines the two verified sources with 27,910 additional designs for 7,014,282 observations. The original files remain intact for historical replay. Their [measurement audit](dataset/training-audit.csv) counts 93,219,436 measured final values out of 95,349,234 eligible values after excluding transmitter diagnostics.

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

### ASAP7 and FreePDK3 tuning

All eight transfer cells have operating candidates. Across all seven processes, `folded_cascode` and `shunt_trim` qualify. `nested_miller` operates on seven but has just one full pass. `pmos_input` lacks a SKY130 candidate. At −40 °C the smallest late output error in its [4,096 original SKY130 designs](../data/releases/phase1/) was 0.477 V, above the 0.216 V [operating limit](../src/anakim/dataset/operation.py).

The [first independent checks](dataset/ports/checks.csv) confirmed 417 of 462 previously measured cells across these two kits, including the eight panel cells. The [earlier screen](dataset/ports/status.csv.gz) also included preliminary measurements. Use the unified cell table above for current coverage.

### Additional bandgap references

The [eight added references](performance/pretraining/references.csv) contributed 28,672 functional designs across seven kits. Of these, 19,121 passed all limits. The [startup review](../data/releases/phase1/temperature_checks.csv) masked 79 disputed temperature coefficients.

### Cold bandgap headroom

All [19,584 legal settings](dataset/ports/cold.csv) on the two target kits exceeded the 0.822 VDD minimum-supply ceiling at −40 °C. The best results were 0.931545 VDD on ASAP7 and 0.829241 VDD on FreePDK3.

### Why four categories have so many variants

Of the [6,273 variants](dataset/variants/sources.csv), [6,261](dataset/variants/schematics.csv.gz) originally had just twelve SKY130 designs each. This explains why schematic counts and design counts differ so much across categories.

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
<summary>Rebuild from the published measurements without a simulator</summary>

```sh
e=docs/dataset/ports
python3 scripts/unify_dataset.py --out runs/rebuilt/unified \
    --evidence "$e/missing" "$e/revisit" "$e/ratios" "$e/isolation" "$e/finalists" "$e/fine" \
    --followup "$e/search" "$e/near" "$e/disputed" "$e/pairs" \
    --companions "$e/companion" "$e/additional" "$e/last"
diff -rq runs/rebuilt/unified data/releases/unified
```

</details>

<details>
<summary>Repeat the searches and partial measurements with HSPICE and the pinned kits</summary>

```sh
out=runs/ports-new
e=docs/dataset/ports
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
build_catalog() {
    dest=$1
    shift
    python3 scripts/unify_dataset.py --out "$dest" --evidence "$out/missing" "$out/revisit" \
        "$out/ratios" "$out/isolation" "$out/finalists" "$out/fine" "$@"
}
build_catalog "$out/first"
collect_ports search search31 --search "$e/search.csv.gz"
build_catalog "$out/stage" --followup "$out/search"
collect_ports near close31 --search "$e/near.csv.gz"
collect_ports disputed settle31 --search "$e/disputed.csv.gz"
collect_ports pairs pairs31 --search "$e/pairs.csv.gz"
python3 scripts/measure_ports.py --run-id companion31 --catalog "$out/first" --out "$out/companion"
python3 scripts/measure_ports.py --run-id companion31 --tighten --out "$out/companion"
python3 scripts/measure_ports.py --run-id additional31 --catalog "$out/stage" \
    --exclude "$out/companion/designs.csv" --out "$out/additional"
python3 scripts/measure_ports.py --run-id additional31 --tighten --out "$out/additional"
build_catalog "$out/combined" --followup "$out/search" "$out/near" --companions "$out/companion" "$out/additional"
python3 scripts/measure_ports.py --run-id last31 --catalog "$out/combined" --out "$out/last" \
    --exclude "$out/companion/designs.csv" "$out/additional/designs.csv"
python3 scripts/measure_ports.py --run-id last31 --tighten --out "$out/last"
python3 scripts/recheck_partial.py --run-id masks31 --out "$out/source" --isolate
build_catalog "$out/unified" --followup "$out/search" "$out/near" "$out/disputed" "$out/pairs" \
    --companions "$out/companion" "$out/additional" "$out/last"
```

Each search used a frozen roster. See [sizing budgets](dataset/ports/search.csv.gz), [local refinements](dataset/ports/near.csv.gz), [disputed cases](dataset/ports/disputed.csv.gz) and [isolated pairs](dataset/ports/pairs.csv.gz). To regenerate the first two rosters, run [search_ports.py](../scripts/search_ports.py) on the first cell table, then on the stage table with `--refine "$out/search"`. For companion replay, keep the original `designs.csv` and use `--verify` without `--catalog` or `--exclude`.

Compare against the earlier catalog with `python3 scripts/audit_unified.py --jobs 8 --previous "$out/first"`. Use fresh run IDs on a new machine. The [isolation roster](dataset/ports/unresolved.csv) comes from incomplete first sweeps. Use `--verify` on the replay and AC commands to inspect stored runs offline. The [prior collection and replay instructions](https://github.com/ShenShan123/Anakim/blob/d7479b7e09160346f36e32db9b3571fd24f04ed7/docs/dataset.md#reproduce-the-engineering-checks) cover the original broad draw and source checks.

</details>
