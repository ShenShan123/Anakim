# Final audit of the seven analog circuit sources

The [original source list](original_plan.md#21-数据来源概览) led to **3,244 additional topologies**. The [campaign report](source-coverage.csv) separates processes, observations, missing measurements, nonfunctional responses and rejected attempts. The two [datasets](dataset.md) keep the original design IDs, partitions, joint tests and both balanced selections. All new targets come from HSPICE N-2017.12-SP2.

**HSPICE measured 1,361,185 of 1,374,000 eligible values (99.07%)** on the new circuits. All 118,188 observations have usable measurements. The 12,815 blanks have recorded reasons, with 11,628 on op-amps, 235 on regulators and 952 on voltage amplifiers without a half-power crossing in the sweep. No value was copied from an adjacent design.

| Process | Distinct designs | Observations | Measured values | Eligible values | Nonfunctional observations |
|---|---:|---:|---:|---:|---:|
| SKY130 | 39,108 | 117,324 | 1,346,339 | 1,359,120 | 13,521 |
| FreePDK45 | 288 | 864 | 14,846 | 14,880 | 328 |
| **Total** | **39,396** | **118,188** | **1,361,185** | **1,374,000** | **13,849** |

The [coverage CSV](source-coverage.csv) counts a topology once per process. Its 3,253 topology–process combinations include nine circuits measured twice. Only 5 of 192 transmitter observations and 0 of 192 receiver observations passed the functional checks. Both wanted tones in the receiver stayed below 1 µV peak, well below the 100 µV threshold. Treat these as weak-response measurements. They cannot support functional-only comparisons or establish RF yield.

## What changed

| Source | Additional topologies | Evidence and limits |
|---|---:|---|
| [LOADBench](https://zenodo.org/records/21759759) | 84 | The original import used 17 amplifiers. All 101 combined testbenches now have an adaptation. We used the circuit definitions and ignored optimization histories. |
| [AnalogGym](https://github.com/CODA-Team/AnalogGym/tree/0a9d1390ade361e2b4a2d33181e22367edbb8afc) | 30 | Three more LDOs and 27 sensing front ends. The original 17 amplifiers, two LDOs, PLL charge pump and four SKY130 reference circuits remain available. The complete PLL is a Cadence library without a qualified portable bench. |
| [Analog Circuits SKY130](https://huggingface.co/datasets/pphilip/analog-circuits-sky130/tree/5a859d4c4376b6641367b66f5b125750819f985b) | 382 | Additional AnalogToBi circuits from the 130,409-row collection. The OCB portion is counted separately below. |
| [AICircuit](https://github.com/AvestimehrResearchGroup/AICircuit/tree/eaf803a6b17151bd44b7ec1bbcc36a8a8897d751) | 9 | The 11 Spectre views describe seven individual circuits and two systems. Use the main netlist per design, including one mixer and one receiver. |
| [Analog Design Bench](https://github.com/Arcadia-1/analog-design-bench/tree/d47cd153b915efa5ec6b524000bc15647c9b825f) | 0 | Matched all 50 [tasks](https://huggingface.co/datasets/Arcadia-2026/analog-design-bench) to their reference DUTs. Respect the authors’ evaluation-only notice for all sizes. No solutions, reference metrics or derived training examples were imported. |
| [OCB / CktGNN](https://github.com/zehao-dong/CktGNN/tree/main/OCB) | 2,731 | Used the [SKY130 transistor conversion](licenses/benchmarks/NOTICE) of Ckt-Bench-101 and Ckt-Bench-301. All 60,000 bases resolve to 3,235 source wirings, of which 504 already had representatives. |
| [AMPICBench](https://github.com/AMPICLab/AMPICBench/tree/4ba5fc7a9b082df144225672e33d58a8e162af96) | 8 | Two bias networks and six amplifiers. The flat Opamp1 and hierarchical two-stage differential class-A amplifier become equivalent after substituting the shared compensation capacitor and reversing a resistor. The [register](../configs/spaces/ampic.json) keeps both hashes. The two device characterization sweeps are outside the circuit count. |

Use the [main source pins](../configs/benchmark_sources.json), [AMPICBench pin](../configs/audit_sources.json) and [original inventory](benchmark-circuits.csv) to locate each upstream file. The [response register](source-responses.csv) groups the 63,354 SKY130 bases by device, terminal role, net incidence and external role. Sum `bases` or `rows` after excluding the 27 direct AnalogGym front ends. The [interface review](source-interfaces.csv) revisits 576 unresolved groups and adds 163 of the 382 AnalogToBi circuits. The other 219 came from the first pass.

The remaining 413 groups represent 416 bases. Of these groups, 167 lacked an identifiable output, 126 had no MOS device with a characterized model, 48 lacked a supply connection and 19 lacked independent sizing controls for their fixtures. The register details the other 53, including ambiguous inputs, dangling nets and unsupported devices. Do not infer a measurement from a circuit name. For example, a voltage marked as an RF input cannot be assumed to be a mixer output.

Source selection uses a canonical colored graph. Offline release verification first compares counts of device terminals on each net. When those counts coincide, it compares adjacent device connections over three rounds, ignoring internal names. This distinguishes circuits with identical terminal counts but different feedback paths. The source check also compares the full portable graphs with igraph.

## Rights and attribution

**The eight `ampic_` adaptations are for noncommercial research under [CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/).** Credit Vishal Saxena, AMPIC Group, *AMPICBench: Analog Circuit Benchmarks for Sizing, Simulation, and Layout Tools*, version 0.1.0. Keep the [license](licenses/benchmarks/AMPICBench-CC-BY-NC-4.0.txt) and identify the adaptations described below. The repository MIT license does not replace these terms. Identify the affected designs before constructing a training population.

```python
from anakim.dataset import Dataset

phase1 = Dataset("phase1")
restricted = {t for t, spec in phase1.imported.items() if spec.get("license") == "CC-BY-NC-4.0"}
assert len(restricted) == 8
examples = phase1.samples("opamp", split="train")
keep = ~examples.inputs.topology.isin(restricted)
x, y, mask = examples.inputs[keep], examples.targets[keep], examples.target_mask[keep]
```

Apply the same selection to `biasref` when excluding these sources. Retain the [LOADBench and AnalogGym credits](benchmarks.md#source-attribution), [SKY130 notices](licenses/benchmarks/NOTICE), [component licenses](licenses/benchmarks/LICENSES/), [AnalogToBi license](licenses/benchmarks/AnalogToBi-MIT.txt) and the [AICircuit MIT license](licenses/benchmarks/AICircuit-MIT.txt). The original model libraries stay local.

## Measurement definitions

The [small amplifiers](../configs/spaces/small_amplifiers.json), [AMPICBench circuits](../configs/spaces/ampic.json), [response circuits](../configs/spaces/source_responses.json) and [additional interfaces](../configs/spaces/source_interfaces.json) use 12 SKY130 designs per topology with an 8/2/2 split. The [nine AICircuit adaptations](../configs/spaces/aicircuit.json) have 32 designs per topology on each of SKY130 and FreePDK45 with a 24/4/4 split. Draws share the family’s characterized widths and geometry partitions. Measure all three [PVT conditions](dataset.md#processes-and-operating-conditions) at nominal supply. The small splits limit the support budgets these additions can test.

- The new op-amps and LDOs use the [same 21 and 19 metrics](measurements.md#phase-1-targets) as their parent categories. Small amplifiers retain a matched input pair. The mirror, bias diode and output branches supply the remaining width controls. Where there is no compensation capacitor, `ccpf` sets output capacitance. The small three-stage LOADBench circuits swap the input connections for negative feedback. LDOs use the existing feedback and load probes.
- AMPICBench circuits use standard release MOS models and geometry in place of LVT models and the original sizing. Flatten the signal stages with their reference and cascode bias generators. Scale the 20 µA sources with `vb`. The telescopic common mode is 0.65 VDD. Measure the NMOS reference or fourth cascode bias terminal on the [rail-step fixture](../circuits/biasref/shared/tb_tran.sp).
- For the [500 ns responses](benchmarks.md#sky130-response-targets), `width` and `mir` control NMOS and PMOS devices or the first and remaining MOS devices in a single-polarity circuit. Start these new SKY130 responses at zero stored energy. The AnalogGym front ends expose only rails and an output, so they receive a supply step. The [current-input test](../circuits/currentport/shared/tb_tran.sp) injects 1 then 5 µA, uses a 100 kΩ return to midrail and measures the output across 10 kΩ. Divide the voltage change by 4 µA for transimpedance and then by 10 kΩ for current gain. Require magnitude ≥0.01 as well as the usual output and ripple checks.
- AICircuit uses scaled bias sources and fixed passives in [the translation](../src/anakim/design/aicircuit.py). The receiver joins the LNA, mixer and cascode through coupling and filtering networks. The transmitter couples the VCO to the two-stage PA. Coupled windings retain their ordered endpoints and coupling coefficient 0.88. These are schematic responses of the loaded adaptations. They do not establish native RF specifications, phase noise, mismatch yield or layout performance.

### Voltage, RF and system targets

The [measurement code](../src/anakim/performance/radio.py) defines the masks and units. The audit table retains the raw voltage and current probes. Power is −VDD times the measured supply-source current. Ideal controls and input generators are outside the supply meter.

| Category | Stimulus and load | Targets |
|---|---|---|
| [Voltage amplifier](../circuits/voltageamp/shared/) | Buffered 1 and 1.1 MHz tones, 10 mV peak each, load `rk` in kΩ | 19 including loaded half-power bandwidth relative to 1 kHz |
| [LNA](../circuits/lna/shared/), [RF stage](../circuits/rfstage/shared/), [PA](../circuits/pa/shared/) | 1 and 1.1 GHz, 50 Ω source and load, 10 mV per tone or 50 mV for PA | 20 including input reflection magnitude and transducer gain |
| [Mixer](../circuits/mixer/shared/), [receiver](../circuits/receiver/shared/) | 1 and 1.1 GHz, 700 MHz LO, 10 kΩ differential load | 14 including conversion gain at 300 MHz and LO and RF feedthrough |
| [VCO](../circuits/vco/shared/), [transmitter](../circuits/transmitter/shared/) | Independent copies at 0.25 and 0.75 VDD, startup pulse, 10 MΩ VCO or 50 Ω transmitter load | 13 or 17 including frequency, tuning slope and output swing at both controls |

For driven circuits, average over 10–20 µs for voltage amplifiers or 40–60 ns for RF. Report output mean, RMS and peak-to-peak voltage. For each wanted tone and the lower third-order intermodulation product, compute peak amplitude as twice the magnitude of the sine and cosine averages. Report power as peak amplitude squared divided by twice the load resistance. Conversion uses the 300, 400 and 200 MHz bins. Voltage gain divides the first wanted amplitude by the open-circuit drive. Require both wanted amplitudes to reach 1% of the corresponding drive. AC benches sweep 1 kHz–10 GHz, recording low, first-tone, high and maximum gain magnitudes, first-tone phase and loaded output noise density. Transducer gain uses four times the squared loaded gain with the 50 Ω reference.

For free-running circuits, measure early tank RMS at 40–80 ns and late RMS, extrema, current and ten rising-edge intervals at 80–120 ns. Frequency requires ten cycles and a tank RMS of at least 1% of VDD. Report signed frequency change per volt across the two settings. A functional oscillator must also retain at least 80% of early RMS at both settings. The transmitter must deliver at least 100 µV RMS at both settings. Keep the measured power and swing when frequency is undefined.

## Verification and reproduction

The RC and device checks used the pinned SKY130 and FreePDK45 SPICE libraries. All 18 [analytic fixture measurements](../scripts/check_measures.py) passed. The nominal pilot runs the first three training designs singly, forward and in reverse for each topology, process and analysis. The grid repeats all designs in both orders. The publisher regenerates the decks, mappings and pre-simulation draw, checks the raw simulator output and rebuilds the final targets. Keep valid measurements on nonfunctional rows. Specification checks remain `not_run`.

The published evidence contains 19,085 pilot and 24,402 production attempts. Production includes 1,368 isolated repeats and two finer sweeps. The 8,062 production attempts with warnings include auxiliary measurement sources, floating nodes and model warnings. Inspect the per-batch warning counts and original listings before treating a circuit as a reference design. Exploratory runs and abandoned retries are outside the accepted counts.

For `port_at_0591`, the original transient stalled. The adopted Gear method, 2 ps timestep limit, explicit pivoting and [shorter batches](../configs/spaces/interface_batches.json) completed the paired sweeps. The 1 GHz SKY130 adaptations use 5 nH windings with 1 Ω series resistance. Other SKY130 core substitutions follow the [earlier response fixtures](benchmarks.md#simulation-scope).

The transmitter initially showed order-dependent output peaks at the FreePDK45 fast, cold condition. Changing only the output reference did not resolve them. On training designs, we compared termination and winding damping. We selected 25 Ω from each PA input arm to ground and 50 Ω in series with each PA winding. The standalone PA keeps its 12 Ω series resistance. At 50 Ω, the three additional training cases passed the standalone and reordered checks. At 32 Ω the batch result disagreed with a standalone run. The transmitter uses Gear integration with explicit pivoting and a 3 ps maximum step. These damping values model the fixture. No transformer layout was extracted. The new deck was qualified again and used at all six process and PVT combinations. See the [transmitter batches](../configs/spaces/aicircuit_batches.json). A FreePDK45 SS/125 °C early tank reading differed by about 0.2% with sweep order. Both readings agreed on the finer sweep, with a 1.5 ps maximum step. The correction register retains the original probes. Timestep convergence beyond these checks remains unverified.

| Source group | Published pilot | Published grid |
|---|---|---|
| Small amplifiers | `small-amps-feedback` | `small-amps-final` |
| Response circuits | `gaps-check` | `audit-responses` |
| AMPICBench | `audit-ampic-check` | `audit-ampic-grid` |
| Additional interfaces | `audit-ports-probes` | `audit-ports-pairs` |
| AICircuit | `source-rf-check` | `source-rf-grid` |

To reproduce, install the `benchmarks` extra and use the [workspace layout](../README.md#workspace-setup) with the [pinned PDKs](../pdks/README.md). Start from both releases at `b342bf1` in a separate workspace. Use fresh run IDs. Omit `--download` if the source snapshots are already cached. The following commands use the committed DUTs and check them against the originals. Omit `--check` on the source command to regenerate them. The [published campaigns](../data/releases/phase1/manifest.json) also identify prior runs whose matching raw results were replayed.

```sh
python3 scripts/audit_sources.py --download --check
python3 scripts/qualify.py --spice-only --pdk sky130 freepdk45 --corners TT SS FF --run-id source-devices
python3 scripts/check_measures.py --run-id source-fixtures
set -e
for group in small-amps responses ampic interfaces aicircuit
do
  set --
  case "$group" in
    interfaces) set -- --settings configs/spaces/interface_batches.json ;;
    aicircuit) set -- --settings configs/spaces/aicircuit_batches.json ;;
  esac
  python3 scripts/collect_benchmarks.py "--$group" --pilot --run-id "$group-check" --jobs 6
  python3 scripts/collect_benchmarks.py "--$group" --run-id "$group-grid" --jobs 12 "$@"
  python3 scripts/datasets.py --benchmarks "$group-grid" "$group-check" --jobs 10
done
```

On an expanded checkout run the offline audits directly. The source regeneration check additionally requires the cached upstream files.

```sh
python3 scripts/datasets.py --audit-training runs/training-audit.csv --jobs 10
python3 scripts/audit_imports.py --source-audit > runs/source-coverage.csv
python3 scripts/audit_sources.py --check
```
