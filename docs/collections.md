# Expanded candidates and hierarchical systems

Phase 1 spans three disjoint measurement sets, [v2](../data/releases/phase1-v2/), [v3](../data/releases/phase1-v3/) and [v4](../data/releases/phase1-v4/). For Phase 5, [v2](../data/releases/phase5-v2/) already includes [v1](../data/releases/phase5-v1/). See the [reading example](dataset.md#read-the-complete-collections). Both collections use the same six model revisions and three [PVT conditions per process](plan.md#161-keep-four-independently-verifiable-datasets). All supply voltages are nominal. Results describe schematic simulations with ideal components. Functionality is specific to each bench. Specification compliance is `not_run`.

## Source selection

The [source register](circuit-sources.csv) maps the Phase 1 additions and the six original system designs to upstream files, fixed revisions, SHA-256 values and licenses. The [Phase 5 variants](#phase-5-variants) link the twelve derived DUTs to those six designs. The circuits are original Anakim implementations of architectural ideas. No upstream netlists, PDK files, optimized sizes, code, labels or task text are included. The upstream licenses apply to the referenced material. In particular, AMPICBench and Analog Design Bench content have noncommercial terms.

- [AMPICBench](https://github.com/AMPICLab/AMPICBench/tree/4ba5fc7a9b082df144225672e33d58a8e162af96/Opamps) provides examples of folded and telescopic cascodes and differential stages.
- [AnalogGym](https://github.com/CODA-Team/AnalogGym/tree/0a9d1390ade361e2b4a2d33181e22367edbb8afc/AnalogGym) supplied examples of nested compensation, PMOS regulator inputs, bias feedback and sensor front ends. Its voltage references are distinct from the PNP hybrids here.
- [LOADBench](https://zenodo.org/records/21759759) supplied the stage and compensation comparison. In `AllCombinedTestbenches.zip`, `SimpleThreeStageOpAmp_SimpleOpAmp47_1_2.cir` connects the first two stage outputs to the final output through separate capacitors. Our middle stage, biases, devices and bench differ.
- [Analog Design Bench](https://github.com/Arcadia-1/analog-design-bench/tree/972f7cd7c95381134387b250edf18f3bd23bdd25/tasks) supplied architecture and test ideas, including the half bridge, NMOS pass element, flash converter, switched-resistor DAC and two-phase power converter. The targets and tests here are independent. The half-bridge task does not supply a closed-loop buck. The [interleaved buck example](https://github.com/Natchpai/LQRx-InterleavedBuck/tree/56691cb97af76e9898dbdcd7eec4efdc7e95aa67) illustrates the half-period offset. We retain the pilot voltage controller.

## Phase 1 candidates

Each class grows from four to six distinct device–net graphs. The [configuration](../configs/spaces/collection.json) lists all 30. Each new DUT reuses the pilot class bench and its [thresholds](dataset.md#bench-definitions), including the expanded OTA multiplicities. The graph stores controlled-source inputs as well as external connections and terminal roles.

| Class | Added schematics | Interpretation |
|---|---|---|
| OTA | [Telescopic](../circuits/ota/telescopic/dut.sp), [folded cascode](../circuits/ota/folded_cascode/dut.sp) | Stacked NMOS and PMOS cascodes, or PMOS inputs folded through common-gate NMOS devices. Cascode biases are ideal fractions of supply. |
| Op-amp | [Nested Miller](../circuits/opamp/nested_miller/dut.sp), [push-pull](../circuits/opamp/push_pull/dut.sp) | A three-stage amplifier with two feedback capacitors, or a complementary output pair with a shared gate. |
| Bandgap | [Cascode branches](../circuits/bandgap/cascode_reference/dut.sp), [PTAT feedback](../circuits/bandgap/ptat_feedback/dut.sp) | Add supply-tracking cascode bias or feed the emitter voltage difference back into the bias sink. Both retain the external PNPs and ideal summer. |
| LDO | [NMOS pass](../circuits/ldo/nmos_pass/dut.sp), [PMOS input](../circuits/ldo/pmos_input/dut.sp) | Reverse amplifier polarity for the unboosted source follower, or use a PMOS input pair with an NMOS mirror. The original target stresses headroom. |
| Buck | [Interleaved](../circuits/buck/interleaved_pwm/dut.sp), [CMOS driver](../circuits/buck/cmos_driver/dut.sp) | Two half-size power stages with separate inductors, or CMOS gate inverters with ideal predrivers. Switch span monitors the first leg only. Output measurements include both legs. |

**Frozen population.** Each of the 120 existing cells keeps its 2,500 designs and adds 1,596 training candidates. Each of the 60 new cells gets 3,328 train, 256 validation and 512 test candidates. That yields 737,280 designs across 180 cells, including 300,000 parent designs. The 437,280 new candidates comprise 391,200 training, 15,360 validation and 30,720 test designs. The five `*_candidates.csv.gz` files contain only these additions. Resolve the parent designs from its splits and one row per design in its class tables.

The sampler excludes all parent geometry groups. OTA triples use effective sizes, including parallel count, and exclude qualification fixtures. The 14 previous sizes yield only 2,744 triples. Adding 10, 12 and 14 copies of the largest characterized device yields 17 effective sizes and 4,913 triples before exclusions. Both polarities passed five-bias scaling checks at all ten multiplicities including unity, across 18 process conditions. The 1,800 device currents are separate from circuit counts. OTA bias sampling uses the original training-only thresholds. All new bandgap draws include the wider PTAT grid given the pilot's near-universal success. Other transient ranges remain fixed.

**First measurements in v3.** Within each split, the lowest design hashes select 128 additions per cell before simulation. Old cells contribute training rows only. Each new cell contributes 104 train, 8 validation and 16 test rows. Filter `selected=1` in the candidate files or use [splits.csv.gz](../data/releases/phase1-v3/splits.csv.gz) for the 23,040 measured designs. The original v2 and v3 tables together contain 323,040 designs and 969,120 observations. The pilot is already included in v2.

The [180-cell report](../data/releases/phase1-v3/coverage.csv) records 38,049 functional and 31,071 nonfunctional new observations. Real processes contributed 18,128 functional and 16,432 nonfunctional rows. Predictive processes contributed 19,921 and 14,639. All 540 batches matched reversal and an independent check. The 1,620 circuit attempts took 14,298.494 summed job seconds, including concurrent license waits. Of these, 540 carried warnings. One buck ratio is masked and 620 exceed one. Keep the [windowed-power limitations](expansion.md#sensitivity-to-solver-settings) with these data.

**Remaining measurements in v4.** The collector regenerates the frozen Sobol draws and checks the IDs, group, split, sizing, seed and selection flag against v3. It simulates only the 414,240 previously unselected designs. The original 120 cells each contribute 1,468 more designs. The 60 newer cells each contribute 3,968. Every design contributes all three conditions, giving 1,242,720 observations in the [completion supplement](../data/releases/phase1-v4/manifest.json). Match its [splits](../data/releases/phase1-v4/splits.csv.gz) to `selected=0` in v3. The [completion audit](../data/releases/phase1-v4/coverage.csv) covers the added rows. The combined population now has 737,280 designs and 2,211,840 observations.

The v4 increment contains 672,833 functional and 569,887 nonfunctional observations. Real processes yielded 320,207 functional and 301,153 nonfunctional rows. Predictive processes yielded 352,626 functional and 268,734 nonfunctional rows. All 4,062 circuit attempts completed, including the original comparisons and recoveries. Of these, 2,224 carried warnings. Summed job time was 201,797.495 seconds, including overlapping license waits. Seven new buck power ratios are undefined and masked. Another 10,182 exceed one over the measurement window. Preserve the [power and timestep limits](expansion.md#sensitivity-to-solver-settings) when using these data.

**Combined Phase 1 coverage.** Each class has 147,456 designs and 442,368 observations across v2, v3 and v4. The three real and three predictive processes each contribute half the observations. No execution or functionality outcome is unresolved. The 14 undefined buck ratios across these releases remain excluded from regression on that metric.

| Class | Real functional | Real nonfunctional | Predictive functional | Predictive nonfunctional |
|---|---:|---:|---:|---:|
| OTA | 133,060 | 88,124 | 153,378 | 67,806 |
| Op-amp | 75,574 | 145,610 | 111,728 | 109,456 |
| Hybrid bandgap | 169,305 | 51,879 | 126,246 | 94,938 |
| LDO | 92,266 | 128,918 | 119,730 | 101,454 |
| Buck | 120,320 | 100,864 | 132,595 | 88,589 |
| Total | 590,525 | 515,395 | 643,677 | 462,243 |

The [order-sensitive row audit](simulation-sources.md#order-sensitive-rows) explains the extra checks on 1,014 FreePDK45 op-amp observations, including one changed label and two cases where independent repeats agreed with neither original sweep.

## Phase 5 systems

The [sizing grids](../configs/spaces/phase5.json) vary one matched MOS size per system over the eight characterized values in each process, plus discrete gains, resistors, capacitors or transconductances. The grid is a schematic exploration. It does not establish layout or absolute ratings. In the first release, each system and process has 26 training, 2 validation and 4 test designs. Each of those 1,152 designs has three observations. The [hierarchy](../data/releases/phase5-v1/graphs.json) retains named blocks and pin maps. Its expanded instances have scoped internal nets. For example, the first flash comparator drives `Xc1.raw` and the second drives `Xc2.raw`. [Designs](../data/releases/phase5-v1/designs.json) record the actual simulator prefix, model, shared width, multiplicity and units. Device curves use the matched Phase 1 revision and `device_condition_id`.

| System and test | Quantities and provisional functionality |
|---|---|
| [Bridge readout](../circuits/sensor/bridge_readout/tb_tran.sp) | Four active 10 kΩ arms change by ±1%. Check bridge and preamp polarity, gain of at least one and output inside 2–98% of VDD. Offset in V is the midpoint error. The final readout is ideal and limited. Noise, mismatch and absolute precision remain untested. |
| [Fully differential chain](../circuits/differential/dual_stage/tb_tran.sp) | Two resistively loaded pairs with ideal interstage common-mode restoration. Apply a differential step of 0.02 VDD. Check stage polarity, sign reversal, gain of at least one and both final outputs inside 2–98% of VDD. Retain common mode in V. |
| [Baseband biquad](../circuits/filter/gm_c_biquad/tb_tran.sp) | CMOS input gates drive matched ideal transconductance–capacitor sections. Measure differential RMS at 1 MHz over 3–5 µs and at 20 MHz over 7–8 µs. Require gain 0.7–1.5 at 1 MHz, below 0.25 at 20 MHz and nonzero band-pass response. Ideal transconductors preclude a meaningful supply-power target. |
| [Three-bit flash ADC](../circuits/adc/flash_3b/tb_tran.sp) | Seven smooth comparators with CMOS restoring inverters and an ideal thermometer sum. Sample eight bin centers. Decode at VDD/8 per code. Require a strictly increasing response, maximum error below half an LSB and an asserted fourth bit of the thermometer code at bin four. |
| [Three-bit R–2R DAC](../circuits/dac/r2r_3b/tb_tran.sp) | CMOS inverters drive a terminated ladder. Sweep all eight codes with active-low inputs. Apply the same monotonicity and error tests, checking the MSB driver at code four. Both converters average from 80 to 95 ns in each 100 ns interval. These are static checks. They do not measure transition-level INL, DNL or dynamic resolution. |
| [Flying-capacitor converter](../circuits/converter/flying_cap_2to1/tb_tran.sp) | Four CMOS transmission gates clocked at 20 MHz transfer charge to a 10 kΩ load. Require 0.40–0.52 of VDD over the last four periods, ripple ≤0.10 VDD, mean change ≤0.02 VDD from the preceding four periods and positive supply power. Clock power is excluded. |

All six benches probe internal nodes. The [functional checks](../src/anakim/performance/benches.py) retain raw values on failures and keep simulation status and specification separate. The [36-cell report](../data/releases/phase5-v1/coverage.csv) separates real and predictive processes. Treat the sensor and differential chain as related through their input cell, the ADC and DAC through their inverter, and the filter and converter through their switch. For strict transfer, hold out related circuits together and exclude the target process independently. The Phase 1 family groupings still apply. The public collection excludes restricted commercial models and RF.

The [system checks](../data/releases/phase5-v1/coverage.csv) found 1,231 functional and 497 nonfunctional observations on real processes, with 1,346 functional and 382 nonfunctional on predictive processes. The 324 circuit attempts completed in 4,663.48 summed job seconds. Of these, 145 carried warnings, including IHP Verilog-A compilation messages, the [predictive-model warnings](simulation-sources.md#six-process-hspice-collection) and automatic DC paths on the filter.

### Phase 5 variants

The [expanded system collection](../data/releases/phase5-v2/manifest.json) has 18 distinct device–net graphs. Each row below extends a system from v1 with two new DUTs. These are original changes to the parent designs in the [source register](circuit-sources.csv). Each reuses the corresponding v1 stimulus, probe locations, loads and thresholds. The renderer substitutes the subcircuit name before hashing the bench. Compare variants within a category at the same operating condition.

| Category | First addition | Second addition |
|---|---|---|
| Sensor | [Half bridge](../circuits/sensor/half_bridge/dut.sp) varies the two upper arms and adds source degeneration. | [PMOS bridge](../circuits/sensor/pmos_bridge/dut.sp) uses a high-side input pair and grounded loads. |
| Differential chain | [Cascoded](../circuits/differential/cascode_chain/dut.sp) stacks common-gate devices over each pair with ideal bias at 0.88 VDD. | [Degenerated](../circuits/differential/degenerated_chain/dut.sp) adds local feedback to both stages. |
| Baseband filter | [Sallen–Key](../circuits/filter/sallen_key/dut.sp) uses a unity follower, input resistors of 1/gm and capacitive feedback. The R2 voltage drop gives the band-pass probe. | [Third-order gm-C](../circuits/filter/gm_c_third_order/dut.sp) adds an input RC pole and 1 GΩ leakage across both integrating capacitors per side. |
| ADC | [Interpolating flash](../circuits/adc/interpolating_flash/dut.sp) interpolates five limited preamplifier outputs for seven decisions. | [Subranging](../circuits/adc/subranging_3b/dut.sp) subtracts the coarse decision before three fine comparisons. The internal midpoint probe reads the coarse bit. |
| DAC | [Weighted](../circuits/dac/weighted_3b/dut.sp) sums binary conductances into a terminated output. | [Segmented](../circuits/dac/segmented_3b/dut.sp) decodes the two upper bits onto three equal branches and retains one binary LSB branch. |
| Converter | [Rail switches](../circuits/converter/rail_switch_2to1/dut.sp) use a PMOS at the upper rail and an NMOS at ground. | [Interleaved](../circuits/converter/interleaved_2to1/dut.sp) shares flying capacitance and switch multiplicity across two opposite phases. The probe reads the first flying capacitor. |

The [variant configuration](../configs/spaces/phase5-v2.json) retains the original legal grid and applies an independent Sobol seed offset to each variant. The eight widths or fin counts and two four-value axes give exactly 128 combinations for the differential, ADC, DAC and converter cells. Sensor and filter cells sample 128 of 512 combinations. The [design table](../data/releases/phase5-v2/designs.json) contains 768 designs per variant and 2,304 per category. The [hierarchy](../data/releases/phase5-v2/graphs.json) exposes actual instance bindings, controlled-source inputs and block pins.

The original 36 cells add 96 training designs each. The other 72 cells each contain 104 training, eight validation and 16 test designs. Retain the parent assignments when reproducing the 11,880 / 648 / 1,296 train / validation / test split. Report per-variant metrics because new variants contribute more holdouts. The shared-block exclusions above apply to all three variants in a category.

**Measured results.** The [108-cell report](../data/releases/phase5-v2/coverage.csv) counts 30,389 functional and 11,083 nonfunctional observations. The three real processes contributed 14,332 functional and 6,404 nonfunctional observations. The predictive processes contributed 16,057 and 4,679. Each category contributed 2,304 designs and 6,912 observations.

| Category | Functional | Nonfunctional |
|---|---:|---:|
| Sensor | 5,701 | 1,211 |
| Differential chain | 4,077 | 2,835 |
| Filter | 4,635 | 2,277 |
| ADC | 5,888 | 1,024 |
| DAC | 5,049 | 1,863 |
| Converter | 5,039 | 1,873 |

The [attempt table](../data/releases/phase5-v2/attempts.csv) includes 324 original and 1,412 new circuit jobs. The 57,965.53 summed job seconds include overlapping jobs, checks and license waits. A total of 1,255 circuit attempts logged warnings, including low free memory on the shared host, model warnings and automatic DC paths. All accepted rows passed the replay checks after recovery. One R–2R DAC row on FreePDK3 at TT/−40 °C differed in supply current on reversal, while the eight output codes agreed. Changing the training control gave −51.2704 µA in both orders, matching two standalone results and the original reverse sweep. This supersedes the disputed measurements for that row only.

## Numerical checks

The diagnostic runs select the eight lowest training design hashes per cell without consulting outcomes. Each comparison uses all three conditions, so batch composition also changes. The original rows stay fixed. A row exceeds tolerance when any signal or its label fails the [replay criteria](plan.md#14-accelerate-simulation-without-changing-the-benchmark).

**Phase 1 v3.** The [4,320-row comparison](phase1-v3-sensitivity.csv) uses the [tighter DC and transient settings](expansion.md#sensitivity-to-solver-settings). It found 1,916 out-of-tolerance rows and 237 label changes. Each class contributed 864 comparisons. The one OTA disagreement was the FreePDK3 telescopic stage at −40 °C. Its two clamp currents stayed within tolerance but their small difference moved signed transconductance from −16.197 to −16.216 µS. Both results failed functionality.

| Class | Outside tolerance | Changed functionality |
|---|---:|---:|
| OTA | 1 | 0 |
| Op-amp | 303 | 12 |
| Hybrid bandgap | 104 | 14 |
| LDO | 644 | 55 |
| Buck | 864 | 156 |

**Phase 1 v4.** The [completion sample](phase1-v4-sensitivity.csv) used the same tighter solver settings on eight newly measured training designs per cell. Of 4,320 observations, 1,982 exceeded tolerance and 274 changed functionality. Changes affected 200 buck, 46 LDO, 15 bandgap and 13 op-amp labels. All 864 OTA measurements remained within tolerance. The two samples use different designs and should be reported separately.

**Phase 5 v1.** The [864-row comparison](phase5-v1-sensitivity.csv) halved each bench's maximum internal timestep. None of the sampled labels changed. At least one raw measurement exceeded tolerance on 184 rows, including 106 filter, 49 converter, 20 ADC and 9 DAC observations. The sensor and differential samples stayed within tolerance. These checks establish neither numerical convergence nor silicon accuracy.

**Phase 5 v2.** The [2,592-row comparison](phase5-v2-sensitivity.csv) took eight new training designs in each of 108 cells and halved the maximum timestep. All functionality labels stayed fixed. At least one raw signal moved beyond tolerance on 562 rows. Of 432 comparisons per category, this affected 305 filter, 171 converter, 48 ADC and 38 DAC observations. Both sensor and differential samples stayed within tolerance.

**Filter DC paths.** HSPICE adds DC paths at both band-pass and both low-pass nodes. A separate [144-row test](phase5-v1-leakage.csv) shunted each integrating capacitor with 1 GΩ to the common-mode reference. This removed the path warning. All raw signals and labels stayed within the replay limits.

## Reproduction

Use the [Anakim environment](../README.md#workspace-setup) and keep each release with its parents in the workspace. The portable Phase 1 audit uses the standard library. The system audit also regenerates Sobol candidates and needs the pinned Python dependencies. These audits run offline.

```sh
python3 scripts/audit_phase1.py --release phase1-v3 --portable
python3 scripts/audit_phase1.py --release phase1-v4 --portable
python3 scripts/phase5.py --release phase5-v1 --verify
python3 scripts/phase5.py --release phase5-v2 --verify
```

The following commands need the six pinned PDKs, the HSPICE license environment and new IDs. The diagnostic comparisons for the additions used `grid-02-check` and `systems-02-check`. The original runs used `grid-01` with 32 workers and `systems-01` with 12 workers. The follow-ups used `grid-02` with 48 workers and `systems-02` with 44 workers. All use HSPICE V-2023.12-SP1 with independent starts, analytic RC qualification, reversed batches and a standalone training row per batch. The exporter checks raw files and row IDs. Artifacts remain under `runs/hspice/<run_id>/<batch_id>/`. The [attempts](../data/releases/phase5-v1/attempts.csv) pin deck, row-map and raw hashes.

```sh
python3 scripts/expand_phase1.py --collection --run-id grid-replay --jobs 4
python3 scripts/release_expansion.py --run-id grid-replay --release grid-replay
python3 scripts/audit_phase1.py --release grid-replay
python3 scripts/phase5.py --run-id systems-replay --jobs 4
python3 scripts/phase5.py --run-id systems-replay --release systems-replay
python3 scripts/phase5.py --release systems-replay --verify
python3 scripts/check_sensitivity.py --expansion grid-replay --run-id grid-check --jobs 4
python3 scripts/check_sensitivity.py --expansion systems-replay --run-id systems-check --jobs 4
python3 scripts/check_sensitivity.py --expansion systems-replay --run-id filter-check --filter-leakage --jobs 4
```

For the follow-ups, use the published `phase1-v2`, `phase1-v3` and `phase5-v1` folders as fixed inputs. The first two commands below collect and export the remaining Phase 1 designs. The second collection copies the Phase 5 parent rows once and appends only new measurements. Reuse a run ID with `--resume` only after inspecting incomplete batches and their logs.

```sh
python3 scripts/expand_phase1.py --remaining --run-id remaining-replay --jobs 4
python3 scripts/release_expansion.py --run-id remaining-replay --release remaining-replay
python3 scripts/audit_phase1.py --release remaining-replay --portable
python3 scripts/check_sensitivity.py --expansion remaining-replay --run-id remaining-check --jobs 4
python3 scripts/phase5.py --expand --run-id variants-replay --jobs 4
python3 scripts/phase5.py --run-id variants-replay --release variants-replay
python3 scripts/phase5.py --release variants-replay --verify
python3 scripts/check_sensitivity.py --expansion variants-replay --run-id variants-check --jobs 4
```
