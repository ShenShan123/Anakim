# Anakim datasets

The [balanced benchmark](#balanced-circuit-scales) uses 32 topologies from the two releases. The tables retain all 60 original schematics and their frozen splits. Each of the 24 additional transistor arrays has 144 designs per topology and process. The original schematics have 4,096 each. The [initial imports](benchmarks.md) add 1,530 topologies and 75,060 observations. Of these circuits, 37 have 32 designs per process on six processes and 1,493 have 12 designs each on SKY130. The [Git adaptations](git-circuits.md) add 34 medium and large topologies across the preceding 29 categories, with 12 designs per supported topology and process.

The [hierarchical systems](modules.md) contribute 48 schematics with 12 designs per process and eight further [large and extra-large variants](../configs/spaces/module_candidates.json) with 24 each. All 56 cover six processes. The full inventory contains 39 circuits with 101–499 transistors, 20 with 500–999 and 16 with at least 1,000. Extra-large circuits integrate distinct functional modules. The [architecture guide](modules.md#architecture-and-sources) describes the signal paths and behavioral sources.

| Complete dataset | Train | Validation | Test | Distinct designs | HSPICE observations |
|---|---:|---:|---:|---:|---:|
| Phase 1 | 671,000 | 33,200 | 63,368 | 767,568 | 2,302,704 |
| Phase 5 | 697,304 | 21,296 | 40,664 | 759,264 | 2,277,792 |
| **Total** | **1,368,304** | **54,496** | **104,032** | **1,526,832** | **4,580,496** |

[Read the data](#read-the-complete-collections) · [Design variables](#design-variables) · [Performance metrics](#multi-metric-performance-targets) · [Retuning](#retuning-designs) · [Splits](#splits-and-holdouts) · [Audit fields](#execution-and-provenance)

## Four-size design candidates

Both release manifests list a measured candidate population under `candidate_balance`. Use `Dataset.balanced_candidates(category)` for its performance rows, `Dataset.candidate_roster` for its size and topology assignments, and `joint_source=True` for source-process training rows. Every size has the same number of topologies and designs within each phase, process and split. All three PVT observations accompany each selected design.

| Flattened transistor count | All topologies | All designs | Selected topologies | Selected designs | Selected PVT observations |
|---|---:|---:|---:|---:|---:|
| Small, 1–19 | 60 | 1,474,560 | 16 | 1,440 | 4,320 |
| Medium, 21–100 | 1,419 | 31,284 | 16 | 1,440 | 4,320 |
| Large, 101–999 | 59 | 17,208 | 16 | 1,440 | 4,320 |
| Extra-large, 1,000 or more | 16 | 1,440 | 16 | 1,440 | 4,320 |
| Historical boundary at 20 | 150 | 2,340 | 0 | 0 | 0 |
| **Total** | **1,704** | **1,526,832** | **64** | **5,760** | **17,280** |

The selection uses every eligible extra-large schematic and matches its per-topology sampling depth in the other three bands. Within each phase and process, two topologies per band contribute 16 train, four validation and four test designs each. Six more contribute eight, two and two. This gives 80 train, 20 validation and 20 test designs per size per phase per process. The joint-source selection contributes 640 training designs per size across both phases. The selected variants span 16 distinct topology clusters at small scale, 16 at medium, 12 at large and eight at extra-large. Related variants retain their shared cluster and geometry assignments.

Selection uses the original splits, capacity on all six PDKs, cluster membership and a deterministic topology hash. It excludes the clusters of both historical holdout rosters. Within each eligible split it selects by design ID. Use the original held-out intersections for joint-transfer scoring. Both releases retain their full measured tables and frozen evaluation sets. Run `python3 scripts/circuit_scale.py --candidates` to reproduce the [roster and split budgets](candidate-topologies.csv) and `--populations` for the [phase-by-size counts](candidate-scales.csv).

## Balanced circuit scales

Run `python3 scripts/circuit_scale.py` to reproduce the [class statistics](scale-classes.csv) for all 1,704 topologies. Add `--roster` for the historical balanced benchmark. Use `Dataset.roster` for those [selected topologies](scale-topologies.csv) and `Dataset.balanced(category)` for their rows. Count MOS and bipolar instances after expanding subcircuits. Exclude benches, passives, sources and parallel multiplicity. The historical selection assigns 500 to the very large tier and leaves 20 unassigned.

| Scale | Transistors observed | Phase 1 | Phase 5 | Distinct designs | Observations | Source topologies | Held-out topologies |
|---|---:|---:|---:|---:|---:|---:|---:|
| Simple (<20) | 4–8 | 4 | 4 | 6,912 | 20,736 | 6 | 2 |
| Medium (21–100) | 36–99 | 4 | 4 | 6,912 | 20,736 | 6 | 2 |
| Large (101–499) | 146–320 | 4 | 4 | 6,912 | 20,736 | 6 | 2 |
| Very large (500–999) | 509–883 | 4 | 4 | 6,912 | 20,736 | 6 | 2 |
| **Total** | **4–883** | **16** | **16** | **27,648** | **82,944** | **24** | **8** |

Each topology uses six PDKs and 132 train, four validation and eight test designs per PDK. For the eight retained simple circuits, select the lowest design IDs separately in each existing split. The preferred `r2r_3b` has only two validation and four test designs per PDK. The selector therefore uses the first eligible same-class source alphabetically, `weighted_3b`. No performance label enters the selection.

For the arrays, [seed 20261226](../configs/spaces/scale.json) determines the order of the 512 possible triples per family and process. Take 144 without replacement. Each triple contains drawn NMOS width `width`, drawn PMOS width `mir` and resistance scale `rk` in kΩ. Both polarities use the [eight characterized sizes](../configs/spaces/ota_5t/) and the process length. The 2–40 kΩ resistor grid explores current and loading sensitivity across ladder lengths. Schematic factors apply to this scale. The ideal resistors make no layout claim. The three related sizes share `family_group_id` and split at a given setting. Each schematic has its own `design_id` and `group_id`.

The [generator](../src/anakim/design/scale.py) implements eight families at three sizes each. Every switch branch selects a distinct path, and each differential or shunt branch connects to a different reference or gate tap. The [source register](scale-sources.csv) identifies architecture references and pins GitHub README revisions. The netlists and stimuli are original to this project. No upstream model, netlist, layout or performance labels are redistributed.

| Phase | Category | Implementations | DC input as fraction of VDD |
|---|---|---|---|
| 1 | [Linearizer](../circuits/linearizer/) | Offset differential pairs with active loads and resistive summation, with or without source degeneration | 0.55, 0.65, 0.75 |
| 1 | [Shunt](../circuits/shunt/) | Ladder-controlled networks with stacked NMOS branches or locally gated CMOS branches | 0.30, 0.60, 0.90 |
| 5 | [Flash](../circuits/flash/) | 3–6 bit threshold banks with one or two differential stages and a resistor-summed thermometer output | 0.25, 0.50, 0.75 |
| 5 | [Resistor DAC](../circuits/rdac/) | 3–7 bit strings with binary transmission-gate trees or stacked gates with off-state midpoint clamps | 0.25, 0.50, 0.75 |

Each [DC test](../src/anakim/performance/arrays.py) uses a 10 MΩ output load. The resistor DAC uses an ideal normalized-code input to generate digital controls. The flash bank exposes the analog sum before binary encoding. The **three-point DC measurements** do not establish converter resolution, full-code linearity, noise, speed or settling.

The original seven DC targets in order are signed endpoint slope `dc_gain` (V/V), output at the three increasing input levels (`output_low_input_v`, `output_mid_input_v`, `output_high_input_v`), `midpoint_error_v` (central output minus endpoint mean), `supply_power_w` at the central input and `peak_power_w` over the three inputs. VDD power excludes stimulus and ideal control sources. Functionality requires a monotone response with at least 1% VDD endpoint swing, decreasing for shunt and increasing otherwise. Retain every confirmed measurement, including nonfunctional cases. Specification status stays `not_run`.

The 24 arrays contributed 20,736 designs and **62,208 HSPICE observations**, with all 435,456 DC values measured. Of those observations, 568 failed the response check, including 504 shunt, 60 linearizer and four flash cases. The [class and process audit](training-audit.csv) gives the breakdown. HSPICE reported model warnings on FreePDK45 and FreePDK3 and sometimes retried operating points. Paired sweeps check repeatability. The [simulator limits](#numerical-checks) still apply.

The [joint benchmark](../scripts/benchmark_performance.py) reserves `nmos_pass`, `equalized_latch`, the entire degenerated linearizer family and the entire two-stage flash family. Exclude ASAP7 and FreePDK3 independently. This gives 24 × 4 × 132 = **12,672 source designs** and 8 × 2 × 8 = **128 test designs**. Report these in `scale_scores.csv`. Separately, `scores.csv` evaluates the original 9,408 test designs with the same model. The 128-design test has 4,882 measured values out of 4,992 eligible after adding power, impedance and noise. The reports share 32 simple queries. Never add them together.

```python
from anakim.dataset.phases import Dataset

ds = Dataset("phase5")
for kind in sorted({entry["category"] for entry in ds.roster.values()}):
    rows = ds.balanced(kind)
    print(kind, rows.design_id.nunique(), len(rows))
```

### Reproduce the expansion

Use the [qualification commands](#add-or-reproduce-metrics) first. The collection commands need HSPICE, pinned models and fresh run IDs. The pilot checks three training designs individually and in both sweep orders at nominal temperature for every new topology and process. The full run uses forward and reverse batches of 24. At −40 °C the 883-transistor FreePDK3 flash bank required frequent solver retries. For this one condition limit Newton steps to 0.1 V, allow 500 iterations and run batches of six. Six independent comparisons and the original forward sweeps for all 144 designs agreed with the adjusted solver within tolerance. The largest differences were 7.7 nV and 3.75 nA or less. Compare raw values to 0.1% relative tolerance with absolute floors of 1 µV and 1 pA. The collector saves portable inputs and any staged model cards in `data/sources/<run-id>/`. The publisher replays row maps, decks, device bindings, measurements and solver checks. It appends to the pre-expansion releases once. On a populated checkout use the final verification command.

```sh
python3 scripts/collect_scale.py --run-id scale-qualified --pilot --jobs 24
python3 scripts/collect_scale.py --run-id scale-bounded --jobs 24 --limit-step flash_preamp_6b freepdk3 -40
python3 scripts/datasets.py --scale scale-bounded scale-qualified
python3 scripts/datasets.py --audit-training runs/training-audit.csv
```

The published run also used `--reuse scale-grid` to replay 2,586 verified pairs from the other 431 conditions. The 24 replacement pairs cover the entire cold flash condition. The slower, superseded reverse sweeps were stopped after the independent comparison. Only completed pairs enter the releases. A clean run needs no reuse directory. For array rows use `batch` and `row_id` directly from the audit table. The batch offset is in frozen draw order. `scale_pilot.csv` records qualification separately from the main `attempts.csv`. The manifest’s `scale` section records the cohort, split sizes, model hashes and run IDs. The SKY130 installation used the documented SPICE-only exception.

## Read the complete collections

A **design** fixes the circuit, process and parameter values. An **observation** measures that design at one process corner, voltage and temperature (PVT). Each design has three observations. The unique row key is `(design_id, condition_id)`.

### Load a dataset in Python

There are two datasets, `phase1` and `phase5`. Each category is **one table** whose rows hold the design variables, operating condition and every performance metric. Run from the repository root with `PYTHONPATH=src` or an installed Anakim package.

```python
from anakim.dataset.phases import Dataset
from anakim.dataset.performance import TARGETS, outcomes, performance

phase1 = Dataset("phase1")                       # verifies every file once
assert phase1.designs == 767568 and phase1.observation_count == 2302704

amps = performance(phase1, "opamp", features=True)
x = amps[list(phase1.variables("opamp"))]        # design variables
y = amps[list(TARGETS["opamp"])]                 # metrics, NaN where undefined
train = amps[amps.split == "train"]
status = outcomes(phase1, "opamp")               # for analysis only
print(status.slew_rise_vps.value_counts())

# Select just the imported op-amps and count confirmed input ranges.
added = amps.topology.isin(phase1.imported)
assert added.sum() == 20016
assert amps.loc[added, "input_range_v"].count() == 20016
```

`Dataset.table(category)` returns the complete table and `Dataset.rows(category)` streams it without pandas. The [reader](../src/anakim/dataset/phases.py) looks in `data/releases/` under `ANAKIM_WORKDIR` or the current directory. Pass `root=Path(...)` to select another directory. The [benchmark training loader](../src/anakim/dataset/endpoints.py) keeps the original and balanced experiments fixed. Use the complete tables for training on imported circuits.

### Files and keys

`data/releases/phase1/` and `data/releases/phase5/` have the same layout.

| File | Contents and joins |
|---|---|
| `<category>.csv.gz` | One observation per row: `topology`, `pdk`, `design_id`, `condition_id`, `split`, PVT, design variables, metrics in [slot order](plan.md#output-labels) and `functionality`. |
| `<category>_audit.csv.gz` | The same rows in the same order with probe measurements, simulation status, run IDs and the sampling record. Never use these columns as model inputs. |
| `graphs.json` | Look up `topology`. `topology_id` identifies the circuit graph, `class` names the category, `cluster` groups schematics, `ports` lists external nets, `blocks` describes hierarchy and `behavioral` lists idealizations. |
| `instances` in the graph | `terminals` maps pins to nets. `control_nets` lists sensed nets. `definition` gives the device expression. For a MOS device, `model` selects polarity, `size` names its sizing field and `multiplicity` gives the count or count field. |
| `models.json` | Look up `pdk`. `revision` pins the kit, `models` maps polarities to model names, `prefix` and `geometry` describe netlist syntax, `corners` maps process sections. |
| `conditions.json` | Look up `condition_id` for PVT and `testbench_rev`. For arrays, the pinned bench defines the stimulus and load. |
| `device_curves.csv` | Match the condition’s `device_condition_id` to the curve’s `condition_id`, then match `model` and single-device `size`. `id_a` is drain current in A, positive for on-current. |
| `cells.csv` | Split sizes, functional counts and failure reasons for every topology and process. |
| `candidate_designs.csv` | Frozen membership of the four-size selection. Join on `design_id` to retrieve all three PVT observations. Each phase lists 2,880 designs with their topology, size, PDK and original split. |
| `coverage.csv` | Eligible, measured and missing values for every metric and process. |
| `outcomes.csv` | Number of eligible blanks per category, process, metric and reason. The individual codes are in the audit tables. |
| `dc_checks.csv` | HSPICE checks of wider DC ranges, including hashes of the deck, row map, raw measurements and listing. The manifest identifies `dc_range_run`. |
| `optimization_checks.csv` | Simulation hashes, versions and row counts for the targeted sizing and extended timing experiments. |
| `timing_checks.csv` | Training-only diagnostics by design, condition and metric. `duration_s` is present only for repeatable crossings. |
| `array_port_checks.csv` | Port pilot and production runs with HSPICE version and hashes of the deck, row map, listing and raw results. Each accepted forward sweep also binds the ordered design and condition IDs to its published values. |
| `timing_review_checks.csv`, `timing_review_samples.csv.gz` (Phase 1) | Original-condition LDO and op-amp rechecks. Join the samples to a design, condition and metric, then resolve the batch ID to its step setting, order and source hashes. |
| `confirmations.csv` | Targeted HSPICE rechecks with solver setting and sweep order in the batch ID, plus deck, row map, raw result and listing hashes. |
| `point_checks.csv` | HSPICE versions, run and batch IDs, counts and hashes for the [operating-point checks](#observation-audit-and-corrections). |
| `point_results.csv` | Original and confirmed values, keyed by design, condition and field. |
| `follower_points.csv.gz` (Phase 1) | [Isolated DC solves](benchmarks.md#confirmed-input-ranges) keyed by design, condition, sample and batch. Rejected attempts have a reason and no voltage. |
| `attempts.csv` | One row per simulator batch with version, deck, row map and raw output hashes. |
| `manifest.json` | Categories, variables with units, metrics, split totals, holdouts, bench hashes and file checksums. |

Each device curve samples five gate–source voltage magnitudes (`abs_vgs_v`) from 0 to VDD. Drain–source magnitude (`abs_vds_v`) is VDD/2 and body–source voltage (`vbs_v`) is zero.

### Processes and operating conditions

`pool` separates real (`core`) and predictive (`expansion`) kits. `vdd_v` is the applied supply, `length_nm` the fixed MOS length and `size_unit` the width unit. The final three columns show `corner` by `temperature_c`. TT, FF and SS mean typical, fast and slow models for both polarities.

| `pdk` | Pool | VDD | Length | Width | −40 °C | 25 °C | 125 °C |
|---|---|---:|---:|---|---|---|---|
| `sky130` | Real | 1.8 V | 500 nm | nm | FF | TT | SS |
| `gf180mcu` | Real | 3.3 V | 500 nm | nm | FF | TT | SS |
| `ihp_sg13g2` | Real | 1.2 V | 500 nm | nm | FF | TT | SS |
| `freepdk45` | Predictive | 1.0 V | 100 nm | nm | FF | TT | SS |
| `asap7` | Predictive | 0.7 V | 20 nm | fins | FF | TT | SS |
| `freepdk3` | Predictive | 0.8 V | 15 nm | fins | TT | TT | TT |

## Design variables

See [imported circuit sizing](benchmarks.md#simulation-scope) and [Git circuit bindings](git-circuits.md#sizing-and-measurements) for the adaptations. The tables below describe the historical tasks.

The four [array categories](#balanced-circuit-scales) and all [hierarchical systems](modules.md#sizing-and-splits) use `width` for NMOS, `mir` for PMOS and `rk` for the resistance scale. The following tables describe the original categories. All MOS sizes are per device, in nm or integer fins. Multiplicity gives the parallel count. Use the drawn size for curve lookup and size × multiplicity for effective sizing. Category links open the circuit templates. The schematic determines which devices share a variable.

### Phase 1 schematics

| Category | Variables |
|---|---|
| [`ota`](../circuits/ota/) · transconductance amplifier | `inp`, `mir`, `tail` size the input, mirror/load and bias groups. `minp`, `mmir`, `mtail` are their multipliers. `vb` is the bias voltage divided by VDD. |
| [`opamp`](../circuits/opamp/) · voltage amplifier | `inp`, `mir`, `tail`, `vb` as above. `drive` and `sink` size the pull-up and pull-down groups. `ccpf` sets compensation capacitance (pF). |
| [`bandgap`](../circuits/bandgap/) · hybrid reference | `biasw` and `branch` size the mirror bias and output branches. `rbk` is bias resistance (kΩ). `kptat` weights the bipolar voltage difference in the ideal summer. |
| [`ldo`](../circuits/ldo/) · linear regulator | `inp`, `mir`, `tail`, `vb` control the error amplifier. `drive` sizes the pass transistor. `ccpf` sets gate compensation (pF). |
| [`buck`](../circuits/buck/) · switching regulator | `highw`, `loww` size the high- and low-side switches. `luh` sets inductance (µH), `cpf` output capacitance (pF) and `gainfb` feedback gain (V/V). |

### Phase 5 systems

Each original systems category uses `width` for the shared MOS size before instance multipliers. Resistances ending in `k` are in kΩ. Capacitances ending in `pf` or `ff` are in pF or fF.

| Category | Other variables |
|---|---|
| [`sensor`](../circuits/sensor/) · bridge readout | `rtk` tail resistance, `rlk` branch load resistance, `av` readout gain (V/V). |
| [`differential`](../circuits/differential/) · differential chain | `rtk` tail resistance and `rlk` load resistance shared across stages. |
| [`filter`](../circuits/filter/) · baseband filter | `gmu` transconductance scale (µS), `cpf` section capacitance, `damp` dimensionless damping factor. |
| [`adc`](../circuits/adc/) · three-bit ADC | `rk` reference ladder resistance scale, `slope` comparator transition steepness for normalized input. |
| [`dac`](../circuits/dac/) · three-bit DAC | `rk` resistor network scale, `cpf` output capacitance. |
| [`converter`](../circuits/converter/) · switched-capacitor converter | `flypf` flying capacitance, `outpf` output capacitance. |
| [`sampler`](../circuits/sampler/) · sample and hold | `rsk` source resistance, `cpf` hold capacitance, `leakmeg` leakage resistance (MΩ). |
| [`mux`](../circuits/mux/) · analog multiplexer | `rsk` input series resistance, `rlk` output termination, `cpf` output capacitance. |
| [`comparator`](../circuits/comparator/) · clocked latch | `rtk` bias resistance, `rlk` output load resistance, `cff` capacitance per output. |
| [`delay`](../circuits/delay/) · delay buffer | `rk` delay resistance, `cff` internal delay capacitance, `outff` output capacitance. |

## Multi-metric performance targets

The two datasets provide **445 category–metric pairs** across 33 categories. Use the [ordered labels and holdouts](plan.md#output-labels) for regression. Keep internal nodes, currents, simulator flags, functionality, sample history and validity masks for query outcomes out of both model inputs and accuracy metrics. Report MAE in physical units for each target with valid and missing counts. Preserve valid outcomes on nonfunctional designs.

A blank marks a metric that is ineligible, undefined or unconfirmed for that observation. A measured zero is valid. The next two sections define the functional and small-signal metrics. The [stability, noise, linearity and large-signal metrics](#stability-noise-linearity-and-large-signal-targets) follow for the original 15 categories. All eight array and system classes include [two-frequency loaded impedance and output noise](modules.md#dc-operating-points-output-impedance-and-noise). The four original array categories also publish the complete three-point output and supply-power curves. The [four new system classes](modules.md#dc-targets) use five control points and a heavier load. The [charge pump and nine SKY130 response categories](benchmarks.md#simulation-scope) have their own transient protocols. The [historical benchmark](endpoint-scaling.md) used one endpoint per category.

### Phase 1 targets

| Category | DC | Transient | AC |
|---|---|---|---|
| OTA | [Clamped transconductance](../circuits/ota/shared/tb_dc.sp), PVT spread and supply power | [Loaded pulse swing](../circuits/ota/shared/tb_pulse.sp) | [Gain, bandwidth, GBW, unity frequency and PSRR](../circuits/ota/shared/tb_ac.sp) |
| Op-amp | [Follower error](../circuits/opamp/shared/tb_dc.sp) | [Step gain, tracking error, late span and power](../circuits/opamp/miller_2stage/tb_tran.sp) | [Gain, bandwidth, GBW, unity frequency and PSRR](../circuits/opamp/shared/tb_ac.sp) |
| Bandgap | [Line regulation](../circuits/bandgap/shared/tb_dc.sp) | [Reference voltage, PVT spread, late span and power](../circuits/bandgap/dual_pnp/tb_tran.sp) | [PSRR at 1 kHz and 1 MHz](../circuits/bandgap/shared/tb_ac.sp) |
| LDO | [Line regulation](../circuits/ldo/shared/tb_dc.sp) | [Load regulation, droop, late span and power](../circuits/ldo/pmos_feedback/tb_tran.sp) | [PSRR at 1 kHz and 1 MHz](../circuits/ldo/shared/tb_ac.sp) |
| Buck | — | [Mean output, ripple, cycle span, load and supply power](../circuits/buck/synchronous_pwm/tb_tran.sp) | — |

- The OTA uses ±1 mV differential input around 0.65 VDD. DC transconductance is the clamp current change divided by 2 mV. The pulse bench returns the output at 3 ns minus that at 0.4 ns across 1 kΩ to midrail and 0.5 pF to ground. The edge spans 0.5–0.6 ns.
- The op-amp DC error is follower output minus 0.65 VDD. Transient step gain is the output change divided by 0.1 VDD. Tracking error is final mean minus 0.7 VDD. LDO load regulation and droop are pre-step mean minus settled mean and minimum respectively. Late span is the final peak-to-peak variation. Buck cycle span is the range of the five cycle means.
- Line regulation is signed output change divided by 0.01 VDD for a 99% to 100% supply sweep. LDO DC and AC tests hold the reference and bias fixed with both post-step load branches connected. Bandgap load is 10 MΩ. The two PVT spreads are max minus min over three conditions, scored once at 25 °C. They combine temperature and process effects.
- For both amplifiers, two identical open-loop DUTs have fixed bias, 0.65 VDD input common mode, a midrail DC output clamp through 10¹² H and 0.5 pF AC load. One sees a balanced 1 V differential excitation, the other a 1 V positive-rail perturbation. Input-referred PSRR is differential gain in dB minus supply gain in dB at 1 kHz. Regulator and reference PSRR is minus the dB rail transfer.
- Frequency sweeps use 12 points per decade from 1 Hz to 1 THz. Gain is the 1 Hz magnitude in dB. Bandwidth is the first downward crossing of this level minus 3.0103 dB. GBW is bandwidth times linear low-frequency gain. Unity frequency is the independently measured first falling 0 dB crossing. Mask each absent crossing and its dependent values. The upper sweep limit is a numerical search bound and does not establish model validity at that frequency.

### Phase 5 targets

| Category | DC | Transient | AC |
|---|---|---|---|
| Sensor | [Sensitivity](../circuits/sensor/shared/tb_dc.sp) | [Step gain, offset, power](../circuits/sensor/bridge_readout/tb_tran.sp) | [Readout gain](../circuits/sensor/shared/tb_ac.sp) |
| Differential | [Static gain](../circuits/differential/shared/tb_dc.sp) | [Step gain, output common mode, power](../circuits/differential/dual_stage/tb_tran.sp) | [Differential gain and bandwidth](../circuits/differential/shared/tb_ac.sp) |
| Filter | [Static gain](../circuits/filter/shared/tb_dc.sp) | [Passband and stopband gain](../circuits/filter/gm_c_biquad/tb_tran.sp) | [Differential gain and bandwidth](../circuits/filter/shared/tb_ac.sp) |
| ADC | [Maximum static code error](../circuits/adc/shared/tb_dc.sp) | [Maximum error, minimum step, power](../circuits/adc/flash_3b/tb_tran.sp) | — |
| DAC | [Maximum static error and DNL](../circuits/dac/shared/tb_dc.sp) | [Maximum error, minimum step, power](../circuits/dac/r2r_3b/tb_tran.sp) | — |
| Converter | — | [Conversion ratio, ripple, settling shift, power](../circuits/converter/flying_cap_2to1/tb_tran.sp) | — |
| Sampler | [Tracking error](../circuits/sampler/shared/tb_dc.sp) | [Hold error, droop, power](../circuits/sampler/tg_hold/tb_tran.sp) | [Track-mode gain](../circuits/sampler/shared/tb_ac.sp) |
| Mux | [Tracking error](../circuits/mux/shared/tb_dc.sp) | [Selection error, step gain, power](../circuits/mux/tg_mux/tb_tran.sp) | [Selected-path gain](../circuits/mux/shared/tb_ac.sp) |
| Comparator | — | [Decision margin, reset error, power](../circuits/comparator/p_latch/tb_tran.sp) | — |
| Delay | — | [Rise and fall propagation delay](../circuits/delay/shared/tb_timing.sp), [power](../circuits/delay/delay_pair/tb_tran.sp) | — |

- Static differential and filter gain divide output change by 0.02 VDD. Common-mode inputs are 0.7 and 0.5 VDD respectively. AC uses the same gain and bandwidth conventions as the amplifiers. Filter passband and stopband gains are differential RMS at 1 and 20 MHz times √2 divided by 0.05 VDD.
- Sensor DC sensitivity is output change per unit fractional strain between ±1%. Sensor and differential transient step gains divide output change by 0.02 VDD. Sensor offset is the output midpoint minus half supply. Differential common mode is the average final output. Sensor AC uses zero strain and reports VDD-normalized output per unit strain at 1 and 100 MHz.
- For the ADC and DAC, code i ranges from 0 to 7. At each bin center or active-low drive code, set cᵢ = 8 × output / VDD. Report maximum |cᵢ − i| in LSB. Transient uses the eight window means and minimum signed adjacent step. Static DAC DNL reports maximum |cᵢ₊₁ − cᵢ − 1| in LSB.
- Converter ratio is final mean divided by VDD. Ripple is final peak-to-peak voltage. Settling shift is final minus preceding mean. Sampler hold error takes the larger absolute error from 0.25 and 0.75 VDD. Droop is initial high hold minus final high hold. Mux selection error takes the largest absolute error from 0.2, 0.8, 0.2 VDD. Step gain divides high minus final low by 0.6 VDD.
- For sampler and mux DC, take the larger absolute tracking error at 0.25 and 0.75 VDD. AC gain magnitudes at 1 and 100 MHz use a midrail operating point in track mode or with B selected. Comparator margin is min(−negative differential, positive differential). Reset error is absolute residual differential. Propagation delays use the first matching input and output half-supply crossings in each 10 ns edge window. The earlier pulse-area diagnostics are excluded from scoring.

### Stability, noise, linearity and large-signal targets

These 101 metrics include differential GBW and sampler pedestal derived from stored measurements. The remaining 99 come from 34 additional benches and the static DAC levels. All share the original designs and conditions. Values are in SI units unless the suffix says otherwise: `_db` decibels, `_deg` degrees, `_vps` V/s, `_vrthz` V/√Hz, `_vrms` V RMS, `_ppm_c` ppm/°C, `_pct` percent, `_lsb` least significant bits and `_spv` s/V. The [conversions](../src/anakim/performance/metrics.py) turn raw measurements into targets.

**Shared definitions**

- **Loop stability.** Read the unwrapped loop response around a zero-volt probe. Phase margin uses the last unity-gain crossing. Gain margin is the negative gain in dB at the first −180° phase crossing. A missing crossing leaves the corresponding margin blank. Phase wrap and resonant peaks are covered by the [analytic fixtures](../scripts/check_measures.py).
- **Settling.** Time from the stimulus until the response last enters its final band. The band is ±1% of the final level or step unless noted. Blank when the response still moves in the last 5% of the window.
- **Compression.** Input amplitude at which the large-signal gain falls 1 dB below its small-signal value.
- **Spectra.** SNDR compares the fundamental with all other non-DC bins of a coherent record. SFDR compares it with the largest one. THD uses harmonics two to nine of one sampled period.
- **Isolation.** Minus the input-to-output gain in dB with the path switched off.
- **Noise.** Spot density at the named frequency. Behavioral sources and ideal references are noiseless.

| Category | Benches | Targets and definitions |
|---|---|---|
| OTA | [Loop, CMRR and noise](../circuits/ota/shared/tb_open.sp), [static sweep](../circuits/ota/shared/tb_static.sp) | Margins and input-referred noise in unity feedback at 0.65 VDD input with 0.5 pF. `cmrr_1khz_db` is differential minus common-mode gain at 1 kHz with the output held at midrail. `offset_v` is the differential input that nulls the current into a midrail clamp. `p1db_v` compresses that current. `slew_rise_vps` and `slew_fall_vps` divide the clamped current at ±0.2 VDD input by 0.5 pF. `rout_ohm` uses 0.45 and 0.55 VDD output. `output_swing_v` is the open output difference between ±0.2 VDD inputs. |
| Op-amp | [Loop, CMRR and noise](../circuits/opamp/shared/tb_open.sp), [range](../circuits/opamp/shared/tb_range.sp), [steps](../circuits/opamp/shared/tb_step.sp) | Margins, CMRR and noise as for the OTA. `input_range_v` is the widest follower range with error below 2% of VDD. `output_swing_v` uses ±0.1 VDD open-loop input. `settling_time_s` follows a 0.60 to 0.70 VDD step to ±0.1% of VDD. `overshoot_pct` is relative to that 0.1 VDD step. Slew rates cover 0.56 to 0.74 VDD on the 0.50 to 0.80 VDD step and its reverse. Both threshold crossings must fall within 15–20 µs for the rise or 20–25 µs for the fall, in the correct order. |
| Bandgap | [Temperature](../circuits/bandgap/shared/tb_temp.sp), [supply](../circuits/bandgap/shared/tb_supply.sp), [noise](../circuits/bandgap/shared/tb_noise.sp), [startup](../circuits/bandgap/shared/tb_start.sp) | `tempco_ppm_c` is the box coefficient from −40 to 125 °C at the TT corner, stored once at the 25 °C row. `min_supply_v` is the lowest supply that keeps the output within 5% of nominal. `noise_vrms` integrates 10 Hz to 1 MHz. `startup_time_s` starts at the middle of the 50 ns supply ramp. |
| LDO | [Loop](../circuits/ldo/shared/tb_loop.sp), [noise](../circuits/ldo/shared/tb_noise.sp), [supply](../circuits/ldo/shared/tb_supply.sp), [load steps](../circuits/ldo/shared/tb_load.sp) | Loop gain, margins, unity frequency and noise at the post-step load. `output_error_v` is output minus the 0.70 VDD target. `ground_current_a` is input minus load current. `dropout_v` is supply minus output where the output has fallen 2%, blank unless the nominal output is within 10% of target. `recovery_time_s` follows the load step. `overshoot_v` follows load release. |
| Buck | [Load step](../circuits/buck/shared/tb_load.sp) | `efficiency`, `steady_v` and `steady_ripple_v` cover ten settled cycles at 2 kΩ. `startup_time_s` reaches 95% of that output from the middle of the 100 ns supply ramp. `undershoot_v` and `load_step_v` are the dip and settled drop after the load current doubles. |
| Sensor | [AC and noise](../circuits/sensor/shared/tb_band.sp), [static line](../circuits/sensor/shared/tb_line.sp), [step](../circuits/sensor/shared/tb_settle.sp) | `strain_noise_1khz` and `strain_noise_1mhz` are strain-referred in 1/√Hz. `nonlinearity_pct` is the largest deviation from the endpoint line over ±1% strain, relative to full scale. `settling_time_s` follows a −1% to +1% step. |
| Differential | [Noise](../circuits/differential/shared/tb_noise.sp), [range](../circuits/differential/shared/tb_range.sp), [step and tone](../circuits/differential/shared/tb_tone.sp) | `gbw_hz` is low-frequency gain times bandwidth. `output_swing_v` is twice the output at 0.4 VDD input. `thd_db` uses a 1 MHz tone of 0.01 VDD peak. `settling_time_s` follows a 0.02 VDD step. |
| Filter | [Response shape](../circuits/filter/shared/tb_shape.sp), [step](../circuits/filter/shared/tb_step.sp) | `peaking_db` is the largest gain above the 1 kHz gain. `stop_hz` is the first frequency 40 dB below it. `group_delay_s` is measured at 100 kHz. Settling and overshoot follow a 0.05 VDD step. |
| ADC | [Ramp](../circuits/adc/shared/tb_ramp.sp), [tone and code step](../circuits/adc/shared/tb_tone.sp) | The seven transitions of a 1 ms ramp give endpoint-fit `dnl_lsb` and `inl_lsb`, `offset_lsb` of the first and `gain_error_lsb` of their span. `sndr_db` and `sfdr_db` use 32 samples at 50 MS/s of a 20.3 MHz tone at 99.8% of full scale. `max_rate_hz` is the reciprocal of the slower full-scale code transition. Both crossings must occur within their respective 200 ns input steps. |
| DAC | [DC levels](../circuits/dac/shared/tb_dc.sp), [tone and steps](../circuits/dac/shared/tb_tone.sp) | Endpoint-fit `inl_lsb`, `offset_lsb` and `gain_error_lsb` use the static levels at all eight codes. SNDR and SFDR use 32 samples at 10 MS/s of a 4.06 MHz full-scale code sequence. `settling_time_s` follows code 0 to 7 into ±0.5 LSB. `glitch_v` is the excursion beyond both levels at the 3 to 4 transition. |
| Converter | [Load step](../circuits/converter/shared/tb_load.sp) | `efficiency` covers four settled cycles at 10 kΩ. `startup_time_s` reaches 95% of the output from the middle of the 20 ns ramp. `rout_ohm` is the drop from doubling the load divided by the added current. |
| Sampler | [Track and hold](../circuits/sampler/shared/tb_band.sp), [acquisition and tone](../circuits/sampler/shared/tb_tone.sp) | Track bandwidth, hold isolation at 1 and 100 MHz and noise integrated from 1 kHz to 1 THz. `acquisition_time_s` settles a 0.25 to 0.75 VDD step to ±0.5% of VDD. SNDR and SFDR use 16 held samples at 50 MS/s of a 21.9 MHz tone. `pedestal_v` is the held output minus the tracked level in the original test. |
| Mux | [Bandwidth and isolation](../circuits/mux/shared/tb_band.sp), [on-resistance](../circuits/mux/shared/tb_switch.sp), [switching and tone](../circuits/mux/shared/tb_tone.sp) | `on_resistance_ohm` divides a 10 mV drop at midrail by the path current and subtracts the source resistor. `thd_db` uses a 1 MHz tone of 0.25 VDD peak. `switch_time_s` selects 0.8 after 0.2 VDD and settles to ±1% of VDD. |
| Comparator | [Decisions](../circuits/comparator/shared/tb_edges.sp) | `delay_s` and `delay_small_s` run from release to a 0.25 VDD output for 0.1 and 0.01 VDD inputs. The windows are 10–50 ns and 80–130 ns. `reset_time_s` measures the return below 0.01 VDD in the 50–80 ns window. Times start at the midpoint of each 0.2 ns control edge, so a reset can be slightly negative. A crossing outside its window stays blank. `kickback_v` is the largest disturbance across a 1 kΩ source. |
| Delay | [Edges](../circuits/delay/shared/tb_edges.sp), [static current](../circuits/delay/shared/tb_leak.sp) | `rise_time_s` and `fall_time_s` cover 10% to 90% of VDD. `supply_sensitivity_spv` is the rising delay change per volt between 95% and 100% supply. `static_power_w` averages both input levels. |

Some targets are limited by the circuits themselves. The ADCs have no clock, so `max_rate_hz` replaces a sampling rate. ENOB is (SNDR − 1.76) / 6.02. Devices are perfectly matched, so linearity errors are systematic and the comparator has no random offset. The [plan](plan.md#151-complete-the-final-performance-metrics) lists the metrics left undefined and the [design variables still missing](plan.md#152-missing-design-variables).

### Bench definitions

The following fields explain the targets and functionality checks. Hide all measured fields for queries. `before_v` and `after_v` are means. For op-amp, bandgap, LDO, buck and converter, late span or ripple equals the final maximum `high_v` minus the final minimum `low_v`.

| Category | Measurement fields and windows |
|---|---|
| OTA | `common_mode_v` input midpoint, `differential_v` input sweep, `output_clamp_v` fixed output bias. |
| Op-amp | `before_v` at 50–95 ns, `after_v` at 500–600 ns for a follower step from 0.60 to 0.70 VDD. |
| Bandgap | `vbe1_v`, `vbe8_v` are emitter voltages for the 1:8 PNP pair at 1 µs. `delta_vbe_v` is the first minus the second. |
| LDO | `before_v` at 0.8–0.99 µs, `dip_v` minimum at 1–1.8 µs, `after_v` at 1.8–2 µs. |
| Buck | `cy1_v` through `cy5_v` are consecutive 100 ns means. `rms_v` is output RMS. `sw_lo`, `sw_hi` are switch-node extrema. `load_power_w` = RMS² / 2 kΩ. `power_ratio` = load / supply power only when `power_ratio_valid` is 1. |
| Sensor and differential | `before_v` at 200–300 ns and `after_v` at 500–600 ns. `bridge_v`, `preamp_v`, `stage_v` are bridge, preamp and interstage differential signals. `pos_v`, `neg_v` are the two final output means. |
| Filter | `pass_v`, `stop_v` are output RMS over 3–5 and 7–8 µs. `band_v` is internal band-pass RMS. |
| ADC and DAC | `d0_v` through `d7_v` are output means at 80–95 ns of each 100 ns interval. `mid_v` probes the ADC midpoint bit or DAC MSB driver at code four. |
| Converter | `early_v`, `avg_v` are means at 0.6–0.8 and 0.8–1 µs. `fly_v` is mean flying-capacitor voltage in the latter window. |
| Sampler | `low_v`, `initial_v`, `high_v` are means at 18–19, 31–32 and 38–39 ns. `track_v` is the storage-node mean at 29–30 ns. `acquisition_error_v` = `track_v` − 0.75 VDD. |
| Mux | `before_v`, `high_v`, `low_v` are 1 ns output means ending at 2, 12 and 22 ns. `branch_v` probes the selected high branch. |
| Comparator | `negative_v`, `reset_v`, `positive_v` are differential means at 9–10, 13.5–14 and 21–22 ns. `tail_v` is the last window’s tail voltage. |
| Delay | `rise_mean_v`, `fall_mean_v` average the 2–12 and 12–22 ns windows. `high_v`, `low_v` average their last 1 ns. `internal_v` probes the tap at 11–12 ns. |

In the original classes, Phase 1 `idd_a` is current drawn from VDD and Phase 5 `i_vdd` is current through the supply source with opposite sign. The arrays measure signed source currents `i_minus`, `i_center` and `i_plus` at the three input levels. `supply_power_w` = VDD × current drawn, excluding ideal sources. The filter omits supply metrics. Supply power is a target. Current remains diagnostic. The filter uses ideal transconductors with no modeled consumption. A buck power ratio above one can reflect stored energy over the finite window.

### Measured coverage

Both datasets include all 4,580,496 scheduled observations. Of the 445 category–metric pairs, 343 cover all six processes. The other 102 are [SKY130 response measurements](benchmarks.md#sky130-response-targets). **59,035,397 of 61,037,640 eligible values are available (96.72%).** The two PVT spans and the bandgap temperature coefficient count once per design. A missing value means the specified measurement was undefined or could not be confirmed. Common examples are an absent unity crossing and a response that never settled in the measurement window.

The tables count missing values individually. The nonfunctional counts use the circuit checks, including the updated OTA check. A nonfunctional observation can supply valid measurements. The [initial import audit](benchmark-coverage.csv), [Git circuit audit](git-coverage.csv) and [hierarchical system audit](module-coverage.csv) count rejected production attempts separately. [Independent DC solves](benchmarks.md#confirmed-input-ranges) confirmed the last 123 missing op-amp input ranges. The original swing readings remain unchanged. The four rejected OTA static sweeps on IHP were replaced by two pairs of forward and reverse sweeps with stricter current balance.

| Category | Metrics | Eligible | Measured | Missing | Nonfunctional observations |
|---|---:|---:|---:|---:|---:|
| `ota` | 20 | 8,560,800 | 7,815,678 | 745,122 | 155,942 |
| `opamp` | 21 | 9,710,064 | 9,015,462 | 694,602 | 269,947 |
| `bandgap` | 12 | 4,720,896 | 4,674,147 | 46,749 | 146,911 |
| `ldo` | 19 | 8,430,984 | 8,215,731 | 215,253 | 231,732 |
| `buck` | 11 | 4,868,424 | 4,868,424 | 0 | 189,460 |
| `linearizer` | 13 | 230,256 | 230,256 | 0 | 857 |
| `shunt` | 13 | 230,256 | 230,256 | 0 | 504 |
| `biasref` | 11 | 97,020 | 97,020 | 0 | 5,112 |
| `gainstage` | 11 | 73,656 | 73,656 | 0 | 4,170 |
| `passbank` | 12 | 170,640 | 170,640 | 0 | 8,896 |
| `powergate` | 24 | 41,472 | 41,472 | 0 | 0 |
| `gainbank` | 24 | 41,472 | 41,472 | 0 | 124 |
| `sensor` | 11 | 2,435,400 | 2,433,638 | 1,762 | 32,012 |
| `differential` | 13 | 2,878,200 | 2,864,642 | 13,558 | 105,559 |
| `filter` | 10 | 2,214,000 | 2,214,000 | 0 | 56,658 |
| `adc` | 11 | 2,435,400 | 2,351,702 | 83,698 | 51,194 |
| `dac` | 12 | 2,656,800 | 2,656,800 | 0 | 69,514 |
| `converter` | 7 | 1,549,800 | 1,549,800 | 0 | 84,758 |
| `sampler` | 14 | 3,099,600 | 3,099,401 | 199 | 170,765 |
| `mux` | 12 | 2,656,800 | 2,656,800 | 0 | 158,992 |
| `comparator` | 7 | 1,549,800 | 1,394,740 | 155,060 | 69,496 |
| `delay` | 7 | 1,549,800 | 1,503,560 | 46,240 | 53,082 |
| `flash` | 13 | 219,024 | 219,024 | 0 | 4 |
| `rdac` | 13 | 227,448 | 227,448 | 0 | 0 |
| `clockbank` | 11 | 11,880 | 11,880 | 0 | 1,044 |
| `currentstage` | 12 | 864 | 864 | 0 | 44 |
| `lcstage` | 11 | 99,000 | 99,000 | 0 | 8,446 |
| `samplebank` | 12 | 163,728 | 163,728 | 0 | 13,596 |
| `slicer` | 11 | 3,960 | 3,960 | 0 | 263 |
| `tuning` | 11 | 1,980 | 1,980 | 0 | 144 |
| `chargepump` | 9 | 7,128 | 7,128 | 0 | 23 |
| `currentdac` | 24 | 41,472 | 41,472 | 0 | 4 |
| `sensorhub` | 23 | 59,616 | 59,616 | 0 | 0 |
| **Total** | 445 | 61,037,640 | 59,035,397 | 2,002,243 | 1,889,253 |

| Process | Pool | Eligible | Measured | Missing | Nonfunctional observations |
|---|---|---:|---:|---:|---:|
| `sky130` | Real | 10,691,880 | 10,287,749 | 404,131 | 436,936 |
| `gf180mcu` | Real | 10,069,152 | 9,723,352 | 345,800 | 310,181 |
| `ihp_sg13g2` | Real | 10,069,152 | 9,738,938 | 330,214 | 309,740 |
| `freepdk45` | Predictive | 10,069,152 | 9,830,448 | 238,704 | 277,512 |
| `asap7` | Predictive | 10,069,152 | 9,785,826 | 283,326 | 269,923 |
| `freepdk3` | Predictive | 10,069,152 | 9,669,084 | 400,068 | 284,961 |

For the breakdown by category, process and metric, see [Phase 1 coverage](../data/releases/phase1/coverage.csv) and [Phase 5 coverage](../data/releases/phase5/coverage.csv). The [Phase 1](../data/releases/phase1/cells.csv) and [Phase 5](../data/releases/phase5/cells.csv) cell counts separate functionality and failed attempts for all 2,714 topology–process pairs. In `coverage.csv`, the test columns include the original intersections and the additional array intersections. At the original 30 joint holdouts, 178,988 of 188,928 validation values and 358,131 of 377,856 test values are measured.

### Observation audit and corrections

The pre-import audit corrected **70,095 regression values in 70,053 observations**. These included 63,237 train, 2,280 validation and 4,536 test observations. Some LDO observations needed both a dropout and a line-regulation correction. All design IDs, variables, PVTs, splits and missing-value masks stayed fixed. Recompute benchmark scores that used the earlier labels before comparing models.

Run `python3 scripts/datasets.py --audit-training runs/training-audit.csv` to verify both releases and regenerate the [category and process report](training-audit.csv). The [audit](../src/anakim/dataset/trainability.py) checks each design's PVT siblings, sizing, split and geometry group. It builds the feature and device arrays for all 2,714 topology–process pairs, checks timing windows and metric domains, and recomputes the original functionality and probe-derived labels. Each observation must have a finite target. Counts under `train_rows` and `train_values` refer to the train partitions before applying the joint holdouts.

**Supply thresholds.** The old interpolation used the magnitude of the deviation from nominal. This could select an upward excursion as dropout, or interpolate across the fold at nominal. Follow the sweep from nominal toward lower supply and interpolate the signed output at 98% of nominal for LDO dropout. The bandgap accepts either edge of its ±5% band. Replaying both sweep orders for all 442,368 observations per category corrected 70,000 dropout values, with a maximum change of 0.936 V. The original readings are in `original_dropout_v` in the LDO audit. The bandgap values, eligibility masks and optimized LDO results were unchanged within stored precision.

**FreePDK3 operating points.** Two Newton step limits (50 and 25 mV), each in both sweep orders, screened 221,184 DC observations across differential chains, sensors, op-amps and LDOs. A change larger than both 0.1% and 1 µV in the output difference triggered a recheck. The differential transient check also flagged matched pairs whose opposite step levels summed to more than 0.1% of VDD in magnitude. New measurements used the original design, PVT, stimulus and deadline. The [confirmation](../src/anakim/simulation/dc_review.py) required both orders at 12.5 and 6.25 mV limits plus an independent single. The transient maximum steps were 250 and 125 ps.

The [Phase 1 register](../data/releases/phase1/point_results.csv) records 102 LDO and six op-amp checks. At stored precision, 71 line-regulation values and all six DC errors changed. The [Phase 5 register](../data/releases/phase5/point_results.csv) records nine corrected differential DC gains and three transient rechecks. All three changed step gain, common-mode voltage and supply power. Two observations passed the functionality test after remeasurement. Both registers include the original readings. The transient comparisons used different HSPICE versions and solver settings, so they do not isolate the effect of timestep.

To reproduce the corrections from the pre-audit releases, use the original HSPICE workspace, including the saved supply sweeps and sizing checks. Follow the [qualification instructions](#add-or-reproduce-metrics) first. Choose fresh IDs.

```sh
python3 scripts/check_dc_points.py --run-id check50 --dv 0.05 --jobs 8
python3 scripts/check_dc_points.py --run-id check25 --dv 0.025 --jobs 8
python3 scripts/check_dc_points.py --run-id check-final --confirm check50 check25 --jobs 8
python3 scripts/datasets.py --repair check-final --jobs 5
```

### Measurement outcomes

Confirmation restored 31,800 values and [wider DC sweeps](#extending-the-dc-sweeps) restored 101,061. Before the latest timing review the pre-import tables had 1,930,164 eligible blanks. At that point 1,928,435 failed a physical criterion, 1,466 had insufficient DC signal and 263 had conflicting solver readings. See the [Phase 1](../data/releases/phase1/outcomes.csv) and [Phase 5](../data/releases/phase5/outcomes.csv) counts.

The targeted timing review repeated all 250 disputed regulator recovery measurements and 13 follower slew measurements at the original sizing, PVT, load and measurement deadline. Each batch included a training control. HSPICE ran both sweep orders plus the first affected design alone. Regulator step limits began at 0.5 and 0.25 ns with forced breakpoints during the first 100 ns after the load edge. Persistent disagreements received 0.05 and 0.025 ns limits. The last checks used Gear and trapezoidal integration at 0.0125 and 0.00625 ns limits with relative tolerance 10⁻⁶. A zero recovery time requires extrema inside the 1% band throughout the post-trigger interval. A later measured recovery requires reproducible band crossings before the original deadline.

Follower checks matched the absolute 20% and 80% crossings in the simulator listing to the same input transition. They compared 0.0125 and 0.00625 ns limits, then independently repeated each case with tight error control using Gear and trapezoidal integration. Each accepted duration and derived slew rate had to agree within 0.1% with absolute floors of 1 fs and 10⁻⁶ V/s. The sample register retains each reading and batch ID for replay. [Review implementation](../src/anakim/dataset/timing_review.py)

| Originally disputed metric | Reviewed | Confirmed numeric values | No qualifying crossing in the window | Continuing solver disagreement |
|---|---:|---:|---:|---:|
| `ldo.recovery_time_s` | 250 | 246 | 2 | 2 |
| `opamp.slew_fall_vps` | 11 | 1 | 2 | 8 |
| `opamp.slew_rise_vps` | 2 | 2 | 0 | 0 |
| **Total** | 263 | 249 | 4 | 10 |

The before-and-after comparison preserved all previously measured values and every design and condition ID. The review register links every resolved or still-masked value to its original observation. [Recorded timing samples](../data/releases/phase1/timing_review_samples.csv.gz) · [Run evidence](../data/releases/phase1/timing_review_checks.csv)

One interrupted IHP regulator batch completed on repeat with identical deck and row-map hashes. Both attempts are recorded in the Phase 1 manifest. Two cold FreePDK45 standalone runs were repeated with the original integer sizing literals so their decks and row maps could be verified exactly.

`outcomes(dataset, category)` follows `performance()` row order. Verified zeros count as `measured`. Off-nominal PVT spans and temperature coefficients are `nominal_only` and excluded from coverage. Each eligible blank has an audit `<metric>_reason`. For example, `late_band_crossing` means the last crossing fell in the final 5% of the window.

All 4,580,496 final observations completed, including 1,889,253 that failed a circuit functionality check. The audit retains 558 earlier failed cell attempts, three rejected port attempts, 22 interrupted port attempts and one interrupted timing attempt. The 153 category–process entries report coverage, failures and recovered timing values. [Training audit](training-audit.csv)

The [historical retuning report](measurement-coverage.csv) covers the 15 original categories. In that report, `recovered` includes `dc_recovered`. The fields `solver`, `dc_weak` and `dc_grid` count numerical failures, `validation` and `test` count measured joint holdout values, and `train_missing` through `full_functional` count training designs.

### Extending the DC sweeps

Both inputs stayed within the rails. We held the designs, loads, clamp voltage, common mode and 1 dB criterion fixed. The [OTA](../circuits/ota/shared/tb_clamp_range.sp) uses the odd component of the clamped current.

| Bench | Differential sweep (× VDD) | Common mode (× VDD) | Reference (× VDD) |
|---|---|---:|---:|
| OTA | ±0.2 to ±0.7 | 0.65 | 0.002 |
| [Differential chain](../circuits/differential/shared/tb_extended_range.sp) | 0.4 to 0.6 | 0.7 | 0.001 |

| Measurement | Checked | Recovered | No bracket | Below resolution |
|---|---:|---:|---:|---:|
| OTA input offset | 159,242 | 43,498 | 114,446 | 1,298 |
| OTA 1 dB compression | 86,604 | 54,048 | 32,392 | 164 |
| Differential 1 dB compression | 15,031 | 3,515 | 11,512 | 4 |
| **Total** | **260,877** | **101,061** | **158,350** | **1,466** |

A 0.1 VDD scan located brackets and may miss narrow excursions. HSPICE resampled each bracket at 0.005 VDD in both orders with 0.1 and 0.05 V Newton limits. Checks compared references, endpoints, sweep orders and crossings on full and half-density grids. Tolerances were 0.1% or an absolute floor of 1 pA or 1 µV. All 163 grid disagreements received a 0.00125 VDD recheck.

Trace `range_batch` with suffix `-scan` and `range_row_id`. For `-batch` and `-reverse`, use `range_<metric>_row_id` and insert `-tight` before the suffix for 80 parts instead of 20. The audit stores the outcome and coarse estimate. The performance table stores the verified fine-grid value.

**FreePDK3.** Six of 848,822 reference and boundary readings exceeded tolerance. [Isolated checks](dc-probe-checks.csv) reproduced the originals, while a 0.025 V Newton limit reproduced the wider sweep. We kept the originals. Treat two differential swings (`s20`), three OTA sourcing slew rates (`i_20`) and one compression reference probe (`i_11`) as solver-sensitive. Both new negative-interval offsets agreed at both settings.

### Retuning designs

For the initial imports, [training-only retunes](benchmarks.md#training-grid-alternatives) found settings with more measured metrics for 3,640 op-amp and LDO designs. The [Git campaign](git-circuits.md) uses the same selection rule. Run `python3 scripts/audit_retunes.py --imports` to count both import groups separately from the historical grid.

The historical [grid search](../src/anakim/design/retune.py) considered 265,183 training designs with missing metrics. Within each topology and process, one setting must improve coverage across three PVTs while retaining every measured target and functional condition at each PVT. Rank by measurements, functional conditions, shortest Euclidean distance scaled by training ranges, then lowest design ID.

| Audit `retune_outcome` | Designs | Result |
|---|---:|---|
| `complete` | 211,429 | All eligible metrics measured. 207,167 also passed functionality at every PVT. |
| `partial` | 39,922 | More metrics measured, some still missing. |
| `no_improvement` | 13,832 | No qualifying grid setting. |

Join `retune_design_id` to `design_id` within the category and match corner, voltage and temperature. Count shared settings once. The [coverage report](retune-coverage.csv) counts source gaps instead. Of 1,673,225 physical training gaps, the grid covered 1,448,548, including 1,323,014 at settings functional across all PVTs. The 255,210 validation and test gaps stayed outside both searches.

All [54 independent HSPICE comparisons](retune-checks.csv) reproduced the stored values and masks. In a [SKY130 comparator check](latch-window.csv), reducing only output capacitance from 256 to 2 fF restored 18 large-input and 19 small-input delays across 144 paired comparisons. The 50 ns deadline excluded 24 repeatable late decisions.

### Targeted parameter optimization

**All 224,677 remaining physical training gaps link to measurements at 35 settings.** All 53,754 source designs have `optimization_outcome=complete`. Retuning leaves the original labels, splits and timing limits unchanged. The [observation audit](#observation-audit-and-corrections) separately corrects readings at the original settings.

| Category | First search | Follow-up | Gaps covered | Selected settings |
|---|---:|---:|---:|---:|
| LDO | 69,184 | 20,624 | 89,808 | 17 |
| OTA | 6,152 | 111,727 | 117,879 | 13 |
| Op-amp | 278 | 3,400 | 3,678 | 3 |
| Comparator | 6,656 | 6,656 | 13,312 | 2 |
| **Total** | **82,270** | **142,407** | **224,677** | **35** |

The [first search](../configs/spaces/optimization.json) tested 5,664 vectors, reaching 96 µm planar widths and 192 fins for the ASAP7 pass device. All [34 follow-up finalists](../configs/spaces/finalists.json) passed functionality and yielded all 1,828 eligible measurements across 102 observations. The [selection code](../src/anakim/design/optimization.py) retained 16 earlier settings and 19 finalists using the grid rules above. It excludes held-out geometries and gives no credit for numerical disputes.

The [report](retune-coverage.csv) satisfies `training = retuned + optimized + still_missing`. Both rounds count toward `optimized`, with 99,197 matches on real PDKs and 125,480 on predictive PDKs. The 35 settings yielded 1,954 values across 105 observations. Only **279 distinct setting–PVT–metric combinations** supply the matches.

Use the [audit reader](../src/anakim/dataset/performance.py) to count each setting once per PVT. Pair `optimized_<metric>` with its own `optimized_<variable>`, `optimized_design_id`, `optimized_condition_id` and `optimized_functionality`. Unsearched rows have empty optimization fields.

```python
from anakim.dataset.phases import Dataset
from anakim.dataset.performance import optimized_settings

ldo = optimized_settings(Dataset("phase1"), "ldo")
assert ldo.design_id.nunique() == 17 and len(ldo) == 51
assert ldo.functionality.eq("functional").all()
```

**Schematic limits.** The [bench generator](../src/anakim/simulation/optimization.py) kept connectivity, external loads and PVTs fixed. HSPICE checked five-point currents for both polarities and all 192 finalist bench–PVT groups in isolation and both sweep orders. The manifest lists additional dimensions in `optimization_variables`. Lengths are in nm.

| Category | Sizing change and interpretation |
|---|---|
| OTA | Varying `linp`, `lmir` and `ltail` restored phase crossings. The selected diode loads use 500 nm input channels in ASAP7 and 300 nm in FreePDK3, versus 20 and 15 nm originally. Treat these as model extrapolations. |
| LDO | To reach regulation and loop unity, the SKY130 pass device uses `ldrive=150` and `mdrive=1024` parallel devices of width 7 µm. GF180MCU uses eight at 280 nm. |
| Comparator | With `lch=150` at FF and −40 °C, SKY130 small-input delays were 1.192 ns for `p_latch` and 1.570 ns for `equalized_latch`. |
| Op-amp | The original sizing variables sufficed. Six of nine selected observations have negative phase margin despite passing functionality. |

These checks establish measurement coverage. Layout feasibility, stability, specification compliance and silicon accuracy remain unverified.

### Longer transient checks

The [extended benches](../src/anakim/simulation/windows.py) held the stimulus after the tested edge. **2,228 of 6,561 checks** showed repeatable late responses. All durations remain diagnostic, including eight startup crossings within the cutoff only under the later reference. Original deadlines, thresholds and the 5% settling guard still apply.

| Measurement | Original → extended end | Checked | Late | Unsettled | Unstable | Other |
|---|---:|---:|---:|---:|---:|---|
| LDO startup | 10 → 40 µs | 3,891 | 1,572 | 1,284 | 1,027 | 8 within cutoff |
| LDO recovery | 20 → 50 µs | 2,560 | 656 | 1,118 | 786 | — |
| Op-amp settling | 10 → 40 µs | 26 | 0 | 9 | 15 | 2 small steps |
| Op-amp rise | 20 → 30 µs | 12 | 0 | — | 5 | 7 absent pairs |
| Op-amp fall | 25 → 35 µs | 8 | 0 | — | 1 | 7 absent pairs |
| Comparator small input | 130 → 580.1 ns | 64 | 0 | — | 0 | 64 absent decisions |

See [Phase 1](../data/releases/phase1/timing_checks.csv) and [Phase 5](../data/releases/phase5/timing_checks.csv) for individual results. HSPICE used both sweep orders at run levels 5 and 6, isolated first rows and 0.2 and 0.1 ns comparator step limits. Settling required both extrema in band around the final microsecond’s mean.

### Add or reproduce metrics

Use the [source import and replay commands](benchmarks.md#reproduction) for the initial imports, followed by the [Git campaign and range recovery](git-circuits.md#reproduction) and the [hierarchical collection](modules.md#reproduction). Reproduce the historical campaigns below before importing additional designs.

Run `python3 scripts/datasets.py` for offline verification. Add metrics as columns in the same two datasets, keeping designs, PVTs, splits and unrelated labels fixed. For simulation, install the [PDKs](../pdks/README.md), use fresh run IDs and qualify RC, devices and OTAs first. FreePDK3 uses TT at all three temperatures.

```sh
export META_QUEUE=1
export C_INCLUDE_PATH=/usr/include/x86_64-linux-gnu LIBRARY_PATH=/usr/lib/x86_64-linux-gnu
python3 scripts/datasets.py
python3 scripts/qualify.py --run-id check-corners --spice-only --pdk sky130 gf180mcu freepdk45 asap7 ihp_sg13g2 --corners TT SS FF
python3 scripts/qualify.py --run-id check-tt --pdk freepdk3
python3 scripts/check_measures.py --run-id check-measures
python3 scripts/collect_performance.py --run-id check-benches --pilot --jobs 4 --pdk sky130 gf180mcu freepdk45 asap7 freepdk3 ihp_sg13g2
python3 scripts/collect_performance.py --run-id full-five --jobs 22 --batch-size 1024 --pdk sky130 gf180mcu freepdk45 asap7 freepdk3
python3 scripts/collect_performance.py --run-id full-ihp --jobs 22 --batch-size 256 --pdk ihp_sg13g2
python3 scripts/datasets.py --runs full-five full-ihp
python3 scripts/confirm_measurements.py --run-id check-recovery --jobs 8
python3 scripts/datasets.py --confirm check-recovery --jobs 5
python3 scripts/check_dc_ranges.py --run-id check-dc-range --jobs 8
python3 scripts/datasets.py --extend-dc check-dc-range --jobs 5
```

To repeat sizing on the published datasets, run these commands in order. The pilots check three settings per cell at 25 °C and all 34 finalists at every PVT. The full run combines the seeded search (20261225) and fixed finalists.

```sh
python3 scripts/optimize_failures.py --run-id sizing --widths
python3 scripts/optimize_failures.py --run-id sizing-pilot --pilot --jobs 8
python3 scripts/optimize_failures.py --run-id finalist-pilot --pilot --finalists --jobs 8
python3 scripts/optimize_failures.py --run-id sizing --jobs 16
python3 scripts/optimize_failures.py --run-id sizing --supplement --jobs 8
python3 scripts/optimize_failures.py --run-id sizing --windows --jobs 8
python3 scripts/datasets.py --optimize sizing --jobs 8
python3 scripts/audit_retunes.py --csv docs/retune-coverage.csv
```

The [exporter](../src/anakim/dataset/optimization.py) verifies the wider clamp and regulator checks and records `optimization_run` in each manifest. The [Phase 1](../data/releases/phase1/optimization_checks.csv) and [Phase 5](../data/releases/phase5/optimization_checks.csv) registers pin decks, row maps, raw files and listings.

- **Sizing.** The audit field `optimized_trial` indexes settings in `runs/hspice/<run-id>/<category>_trials.csv.gz` from zero within topology, process and PVT. The primary sweep row ID is `optimized_trial - sweep_offset + 1`.
- **Timing.** Append `-<base|fine>-<batch|reverse|single>` to `batch` and use `row_id`. Reproduce the separate latch diagnostic with `python3 scripts/check_latch_window.py --run-id check-latches`.
- **Updates.** Confirmation and DC extension can each run directly on the published data. Older tables without reasons need `--runs` first. Both staged releases must verify before replacement. Prior folders move to `runs/replaced/<run-id>/`.

The default collection runs 54 benches per process, including 20 AC and DC checks. Original OTA pulse and delay timings carry over. Use `--kinds adc_tone comparator_edges` with `--runs` to refresh specific benches on all processes. Use `--from-archive` to audit historical exports without replacing existing datasets. Runs limited with `--designs N` or using half steps with `--refine` are ineligible for export.

**Replay checks.** The pilot compares three training designs at 25 °C per category and PDK, individually and in both sweep orders. Full collections pair forward and reverse sweeps. With `--reuse`, prior IDs must match the reconstructed decks, model cards, parameters and row maps. Retain raw evidence locally.

The [measurement rules](../src/anakim/simulation/performance.py) use 0.1% relative tolerance or absolute floors including 1 fs, 1 pA, 1 pV/√Hz and 0.1 mV for ADC/DAC tone samples. Check op-amp trigger and target times against the listing. Refine disputed rows with neighbors where possible. Mask order-dependent readings and both settling edges if either is disputed. Missing rows or required readings block export.

A raised GMINDC rejects both sweeps. Retry with tighter current balance or smaller Newton steps. After a matrix rebuild, use unaffected AC or transient readings from either direction and rerun unresolved rows in shorter sweeps or individually.

**Simulator limits.** Original functionality used HSPICE V-2023.12-SP1. Later benches used N-2017.12-SP2. See `attempts.csv` for versions. The IHP Verilog-A compiler needed the include and library paths above. SKY130 used the [SPICE-only installation](../pdks/README.md#ota-qualification-inputs). All 30 device-current checks agreed with ngspice on the full primitive library. HSPICE warns about amplifier bias inductors and FreePDK45 models and ignores FreePDK3’s unsupported `prwg`. Reversal tests establish repeatability only. Cross-version equivalence and timestep or frequency-grid convergence remain unverified.

## Splits and holdouts

- `split` assigns a design to `train`, `validation` or `test`. Keep every `group_id` (related geometries) and all PVTs together. The audit tables store `group_id` with `space_id`, `seed` and `stage`, which record the sampling configuration, random seed and sampling step.
- For [joint transfer](plan.md#joint-holdout), exclude the target topology on every process and the target process on every topology. Keep the [array families](#balanced-circuit-scales) and [system clusters](modules.md#sizing-and-splits) together across sizes and styles. For the historical family study, group original Phase 1 variants by class. In Phase 5 keep sensor, differential and comparator together. The other seven categories share switches or inverters.
- Fit preprocessing on training data. Use only disjoint support designs for measured examples. Hide all query outcomes and validity flags. Compute `gm_span_s` and `ref_span_v` only from three complete conditions of one design. Score them and `tempco_ppm_c` once at TT/25 °C.
- `status` records simulation completion. `functionality` is `functional` or `nonfunctional` under the [OTA](../src/anakim/performance/ota.py), [transient](../src/anakim/performance/transient.py), [system](../src/anakim/performance/benches.py), [array](../src/anakim/performance/arrays.py) or [interface](../src/anakim/performance/interfaces.py) checks. `specification` is `not_run`. Keep valid measurements on nonfunctional designs. Preserve zeros and mask undefined fields individually, including 14 buck ratios.

## Execution and provenance

For imported circuits, use `benchmarks.topologies` in the manifest to find each configuration, then join the generated name to the source member and checksum. The `benchmark_pilot.csv` register covers singletons and both batch orders. See the [initial import](benchmarks.md), [Git circuit guide](git-circuits.md) and [hierarchical systems](modules.md) for sources, exclusions and solver retries.

| Record | Fields |
|---|---|
| `point_checks.csv` | HSPICE versions, run and batch IDs, counts and hashes for the [operating-point checks](#observation-audit-and-corrections). |
| `point_results.csv` | Original and confirmed fields for each rechecked observation. Match `batch` with suffix `-tight-batch`, `-tight-reverse`, `-fine-batch`, `-fine-reverse` or `-fine-single-<row_id>` under the manifest’s `point_run`. |
| `attempts.csv` | Join `run_id` (collection) and `batch_id` (sweep), then `row_id` (local row) from the audit table. Exclude `superseded_row_ids`. `bench` names the later benches, which use the same designs in their own row order. `engine` and `version` identify the simulator. |
| Batch statistics | `rows` counts inputs. The original and array benches record duration in `elapsed_s` and warning counts in `warnings` and `batch_warning_count`. Blank duration and warning fields for later benches mean unreported. |
| `cells.csv` | Per category, topology and PDK, split counts are designs. `functional` and `nonfunctional` count observations of the functional check, refreshed for the repeated OTA and differential measurements. `failures` counts failed criteria, which can overlap. |
| Execution totals | `job_seconds` sums overlapping jobs. `failed_attempts` counts incomplete jobs. Phase 1 `warning_attempts` counts jobs with warnings. Phase 5 `warnings` counts warning messages. `recovered_rows` counts replaced rows. |
| Phase 1 checks | `nominal_train_functional` counts nominal train passes. `negative_gm` counts negative transconductances. `rail_excursion` counts outputs beyond a rail by over 1% of VDD. `ratio_undefined` and `ratio_above_one` count buck ratio exceptions. |
| `corrections.csv` | Signals that disagreed or needed replacement during the original collection. A blank correction can have a later confirmed value. `original_condition_id`, `original_batch` and `original_row_id` locate the old row. `disputed_check` names the replay and `control_design_id` the paired control. |
| Correction values | For each `signal`, `original` and `check` are the disputed readings. `comparison` is the confirming reading when available. `corrected` is the accepted reading after isolation or refinement. |
| `confirmations.csv` | Use the manifest's `confirmation_run` and the audit row's `confirmation_batch` followed by `-<level>-<order>`. The row map uses `confirmation_row_id` in both orders. `confirmation_level` identifies the finer setting in the accepted pair, including for inconclusive checks. `recovered_metrics` lists restored targets separated by spaces. |
| Model provenance | `source`, `license`, `files` and `reference_files` identify model sources and terms. `nominal_vdd_v` is nominal supply, `probe_size` the qualification size and model `status` the setup state. |
| `manifest.json` | `rows_sha256` identifies the designs, conditions and variables of each category and stays fixed when metrics are added. `variables` gives units, where `size_unit` means nm or fins from `models.json`. `benches` pins each netlist and testbench. `origin` pins the earlier exports from which the two datasets were assembled. |
| Integrity | `sha256` pins every file. `deck_sha256`, `rows_sha256` and `raw_sha256` in `attempts.csv` pin each simulation deck, row map and output. For op-amp slew measurements, `listing_sha256` also pins the log with the crossing times. |

For a later measurement on the original grid, select its `bench` in `attempts.csv`. The audit row retains the original run and condition. For example, the updated OTA `gm_s`, `supply_power_w` and audit current `idd_a` use `ota_dc`. Sort observations within the same topology, PDK, corner and temperature by `design_id`. Subtract the batch’s starting offset from the zero-based position and add one to get `row_id` in either sweep order. The offset follows the temperature in the batch ID and defaults to zero for an unsplit sweep. Use the row map for isolated or refined attempts.

### Numerical checks

All circuit rows use HSPICE. Timestep changes can move transient measurements and flip functionality. FreePDK45 model warnings remain under review. Except on FreePDK3, corner and temperature change together. The data describe schematic benches and do not establish silicon accuracy.

**Targeted confirmation.** HSPICE N-2017.12-SP2 ran 3,070 batches for 30 disputed observations and 38,538 missing LDO recovery times. The [confirmation logic](../src/anakim/simulation/confirmation.py) uses both sweep orders at the two finest settings for each observation. It also checks isolated runs for every disputed observation and representative LDO rows. Agreement restored four OTA measurements, ten op-amp slew rates and both spectral ratios on two DAC observations. Thirteen op-amp slew rates and 250 LDO recovery times still disagree. The remaining disputed blanks lack the required crossing.

**Regulator recovery.** The trigger is 10.005 µs, midway through the load edge. The final band is ±1% of the mean from 19 to 20 µs. In 30,855 cases, extrema over the entire trigger-to-20 µs interval stayed within the band and there was no later crossing, so recovery time is zero. The audit stores `confirmation_step_min_v`, `confirmation_step_max_v` and `confirmation_heavy_v`. The extrema and mean must agree within 0.1% or 1 µV across checks. A further 927 recoveries had reproducible positive times within 0.1% or 1 fs. The 6,506 late crossings remain masked. The paired settings were `base/fine` (run levels 5 and 6), `tight/tighter` (2 and 1 ns step limits) and `grid/dense` (additional 100 and 50 ps breakpoints in the first 100 ns of the load response). An isolated terminated source supplies the breakpoints without changing the load.

**Bandgap operating point.** With tighter voltage and current convergence, the largest change in supply rejection from the archived measurements was 67.35 dB. We repeated the observation with the largest absolute change across the two frequencies in each of the 36 topology–process pairs, plus all 29 observations whose validity changed. All 65 independent HSPICE runs agreed with both current PSRR readings or their masks.

**Timing windows.** HSPICE’s delay setting specifies when to start looking for a crossing. A later input can still trigger it. Checking the stimulus boundaries excluded 20,958 rising slew rates from the op-amp steps, 1,323 large-input comparator delays, 13 comparator reset times and 22 ADC conversion rates. The corresponding observations and their other measured values remain in the tables.

**OTA operating point.** The shared DC bench checks current balance, tightens voltage convergence and limits each Newton step to 0.1 V. Compared with the original measurements, 217 of 442,368 observations differed beyond 0.1% relative tolerance with absolute floors of 1 nS for transconductance and 10 pA for supply current. All were on FreePDK3. Independent single-design runs confirmed all 217 new results within tolerance. At the 1 µS threshold, 14 training observations became functional and one became nonfunctional. No validation or test observation changed functionality. The historical and current runs also use different simulator versions, so this comparison does not isolate the solver settings.

The stability, noise, linearity and large-signal transients use tighter error control (`runlvl` 5 or 6) than the original benches. On eight training designs per topology and corner for ASAP7 and SKY130, halving the step limits at `runlvl=6` changed each target by at most 2.7% of its spread on average. Buck results at the default control differed more. In a 16-design check the median efficiency error was 0.05 and undershoot moved by 0.03 V. **The original buck labels `ripple_v`, `cycle_span_v` and `avg_v` use that default control.** Prefer `steady_v` and `steady_ripple_v` where accuracy matters.

[Analytic fixtures](../scripts/check_measures.py) compare loops with one, four and six poles and a resonant peak, resistor noise, kT/C noise and a 1% settling time with closed forms. Phase margins agree within 0.3%, spot noise within 0.1%, integrated noise within 2% and settling within 1%. At the sharp resonance the 48-point-per-decade curve reads 5.13 dB at −180° against 6.02 dB analytically.

[Offline verification](../README.md#use-the-dataset) · [Circuit sources](circuit-sources.csv) · [Model mappings](../configs/pdks/) · [Sizing grids](../configs/spaces/) · [Replay criteria](plan.md#14-accelerate-simulation-without-changing-the-benchmark)
