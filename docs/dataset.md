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

### Load a dataset in Python

There are two datasets, `phase1` and `phase5`. Each category is **one table** whose rows hold the design variables, operating condition and every performance metric. Run from the repository root with `PYTHONPATH=src` or an installed Anakim package.

```python
from anakim.dataset.phases import Dataset
from anakim.dataset.performance import TARGETS, outcomes, performance

phase1 = Dataset("phase1")                       # verifies every file once
assert phase1.designs == 737280 and phase1.observation_count == 2211840

amps = performance(phase1, "opamp", features=True)
x = amps[list(phase1.variables("opamp"))]        # design variables
y = amps[list(TARGETS["opamp"])]                 # metrics, NaN where undefined
train = amps[amps.split == "train"]
status = outcomes(phase1, "opamp")               # for analysis only
print(status.slew_rise_vps.value_counts())
```

`Dataset.table(category)` returns the complete table and `Dataset.rows(category)` streams it without pandas. The [reader](../src/anakim/dataset/phases.py) looks in `data/releases/` under `ANAKIM_WORKDIR` or the current directory. Pass `root=Path(...)` to select another directory. The [training loader](../src/anakim/dataset/endpoints.py) builds model tensors from the same tables.

### Files and keys

`data/releases/phase1/` and `data/releases/phase5/` have the same layout.

| File | Contents and joins |
|---|---|
| `<category>.csv.gz` | One observation per row: `topology`, `pdk`, `design_id`, `condition_id`, `split`, PVT, design variables, metrics in [slot order](plan.md#output-labels) and `functionality`. |
| `<category>_audit.csv.gz` | The same rows in the same order with probe measurements, simulation status, run IDs and the sampling record. Never use these columns as model inputs. |
| `graphs.json` | Look up `topology`. `topology_id` identifies the circuit graph, `class` names the category, `cluster` groups schematics, `ports` lists external nets, `blocks` describes hierarchy and `behavioral` lists idealizations. |
| `instances` in the graph | `terminals` maps pins to nets. `control_nets` lists sensed nets. `definition` gives the device expression. For a MOS device, `model` selects polarity, `size` names its sizing field and `multiplicity` gives the count or count field. |
| `models.json` | Look up `pdk`. `revision` pins the kit, `models` maps polarities to model names, `prefix` and `geometry` describe netlist syntax, `corners` maps process sections. |
| `conditions.json` | Look up `condition_id` for PVT, `testbench_rev`, `stimulus` and `load` of the original bench. |
| `device_curves.csv` | Match the condition’s `device_condition_id` to the curve’s `condition_id`, then match `model` and single-device `size`. `id_a` is drain current in A, positive for on-current. |
| `cells.csv` | Split sizes, functional counts and failure reasons for every topology and process. |
| `coverage.csv` | Eligible, measured and missing values for every metric and process. |
| `outcomes.csv` | Number of eligible blanks per category, process, metric and reason. The individual codes are in the audit tables. |
| `dc_checks.csv` | HSPICE checks of wider DC ranges, including hashes of the deck, row map, raw measurements and listing. The manifest identifies `dc_range_run`. |
| `confirmations.csv` | Targeted HSPICE rechecks with solver setting and sweep order in the batch ID, plus deck, row map, raw result and listing hashes. |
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

The two datasets provide **187 category–metric pairs** across 15 categories. Use the [ordered labels and holdouts](plan.md#output-labels) for regression. Keep internal nodes, currents, simulator flags, functionality, sample history and validity masks for query outcomes out of both model inputs and accuracy metrics. Report MAE in physical units for each target with valid and missing counts. Preserve valid outcomes on nonfunctional designs.

A blank marks a metric that is ineligible, undefined or unconfirmed for that observation. A measured zero is valid. The next two sections define the functional and small-signal metrics. The [stability, noise, linearity and large-signal metrics](#stability-noise-linearity-and-large-signal-targets) follow for all 15 categories. The [historical benchmark](endpoint-scaling.md) used one endpoint per category.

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

Phase 1 `idd_a` is current drawn from VDD. Phase 5 `i_vdd` is current through the supply source with opposite sign. `supply_power_w` = VDD × current drawn, excluding ideal sources. The filter omits supply metrics. Supply power is a target. Current remains diagnostic. The filter uses ideal transconductors with no modeled consumption. A buck power ratio above one can reflect stored energy over the finite window.

### Measured coverage

Both datasets include all 4,423,680 scheduled observations. Each of the 187 targets has measurements on all six processes. **56,904,780 of 58,834,944 eligible values are available (96.72%).** The two PVT spans and the bandgap temperature coefficient count once per design. A missing value means the specified measurement was undefined or could not be confirmed. Common examples are an absent unity crossing and a response that never settled in the measurement window.

The tables count missing values individually. The nonfunctional counts use the circuit checks, including the updated OTA check. A nonfunctional observation can supply valid measurements. All simulations required for each class and process completed. The four rejected OTA static sweeps on IHP were replaced by two pairs of forward and reverse sweeps with stricter current balance.

| Category | Metrics | Eligible | Measured | Missing | Nonfunctional observations |
|---|---:|---:|---:|---:|---:|
| `ota` | 20 | 8,552,448 | 7,808,107 | 744,341 | 155,917 |
| `opamp` | 21 | 9,289,728 | 8,662,155 | 627,573 | 255,066 |
| `bandgap` | 12 | 4,718,592 | 4,671,888 | 46,704 | 146,817 |
| `ldo` | 19 | 8,404,992 | 8,192,732 | 212,260 | 230,372 |
| `buck` | 11 | 4,866,048 | 4,866,048 | 0 | 189,453 |
| `sensor` | 11 | 2,433,024 | 2,431,518 | 1,506 | 31,838 |
| `differential` | 13 | 2,875,392 | 2,862,177 | 13,215 | 105,345 |
| `filter` | 10 | 2,211,840 | 2,211,840 | 0 | 56,459 |
| `adc` | 11 | 2,433,024 | 2,349,595 | 83,429 | 51,113 |
| `dac` | 12 | 2,654,208 | 2,654,208 | 0 | 69,379 |
| `converter` | 7 | 1,548,288 | 1,548,288 | 0 | 84,566 |
| `sampler` | 14 | 3,096,576 | 3,096,377 | 199 | 170,568 |
| `mux` | 12 | 2,654,208 | 2,654,208 | 0 | 158,828 |
| `comparator` | 7 | 1,548,288 | 1,393,540 | 154,748 | 69,383 |
| `delay` | 7 | 1,548,288 | 1,502,099 | 46,189 | 53,014 |
| **Total** | 187 | 58,834,944 | 56,904,780 | 1,930,164 | 1,828,118 |

| Process | Pool | Eligible | Measured | Missing | Nonfunctional observations |
|---|---|---:|---:|---:|---:|
| `sky130` | Real | 9,805,824 | 9,421,630 | 384,194 | 390,518 |
| `gf180mcu` | Real | 9,805,824 | 9,469,464 | 336,360 | 307,161 |
| `ihp_sg13g2` | Real | 9,805,824 | 9,485,898 | 319,926 | 306,650 |
| `freepdk45` | Predictive | 9,805,824 | 9,578,214 | 227,610 | 274,375 |
| `asap7` | Predictive | 9,805,824 | 9,534,549 | 271,275 | 267,014 |
| `freepdk3` | Predictive | 9,805,824 | 9,415,025 | 390,799 | 282,400 |

For the breakdown by category, process and metric, see [Phase 1 coverage](../data/releases/phase1/coverage.csv) and [Phase 5 coverage](../data/releases/phase5/coverage.csv). The [Phase 1](../data/releases/phase1/cells.csv) and [Phase 5](../data/releases/phase5/cells.csv) cell counts separate functionality and failed attempts for all 360 topology–process pairs. At the 30 joint holdouts, 178,988 of 188,928 validation values and 358,131 of 377,856 test values are measured.

### Measurement outcomes

The first confirmation run restored 31,800 values. The [wider DC sweeps](#extending-the-dc-sweeps) restored another **101,061**. All earlier measured numbers, parameters, conditions, functionality labels and splits matched the preceding release exactly. Of the 1,930,164 remaining eligible blanks, 1,928,435 lack a required response or fail a physical measurement criterion, 1,466 have insufficient DC signal and 263 have conflicting solver results. See [Phase 1 outcomes](../data/releases/phase1/outcomes.csv) and [Phase 5 outcomes](../data/releases/phase5/outcomes.csv) for counts by process, target and reason.

Use `outcomes(dataset, category)` to read one status per metric in the same observation order as `performance()`. A value is `measured` when present, including a verified zero. For the two PVT spans and the temperature coefficient, off-nominal rows are `nominal_only` and sit outside the denominator. Each eligible blank has a `<metric>_reason` in the audit table. For example, `no_loop_unity_crossing` means a loop never reached the required unity crossing in the sweep, `late_band_crossing` means the last crossing fell in the final 5% of the window, and `solver_disagreement` means the checks disagreed. A code identifies the failed measurement criterion. Several circuit behaviors can cause the same outcome.

The [category and process report](measurement-coverage.csv) counts nonfunctional observations and failed original attempts separately. `recovered` counts values restored across both checks, including `dc_recovered` from the wider sweeps. `solver`, `dc_weak` and `dc_grid` count unresolved solver, signal-level and interpolation issues. `validation` and `test` count measured values at the joint holdouts. The fields from `train_missing` through `full_functional` count training designs.

### Extending the DC sweeps

The original transfer sweeps could stop before the clamp current reached zero or the gain fell by 1 dB. We extended the [OTA clamp sweep](../circuits/ota/shared/tb_clamp_range.sp) from ±0.2 to ±0.7 VDD at 0.65 VDD common mode and the [differential sweep](../circuits/differential/shared/tb_extended_range.sp) from 0.4 to 0.6 VDD at 0.7 VDD common mode. These limits keep both inputs between ground and VDD. The designs, load, clamp voltage and 1 dB criterion stayed fixed. The compression reference amplitudes remain 0.002 VDD for the OTA and 0.001 VDD for the differential chain. The OTA uses the odd component of the clamped current.

| Measurement | Original blanks checked | Recovered | No bracket | Below resolution |
|---|---:|---:|---:|---:|
| OTA input offset | 159,242 | 43,498 | 114,446 | 1,298 |
| OTA 1 dB compression | 86,604 | 54,048 | 32,392 | 164 |
| Differential 1 dB compression | 15,031 | 3,515 | 11,512 | 4 |
| **Total** | **260,877** | **101,061** | **158,350** | **1,466** |

The scan located candidate intervals at 0.1 VDD spacing. An unbracketed result means the sampled points did not bracket a crossing. Narrow excursions between points may remain undetected. Each candidate interval was resampled at 0.005 VDD in forward and reversed batches with Newton voltage limits of 0.1 and 0.05 V. We checked agreement with the scan at the reference and endpoints, between sweep orders, and between the full grid and every second point. Raw tolerances were 0.1% or 1 pA for current and 1 µV for voltage. A crossing must agree within 0.1% or 1 µV. All 163 initial grid disagreements received another check at 0.00125 VDD spacing. `below_dc_resolution` means the reference or bracket did not clear the absolute signal floor.

Use `range_batch` plus `-scan` and `range_row_id` to trace the scan. For a bracketed target, `range_<metric>_row_id` identifies the row in the `-batch` and `-reverse` attempts. Insert `-tight` before these suffixes when `range_<metric>_parts` is 80 instead of 20. `range_<metric>_outcome` records the result, and `range_<metric>_coarse` stores the coarser voltage for accepted values. The performance table holds the verified fine-grid value.

**FreePDK3 solver sensitivity.** We compared 848,822 raw readings at the original sweep boundaries and small-signal reference amplitudes. Six exceeded tolerance. In [isolated rechecks](dc-probe-checks.csv) the original and denser grids reproduced the earlier readings, while a 0.025 V Newton step limit on the original bench agreed with the wider sweep. Treat the original differential swing at the two `s20` rows and the OTA sourcing slew at the three `i_20` rows as solver-sensitive. The remaining `i_11` probe helps set the compression reference. The two new offsets on these rows use the negative input interval and matched in isolation at both settings. We retained the original readings for these six observations.

### Retuning designs

For each of the 265,183 training designs with missing measurements, the [sizing search](../src/anakim/design/retune.py) considered other measured training settings of the same topology and process. One vector must work at all three original operating points. It must add at least one eligible measurement, retain coverage of every previously measured metric at each condition and preserve every functional condition. Rank candidates by most measured values, then most functional conditions, then smallest Euclidean sizing change after scaling each variable by its range in that training cell. Ties go to the lowest design ID. Validation and test designs are excluded.

| Audit `retune_outcome` | Training designs | Result at the selected settings |
|---|---:|---|
| `complete` | 211,429 | Every eligible metric measured. Of these, 207,167 also pass functionality at all three conditions. |
| `partial` | 39,922 | More measurements available, with at least one remaining blank. |
| `no_improvement` | 13,832 | No sampled setting met the improvement requirements. |

Join `retune_design_id` to `design_id` in the same category and match corner, voltage and temperature. The design-level choice repeats on all three audit rows. Several designs may share a candidate. Count each candidate once when sampling. Retuning leaves the original measurements attached to their original settings and adds no observations to the coverage totals.

For example, the ASAP7 `delay_four` design with ID starting `00240b98` had neither propagation delay at any condition. Reducing `cff` from 320 to 40 fF and `outff` from 80 to 40 fF at the same resistance and width gave design `eac218ce`. Both delays measured at all three conditions, including 2.513 ns rising and 2.675 ns falling at TT and 25 °C. The [54 independent comparisons from the first confirmation run](retune-checks.csv) cover one delay, comparator and OTA pair per process at all three conditions. All agreed with the stored bench values and masks in isolated, forward and reverse HSPICE runs. Only changed settings are listed.

The [retuning report](retune-coverage.csv) counts individual physical blanks by topology, process, target and reason. Of 1,673,225 such blanks in training, 1,448,548 have a value at the linked settings, including 1,323,014 with functionality at all three conditions. Another 224,677 are still missing there or have no qualifying candidate. Validation and test account for 255,210 physical blanks and stay outside the search. Recount with `python3 scripts/audit_retunes.py`.

**One-component check.** We matched 24 pairs of SKY130 training designs in each of the two P-input comparator variants, holding width, bias resistance and load resistance fixed. We selected the widest available devices first, then low bias resistance and high load resistance. Across 144 paired PVT comparisons, changing only the per-output capacitance from 256 to 2 fF restored 18 large-input and 19 small-input delays in their original windows. Extending the final observation to 500 ns after release also found 24 repeatable late small-input decisions among 288 observations. The original 50 ns criterion excludes those late decisions. The [diagnostic report](latch-window.csv) records three large-input and seven small-input checks as unstable between settings. These experiments do not change the published comparator labels.

### Add or reproduce metrics

New metrics become new columns of the same two datasets. The collector reads the designs, runs the benches and records run IDs. The dataset command checks the raw evidence, updates the measured columns and recomputes dependent metrics. It retains the design variables, PVTs, splits and unrelated labels. The original source exports remain available for auditing. Without arguments it verifies both datasets offline.

Install the [PDKs](../pdks/README.md) and run RC, device and OTA qualification first. Use TT only for FreePDK3, which has three temperatures at TT. The collections have no new random draw.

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

The confirmation pair and the DC extension pair can each recheck the published datasets directly. Use a fresh run ID for each pair. The simulation script generates targeted checks. The dataset command reconstructs and verifies their evidence, recomputes the training links and verifies both staged datasets before replacing the release folders. Run `python3 scripts/check_latch_window.py --run-id check-latches` separately to reproduce the comparator diagnostic under `runs/hspice/check-latches/`. The previous folders move to `runs/replaced/<run-id>/`. When starting with older tables without reason codes, first replay the original benches with `--runs` to classify failures that depend on raw probes.

The default collection covers 54 benches per process, including all 20 AC and DC benches needed for the operating-point checks. The earlier OTA pulse and delay timing measurements carry over. To recompute the ADC dynamic and comparator timing measurements on a complete dataset, run `python3 scripts/datasets.py --runs full-five full-ihp --kinds adc_tone comparator_edges`. Each selected bench still requires every process and both datasets must pass verification. To audit the historical exports separately, run `python3 scripts/datasets.py --from-archive`. It checks the original measurements in a temporary folder and leaves existing datasets in place. `--designs N` checks the first training designs in every cell and `--refine` repeats transients with half the step limit. The dataset command rejects runs made with either option.

The pilot compares three training designs at 25 °C on one topology per category and PDK, individually and in both sweep orders. The full collection pairs each forward sweep with its reverse. Use a fresh ID and `--reuse` followed by prior IDs to recover completed attempts with matching decks, batches and row maps. The exporter reconstructs the decks, checks model cards and matches design, condition, parameter and row IDs to both raw outputs. Retain the raw evidence in the workspace.

Replays use 0.1% relative tolerance or an absolute floor. For the new benches the floors include 1 fs for timing, 1 pA for current, 1 pV/√Hz for noise density and 0.1 mV for ADC and DAC tone samples. See [the measurement rules](../src/anakim/simulation/performance.py) for the full list. For the op-amp, the collector matches each measured duration to its row ID and absolute trigger and target times in the HSPICE listing before comparing the sweeps. The collector repeats disputed rows with neighbours at a finer setting when available. A reading that remains order-dependent stays blank. A disputed settling-band edge invalidates both edges. A missing row or failed required measurement blocks the export.

If HSPICE raises GMINDC, the collector rejects both sweeps and repeats them with stricter current balance or a smaller Newton voltage step. A matrix rebuild can affect subsequent AC or transient rows. Use only clean readings from either direction and rerun rows with no clean reading in shorter sweeps or individually. The DC benches already use strict voltage convergence.

The original functional benches ran on HSPICE V-2023.12-SP1. The later benches, including the repeated OTA DC measurement, ran on N-2017.12-SP2. `attempts.csv` records the version of every batch. The server's IHP Verilog-A compiler needed `C_INCLUDE_PATH=/usr/include/x86_64-linux-gnu` and `LIBRARY_PATH=/usr/lib/x86_64-linux-gnu`. SKY130 used the [SPICE-only installation](../pdks/README.md#ota-qualification-inputs). All 30 device-current checks also agreed with ngspice on the fully staged primitive library. This version of HSPICE warns about the amplifier bias inductors, ignores FreePDK3's unsupported `prwg` and reports FreePDK45 model warnings. Cross-version equivalence has not been established. Reversal checks test repeatability, not timestep or frequency-grid convergence.

## Splits and holdouts

- `split` assigns a design to `train`, `validation` or `test`. Keep every `group_id` (related geometries) and all PVTs together. The audit tables store `group_id` with `space_id`, `seed` and `stage`, which record the sampling configuration, random seed and sampling step.
- For [joint transfer](plan.md#joint-holdout), exclude the target topology on every process and the target process on every topology. Group Phase 1 variants by class. In Phase 5 keep sensor, differential and comparator together. The other seven categories share switches or inverters.
- Fit preprocessing on training data. Use only disjoint support designs for measured examples. Hide all query outcomes and validity flags. Compute `gm_span_s` and `ref_span_v` only from three complete conditions of one design. Score them and `tempco_ppm_c` once at TT/25 °C.
- `status` records simulation completion. `functionality` is `functional` or `nonfunctional` under the [OTA](../src/anakim/performance/ota.py), [transient](../src/anakim/performance/transient.py), [system](../src/anakim/performance/benches.py) or [interface](../src/anakim/performance/interfaces.py) checks. `specification` is `not_run`. Keep valid measurements on nonfunctional designs. Preserve zeros and mask undefined fields individually, including 14 buck ratios.

## Execution and provenance

| Record | Fields |
|---|---|
| `attempts.csv` | Join `run_id` (collection) and `batch_id` (sweep), then `row_id` (local row) from the audit table. Exclude `superseded_row_ids`. `bench` names the later benches, which use the same designs in their own row order. `engine` and `version` identify the simulator. |
| Batch statistics | `rows` counts inputs. The original benches record duration in `elapsed_s` and warning counts in `warnings` and `batch_warning_count`. Blank duration and warning fields for later benches mean unreported. |
| `cells.csv` | Per category, topology and PDK, split counts are designs. `functional` and `nonfunctional` count observations of the functional check, refreshed for the repeated OTA DC measurement. `failures` counts failed criteria, which can overlap. |
| Execution totals | `job_seconds` sums overlapping jobs. `failed_attempts` counts incomplete jobs. `warning_attempts` counts jobs with warnings. `recovered_rows` counts replaced rows. |
| Phase 1 checks | `nominal_train_functional` counts nominal train passes. `negative_gm` counts negative transconductances. `rail_excursion` counts outputs beyond a rail by over 1% of VDD. `ratio_undefined` and `ratio_above_one` count buck ratio exceptions. |
| `corrections.csv` | Signals that disagreed or needed replacement during the original collection. A blank correction can have a later confirmed value. `original_condition_id`, `original_batch` and `original_row_id` locate the old row. `disputed_check` names the replay and `control_design_id` the paired control. |
| Correction values | For each `signal`, `original` and `check` are the disputed readings. `comparison` is the confirming reading when available. `corrected` is the accepted reading after isolation or refinement. |
| `confirmations.csv` | Use the manifest's `confirmation_run` and the audit row's `confirmation_batch` followed by `-<level>-<order>`. The row map uses `confirmation_row_id` in both orders. `confirmation_level` identifies the finer setting in the accepted pair, including for inconclusive checks. `recovered_metrics` lists restored targets separated by spaces. |
| Model provenance | `source`, `license`, `files` and `reference_files` identify model sources and terms. `nominal_vdd_v` is nominal supply, `probe_size` the qualification size and model `status` the setup state. |
| `manifest.json` | `rows_sha256` identifies the designs, conditions and variables of each category and stays fixed when metrics are added. `variables` gives units, where `size_unit` means nm or fins from `models.json`. `benches` pins each netlist and testbench. `origin` pins the earlier exports from which the two datasets were assembled. |
| Integrity | `sha256` pins every file. `deck_sha256`, `rows_sha256` and `raw_sha256` in `attempts.csv` pin each simulation deck, row map and output. For op-amp slew measurements, `listing_sha256` also pins the log with the crossing times. |

For a later measurement, select its `bench` in `attempts.csv`. The audit row retains the original run and condition. For example, the updated OTA `gm_s`, `supply_power_w` and audit current `idd_a` use `ota_dc`. Sort observations within the same topology, PDK, corner and temperature by `design_id`. Subtract the batch’s starting offset from the zero-based position and add one to get `row_id` in either sweep order. The offset follows the temperature in the batch ID and defaults to zero for an unsplit sweep. Use the row map for isolated or refined attempts.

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
