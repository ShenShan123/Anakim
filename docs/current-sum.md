# PMOS input pairs and the current-mode bandgap

**The [follow-up study](functional.md) found working PMOS regulators and current-mode references on all seven processes.** It adds two direct-drive regulator schematics and 24 more `current_sum` designs per kit. All 168 new temperature coefficients passed startup checks. The 42 older disputes remain masked.

The original six processes gained 2,880 PMOS-input training designs and 864 bandgap designs in the first expansion. The four PMOS variants can now supply a full task of 100 examples and 32 queries per process. Independent startup checks identified 42 ambiguous bandgap temperature coefficients. Their other valid measurements remain available.

## Original draw

The [sampling plan](../configs/spaces/analog_extension.json) adds designs on the eight characterized widths or fin counts per process. Each row below describes one topology on one process. Keep the original evaluation designs in place.

| Topology | Previous train | Added train | Final train / validation / test |
|---|---:|---:|---:|
| `git_alfio_raffc_deg`, `git_fan_smc_deg` | 8 each | 124 each | 132 / 2 / 2 |
| `ag_basic` | 24 | 108 | 132 / 4 / 4 |
| `git_lead_ldo` | 8 | 124 | 132 / 2 / 2 |
| `current_sum` | 0 | 132 | 132 / 4 / 8 |

The [sampler](../src/anakim/simulation/analog_extension.py) reserves every prior geometry in each family. The two OTAs share a training draw. The lead-compensated regulator first takes the remaining 16 training geometries of its parent and then shares the next 108 with it. The [original licenses](git-circuits.md#sources-and-changes) still apply.

The new [current-mode circuit](../circuits/bandgap/current_sum/dut.sp) uses a transistor amplifier to sense two branches. With equal sense voltages, the mirror sums a current proportional to the smaller emitter voltage and one proportional to the difference between the emitter voltages. A 120 kΩ resistor converts the mirrored current to voltage. Finite amplifier gain, startup, mirror error and loading can all affect this voltage. The two bipolar devices still use a generic external PNP model with a 1:8 area ratio. The resistors and capacitors are ideal. This is a schematic experiment with limited process fidelity.

## Results and regulator limits

All 11,232 observations completed. Of 197,472 eligible final values, 178,117 were measured. This includes valid measurements from nonfunctional observations.

| Added observations | Functional / total | Measured final values | Missing |
|---|---:|---:|---:|
| OTA | 4,208 / 4,464 | 78,466 | 7,838 |
| LDO | 42 / 4,176 | 72,045 | 11,475 |
| Bandgap | 2,564 / 2,592 | 27,606 | 42 |

Only GF180MCU produced functional LDO observations, both in the original draws (8/792 across all splits) and the additions (42/4,176). The [load-step test](../circuits/ldo/pmos_feedback/tb_tran.sp) requires output between 65% and 75% of supply before and after the step. Just 52 observations met the first check, 53 the second and 42 both. Those 42 also met the ripple limit. The [longer test](../circuits/ldo/shared/tb_load.sp) found 61 within the same voltage band at both 9–10 and 19–20 µs. Waiting longer explains little of the shortfall.

The 100/400 kΩ divider senses about 80% of the output, so a 0.56 VDD reference targets 0.70 VDD. A [separate drive check](performance/extension/ldo-drive.csv) varied the reference from 0.55 to 0.57 VDD on three training designs per cell. All 36 center readings matched the production DC results. In the 15 cases where output changed by more than 1 µV, the PMOS gate voltage fell and output rose as expected. The other 21 barely responded. This check found no clear polarity reversal.

The [regulator adaptation](../circuits/ldo/ag_basic/dut.sp) ties transistor widths, fixes pass multiplicity at eight and uses the standard PMOS model for the gate driver. The [upstream design](https://github.com/CODA-Team/AnalogGym/blob/0a9d1390ade361e2b4a2d33181e22367edbb8afc/AnalogGym/Low%20Dropout%20Regulator/spice_netlist/LDO_netlist.txt) uses distinct mirror ratios and a low-threshold driver. On GF180MCU, the median pass-to-tail width ratio including multiplicity was 26 among functional observations and 6.4 among failures. These are associations within the sampled space. The [controlled experiment](functional.md#regulator-design) found that changing widths and mirror ratios alone left both SKY130 and ICsprout55 without a nominal pass.

## Temperature verification

The [DC bench](../circuits/bandgap/shared/tb_temp.sp) measures the maximum, minimum and mean reference voltage at the nominal process corner over 12 temperatures from −40 to 125 °C in 15 °C steps. The temperature coefficient is the voltage span divided by the mean and by 165 °C, multiplied by one million. A valid result requires a mean above 1% of the supply.

Multiple operating points can satisfy the same DC equations. At −25 °C one IHP design gave 0.1460 V in a direct solve and 0.3164 V after power-up. Initializing the two emitter voltages near conduction let the solver reach the startup solution. The [printed voltages](performance/extension/current-sum-temperature.csv) agree with an independent 1 ns maximum-step ramp to within 0.1 nV at all 12 temperatures. This numerical match applies only to that example.

For every design we repeated the [50 ns supply ramp](../circuits/bandgap/shared/tb_start.sp) at each temperature, averaging the output from 9 to 10 µs. We reconstructed the three voltage statistics, using trapezoidal integration for the mean. A difference above the larger of 1 µV and 0.1% of the larger magnitude triggers a dispute. The two orders and one standalone design per kit also had to agree. The 10,368 temperature points per batch order are diagnostic simulations, separate from the three observations per design in the dataset.

The [temperature checks](../data/releases/phase1/temperature_checks.csv) include both campaigns. Select `ramp_run == "analog-ramps"` for the original 864 designs. The records retain the DC statistics, ramp samples, row mappings and evidence hashes. In 24 ASAP7 and 18 FreePDK3 designs one or more statistics disagreed. Only the nominal `tempco_ppm_c` is masked with reason `solver_disagreement`. The ramp supplies no replacement label. Separate circuit measurements can still be sensitive to initial conditions. No silicon or post-layout validation was performed.

## Reproduction

Follow the [collection and publication commands](icsprout55.md#reproduction) with HSPICE W-2024.09-SP1. All 558 nominal singleton comparisons agreed with the grid. The [waveform checks](performance/extension/analog-waveforms.csv) reconstructed 54 voltages from 3,990 printed samples. The largest absolute difference was 3.61 µV.

We replayed 930 pilot and 2,258 production attempts, including 1,000 extra runs to isolate rows after matrix reordering. Of the production attempts, 1,327 contained warnings, including device parameters, unused Verilog-A variables, large test inductors and DC convergence retries. The [solver settings](../configs/spaces/analog_solvers.json) record shorter batches, solver controls and IHP emitter guesses. No accepted attempt required increased DC conductance. Measurement thresholds, geometry and process models stayed fixed.

After collection, use these commands to replay the raw logs and regenerate the diagnostic tables. For fresh simulations of the two diagnostics, omit `--verify` on the last two commands and give them fresh run IDs.

```sh
python3 scripts/collect_analog_extension.py --pilot --run-id analog-qualify --verify
python3 scripts/collect_analog_extension.py --run-id analog-grid --verify
python3 scripts/collect_analog_extension.py --run-id analog-traces --waveforms analog-qualify --verify
python3 scripts/collect_analog_extension.py --run-id analog-ramps --ramps --verify
python3 scripts/check_reference_temperature.py --pilot analog-qualify --run-id analog-thermal --verify
python3 scripts/check_ldo_drive.py --run-id analog-drive --verify
```
