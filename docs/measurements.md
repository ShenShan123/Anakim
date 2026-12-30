# Measurement and verification reference

**Use final circuit measurements with their original units and validity masks.** Of 598 stored category–measurement pairs, [591 are regression targets](performance/critical/outputs.csv). Seven internal transmitter signals remain diagnostic. The [current challenge](critical.md#frozen-protocol) supplies and scores five metrics per circuit.

- Keep measured zeros and valid values from nonfunctional designs. A blank means ineligible, undefined or unconfirmed. Exclude exact zeros only from MAPE.
- Keep simulation status, functionality and specification compliance separate. Hide query outcomes, masks, raw probes and solver metadata from predictors.
- Treat transient accuracy as provisional. [Numerical checks](#numerical-checks) found timestep sensitivity and changed functionality. These are schematic simulations. Silicon accuracy remains unverified.

[Read the data](dataset.md) · [Metric definitions](#multi-metric-performance-targets) · [Trace a measurement](#execution-and-provenance) · [Validate or collect](#add-or-reproduce-metrics)

## Execution and provenance

Pin each manifest before training and verify every file hash. For imported circuits start at `benchmarks.topologies`. For the [ICsprout55 and analog additions](icsprout55.md), use `extension.added` for additional designs and `cells.csv` for totals. The earlier benchmark records describe the original draws. The [functional additions](functional.md) use the original functionality criteria. The [design audit](pretraining.md#operating-checks) counts the original unrelaxed passes, basic operation and [full performance passes](performance-limits.md) across all three points. The [new switch designs](pretraining.md#sampler-and-multiplexer-measurements) use the same stimuli and limits. For the two direct-drive LDOs, the input pair compares 0.80 times the reference with 0.64 times the output. For temperature checks, join on design and condition, then match the ramp run, batch and row.

| Release | Split and functionality | Missing values | Simulator jobs |
|---|---|---|---|
| [Phase 1 manifest](../data/releases/phase1/manifest.json) | [Cells](../data/releases/phase1/cells.csv) | [Reasons](../data/releases/phase1/outcomes.csv) | [Attempts](../data/releases/phase1/attempts.csv) |
| [Phase 5 manifest](../data/releases/phase5/manifest.json) | [Cells](../data/releases/phase5/cells.csv) | [Reasons](../data/releases/phase5/outcomes.csv) | [Attempts](../data/releases/phase5/attempts.csv) |

| Record | How to trace it |
|---|---|
| `<category>.csv.gz` | One row per `design_id` and `condition_id`. All three PVTs share a split. |
| `<category>_audit.csv.gz` | Same row order. Read probes, status, failure reasons, sampling history, batch and row IDs. |
| `graphs.json` | Use `topology` to resolve cluster, ports, blocks, terminals, control nets, idealizations, model, size and multiplicity. |
| `models.json` and `conditions.json` | Match `pdk` to revision, polarity and model sections. Resolve `condition_id` to actual PVT, device condition and bench revision. |
| `device_curves.csv` | Match `device_condition_id` to curve `condition_id`, then model and drawn size. Five gate–source magnitudes span 0–VDD at half-supply drain bias and zero body bias. |
| `cells.csv` and `candidate_designs.csv` | Split and failure counts by topology and process, plus frozen design membership in the four-size subset. |
| `coverage.csv` and `outcomes.csv` | Eligible, measured and missing counts by metric and process, with reasons for eligible blanks. |
| `attempts.csv` | Match run, batch, bench and local row. Exclude superseded rows. Check simulator build and deck, row map, raw output and listing hashes. |
| `extension_pilot.csv` | Nominal single, batch and reverse checks for the extension campaigns. Join by run and batch together. |
| `corrections.csv` and `confirmations.csv` | Follow original, control and replacement IDs through both solver settings and sweep orders. |

For later benches, use the original design and condition plus the accepted analysis and run. The original grid sorts by `design_id` within topology, PDK, corner and temperature. Subtract the batch offset to locate each row. Array audits give `batch` and `row_id` directly. Check the [raw artifacts](../README.md#trace-a-result) before counting retries. Summed job seconds can exceed wall time.

### Processes and operating conditions

`core` denotes real processes and `expansion` predictive kits. Corner and temperature vary together except on FreePDK3. Use the actual supply, fixed length, width unit and corner from each condition.

| `pdk` | Pool | VDD | Length | Width | −40 °C | 25 °C | 125 °C |
|---|---|---:|---:|---|---|---|---|
| `sky130` | Real | 1.8 V | 500 nm | nm | FF | TT | SS |
| `gf180mcu` | Real | 3.3 V | 500 nm | nm | FF | TT | SS |
| `ihp_sg13g2` | Real | 1.2 V | 500 nm | nm | FF | TT | SS |
| [`icsprout55`](../pdks/README.md#icsprout55-source-process) | Real, preview | 1.2 V | 100 nm | nm | FF | TT | SS |
| `freepdk45` | Predictive | 1.0 V | 100 nm | nm | FF | TT | SS |
| `asap7` | Predictive | 0.7 V | 20 nm | fins | FF | TT | SS |
| `freepdk3` | Predictive | 0.8 V | 15 nm | fins | TT | TT | TT |

## Design variables

Use single-device width in nm or integer fins for curve lookup. Multiply by instance count for effective size. Shared fields follow each schematic's bindings. [Arrays](#balanced-circuit-scales) and [hierarchical systems](modules.md#sizing-and-splits) use `width` for NMOS, `mir` for PMOS and `rk` in kΩ.

### Phase 1 schematics

| Category | Variables |
|---|---|
| [`ota`](../circuits/ota/) · transconductance amplifier | `inp`, `mir`, `tail` size the input, mirror/load and bias groups. `minp`, `mmir`, `mtail` are their multipliers. `vb` is the bias voltage divided by VDD. |
| [`opamp`](../circuits/opamp/) · voltage amplifier | `inp`, `mir`, `tail`, `vb` as above. `drive` and `sink` size the pull-up and pull-down groups. `ccpf` sets compensation capacitance (pF). |
| [`bandgap`](../circuits/bandgap/) · reference | `biasw` and `branch` set MOS sizes in the bias and output branches. `rbk` is bias resistance (kΩ). `kptat` weights the bipolar voltage difference. In [current_sum](../circuits/bandgap/current_sum/dut.sp), it sets the branch resistance to 300 kΩ divided by `kptat`. Earlier variants use an ideal summer. |
| [`ldo`](../circuits/ldo/) · linear regulator | `inp`, `mir`, `tail`, `vb` control the error amplifier. `drive` sizes the pass transistor. `ccpf` sets gate compensation (pF). |
| [`buck`](../circuits/buck/) · switching regulator | `highw`, `loww` size the high- and low-side switches. `luh` sets inductance (µH), `cpf` output capacitance (pF) and `gainfb` feedback gain (V/V). |

### Phase 5 systems

`width` sets shared MOS size before instance multipliers.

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

For imported circuits see [benchmark adaptations](benchmarks.md#simulation-scope), [Git designs](git-circuits.md#sizing-and-measurements) and [additional sources](source-audit.md#measurement-definitions).

## Multi-metric performance targets

The tables below cover the original 15 classes. Other fixtures have their own definitions for [arrays and loaded ports](modules.md#dc-targets), [charge pumps](benchmarks.md#simulation-scope), [500 ns responses](benchmarks.md#sky130-response-targets), [current and RF stages](source-audit.md#voltage-rf-and-system-targets) and [target-kit PA and transmitter loads](paired-targets.md#rf-checks-and-limitations).

### Phase 1 targets

| Category | DC | Transient | AC |
|---|---|---|---|
| OTA | [Clamped transconductance](../circuits/ota/shared/tb_dc.sp), PVT spread and supply power | [Loaded pulse swing](../circuits/ota/shared/tb_pulse.sp) | [Gain, bandwidth, GBW, unity frequency and PSRR](../circuits/ota/shared/tb_ac.sp) |
| Op-amp | [Follower error](../circuits/opamp/shared/tb_dc.sp) | [Step gain, tracking error, late span and power](../circuits/opamp/miller_2stage/tb_tran.sp) | [Gain, bandwidth, GBW, unity frequency and PSRR](../circuits/opamp/shared/tb_ac.sp) |
| Bandgap | [Line regulation](../circuits/bandgap/shared/tb_dc.sp) | [Reference voltage, PVT spread, late span and power](../circuits/bandgap/dual_pnp/tb_tran.sp) | [PSRR at 1 kHz and 1 MHz](../circuits/bandgap/shared/tb_ac.sp) |
| LDO | [Line regulation](../circuits/ldo/shared/tb_dc.sp) | [Load regulation, droop, late span and power](../circuits/ldo/pmos_feedback/tb_tran.sp) | [PSRR at 1 kHz and 1 MHz](../circuits/ldo/shared/tb_ac.sp) |
| Buck | — | [Mean output, ripple, cycle span, load and supply power](../circuits/buck/synchronous_pwm/tb_tran.sp) | — |

- **OTA.** Apply ±1 mV differential input at 0.65 VDD common mode. Divide clamp current change by 2 mV for transconductance. Pulse response is V(3 ns) − V(0.4 ns) with 1 kΩ to midrail and 0.5 pF to ground.
- **Op-amp.** Subtract 0.65 VDD for DC follower error. Divide transient output change by 0.1 VDD for step gain. Tracking error is final mean minus 0.7 VDD.
- **LDO.** Load regulation and droop subtract the late mean and minimum respectively from the pre-step mean. `transient_error_v` uses the 1.8–2 µs mean minus 0.70 VDD. `output_error_v` uses a static supply sweep. Both post-step branches remain connected for DC and AC.
- **Supply.** Line regulation is signed output change divided by 0.01 VDD over 99–100% supply. The bandgap drives 10 MΩ. PVT spans use max minus min over three points, scored once at 25 °C.
- **AC.** Sweep 1 Hz–1 THz at 12 points per decade. Bandwidth is the first downward crossing 3.0103 dB below 1 Hz gain. GBW multiplies bandwidth by linear gain. Unity frequency uses the first falling 0 dB crossing. Mask missing crossings and dependent values.
- **Rejection.** Compare identical amplifier DUTs with 0.65 VDD common mode, midrail clamp through 10¹² H and 0.5 pF load. Subtract 1 V rail gain from balanced 1 V differential gain in dB at 1 kHz. For LDO and bandgap negate the dB rail transfer.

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

- **Sensor.** Divide output change by fractional strain change from −1% to +1%. Offset is midpoint minus VDD/2. AC uses zero strain and VDD-normalized output per unit strain.
- **Differential and filter.** Divide static output change by 0.02 VDD at 0.7 and 0.5 VDD common mode respectively. Sensor and differential step gains use the same divisor. Filter pass/stop gains are √2 × differential RMS / (0.05 VDD) at 1 and 20 MHz.
- **ADC and DAC.** For i = 0…7 use cᵢ = 8 × output / VDD. Report maximum absolute error, √(Σ(cᵢ − i)² / 8) across transient means and minimum signed adjacent step. Static DAC DNL is max |cᵢ₊₁ − cᵢ − 1| LSB.
- **Converter.** Divide final mean by VDD for ratio. Ripple is final peak-to-peak voltage. Settling shift subtracts the preceding mean.
- **Sampler and mux.** Use worst absolute tracking error at 0.25 and 0.75 VDD. Sampler droop subtracts final from initial high hold. Mux selection uses 0.2, 0.8, 0.2 VDD, with 0.6 VDD step divisor. Measure AC at midrail in track mode or with B selected.
- **Comparator and delay.** Margin is min(−negative differential, positive differential). Reset error is absolute residual differential. Match half-supply input and output crossings within each 10 ns edge window.

### Stability, noise, linearity and large-signal targets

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

The clockless ADC reports `max_rate_hz`. ENOB = (SNDR − 1.76) / 6.02. Matched devices expose systematic linearity errors only. Random comparator offset is outside this setup.

### Bench definitions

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

Phase 1 `idd_a` is current drawn. Phase 5 `i_vdd` has opposite sign. Supply power is VDD × draw, excluding ideal sources. The ideal filter has no modeled supply. Buck cycle span is the range of five means. Stored energy can raise the finite-window power ratio above one.

## Validation and recovery

Check [Phase 1](../data/releases/phase1/coverage.csv) and [Phase 5](../data/releases/phase5/coverage.csv) for breakdowns. The [training audit](training-audit.csv) covers 205 category–process rows. Verify offline with `python3 scripts/datasets.py --audit-training runs/training-audit.csv`.

### Source training measurements for the critical metric study

**513,793 new source labels raised the training total to 34,724,469.** The [remaining 907,067 gaps](target-recovery.csv) stay masked. No target test measurement changed.

- [OTA offsets](../circuits/ota/shared/tb_offset.sp). Revisit 232 observations with a bracket endpoint ≤1 pA. Sweep ±0.7 VDD in increments of 0.005 and 0.0025 VDD with Newton limits 0.1 and 0.05 V. Check both orders and independent first rows. Require one null at absolute input 0.2–0.7 VDD and currents of both signs above 1 pA on the 0.1 VDD grid. Compare at 0.1% or 1 pA and 1 µV.
- [Samples](../data/releases/phase1/offset_samples.csv.gz) and [batch checks](../data/releases/phase1/offset_checks.csv) confirm 121 offsets on 93 nonfunctional `symmetric_mirror` designs. GF180MCU contributed 86, SKY130 28, IHP six and FreePDK45 one. The other 111 remain missing.
- The [publisher](../src/anakim/dataset/recovery.py) derived 219,864 LDO transient errors and 146,904 RMS errors each for ADC and DAC on the source train split. Across all splits the respective counts are 443,844, 221,400 and 221,400.

Replay on the `6636d55` inputs after [qualification](#add-or-reproduce-metrics). On installed releases use the last two commands only.

```sh
python3 scripts/check_offsets.py --run-id source-offsets --jobs 4
python3 scripts/datasets.py --recover source-offsets --jobs 12
python3 scripts/datasets.py --audit-training runs/training-audit.csv --jobs 12
python3 scripts/audit_recovery.py --out runs/target-recovery.csv
```

### Observation audit and corrections

**70,095 corrected values on 70,053 observations.** Sizes, PVTs, IDs, splits and masks stayed fixed. Recompute affected benchmark scores before comparison.

- Following signed LDO output from nominal toward lower supply corrected 70,000 dropout readings, by up to 0.936 V. Interpolate at 98% of nominal output. For bandgap use either edge of the ±5% band.
- FreePDK3 DC screens used 50 and 25 mV Newton limits. [Confirmation](../src/anakim/simulation/dc_review.py) required both orders at 12.5 and 6.25 mV plus a singleton. The [Phase 1 register](../data/releases/phase1/point_results.csv) records 71 line-regulation changes and six DC errors. [Phase 5](../data/releases/phase5/point_results.csv) records nine differential gains and three transient rows with three changed outputs each.

Replay from the pre-audit releases with the original supply sweeps and sizing checks.

```sh
python3 scripts/check_dc_points.py --run-id check50 --dv 0.05 --jobs 8
python3 scripts/check_dc_points.py --run-id check25 --dv 0.025 --jobs 8
python3 scripts/check_dc_points.py --run-id check-final --confirm check50 check25 --jobs 8
python3 scripts/datasets.py --repair check-final --jobs 5
```

### Measurement outcomes

`outcomes(dataset, category)` follows `performance()` order. Verified zeros count as measured. Off-nominal spans and temperature coefficients are `nominal_only`. Inspect `<metric>_reason` for each eligible gap.

Initial confirmation restored 31,800 values. Wider DC sweeps recovered 101,061. A [timing review](../src/anakim/dataset/timing_review.py) rechecked 263 disputed values at their original deadlines. It recovered 249 numeric readings. The [sample register](../data/releases/phase1/timing_review_samples.csv.gz) and [batch evidence](../data/releases/phase1/timing_review_checks.csv) preserve raw IDs.

| Originally disputed metric | Reviewed | Confirmed numeric values | No qualifying crossing in the window | Continuing solver disagreement |
|---|---:|---:|---:|---:|
| `ldo.recovery_time_s` | 250 | 246 | 2 | 2 |
| `opamp.slew_fall_vps` | 11 | 1 | 2 | 8 |
| `opamp.slew_rise_vps` | 2 | 2 | 0 | 0 |
| **Total** | 263 | 249 | 4 | 10 |

### Extending the DC sweeps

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

Scan at 0.1 VDD, then resample brackets at 0.005 VDD in both orders with 0.1 and 0.05 V Newton limits. Recheck grid disagreements at 0.00125 VDD. Narrow excursions may escape the scan. Six FreePDK3 readings exceeded tolerance. [Isolated checks](dc-probe-checks.csv) reproduced the originals, which remain in the release.

### Retuning designs

**Alternative settings keep their own design IDs.** Never treat their measurements as recovered labels for the original design. The historical [grid search](../src/anakim/design/retune.py) used training designs only. Within one topology and process, require a setting that preserves all existing targets and functional conditions at each PVT. Rank by coverage, functional conditions, normalized distance and design ID.

| Audit `retune_outcome` | Designs | Result |
|---|---:|---|
| `complete` | 211,429 | All eligible metrics measured. 207,167 also passed functionality at every PVT. |
| `partial` | 39,922 | More metrics measured, some still missing. |
| `no_improvement` | 13,832 | No qualifying grid setting. |

Join `retune_design_id` to `design_id` within category and PVT. The [historical report](retune-coverage.csv) counts 1,448,548 of 1,673,225 physical training gaps covered. It predates the timing review, which classified four more gaps as physical. All [54 HSPICE checks](retune-checks.csv) reproduced values and masks. [Latch diagnostic](latch-window.csv) · [Imported circuits](benchmarks.md#training-grid-alternatives)

### Targeted parameter optimization

The remaining **224,677 gaps** map to 35 settings and only 279 distinct setting–PVT–metric combinations. The [first search](../configs/spaces/optimization.json) tested 5,664 vectors. All [34 finalists](../configs/spaces/finalists.json) passed functionality checks. The [selector](../src/anakim/design/optimization.py) retained 16 initial settings and 19 finalists. Held-out geometries and numerical disputes stayed excluded.

| Category | First search | Follow-up | Gaps covered | Selected settings |
|---|---:|---:|---:|---:|
| LDO | 69,184 | 20,624 | 89,808 | 17 |
| OTA | 6,152 | 111,727 | 117,879 | 13 |
| Op-amp | 278 | 3,400 | 3,678 | 3 |
| Comparator | 6,656 | 6,656 | 13,312 | 2 |
| **Total** | **82,270** | **142,407** | **224,677** | **35** |

Count each distinct setting once.

```python
from anakim.dataset import Dataset
from anakim.dataset.performance import optimized_settings

ldo = optimized_settings(Dataset("phase1"), "ldo")
assert ldo.design_id.nunique() == 17 and len(ldo) == 51
assert ldo.functionality.eq("functional").all()
```

The [generator](../src/anakim/simulation/optimization.py) kept connectivity, loads and PVTs fixed. The extended sizes below have no layout or stability guarantee.

| Category | Sizing change and interpretation |
|---|---|
| OTA | Varying `linp`, `lmir` and `ltail` restored phase crossings. The selected diode loads use 500 nm input channels in ASAP7 and 300 nm in FreePDK3, versus 20 and 15 nm originally. Treat these as model extrapolations. |
| LDO | To reach regulation and loop unity, the SKY130 pass device uses `ldrive=150` and `mdrive=1024` parallel devices of width 7 µm. GF180MCU uses eight at 280 nm. |
| Comparator | With `lch=150` at FF and −40 °C, SKY130 small-input delays were 1.192 ns for `p_latch` and 1.570 ns for `equalized_latch`. |
| Op-amp | The original sizing variables sufficed. Six of nine selected observations have negative phase margin despite passing functionality. |

### Longer transient checks

Of 6,561 [extended-window checks](../src/anakim/simulation/windows.py), 2,228 had repeatable late responses. These durations remain diagnostic. Keep original deadlines and the final 5% settling guard. [Phase 1](../data/releases/phase1/timing_checks.csv) · [Phase 5](../data/releases/phase5/timing_checks.csv)

| Measurement | Original → extended end | Checked | Late | Unsettled | Unstable | Other |
|---|---:|---:|---:|---:|---:|---|
| LDO startup | 10 → 40 µs | 3,891 | 1,572 | 1,284 | 1,027 | 8 within cutoff |
| LDO recovery | 20 → 50 µs | 2,560 | 656 | 1,118 | 786 | — |
| Op-amp settling | 10 → 40 µs | 26 | 0 | 9 | 15 | 2 small steps |
| Op-amp rise | 20 → 30 µs | 12 | 0 | — | 5 | 7 absent pairs |
| Op-amp fall | 25 → 35 µs | 8 | 0 | — | 1 | 7 absent pairs |
| Comparator small input | 130 → 580.1 ns | 64 | 0 | — | 0 | 64 absent decisions |

## Balanced circuit scales

Run `python3 scripts/circuit_scale.py` for [class counts](scale-classes.csv) or add `--roster` for the [historical benchmark](scale-topologies.csv). The 32 selected topologies use 132/4/8 train/validation/test designs per process.

| Scale | Transistors observed | Phase 1 | Phase 5 | Distinct designs | Observations | Source topologies | Held-out topologies |
|---|---:|---:|---:|---:|---:|---:|---:|
| Simple (<20) | 4–8 | 4 | 4 | 6,912 | 20,736 | 6 | 2 |
| Medium (21–100) | 36–99 | 4 | 4 | 6,912 | 20,736 | 6 | 2 |
| Large (101–499) | 146–320 | 4 | 4 | 6,912 | 20,736 | 6 | 2 |
| Very large (500–999) | 509–883 | 4 | 4 | 6,912 | 20,736 | 6 | 2 |
| **Total** | **4–883** | **16** | **16** | **27,648** | **82,944** | **24** | **8** |

For arrays, [seed 20261226](../configs/spaces/scale.json) selects 144 of 512 width, mirror and resistance triples per family and process. Keep `family_group_id` and splits common across sizes. The [generator](../src/anakim/design/scale.py) implements eight families in three sizes. [Sources](scale-sources.csv)

| Phase | Category | Implementations | DC input as fraction of VDD |
|---|---|---|---|
| 1 | [Linearizer](../circuits/linearizer/) | Offset differential pairs with active loads and resistive summation, with or without source degeneration | 0.55, 0.65, 0.75 |
| 1 | [Shunt](../circuits/shunt/) | Ladder-controlled networks with stacked NMOS branches or locally gated CMOS branches | 0.30, 0.60, 0.90 |
| 5 | [Flash](../circuits/flash/) | 3–6 bit threshold banks with one or two differential stages and a resistor-summed thermometer output | 0.25, 0.50, 0.75 |
| 5 | [Resistor DAC](../circuits/rdac/) | 3–7 bit strings with binary transmission-gate trees or stacked gates with off-state midpoint clamps | 0.25, 0.50, 0.75 |

Use a 10 MΩ load. Measure three voltages, signed endpoint slope, midpoint error relative to endpoint mean, midpoint power and peak power. Require monotonicity and ≥1% VDD swing, decreasing for shunts. The 24 arrays supplied 435,456 original DC values over 62,208 observations.

The [historical model](../scripts/benchmark_performance.py) used 12,672 source designs and 128 test designs. Its test overlaps the original 9,408-design comparison by 32. Keep their counts separate.

```python
from anakim.dataset import Dataset

ds = Dataset("phase5")
for kind in sorted({entry["category"] for entry in ds.roster.values()}):
    rows = ds.balanced(kind)
    print(kind, rows.design_id.nunique(), len(rows))
```

### Reproduce the expansion

Use fresh IDs after qualification. Full sweeps batch 24 designs, except the cold FreePDK3 883-transistor flash bank. Use batches of six, 0.1 V Newton limits and 500 iterations there. Only completed sweep pairs enter the release. For an existing installation run the final check.

```sh
python3 scripts/collect_scale.py --run-id scale-qualified --pilot --jobs 24
python3 scripts/collect_scale.py --run-id scale-bounded --jobs 24 --limit-step flash_preamp_6b freepdk3 -40
python3 scripts/datasets.py --scale scale-bounded scale-qualified
python3 scripts/datasets.py --audit-training runs/training-audit.csv
```

## Add or reproduce metrics

Add columns to the same two releases through [scripts/datasets.py](../scripts/datasets.py). Preserve unrelated measurements and assignments. Verify the [PDKs](../pdks/README.md), RC, devices, OTA and [analytic fixtures](../scripts/check_measures.py) first. Use fresh IDs and stay within the HSPICE license allocation.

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

Replay sizing in order with seed 20261225 and fixed finalists.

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

Check [Phase 1](../data/releases/phase1/optimization_checks.csv) and [Phase 5](../data/releases/phase5/optimization_checks.csv) for attempt hashes. Use `--from-archive` for historical export checks. Limited `--designs` and `--refine` runs cannot supply release labels. Both stages must verify before replacement. Previous files go to `runs/replaced/<run-id>/`.

After the initial campaigns, follow [benchmark imports](benchmarks.md#reproduction), [Git circuits](git-circuits.md#reproduction), [hierarchical systems](modules.md#reproduction), [blocks](blocks.md#reproduction), [source audit](source-audit.md#verification-and-reproduction) and [paired additions](paired-targets.md#reproduction).

### Numerical checks

- Compare three nominal training designs singly and in both orders for every pilot. Compare full sweeps in both orders. Before reuse, verify rendered decks, model cards, parameters and row maps.
- Apply the [metric tolerances](../src/anakim/simulation/performance.py), normally 0.1% relative with absolute floors including 1 fs, 1 pA, 1 pV/√Hz and 0.1 mV for code tones. Inspect listing times and stimulus boundaries. Mask conflicting crossings and both settling edges if either is disputed.
- Raised GMINDC rejects both sweeps. Retry with tighter current balance or smaller Newton steps. After matrix rebuilds retain only unaffected readings. Repeat unresolved rows in shorter sweeps or singly. Missing required rows block export.
- HSPICE V-2023.12-SP1 measured original functionality. N-2017.12-SP2 ran later benches. The [seventh-process expansion](icsprout55.md) and [circuit repairs](functional.md) used W-2024.09-SP1. FreePDK45 warnings remain under review. Independent FreePDK3 OTA checks confirmed 217 changed readings, shifting 15 training functionality labels and no evaluation labels.
- LDO recovery starts at 10.005 µs. A zero requires the whole response to stay within ±1% of the 19–20 µs mean. Later crossings must reproduce before the original deadline. Verify op-amp 20% and 80% crossings on the same transition.
- Buck `ripple_v`, `cycle_span_v` and `avg_v` retain default timestep controls. Prefer `steady_v` and `steady_ripple_v` for accuracy. See [solver sensitivity](precision.md#numerical-sensitivity), [circuit sources](circuit-sources.csv) and [simulation checks](plan.md#simulation-checks).
