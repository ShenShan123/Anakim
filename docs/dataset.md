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

The [performance reader](../src/anakim/dataset/performance.py) exposes **86 category–metric pairs** across 15 categories. Use the [ordered labels and holdouts](plan.md#output-labels) for regression. Keep internal nodes, currents, simulator flags, functionality, sample history and validity masks for query outcomes out of both model inputs and accuracy metrics. Report MAE in physical units for each target with valid and missing counts. Preserve valid outcomes on nonfunctional designs.

```python
from anakim.dataset.phases import Dataset
from anakim.dataset.performance import TARGETS, performance

df = performance(Dataset("phase1"), "opamp")
print(df[["design_id", "condition_id", *TARGETS["opamp"]]].head())
print(df.groupby("pdk")[list(TARGETS["opamp"])].count())
```

[performance-v1](../data/releases/performance-v1/manifest.json) supplements the immutable source files. The reader checks the ordered design and condition IDs before joining a compact table to each category. A blank crossing is missing. A measured zero is valid. The original DC and transient tests already cover some outcomes. Read the [bench definitions](#bench-definitions) for their windows. The [historical benchmark](endpoint-scaling.md) used one endpoint per category.

### Phase 1 targets

| Category | DC | Transient | AC |
|---|---|---|---|
| OTA | [Clamped transconductance](../circuits/ota/ota_5t/tb_dc.sp), PVT spread and supply power | [Loaded pulse swing](../circuits/ota/shared/tb_pulse.sp) | [Gain, bandwidth, GBW, unity frequency and PSRR](../circuits/ota/shared/tb_ac.sp) |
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

Phase 1 `idd_a` is current drawn from VDD. Phase 5 `i_vdd` is current through the supply source with opposite sign. `supply_power_w` = VDD × current drawn, excluding ideal sources. The filter omits supply metrics. Supply power is a target. Current remains diagnostic. The filter uses ideal transconductors with no modeled consumption. A buck power ratio above one can reflect stored energy over the finite window.

### Measured coverage

The supplementary collection added 2,875,392 DC, 2,875,392 AC and 663,552 transient design–PVT analyses, each replayed in reverse. All 2,907 accepted batch pairs passed the row checks. The original fixtures and simulator qualification runs are outside those counts. The [coverage table](../data/releases/performance-v1/coverage.csv) records eligible, available and missing labels per metric, category and process.

| Category | Missing targets | Reason |
|---|---:|---|
| OTA | 173,241 | No qualifying crossing for 135,491 unity frequencies or 18,875 bandwidths. The latter also mask GBW. |
| Op-amp | 40,392 | No qualifying crossing for 5,788 unity frequencies or 17,302 bandwidths and their GBWs. |
| Bandgap | 22,500 | On 11,250 shunt-trim observations both rail transfers reached the [zero-response floor](../circuits/smoke/psrr_floor.sp) of −560 dB. Both PSRR values are undefined. |
| Delay | 46,189 | No matching half-supply crossing in the window for 24,401 rising and 21,788 falling edges. |

The other eleven categories have complete coverage. Across all designs, 26,554,670 of 26,836,992 eligible targets are available. The 30 held-out intersections have 169,208 of 170,816 test values. The missing values are individual measurements, so retain each affected design and its remaining metrics.

### Reproduce the performance supplement

Use a separate workspace containing the [pinned exports](../src/anakim/dataset/sources.json). Keep their designs, splits, seeds, device curves, corner, supply and temperature unchanged. The supplemental runs have no new random draw. The original condition ID is the join key for the PVT and original bench. Identify each additional analysis with its category, testbench and run. The [batch register](../data/releases/performance-v1/batches.csv) records deck, ordered mapping and raw measurement hashes. The [manifest](../data/releases/performance-v1/manifest.json) pins model cards, source netlists, benches and the target schema. For a reconstruction, install the [PDKs](../pdks/README.md) and run RC, device and OTA qualification first. Use TT only for FreePDK3, which has three temperatures at TT.

```sh
export META_QUEUE=1
python3 scripts/qualify.py --run-id check-corners --spice-only --pdk sky130 gf180mcu freepdk45 asap7 ihp_sg13g2 --corners TT SS FF
python3 scripts/qualify.py --run-id check-tt --pdk freepdk3
python3 scripts/collect_performance.py --run-id check-benches --pilot --jobs 4 --pdk sky130 gf180mcu freepdk45 asap7 freepdk3 ihp_sg13g2
python3 scripts/collect_performance.py --run-id five --jobs 4 --pdk sky130 gf180mcu freepdk45 asap7 freepdk3
python3 scripts/collect_performance.py --run-id ihp --jobs 4 --batch-size 512 --pdk ihp_sg13g2
python3 scripts/release_performance.py --runs five ihp
```

The pilot compares three training designs at 25 °C on one topology per category and PDK, individually and in both sweep orders. The full collection pairs every forward sweep with a reversed replay. Use a fresh ID and `--reuse` followed by prior IDs to recover a run with missing attempts. Match the PDKs, benches and batch size. The exporter rebuilds the decks and checks each design, condition, temperature, parameter and row ID against both raw measurements. Require matching crossing masks and agreement within 0.1% relative or 1 fs for time and 10⁻⁶ in other reported bench units. Any remaining failure blocks export. Keep all raw attempts in the workspace.

The published supplemental runs use HSPICE N-2017.12-SP2, while the base observations use V-2023.12-SP1. The server's IHP Verilog-A compiler needed `C_INCLUDE_PATH=/usr/include/x86_64-linux-gnu` and `LIBRARY_PATH=/usr/lib/x86_64-linux-gnu`. SKY130 used the [SPICE-only installation](../pdks/README.md#ota-qualification-inputs). All 30 device-current checks also agreed with ngspice on the fully staged primitive library. This version of HSPICE warns about the amplifier bias inductors, ignores FreePDK3's unsupported `prwg` and reports FreePDK45 model warnings. Cross-version equivalence has not been established. Reversal checks test repeatability, not timestep or frequency-grid convergence.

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
