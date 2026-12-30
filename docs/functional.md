# Working regulators and bandgaps on seven processes

**Both revised LDOs and the current-mode bandgap passed all 1,512 new functionality checks.** Each circuit has 24 new designs on each of seven processes, measured at three operating points. All 168 new bandgap temperature coefficients agreed with independent startup simulations. The 42 historical disputes remain masked.

**This campaign gave ICsprout55 functional training examples in all 42 categories.** See the [subsequent pretraining audit](pretraining.md) for the current draw. The seven previously empty categories passed 410 of 420 new checks. The ten failures all occurred at the slow corner at 125 °C. The separate 55 nm `pmos_input` draw passed all 72 checks.

These are HSPICE results for deliberately selected sizing ranges. They do not estimate manufacturing yield, guarantee specification compliance or measure predictor accuracy.

[Per-cell results](performance/functional/functional.csv) · [Release audit](performance/functional/audit.json) · [Training and holdouts](#training-and-holdouts) · [Reproduction](#reproduction)

![Range and median output voltage and temperature coefficient by process](performance/functional/operating-ranges.svg)

The shaded band marks the 65–75% supply window. Each process contributes 144 regulator observations and 24 nominal temperature coefficients. The dashed line marks the 70% regulator target.

## Regulator design

The [original six-kit expansion](current-sum.md#results-and-regulator-limits) had 42 functional observations out of 4,176. To distinguish sizing from gate drive, we applied the same 24 input settings to both original schematics and their two revisions on each kit. The table shows nominal passes out of 48 per kit. We used the [same supply ramp, reference, load step and measurement windows](../circuits/ldo/pmos_feedback/tb_tran.sp).

| Process | Original tied widths | Mirror ratios | Ratios and independent widths | Direct drive with scaled inputs |
|---|---:|---:|---:|---:|
| SKY130 | 0 | 0 | 0 | 48 |
| GF180MCU | 0 | 40 | 9 | 48 |
| IHP SG13G2 | 0 | 46 | 48 | 48 |
| FreePDK45 | 0 | 48 | 46 | 48 |
| ASAP7 | 0 | 0 | 22 | 48 |
| FreePDK3 | 0 | 48 | 48 | 48 |
| ICsprout55 | 0 | 0 | 0 | 48 |

The [control experiment](../scripts/check_ldo_sizing.py) restores 2×, 4× and 8× branch multiplicities from the [AnalogGym source](benchmarks.md). It then draws five separate widths for the NMOS mirror, gate pull-up, driver, sink and reference. These [1,008 nominal control readings](performance/functional/sizing.csv.gz) are diagnostics. Independent widths helped ASAP7 but reduced GF180MCU passes. Neither sizing change by itself gave a working SKY130 or ICsprout55 sample.

- [ag_direct](../circuits/ldo/ag_direct/dut.sp) and [git_lead_direct](../circuits/ldo/git_lead_direct/dut.sp) connect the amplifier mirror output directly to the pass gate. This removes the voltage headroom required by the extra follower. The pass device and input pair use four parallel devices each. The compensation capacitor connects the pass gate to the output. The lead variant also has a capacitor across the upper feedback resistor.
- Lowering both error amplifier input voltages gave the PMOS pair more headroom. The pair now compares 0.80 × Vref with 0.64 × Vout. At Vref = 0.56 × VDD, the intended output is still 0.70 × VDD. With direct gate drive and the original input voltages, only 3/24 basic and 2/24 lead-compensated regulators passed the cold SKY130 screen. The new dividers brought both to 24/24. The reference is ideal and supplies its own divider current.
- The [training sampler](../src/anakim/simulation/functional.py) draws the input pair and mirror from the upper part of the characterized width grid and uses 0.68, 1 or 1.5 pF compensation. The lowest FreePDK3 biases gave weak drive at 125 °C, so the new draw uses 0.14–0.23 VDD there. Original legal bounds and earlier designs remain available.

Across all 1,008 direct-drive observations, average output ranged from 66.39% to 72.72% of VDD before the load step and 65.48% to 71.38% after it. Late ripple stayed below 0.45% of VDD. The original limits are 65–75% and 3% respectively. The smallest measured loop phase margin was 28.08°. Passing the basic voltage checks does not establish adequate stability margin for a particular application.

Separately, the existing [pmos_input](../circuits/ldo/pmos_input/dut.sp) circuit passed all 72 additional ICsprout55 checks with 0.50–0.58 VDD bias and 0.10–0.30 pF compensation. Two cold-corner recovery times lack a qualifying crossing and retain their missing-value flags.

## Bandgap startup and temperature

The [current_sum schematic](../circuits/bandgap/current_sum/dut.sp) is unchanged. The new draw pairs the two largest characterized branch widths with smaller amplifier devices. The earlier training disputes occurred mostly in narrow branches. At −40 °C, four screened one-fin ASAP7 amplifier designs approached the rail. We use two or three fins and 180, 270 or 390 kΩ bias resistance on ASAP7. Other kits use the three smallest amplifier sizes and 120, 180 or 270 kΩ. The reference weight ranges from 6 to 12 on the existing grid.

All 504 observations met the [original reference, emitter difference and ripple checks](../src/anakim/performance/transient.py). The nominal DC sweep measures 12 temperatures from −40 to 125 °C. Each independent run starts from zero supply and measures the reference at 9–10 µs. The [temperature table](../data/releases/phase1/temperature_checks.csv) records the 2,016 new startup voltages under `fix55-ramps`. The minimum, maximum and trapezoidal mean agreed with DC within the larger of 1 µV and 0.1% of magnitude for all 168 designs. Computing a coefficient from the startup samples for comparison gave a maximum absolute difference of 1.49 ppm/°C. The median DC coefficient was 1,732 ppm/°C. Temperature drift can still be large. The bipolar pair uses the same generic PNP model on every process.

For the [42 earlier disputes](performance/functional/disputed.csv), a second startup with a 1 ns maximum step measured 19–20 µs. All 504 voltages agreed with the earlier startups within tolerance. A DC solve initialized near conduction still disagreed on 24/24 ASAP7 and 10/18 FreePDK3 cases. The eight agreements occurred with different solver settings from the original sweep. We kept every original mask and never substituted a startup voltage for a DC label.

## The seven ICsprout55 categories

Each adaptation has its own schematic and retains its parent's cluster. The original 672 failing observations across these seven cells stay in the releases. The [input waveforms and pass criteria](measurements.md) are unchanged. The original [AnalogGym and SKY130 notices](benchmarks.md#source-attribution), [AnalogToBi and AICircuit licenses](source-audit.md#rights-and-attribution) and [ICsprout55 preview restrictions](../pdks/README.md#icsprout55-source-process) still apply.

| Category and new circuit | Change | Functional / total |
|---|---|---:|
| [passbank](../circuits/passbank/blk_balanced_pass/dut.sp) | Balance the sense loads, reduce divider current, parallel the pass FET and compensate its gate | 72 / 72 |
| [currentport](../circuits/currentport/port_return/dut.sp) | Add a 20 kΩ input return to bias the common-gate device into conduction | 72 / 72 |
| [currentstage](../circuits/currentstage/gap_pullup/dut.sp) | Supply the open drain through 10 kΩ so it can drive the existing grounded load | 72 / 72 |
| [slicer](../circuits/slicer/blk_autozero/dut.sp) | Clock complementary switches to sample the reference, reset the inverter and compare the input | 72 / 72 |
| [tuning](../circuits/tuning/blk_tank/dut.sp) | Complete both cross-coupled branches, share the tail resistor and damp the tank | 66 / 72 |
| [receiver](../circuits/receiver/ai_rx_coupled/dut.sp) | AC couple the mixer into a midrail-biased pair and adjust stage currents and bandwidth | 33 / 36 |
| [transmitter](../circuits/transmitter/ai_tx_match/dut.sp) | Increase output-stage width, adjust coupling and gate capacitance, and reduce simulated winding loss | 23 / 24 |

At the slow, hot corner, six tanks fell short of 0.24 V late swing. Three receivers missed the 100 µV second-tone threshold. One transmitter delivered 99.95 and 99.61 µV RMS at the two control settings, just below the 100 µV threshold. These ten cases contributed 118 valid final measurements. In [individual reruns](performance/functional/slow-corner.csv) at half the maximum time step, all ten still failed. Each checked signal changed by less than 0.072%. RF results cover the specified time windows. The simulated passive values and losses are assumptions without layout validation.

## Training and holdouts

The [campaign](../configs/spaces/functional.json) adds **668 training designs, 2,004 observations and 31,966 measured final values**. Of these, 658 designs passed at all three operating points. ICsprout55 contributes 236 designs. The two direct-drive regulators belong to `ag_basic`. Each receives the same sizing draw. Every new geometry is outside its family's earlier draws. The existing validation, test and support designs retain their original measurements and order.

| Pretraining pool | Additional designs | Additional measured final values |
|---|---:|---:|
| Joint control | 500 | 23,232 |
| Cross-technology | 524 | 24,670 |
| Cross-topology | 644 | 30,528 |
| Deployment | 668 | 31,966 |

These counts use the study definitions at the time of the repairs. The [current topology pool](plan.md#transfer-studies) includes all 668 additions except the 24 in the held-out LDO cluster. The [source selector](../src/anakim/dataset/focus.py) still holds out ASAP7 and FreePDK3 for technology transfer. Topology transfer still holds out all four target clusters everywhere, including `pmos_input` on ICsprout55. Both studies keep the same [eight query cells and support prefixes](performance/challenge/queries.json). The [updated roster](performance/functional/variants.csv) and [schedule replay](performance/functional/sampling.csv) cover the new training rows. A 12-design receiver cell uses two eight-design tasks per complete pass at each operating point. The second task uses the last four shuffled designs and four from the beginning. Every task has five distinct supports and three disjoint queries.

We loaded the original frozen models for both transfer studies and both seeds. Replacing hidden outcomes and masks on two validation designs per cell left predictions unchanged in all 192 checks across six budgets. The [earlier validation scores](icsprout55.md#frozen-validation) remain historical. No model was selected or retrained on these additions.

## Simulation checks

HSPICE W-2024.09-SP1 passed the RC, ICsprout55 transistor, OTA and 18 analytic checks. The 161 nominal benches each passed three single runs, a batch and its reverse. All 483 singleton readings matched the grid within the existing tolerances. The 1,140 accepted grid calls include 184 isolated rechecks after matrix reordering. Of the accepted calls, 659 contained warnings. These included suppressed protected-model messages, unused model parameters and auxiliary supply terminations. In one cold SKY130 DC sweep the solver increased conductance. The [retry settings](../configs/spaces/functional_solvers.json) changed the Newton iteration controls. Both orders passed without added conductance.

The [29 waveform traces](performance/functional/waveforms.csv) supplied 70,429 printed samples and 51 comparisons, including both receiver tones. The largest regulator discrepancy was 4.90 µV. The pilot and grid used 7,620 and 13,136 summed simulator seconds respectively, including license checkout. Waveforms, independent temperature startups, historical dispute checks and regulator controls took a further 368, 283, 445 and 744 summed seconds. The ten finer hot-corner reruns took 111 seconds in total. These totals exclude screening, rejected runs and previously completed device characterization.

## Reproduction

Verify the published releases without a simulator from the repository root. The [cumulative audit](performance/functional/audit.json) and [cost table](performance/functional/cost.csv) cover both expansions. The [per-cell table](performance/functional/functional.csv) isolates this round.

```sh
out="${ANAKIM_WORKDIR:-$PWD}/runs/functional-checks"
mkdir -p "$out"
python3 scripts/datasets.py --audit-training "$out/training.csv" --jobs 12
python3 scripts/report_extension.py --out "$out"
python3 scripts/audit_design_ranges.py --out "$out/ranges.csv"
python3 scripts/audit_transfer_variants.py > "$out/variants.csv"
python3 scripts/audit_focus.py --critical --axis joint --out "$out/joint"
cmp "$out/joint/queries.json" docs/performance/challenge/queries.json
python3 -m unittest discover -s tests
```

For a fresh collection use the current code, a separate workspace containing the [parent releases](https://github.com/ShenShan123/Anakim/tree/4602f4d/data/releases), the [pinned models](../pdks/README.md) and an HSPICE license. Use fresh run IDs. The published run reused exact matches from earlier attempts, so elapsed times and run IDs can differ.

```sh
python3 scripts/qualify.py --run-id fix55-qualify --pdk icsprout55 --corners TT SS FF --jobs 3 --spice-only
python3 scripts/check_measures.py --run-id fix55-analytic
python3 scripts/check_ldo_sizing.py --run-id fix55-sizing --jobs 7
python3 scripts/check_startup.py --run-id fix55-fine --disputed --jobs 2
python3 scripts/collect_benchmarks.py --functional --pilot --run-id fix55-qual --jobs 8
python3 scripts/check_extension_waves.py --functional --pilot fix55-qual --run-id fix55-wave --jobs 7
python3 scripts/check_startup.py --run-id fix55-ramps --jobs 5
python3 scripts/collect_benchmarks.py --functional --run-id fix55-final --jobs 8 \
    --settings configs/spaces/functional_solvers.json
python3 scripts/datasets.py --functional fix55-final fix55-qual fix55-ramps --jobs 12 \
    --audit-training runs/functional-training.csv
python3 scripts/check_functional_failures.py --run-id fix55-slow
```
