# Simulator options for the Anakim pilot

## First DC comparison

The [qualification runner](../scripts/qualify.py) used HSPICE and FineSim SPICE V-2023.12-SP1 and ngspice 41. HSPICE wrote DC results to `.ms0` and FineSim to `.md0`. Both wrote the RC results to `.ma0`. Each table includes a measured `row_id`. The [comparison tolerances](plan.md#14-accelerate-simulation-without-changing-the-benchmark) apply to this small check only.

The nominal DC results agree, but the following warnings require review before expanding the benchmark.

- FreePDK45 reports small BSIM4 `Acde` values. FineSim also reports duplicate PMOS `toxref` parameters. Check the effective model before qualifying AC or noise.
- FineSim reports diffusion conductance resets in SKY130 and suppresses repeated warnings in the sweeps. Check explicit junction geometry against the intended device layout.
- GF180MCU's `design.ngspice` enables statistical switches by default. The deterministic deck explicitly sets both switches to zero. FineSim reports these overrides as duplicate parameters.
- HSPICE logged low physical memory during some jobs. The affected rows completed and agreed with independent runs. Measure resource use before increasing concurrency.

Start with independent batches of small circuits and one CPU thread per job. Compare that allocation with fewer jobs using more threads at the same total CPU and license limits. Use the same candidates, analyses, and PVT conditions. Count unique, validated results per wall-clock hour, including time spent waiting for licenses and recovering failed rows. These are proposed experiments for [Phase 1](plan.md), with no measured speedup yet.

## FreePDK45 DC sensitivity

For `ota-dc-v1`, the original pinned model cards supplied every released label. The FreePDK45 batches reported a small BSIM4 `Acde`. The PMOS card also defines `toxref` twice. We replayed the four primary HSPICE batches on separate copies of the VTG cards to isolate the effects of these parameters. Each experiment covered all 768 observations with unchanged stimuli and ordering.

| Change to copied cards | Exact matches at recorded precision | Rows outside DC tolerances | Functionality changes |
|---|---:|---:|---:|
| Double NMOS and PMOS `acde` from 1 to 2 | 768 | 0 | 0 |
| Keep only the final PMOS `toxref` assignment | 768 | 0 | 0 |
| Keep only the first PMOS `toxref` assignment | 256 | 15 | 0 |

The two `toxref` values coincide at SS. Using only the first assignment moved one TT and 14 FF rows outside tolerance. Keep the model checksum and simulator build with the results. Check effective parameters again for another solver and before AC or noise work. The workspace stores the diagnostic script and comparisons under `runs/experiments/ota-dc-v1-model-check/`. No diagnostic row enters the pilot.

## FineSim on the server

The [2018 Synopsys FineSim datasheet](https://www.synopsys.com/content/dam/synopsys/verification/datasheets/finesim-ds.pdf) describes full SPICE and FastSPICE engines, HSPICE netlist input, DC, AC and transient analyses, and execution across cores and machines. Its scaling examples concern large designs. They give little guidance for a five-transistor OTA.

Record the installed build, available solver modes, licensed concurrency and actual options printed in the log. Test FineSim full SPICE first. Verify each model library, parameter sweep, row identifier and measurement expression against HSPICE single runs. Begin with the [RC sweep](../circuits/smoke/rc_sweep.sp), then include functional, nonfunctional and borderline designs under each supported condition. Repeat with shuffled rows. Check metric tolerances, missing values and label agreement separately for each PDK revision, testbench and analysis. Keep FastSPICE screening results separate and replay uncertain cases with the reference solver.

## HSPICE options to test

The [Synopsys HSPICE Quick Reference M-2017.03](https://www.synopsys.com/content/dam/synopsys/verification/hspice-quickrefcard-M-2017-03.pdf) documents data-driven DC, AC and transient sweeps, multithreading (`-mt`), distributed processing (`-dp`) and the following options. Check the local manual and license terms before benchmarking each feature.

- Limit saved signals with `.OPTION PROBE` and explicit output lists. For a revised measurement, try `-meas` on a retained waveform if it covers every required signal and time or frequency interval at sufficient resolution.
- Test `AUTOSTOP` only when supported measurements fully determine the outcome at the stopping event. An LDO crossing its target once can still oscillate later. Keep the entire prescribed window for startup, settling and sustained regulation checks.

## Other candidates

- **ngspice.** The [control language tutorial](https://ngspice.sourceforge.io/ngspice-control-language-tutorial.html) shows how to run multiple cases per process. Set parameters with `alterparam`, issue `reset`, then apply any direct `alter` changes. Extract scalars and release old plots inside the loop. Test this for independent checks with compatible PDKs.
- **Xyce.** The [Xyce 7.7 User’s Guide, §11.3](https://xyce.sandia.gov/files/xyce/Xyce_Users_Guide_7.7.pdf#page=182) explains how communication can outweigh parallel solver gains on small systems. Benchmark independent serial jobs first.
- **GPU acceleration.** Synopsys advertises heterogeneous computation for [PrimeSim SPICE](https://www.synopsys.com/implementation-and-signoff/ams-simulation/primesim-spice.html). Consider it for larger designs if the required software, hardware and licenses are available. Verify FineSim capabilities independently.

## Six-process HSPICE collection

The five-class pilot uses HSPICE V-2023.12-SP1. The earlier FineSim comparison does not cover the additional processes or transient benches. The [portable attempt table](../data/releases/phase1-v1/attempts.csv) records solver builds, timing, checksums and warning counts. Elapsed seconds include license waits. Concurrent jobs overlap, so their sum is not wall time.

- In the first six-process attempt, 125 of 154 nominal FreePDK3 OTA rows disagreed on reversal. Repeating the same sweep with `ICSWEEP=0` removed all 125 discrepancies and matched a single-run check. Both final collectors use this setting. The failed attempt contributes no labels.
- FreePDK3 has typical N and P cards. The supplied `prwg` value is zero. This HSPICE build reports that it ignores the parameter. Keep this warning and the build with comparisons to other solvers.
- The IHP adapter selects the low-voltage, non-RF, one-gate pre-layout branch, applies the pinned corner parameters and sets junction areas and perimeters from the wrapper's 0.34 µm extension. HSPICE compiles the supplied PSP103VA module locally. Compiler messages about unused intermediate variables are retained. The runner reuses the compilation within an invocation. Independent solver validation is still pending for IHP and FreePDK3.
- The first buck probes showed large switch-node excursions. The released idealized circuit adds 5 Ω forward-slope rail clamps and 1 pF at the switch node. Treat the device stresses, switching loss and power ratio as model-dependent. No signoff or reliability inference has been made.
- The [independent audit](expansion.md#sensitivity-to-solver-settings) found timestep sensitivity in extreme op-amp, LDO and buck transients, including buck classification changes. Retain the original settings for replay and keep results from smaller timesteps or Gear integration separate.

## Completing the grid and expanding the systems

The [Phase 1 completion](../data/releases/phase1-v4/attempts.csv) and [Phase 5 expansion](../data/releases/phase5-v2/attempts.csv) use the same HSPICE release and independent starts. Both retain row maps, reverse each sweep and replay one training design per batch. The OTA check chooses the training row closest to the 1 µS threshold. The transient check chooses the first training row. See the [replay tolerances](plan.md#14-accelerate-simulation-without-changing-the-benchmark). Job seconds include licensing and concurrent runs.

The [collector](../src/anakim/dataset/expansion.py) limits batch size using the time observed in earlier sweeps. New buck stages have additional switching devices. The 600-second subprocess timeout makes long sweeps of these circuits particularly expensive to retry. The counts below are upper bounds on rows per sweep. The runner divides a cell into nearly equal parts and keeps a training row in every part.

| Phase 1 circuit | IHP | Other processes |
|---|---:|---:|
| CMOS driver or interleaved buck | 256 | 768 |
| Other buck | 512 | 1,500 |
| Op-amp | 1,024 | 1,024 on FreePDK45, otherwise 4,096 |
| Bandgap, LDO or OTA | 1,024 | 4,096 |

For v2 and v3, the [Phase 5 collector](../src/anakim/dataset/systems.py) groups IHP additions in batches of 32. Each other process uses one batch of 96 or 128 additions per variant and condition. The shared benches limit the maximum internal timestep with `DELMAX` at 0.5 ns for sensor, differential, ADC and DAC tests, 1 ns for the filters and 0.2 ns for the converters. The [v3 systems](collections.md#phase-5-interface-circuits) use 0.1 ns for sampling and multiplexing and 0.05 ns for comparator and delay tests. The [numerical checks](collections.md#numerical-checks) compare a training sample with smaller steps. Keep these diagnostics separate from accepted measurements. The original gm-C filter relies on HSPICE's automatic DC paths. Its two new variants have explicit DC paths.

### Order-sensitive rows

The [v2 recovery](expansion.md#order-dependent-measurements) first repeats the disputed rows in both orders with a training control and checks each on its own. New cases required two more checks. Keep both original sweeps and the same numerical tolerances throughout.

1. If a reduced sweep still disagrees, run that design and the control alone as a two-row sweep in both orders. Compare with the standalone result.
2. If that pair disagrees, or a stable recovery disagrees with both original measurements, repeat the two-row comparison using the next undisputed training control and run the design alone again. Require agreement between both new orders, both standalone runs and at least one earlier sweep. Both controls must also reproduce. Reject an unresolved case.

The [replay audit](../src/anakim/dataset/audit.py) verifies the two controls and the row orders. The [measurement audit](../src/anakim/dataset/release.py) checks why each extra comparison was needed and rederives the accepted metrics. `superseded_row_ids` identifies excluded entries in the [attempts](../data/releases/phase1-v4/attempts.csv). Count each recovered design and condition once through its class table. Replaying an interrupted run with `--resume` checks and reuses the recorded decks.

The FreePDK45 op-amp sweeps had 1,014 disputed rows in 20 batches. They comprised 957 nested Miller, 43 two-stage Miller, eight push-pull and six shunt-compensated observations. HSPICE logged matrix pivot changes. These may explain some differences on oscillatory waveforms, but the cause is unconfirmed. Seventy nested Miller rows needed a two-row comparison after the reduced sweeps differed. Standalone results matched 619 original forward values and 393 reverse values within tolerance.

Two nested Miller observations matched neither original direction. In `nested_miller-freepdk45-SS-125C-2`, rows 318 and 340 agreed in the reduced sweep, its reversal, a second control pair in both orders and two standalone runs. Both remained nonfunctional. The sole label disagreement between the original sweeps occurred in `shunt_compensated-freepdk45-TT-25C-1`, row 349. The late span was 20.028 mV forward and 19.127 mV in reverse against a 20 mV limit. Both reduced sweeps and the standalone result reproduced 19.127 mV.

The [Phase 5 DAC recovery](collections.md#phase-5-variants) also used the second control. Original and replayed results remain dependent on solver settings. Keep these cases identifiable in downstream sensitivity analyses.


The [Phase 5 completion](collections.md#phase-5-completion) used batches of up to 32 IHP converter, 64 IHP filter or ADC, 128 IHP DAC and 256 other IHP designs. The other five processes used up to 128 converter, 256 filter, 512 ADC and 1,024 other designs. The four time-refined training rows have explicit comparison and replacement condition IDs. Their accepted maximum steps are 0.78125 ps for the mux, 3.90625 ps for the DAC and 0.390625 ps for the two comparator cases. The original times and loads still define the measurement windows.
