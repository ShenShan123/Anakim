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
