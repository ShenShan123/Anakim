# Hierarchical analog systems

**The original 48 schematics yielded 117,504 of 117,504 DC targets.** HSPICE measured 3,456 designs at 10,368 operating points. Of these, 423 failed functionality checks. [Eight later variants](../configs/spaces/module_candidates.json) added 1,152 designs and 53,568 values. All 16 extra-large circuits appear in the [four-size selection](dataset.md#four-size-design-candidates).

[Initial cohort](module-coverage.csv) · [Additional variants](module-candidate-coverage.csv) · [Size inventory](scale-classes.csv) · [Reproduction](#reproduction)

## Architecture and sources

The [roster](../configs/spaces/modules.json) covers 12 architectures in eight classes. Counts below refer to the largest implementation of each architecture.

| Phase | Class and extra-large schematic | MOS | Signal path |
|---|---|---:|---|
| 1 | [Power gate, single header](../circuits/powergate/sys_powergate_header_88/dut.sp) | 1,088 | Row and column controls drive unary selection gates. PMOS headers feed a resistive distribution grid in groups of eight. |
| 1 | [Power gate, stacked header](../circuits/powergate/sys_powergate_stack_88/dut.sp) | 1,176 | Each header adds an isolation transistor and a weak return to the supply. |
| 1 | [Gain bank, open](../circuits/gainbank/sys_gainbank_open_80/dut.sp) | 1,076 | The decoder programs input conductance through transmission gates. Two CMOS amplifiers with local feedback drive the load. |
| 1 | [Gain bank, parked](../circuits/gainbank/sys_gainbank_park_80/dut.sp) | 1,236 | Complementary switches connect inactive legs to a shared midrail divider. |
| 1 | [Distributed linearizer](../circuits/linearizer/sys_linearizer_distributed_256/dut.sp) | 1,024 | A reference string biases inverter stages with local feedback. Eight stages feed each bus. Resistive combiners sum the buses. |
| 1 | [Segmented shunt](../circuits/shunt/sys_shunt_segmented_208/dut.sp) | 1,040 | NAND stages sense the input and individual ladder taps. Gated pull-down paths feed terminated buses and a common pull-up. |
| 5 | [Current DAC, steering](../circuits/currentdac/sys_currentdac_steer_80/dut.sp) | 1,153 | A diode-connected PMOS sets a shared bias. Selected current cells drive the output while the others drive a dummy load. |
| 5 | [Current DAC, gated bias](../circuits/currentdac/sys_currentdac_gate_80/dut.sp) | 1,233 | Selection gates connect each current source to the bias or park its gate at VDD. |
| 5 | [Sensor hub, direct](../circuits/sensorhub/sys_sensorhub_direct_96/dut.sp) | 1,040 | One-hot selection connects one of 96 resistive bridges to a differential readout. |
| 5 | [Sensor hub, guarded](../circuits/sensorhub/sys_sensorhub_guard_64/dut.sp) | 1,088 | Each path uses two series switches with a midpoint clamp for deselected channels. |
| 5 | [Matrix resistor DAC](../circuits/rdac/sys_rdac_matrix_128/dut.sp) | 1,120 | Buffered row and column controls select one transmission gate on a resistor string. A bank bus routes its tap to the load. |
| 5 | [Flash edge encoder](../circuits/flash/sys_flash_edge_128/dut.sp) | 1,532 | Half-step comparators form a thermometer word. Neighboring decisions select one buffered reference through a switched boundary detector. |

The [pinned SkyWater high-density library](https://github.com/google/skywater-pdk-libs-sky130_fd_sc_hd/tree/ac7fb61f06e6470b94e8afdf7c25268f62fbd7b1) supplies the inverter, buffer and NAND transistor connections. The [source pins](../configs/git_sources.json) record file hashes. The cells are copyright 2020 The SkyWater PDK Authors under [Apache 2.0](licenses/benchmarks/SkyWater-HD-Apache-2.0.txt). The adaptation ties wells to the rails and substitutes process-specific MOS models, sizes and channel lengths, including the standard PMOS mapping for high-threshold devices. Anakim supplies the analog networks, hierarchy, stimuli and loads. These are schematic simulations without extracted layout parasitics.

Ideal sources provide decoding, comparator transfer, reference buffers and the limited sensor amplifier. The graph records `behavioral` and `control_nets`. Only VDD supply power is metered. Dependent sources can supply additional power.

## Sizing and splits

Each process uses [eight characterized sizes per polarity](../configs/spaces/ota_5t/) and [eight resistance scales](../configs/spaces/scale.json). `width` and `mir` specify NMOS and PMOS sizes in nm or fins. `rk` scales resistance in kΩ.

Seed 20261230 gives 8/2/2 train/validation/test settings per class and process. Members share `family_group_id` across styles, sizes and PVTs. The eight additional variants kept these 12 settings and added 12 more with seed 20261231. Neither group supports K = 100.

## DC targets

Linearizer, shunt, flash and resistor DAC fixtures use three controls with a 10 MΩ load. Flash measures the selected reference. The other four classes use VDD fractions ¼, ⅜, ½, ⅝ and ¾, then repeat the midpoint at twice the load conductance. The gain bank also changes its signal from 0.7 to 0.3 VDD at normal load.

| Targets | Definition |
|---|---|
| `output_low_input_v`, `output_mid_input_v`, `output_high_input_v` | Outputs at ¼, ½ and ¾ under the regular load |
| `dc_gain`, `midpoint_error_v` | Endpoint difference divided by 0.5 VDD in V/V, and midpoint minus the endpoint mean in V |
| `supply_power_w`, `peak_power_w` | Midpoint power and maximum across the five regular control settings, each using −VDD × I(Vsup) |
| `minimum_step_v`, `max_line_error_v` | Smallest signed successive output change and maximum absolute departure from the endpoint line over the five points |
| `loaded_output_v`, `load_droop_v`, `loaded_power_w` | Output under double conductance, normal midpoint minus loaded output, and loaded supply power |
| [Power gate](../circuits/powergate/shared/tb_dc.sp) | `rail_drop_v` is VDD minus the midpoint. `load_power_w` is the squared midpoint voltage divided by 5,000 Ω. |
| [Gain bank](../circuits/gainbank/shared/tb_dc.sp) | `signal_gain` is the midpoint output difference between high and low analog inputs divided by 0.4 VDD with a 100 kΩ load. |
| [Current DAC](../circuits/currentdac/shared/tb_dc.sp) | `midscale_current_a` and `current_span_a` divide the midpoint voltage and endpoint difference by 5,000 Ω. |
| [Sensor hub](../circuits/sensorhub/shared/tb_dc.sp) | `readout_error_v` is the maximum absolute difference between the output with a 100 kΩ load and the ideal unloaded response VDD × (0.5 + 0.75 × (q − 0.5)) for normalized address q. |

[Functionality](../src/anakim/performance/arrays.py) requires nondecreasing outputs and ≥1% VDD endpoint swing. Gain banks also need positive signal gain. Each metric has its own mask. Settling, switching energy and exhaustive code behavior remain unverified.

### DC operating points, output impedance and noise

All classes include low- and high-input power, −VDD × I(Vsup). Five-point classes include the intermediate voltages and powers. The gain bank includes low-signal output voltage.

Inject a noiseless 1 A AC current at the output with midpoint controls. Hold the gain-bank signal at 0.7 VDD. Use 10 MΩ for the original four arrays, 5 kΩ for power gates and current DACs, 100 kΩ for gain banks and sensor hubs. Record loaded impedance and output noise including the load at 1 kHz and 1 MHz. [RC fixture](../circuits/smoke/loaded_port.sp) · [Gain-bank fixture](../circuits/gainbank/shared/tb_port.sp)

Across 87 topologies, all four port values were measured at 77,544 observations. The 1,566 singletons and 3,726 paired batches matched within 0.1% or 1 µΩ and 1 pV/√Hz. Join `port_run_id`, `port_batch` and `port_row_id` to [Phase 1](../data/releases/phase1/array_port_checks.csv) or [Phase 5](../data/releases/phase5/array_port_checks.csv).

## Measured results

Original DC campaign, HSPICE N-2017.12-SP2.

| Process group | Designs | Observations | Measured | Missing | Functional | Nonfunctional |
|---|---:|---:|---:|---:|---:|---:|
| Real | 1,728 | 5,184 | 58,752 | 0 | 4,844 | 340 |
| Predictive | 1,728 | 5,184 | 58,752 | 0 | 5,101 | 83 |
| **Total** | 3,456 | 10,368 | 117,504 | 0 | 9,945 | 423 |

- Compare the 864 nominal standalone cases and both sweep orders within 0.1% or 1 µV and 1 pA. Use the [qualified batch sizes](../configs/modules_batches.json).
- Order-dependent flash responses led to buffered references and thresholds half a step below the taps. Weak gain-bank responses led to tenfold resistance increases at fixed ratios.
- Six failed ASAP7 matrix DAC attempts recovered with 300 DC iterations and 0.1 V Newton steps. Three FreePDK3 gain-bank port attempts also required current-balance checks. Keep partial and interrupted runs out of labels.

## Reproduction

Verify the checkout first. Use `--download` only for missing source files.

```sh
python3 scripts/import_git.py --modules --download --check
python3 scripts/datasets.py --audit-training runs/training-audit.csv
python3 scripts/audit_imports.py --modules
python3 scripts/circuit_scale.py
```

To replay from the [Git campaign](git-circuits.md#reproduction), use [licensed HSPICE](measurements.md#add-or-reproduce-metrics), pinned models and fresh IDs. Publishing twice would duplicate topology IDs.

```sh
python3 scripts/collect_benchmarks.py --modules --pilot --run-id systems-check --jobs 12
python3 scripts/collect_benchmarks.py --modules --run-id systems-full --jobs 12 --settings configs/modules_batches.json
python3 scripts/datasets.py --benchmarks systems-full systems-check --jobs 8
```

For the eight additional variants, verify and append the DC data before collecting ports across both releases. The timing review runs independently.

```sh
python3 scripts/import_git.py --module-candidates --check
python3 scripts/collect_benchmarks.py --module-candidates --pilot --run-id candidates-pilot --jobs 8
python3 scripts/collect_benchmarks.py --module-candidates --run-id candidates-grid --settings configs/module_candidate_batches.json --jobs 8
python3 scripts/datasets.py --benchmarks candidates-grid candidates-pilot --jobs 8
python3 scripts/check_measures.py --run-id port-fixtures
python3 scripts/collect_benchmarks.py --array-ports --pilot --run-id ports-pilot --jobs 8
python3 scripts/collect_benchmarks.py --array-ports --run-id ports-grid --jobs 8
python3 scripts/confirm_measurements.py --disputed-only --run-id timing-check --jobs 8
python3 scripts/datasets.py --array-ports ports-grid ports-pilot --timing-review timing-check --jobs 8
```

Join graph and measurements by topology.

```python
from anakim.dataset.phases import Dataset

ds = Dataset("phase5")
top = "sys_sensorhub_guard_64"
graph = ds.load("graphs")[top]
print(sorted(graph["blocks"]))
rows = ds.table("sensorhub")
selected = rows[rows.topology == top]
assert selected.design_id.nunique() == 72 and len(selected) == 216
print(selected.groupby("pdk").readout_error_v.median())
```
