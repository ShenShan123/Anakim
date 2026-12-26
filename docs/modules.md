# Hierarchical analog systems

The [roster](../configs/spaces/modules.json) contains **48 schematics from 12 architectures in eight circuit classes**. Four classes are new. Each architecture has two large implementations (101–499 transistors), one very large implementation (500–999) and one extra-large implementation (1,000 or more). A design also needs different functional modules to qualify as extra large. The [graph checks](../src/anakim/design/scale.py) require at least two distinct subcircuit types beyond the library gates and an instance path through at least two subcircuit calls. The [generator](../src/anakim/design/modules.py) applies this check to all 48 circuits.

The [eight added variants](../configs/spaces/module_candidates.json) bring the [complete inventory](scale-classes.csv) to 39 large, 20 very large and 16 extra-large topologies. The [four-size candidate selection](dataset.md#four-size-design-candidates) includes every extra-large schematic. All observations are in the standard Phase 1 and Phase 5 tables.

## Architecture and sources

The following counts are for the largest implementation of each architecture. Count MOS instances after expanding the hierarchy. Each smaller implementation uses the same module connections with fewer addressable paths, branches or ladder taps.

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

Ideal sources implement conversion from normalized code to row and column controls, the flash comparator transfer and reference buffers, and the limited sensor amplifier. Buffered selection, CMOS switching and the gain-bank amplifiers use explicit MOS devices. The graph records ideal blocks in `behavioral` and preserves their sensed nets in `control_nets`. Power covers the VDD source alone. An ideal dependent source can deliver power outside this budget.

## Sizing and splits

Each topology uses all six pinned processes. Seed 20261230 selects 12 distinct triples per class and process from the [eight characterized sizes for each polarity](../configs/spaces/ota_5t/) and [eight resistance scales](../configs/spaces/scale.json). The NMOS variable `width` and PMOS variable `mir` use nanometres or integer fins as specified by the model. The `rk` variable scales resistance in kΩ. The equations in each DUT apply branch and path-count factors to this scale. The original legal sizing grid stays available.

Each class shares a topology cluster across sizes and styles. All members use the same eight training, two validation and two test settings per process. Keep `family_group_id` intact across styles and all three conditions. Each schematic has separate design IDs. For holdouts exclude the entire cluster and target process independently. Twelve settings per cell cannot support the 100-example evaluation budget.

## DC targets

The [linearizer, shunt, flash and resistor DAC fixtures](dataset.md#balanced-circuit-scales) measure three control values with a 10 MΩ load. The flash output here is the selected reference level.

The four new classes use five normalized controls at ¼, ⅜, ½, ⅝ and ¾ of VDD. A sixth point returns to the midpoint and doubles load conductance. The gain bank adds a seventh point at the midpoint with the normal load. It changes the analog input from 0.7 to 0.3 VDD. Each control selects a code or channel. The [target registry and calculations](../src/anakim/performance/arrays.py) preserve signed output differences.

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

Functionality requires nondecreasing outputs at the five controls and at least 1% VDD endpoint swing. The gain bank also needs positive signal gain. Each metric has its own validity mask. A missing load-current reading leaves the output-based functionality check usable. Specification evaluation, settling, switching energy and exhaustive code sweeps remain open for these systems.

### DC operating points, output impedance and noise

All eight classes publish `power_low_input_w` and `power_high_input_w`, using −VDD × I(Vsup) at the normal load. The four five-point systems also publish `power_quarter_span_w`, `power_three_quarter_span_w`, `output_quarter_span_v` and `output_three_quarter_span_v` at ⅜ and ⅝ of VDD. The gain bank exposes `output_low_signal_v` at 0.3 VDD analog input. Together with the original output, midpoint power and heavy-load columns these preserve the full measured DC curves. Power is signed and covers the modeled VDD source.

The port fixtures inject a noiseless 1 A small-signal current at the output with all controls held at their DC midpoint. The gain bank holds its analog input at 0.7 VDD. The load is 10 MΩ for the original four array classes, 5 kΩ for the power gate and current DAC, and 100 kΩ for the gain bank and sensor hub. Output magnitude gives `loaded_zout_1khz_ohm` and `loaded_zout_1mhz_ohm`. Output-referred noise density, including load-resistor noise, gives `output_noise_1khz_vrthz` and `output_noise_1mhz_vrthz` in V/√Hz. These are measurements at two frequencies. [Analytic fixture](../circuits/smoke/loaded_port.sp) · [Gain-bank fixture](../circuits/gainbank/shared/tb_port.sp)

HSPICE measured all four port values at **77,544 observations** from 87 topologies on six processes. Qualification covered three independent nominal training designs and both batch orders at every topology–process pair. All 1,566 standalone cases matched production within 0.1% relative tolerance or the absolute floors of 1 µΩ and 1 pV/√Hz. The 3,726 production batches each passed in forward and reverse order. Together with the DC probes, these runs supplied 498,096 additional values in 65 category–metric pairs. HSPICE and ngspice also reproduced the impedance and thermal noise of the analytic RC fixture at both frequencies.

Three FreePDK3 gain-bank pilot attempts failed with the solver settings used for their DC control sweeps. The port fixture converged with current-balance checking, a 300-iteration limit and a 0.1 V Newton step. Repeating the standalone and reordered runs confirmed the repair. The registers also identify 22 interrupted production attempts whose replacements passed. The `port_run_id`, `port_batch` and `port_row_id` fields join a published observation to its accepted sweep. [Phase 1 port evidence](../data/releases/phase1/array_port_checks.csv) · [Phase 5 port evidence](../data/releases/phase5/array_port_checks.csv)

## Measured results

The initial DC collection covered 288 topology–process combinations, 3,456 designs and **10,368 observations**. HSPICE supplied **117,504 of 117,504 original DC target values**. Phase 1 and Phase 5 each gained 24 topologies, 1,728 designs, 5,184 observations and 58,752 values. Of the observations, 9,945 passed the response checks and 423 failed them. Both tables below describe that initial DC run. The [current class and process audit](module-coverage.csv) includes the subsequent output, power, noise and impedance targets.

| Process group | Designs | Observations | Measured | Missing | Functional | Nonfunctional |
|---|---:|---:|---:|---:|---:|---:|
| Real | 1,728 | 5,184 | 58,752 | 0 | 4,844 | 340 |
| Predictive | 1,728 | 5,184 | 58,752 | 0 | 5,101 | 83 |
| **Total** | 3,456 | 10,368 | 117,504 | 0 | 9,945 | 423 |

The six processes use the same PVTs as the existing collections. All use nominal VDD, with FF at −40 °C, TT at 25 °C and SS at 125 °C except for FreePDK3, which uses TT at all three temperatures. Report real and predictive processes separately.

| Class | Topologies | Observations | Measured values | Nonfunctional | Rejected production attempts |
|---|---:|---:|---:|---:|---:|
| `currentdac` | 8 | 1,728 | 24,192 | 4 | 0 |
| `flash` | 4 | 864 | 6,048 | 0 | 0 |
| `gainbank` | 8 | 1,728 | 22,464 | 124 | 0 |
| `linearizer` | 4 | 864 | 6,048 | 295 | 0 |
| `powergate` | 8 | 1,728 | 24,192 | 0 | 0 |
| `rdac` | 4 | 864 | 6,048 | 0 | 6 |
| `sensorhub` | 8 | 1,728 | 22,464 | 0 | 0 |
| `shunt` | 4 | 864 | 6,048 | 0 | 0 |

HSPICE N-2017.12-SP2 qualified three training designs per topology and process at 25 °C, each run alone, together and in reverse order. The two `benchmark_pilot.csv` files record 1,440 verified runs. Production accepted 1,834 runs across 864 topology–PVT combinations. The registers retain six rejected production attempts alongside their replacements. Compare probes at 0.1% relative tolerance with floors of 1 µV and 1 pA. The [batch settings](../configs/modules_batches.json) limit the two largest FreePDK3 flash circuits to three and two designs per sweep. The 48- and 80-leg FreePDK3 gain banks at −40 °C also use pairs because individual training designs took over 200 seconds. The 40-, 72- and 128-tap ASAP7 matrix DACs at FF and −40 °C use three designs per batch. All other accepted batches contain 12 designs.

The first flash pilot had eight unsuccessful checks. A later interruption left 38 production runs without verified records. They were run again with the same inputs. The three larger ASAP7 matrix DACs recorded failed probes in both orders. We stopped those six attempts and preserved their partial output hashes. Raising the DC iteration limit from 120 to 300 and limiting Newton steps to 0.1 V recovered all six probes in 24 short forward and reverse runs. No partial result supplies a label. The complete raw audit compared 864 nominal standalone cases to production by design and condition and checked the response labels in both sweep orders.

The first flash prototype let the selected switch load the comparison ladder. Some training solves depended on sweep order or raised GMINDC. The final comparator thresholds lie half a step below their respective taps and unity buffers isolate the selected references. In the gain bank, weak training responses led to a tenfold increase in the input and feedback resistances with the same nominal ratios. A FreePDK3 gain-bank training solve took 25,289 iterations. Limiting Newton steps to 25 mV with `converge=1`, `absi=1e-14` and `reli=1e-7` reduced it to 703 iterations. All output changes were under 4 nV for that comparison. Only the final circuit and solver settings contribute to the accepted qualification results.

The [Phase 1](../data/releases/phase1/attempts.csv) and [Phase 5](../data/releases/phase5/attempts.csv) registers include deck, row, raw measurement and listing hashes. Model and solver warnings affected 743 production runs. In particular the simulator ignored the FreePDK3 `prwg` parameter and warned about small FreePDK45 `Acde` values. Reproducible sweep order does not establish model accuracy. The SKY130 installation lacked optional node metadata. The simulation files matched the pinned hashes.

## Reproduction

The size extension adds two implementations of each of four architectures. The distributed linearizers have 256 and 1,088 transistors, the segmented shunts 240 and 1,080, the matrix DACs 236 and 1,052, and the direct sensor hubs 368 and 1,124. All eight preserve their family’s first 12 sizing and split assignments. Seed 20261231 selects 12 additional settings per process from the remaining legal grid. At 24 settings, six processes and three conditions, this contributes 1,152 distinct designs and 3,456 observations. All 53,568 eligible target values were measured, including the observations from 306 nonfunctional responses. The standalone DC readings and functionality checks matched production on 144 nominal designs. [Extension audit by class and process](module-candidate-coverage.csv)

From the preceding release and its pinned source checkout, verify the generated schematics, qualify the standalone and reordered runs, then append the DC measurements. Omit `--check` from the import command to regenerate the schematics and configuration. After DC publication, the port collector reads the full population from both release manifests. The timing review uses the original disputed rows and can run independently. Use fresh run names for a new collection.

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

Follow the [workspace and qualification instructions](measurements.md#add-or-reproduce-metrics). The checks below verify an existing checkout. Use `--download` once to obtain missing source files.

```sh
python3 scripts/import_git.py --modules --download --check
python3 scripts/datasets.py --audit-training runs/training-audit.csv
python3 scripts/audit_imports.py --modules
python3 scripts/circuit_scale.py
```

To replay collection against the two datasets immediately after the [earlier Git campaign](git-circuits.md#reproduction), use fresh run IDs. The two collection commands require HSPICE and the pinned device models. Publication validates both staged datasets before installing them. Repeating the installation on a populated release would duplicate topology IDs and is rejected.

```sh
python3 scripts/collect_benchmarks.py --modules --pilot --run-id systems-check --jobs 12
python3 scripts/collect_benchmarks.py --modules --run-id systems-full --jobs 12 --settings configs/modules_batches.json
python3 scripts/datasets.py --benchmarks systems-full systems-check --jobs 8
```

For a direct graph and measurement join, use the same topology key in both tables.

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
