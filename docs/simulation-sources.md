# Simulator options for the Anakim pilot

Start with independent batches of small circuits and one CPU thread per job. Compare that allocation with fewer jobs using more threads at the same total CPU and license limits. Use the same candidates, analyses, and PVT conditions. Count unique, validated results per wall-clock hour, including time spent waiting for licenses and recovering failed rows. These are proposed experiments for [Phase 1](plan.md), with no measured speedup yet.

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
