# Anakim datasets

**Phase 1** covers five analog circuit classes with six schematics each. **Phase 5** covers ten hierarchical systems and interfaces with three variants each. Both use six processes and 4,096 designs per topology–process pair.

| Dataset | Train | Validation | Test | Distinct designs | HSPICE observations |
|---|---:|---:|---:|---:|---:|
| Phase 1 | 647,640 | 29,880 | 59,760 | 737,280 | 2,211,840 |
| Phase 5 | 680,040 | 19,080 | 38,160 | 737,280 | 2,211,840 |
| **Total** | **1,327,680** | **48,960** | **97,920** | **1,474,560** | **4,423,680** |

[Read the data](#read-the-complete-collections) · [Design variables](#design-variables) · [Performance metrics](#multi-metric-performance-targets) · [Splits](#splits-and-holdouts) · [Audit fields](#execution-and-provenance)

## Read the complete collections

A **design** fixes the circuit, process and parameter values. An **observation** measures that design at one process corner, voltage and temperature (PVT). Each design has three observations. The unique row key is `(design_id, condition_id)`.

### Check the joins in Python

Run from the repository root with `PYTHONPATH=src` or an installed Anakim package. The [reader](../src/anakim/dataset/phases.py) checks [pinned sources](../src/anakim/dataset/sources.json) and streams each category once. CSV values are strings.

```python
from anakim.dataset.phases import Dataset, observations

assert sum(1 for _ in observations("phase1", "ota")) == 442368
assert sum(1 for _ in observations("phase5", "sampler")) == 221184

phase1 = Dataset("phase1")
assert sum(phase1.splits.values()) == phase1.designs == 737280
assert sum(1 for kind in phase1.categories for _ in phase1.rows(kind)) == 2211840
```

Reuse a `Dataset` across categories to verify its files only once. The default root is `data/releases/` under `ANAKIM_WORKDIR` or the current directory. Pass `root=Path(...)` to select another source directory.

### Files and keys

| File | Contents and joins |
|---|---|
| `<category>.csv.gz` | One observation per row. `topology` names the schematic, `pdk` the process design kit and `split` the design partition. |
| Phase 1 `splits.csv.gz` | One record per `design_id` across the source files. `topology_id` identifies the circuit graph. |
| Phase 5 `<category>_designs.jsonl.gz` | One JSON record per `design_id`. `parameters` holds values, `units` their units and `bindings` each transistor’s model, size variable and multiplicity. |
| `graphs.json` | Look up `topology`. `class` names the category (also `circuit_class` in conditions), `cluster` groups schematics, `ports` lists external nets, `blocks` describes hierarchy and `behavioral` lists idealizations. |
| `instances` in the graph | `terminals` maps pins to nets. `control_nets` lists sensed nets. `definition` gives the device expression. For a MOS device, `model` selects polarity, `size` names its sizing field and `multiplicity` gives the count or count field. |
| `models.json` | Look up `pdk`. `revision` pins the kit, `models` maps polarities to model names, `prefix` and `geometry` describe netlist syntax, `corners` maps process sections. |
| `conditions.json` | Match `condition_id` to PVT, `analysis` (DC or transient), `testbench_rev`, `stimulus` and `load`. Phase 1 stores a list. Phase 5 keys records by ID. |
| `device_curves.csv` | Match the condition’s `device_condition_id` to the curve’s `condition_id`, then match `model` and single-device `size`. `id_a` is drain current in A, positive for on-current. |

Each device curve samples five gate–source voltage magnitudes (`abs_vgs_v`) from 0 to VDD. Drain–source magnitude (`abs_vds_v`) is VDD/2 and body–source voltage (`vbs_v`) is zero. Reuse shared catalogs by key to avoid duplicating observations.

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

All MOS sizes are per device, in nm or integer fins. Multiplicity gives the parallel count. Use the drawn size for curve lookup and size × multiplicity for effective sizing. Category links open the circuit templates. The schematic determines which devices share a variable.

### Phase 1 schematics

| Category | Variables |
|---|---|
| [`ota`](../circuits/ota/) · transconductance amplifier | `inp`, `mir`, `tail` size the input, mirror/load and bias groups. `minp`, `mmir`, `mtail` are their multipliers. `vb` is the bias voltage divided by VDD. |
| [`opamp`](../circuits/opamp/) · voltage amplifier | `inp`, `mir`, `tail`, `vb` as above. `drive` and `sink` size the pull-up and pull-down groups. `ccpf` sets compensation capacitance (pF). |
| [`bandgap`](../circuits/bandgap/) · hybrid reference | `biasw` and `branch` size the mirror bias and output branches. `rbk` is bias resistance (kΩ). `kptat` weights the bipolar voltage difference in the ideal summer. |
| [`ldo`](../circuits/ldo/) · linear regulator | `inp`, `mir`, `tail`, `vb` control the error amplifier. `drive` sizes the pass transistor. `ccpf` sets gate compensation (pF). |
| [`buck`](../circuits/buck/) · switching regulator | `highw`, `loww` size the high- and low-side switches. `luh` sets inductance (µH), `cpf` output capacitance (pF) and `gainfb` feedback gain (V/V). |

### Phase 5 systems

Every category uses `width` for the shared MOS size before instance multipliers. Resistances ending in `k` are in kΩ. Capacitances ending in `pf` or `ff` are in pF or fF.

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

The [proposed model](plan.md#output-labels) uses 35 category–metric pairs in the order below. The [measured benchmark](endpoint-scaling.md) uses the first target only. A dagger (†) means calculate the value from stored fields. All other targets are CSV columns. Voltages are in V, gains and voltage ratios in V/V. A span is maximum minus minimum. Output change is `after_v` − `before_v`.

### Phase 1 targets

| Category | Final metrics | Definitions |
|---|---|---|
| OTA | `gm_s`, `gm_span_s`† | Clamp current at +1 mV minus that at −1 mV, divided by 2 mV (S). Span of that transconductance across the design’s three PVTs (S). |
| Op-amp | `step_gain`, `tracking_error_v`, `late_span_v`† | Output change divided by 0.10 VDD. Final mean minus 0.70 VDD. Late output span. |
| Bandgap | `ref_v`, `ref_span_v`†, `late_span_v`† | Mean reference over 0.8–1 µs. Span of that mean across the three PVTs. Output span within the same time window at one PVT. |
| LDO | `load_regulation_v`, `droop_v`, `late_span_v`† | Pre-step mean minus settled mean. Pre-step mean minus minimum during the load step. Late output span. |
| Buck | `ripple_v`, `avg_v`, `cycle_span_v`† | Peak-to-peak and mean output over 2–2.5 µs. Span of the five individual cycle means. |

### Phase 5 targets

| Category | Final metrics | Definitions |
|---|---|---|
| Sensor | `step_gain`, `offset_v` | Readout change divided by 0.02 VDD. Midpoint of the two output means minus 0.5 VDD. |
| Differential | `step_gain`, `common_mode_v` | Differential output change divided by 0.02 VDD. Average of the two final output voltages. |
| Filter | `pass_gain`, `stop_gain` | Differential RMS at 1 MHz and 20 MHz respectively, each multiplied by √2 and divided by 0.05 VDD. |
| ADC and DAC | `max_error_lsb`, `min_step_lsb` | For each input bin or code i from 0 to 7, set cᵢ = 8 × output mean / VDD. Take the largest absolute error from i and smallest signed adjacent step cᵢ₊₁ − cᵢ, both in least significant bits. |
| Converter | `ratio`, `ripple_v`, `settling_shift_v`† | Final mean / VDD. Final peak-to-peak output. Final mean minus preceding mean. |
| Sampler | `hold_error_v`, `droop_v` | Larger absolute error from the 0.25 and 0.75 VDD targets. Initial high hold minus final high hold. |
| Mux | `max_error_v`, `step_gain` | Largest absolute error from the 0.2, 0.8, 0.2 VDD targets. High mean minus final low mean, divided by 0.6 VDD. |
| Comparator | `decision_margin_v`, `reset_error_v`† | Smaller of −`negative_v` and `positive_v`. Absolute value of `reset_v`. |
| Delay | `rise_deficit_s`, `fall_excess_s` | Signed pulse areas in seconds. Multiply 10 ns by (1 − `rise_mean_v` / VDD) and `fall_mean_v` / VDD respectively. These are not crossing delays. |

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

Phase 1 `idd_a` is current drawn from VDD. Phase 5 `i_vdd` is current through the supply source with opposite sign. `supply_power_w` = VDD × current drawn, excluding ideal sources. The filter omits supply metrics. Current and power are diagnostic fields. A buck power ratio above one can reflect stored energy over the finite window.

## Splits and holdouts

- `split` assigns a design to `train`, `validation` or `test`. Keep every `group_id` (related geometries) and all PVTs together. `space_id`, `seed`, `stage` and candidate flag `selected` record the sampling configuration, random seed, sampling step and selection history.
- For [joint transfer](plan.md#joint-holdout), exclude the target topology on every process and the target process on every topology. Group Phase 1 variants by class. In Phase 5 keep sensor, differential and comparator together. The other seven categories share switches or inverters.
- Fit preprocessing on training data. Use only disjoint support designs for measured examples. Hide all query outcomes and validity flags. Compute `gm_span_s` and `ref_span_v` only from three complete conditions of one design and score each once at TT/25 °C.
- `status` records simulation completion. `functionality` is `functional` or `nonfunctional` under the [OTA](../src/anakim/performance/ota.py), [transient](../src/anakim/performance/transient.py), [system](../src/anakim/performance/benches.py) or [interface](../src/anakim/performance/interfaces.py) checks. `specification` is `not_run`. Keep valid measurements on nonfunctional designs. Preserve zeros and mask undefined fields individually, including 14 buck ratios.

## Execution and provenance

| Record | Fields |
|---|---|
| `attempts.csv` | Join `run_id` (collection) and `batch_id` (sweep), then `row_id` (local row). Exclude `superseded_row_ids`. `engine` and `version` identify the simulator. |
| Batch statistics | `rows` counts inputs, `elapsed_s` measures duration, `warnings` counts warnings. `batch_warning_count` repeats the batch count on each observation. |
| `coverage.csv` | Per `circuit` category, topology and PDK, split counts are designs. `functional` and `nonfunctional` count observations. `failures` counts failed criteria, which can overlap. |
| Execution totals | `job_seconds` sums overlapping jobs. `failed_attempts` counts incomplete jobs. `warning_attempts` counts jobs with warnings. `recovered_rows` counts replaced rows. |
| Phase 1 checks | `nominal_train_functional` counts nominal train passes. `negative_gm` counts negative transconductances. `rail_excursion` counts outputs beyond a rail by over 1% of VDD. `ratio_undefined` and `ratio_above_one` count buck ratio exceptions. |
| `corrections.csv` | Four disputed Phase 5 training rows. Use the accepted category values once. `original_condition_id`, `original_batch` and `original_row_id` locate the old row. `disputed_check` names the replay and `control_design_id` the paired control. |
| Correction values | For each `signal`, `original` and `check` are the disputed readings. `comparison` and `corrected` are finer-step readings under `comparison_condition_id` and the accepted `condition_id`. |
| Model provenance | `source`, `license`, `files` and `reference_files` identify model sources and terms. `nominal_vdd_v` is nominal supply, `probe_size` the qualification size and model `status` the setup state. |
| `manifest.json` | `release_id` identifies the source, `purpose` its role, `base` its parent. `sampling` records the environment, `ota_adaptation` the training-only bias selection, `qualification` and `limitations` the evidence and caveats. |
| Manifest counts | `designs` and `observations` count that source’s contents. `combined_designs` and `combined_observations` include parent data. `inherited_designs` were copied from the parent. Never add overlapping totals. |
| Integrity | `sha256` and `inputs_sha256` pin files and inputs. `base_sha256`, `frozen_sha256`, `collection_sha256` pin the parent, frozen sample and run. `deck_sha256`, `rows_sha256`, `raw_sha256` pin each simulation deck, row map and output. |

### Numerical checks

All circuit rows use HSPICE. Timestep changes can move transient measurements and flip functionality. FreePDK45 model warnings remain under review. Except on FreePDK3, corner and temperature change together. The data describe schematic benches and do not establish silicon accuracy.

[Offline verification](../README.md#use-the-dataset) · [Circuit sources](circuit-sources.csv) · [Model mappings](../configs/pdks/) · [Sizing grids](../configs/spaces/) · [Replay criteria](plan.md#14-accelerate-simulation-without-changing-the-benchmark)
