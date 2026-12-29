# Audit of seven circuit sources

**3,244 added topologies produced 1,361,185 of 1,374,000 eligible values (99.07%).** All 118,188 observations had measurements. The 12,815 gaps comprise 11,628 op-amp values, 235 regulator values and 952 missing voltage-amplifier crossings. [Coverage by process](source-coverage.csv)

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

## What changed

The [original inventory](original_plan.md#21-数据来源概览) led to the following additions across 3,253 topology–process cells. Existing assignments and both balanced selections stayed fixed.

| Process | Distinct designs | Observations | Measured values | Eligible values | Nonfunctional observations |
|---|---:|---:|---:|---:|---:|
| SKY130 | 39,108 | 117,324 | 1,346,339 | 1,359,120 | 13,521 |
| FreePDK45 | 288 | 864 | 14,846 | 14,880 | 328 |
| **Total** | **39,396** | **118,188** | **1,361,185** | **1,374,000** | **13,849** |

| Source | Additional topologies | Evidence and limits |
|---|---:|---|
| [LOADBench](https://zenodo.org/records/21759759) | 84 | The original import used 17 amplifiers. All 101 combined testbenches now have an adaptation. We used the circuit definitions and ignored optimization histories. |
| [AnalogGym](https://github.com/CODA-Team/AnalogGym/tree/0a9d1390ade361e2b4a2d33181e22367edbb8afc) | 30 | Three more LDOs and 27 sensing front ends. The original 17 amplifiers, two LDOs, PLL charge pump and four SKY130 reference circuits remain available. The complete PLL is a Cadence library without a qualified portable bench. |
| [Analog Circuits SKY130](https://huggingface.co/datasets/pphilip/analog-circuits-sky130/tree/5a859d4c4376b6641367b66f5b125750819f985b) | 382 | Additional AnalogToBi circuits from the 130,409-row collection. The OCB portion is counted separately below. |
| [AICircuit](https://github.com/AvestimehrResearchGroup/AICircuit/tree/eaf803a6b17151bd44b7ec1bbcc36a8a8897d751) | 9 | The 11 Spectre views describe seven individual circuits and two systems. Use the main netlist per design, including one mixer and one receiver. |
| [Analog Design Bench](https://github.com/Arcadia-1/analog-design-bench/tree/d47cd153b915efa5ec6b524000bc15647c9b825f) | 0 | Matched all 50 [tasks](https://huggingface.co/datasets/Arcadia-2026/analog-design-bench) to their reference DUTs. Respect the authors’ evaluation-only notice for all sizes. No solutions, reference metrics or derived training examples were imported. |
| [OCB / CktGNN](https://github.com/zehao-dong/CktGNN/tree/main/OCB) | 2,731 | Used the [SKY130 transistor conversion](licenses/benchmarks/NOTICE) of Ckt-Bench-101 and Ckt-Bench-301. All 60,000 bases resolve to 3,235 source wirings, of which 504 already had representatives. |
| [AMPICBench](https://github.com/AMPICLab/AMPICBench/tree/4ba5fc7a9b082df144225672e33d58a8e162af96) | 8 | Two bias networks and six amplifiers. The flat Opamp1 and hierarchical two-stage differential class-A amplifier become equivalent after substituting the shared compensation capacitor and reversing a resistor. The [register](../configs/spaces/ampic.json) keeps both hashes. The two device characterization sweeps are outside the circuit count. |

Use the [main pins](../configs/benchmark_sources.json), [AMPICBench pins](../configs/audit_sources.json) and [initial inventory](benchmark-circuits.csv). The [response register](source-responses.csv) groups 63,354 SKY130 bases by device, terminal role, incidence and ports. Exclude 27 direct AnalogGym front ends before summing bases or rows.

The [interface review](source-interfaces.csv) accepted 163 of 576 unresolved groups. Most exclusions lacked an identifiable output, supported MOS model or supply. The source check compares full portable graphs using igraph. Offline checks compare per-net terminal counts and three rounds of adjacent devices to distinguish feedback paths.

## Measurement definitions

[Small amplifiers](../configs/spaces/small_amplifiers.json), [AMPICBench](../configs/spaces/ampic.json), [response circuits](../configs/spaces/source_responses.json) and [interfaces](../configs/spaces/source_interfaces.json) use 8/2/2 SKY130 designs for training, validation and test. [AICircuit](../configs/spaces/aicircuit.json) uses 24/4/4 on SKY130 and FreePDK45. Keep related geometries and PVTs together.

- Use the [21 op-amp and 19 LDO metrics](measurements.md#phase-1-targets). Where compensation is absent, `ccpf` sets the output load. Three-stage LOADBench adaptations swap inputs for negative feedback.
- AMPICBench uses release MOS devices and sizing, flattened bias generators, 20 µA sources scaled by `vb` and 0.65 VDD common mode for the telescopic amplifier. [Reference bench](../circuits/biasref/shared/tb_tran.sp)
- Start [SKY130 responses](benchmarks.md#sky130-response-targets) at zero stored energy. The [current port](../circuits/currentport/shared/tb_tran.sp) steps from 1 to 5 µA with 100 kΩ to midrail and a 10 kΩ load. Divide ΔV by 4 µA for transimpedance, then by 10 kΩ for current gain. Require magnitude ≥0.01 plus output and ripple checks.
- The [AICircuit translation](../src/anakim/design/aicircuit.py) preserves coupled-winding order and coupling 0.88. These loaded schematic tests do not establish phase noise, yield or layout performance.

### Voltage, RF and system targets

| Category | Stimulus and load | Targets |
|---|---|---|
| [Voltage amplifier](../circuits/voltageamp/shared/) | Buffered 1 and 1.1 MHz tones, 10 mV peak each, load `rk` in kΩ | 19 including loaded half-power bandwidth relative to 1 kHz |
| [LNA](../circuits/lna/shared/), [RF stage](../circuits/rfstage/shared/), [PA](../circuits/pa/shared/) | 1 and 1.1 GHz, 50 Ω source and load, 10 mV per tone or 50 mV for PA | 20 including input reflection magnitude and transducer gain |
| [Mixer](../circuits/mixer/shared/), [receiver](../circuits/receiver/shared/) | 1 and 1.1 GHz, 700 MHz LO, 10 kΩ differential load | 14 including conversion gain at 300 MHz and LO and RF feedthrough |
| [VCO](../circuits/vco/shared/), [transmitter](../circuits/transmitter/shared/) | Independent copies at 0.25 and 0.75 VDD, startup pulse, 10 MΩ VCO or 50 Ω transmitter load | 13 or 17 including frequency, tuning slope and output swing at both controls |

The [metric code](../src/anakim/performance/radio.py) meters −VDD × supply current. Ideal controls and input generators are outside the meter.

- Driven voltage and RF windows are 10–20 µs and 40–60 ns respectively. Compute peak amplitude from twice the sine/cosine projection magnitude. Tone power is peak²/(2R). Conversion uses 300, 400 and 200 MHz bins. Both wanted amplitudes must reach 1% of drive. AC sweeps span 1 kHz–10 GHz.
- For oscillators compare 40–80 ns with 80–120 ns. Frequency requires ten cycles and RMS ≥1% VDD. At both biases require late RMS ≥80% of early RMS and transmitter output ≥100 µV RMS. Retain measured power and swing without a frequency. [Transmitter tank probes](dataset.md#multi-metric-performance-targets) are diagnostic.

## Verification and reproduction

HSPICE N-2017.12-SP2 passed RC, device and 18 [analytic checks](../scripts/check_measures.py). The three-design pilot compared singletons and both batch orders. Production checked both orders for every design. Of 24,402 production attempts, 8,062 had warnings. Review listings before treating a design as a reference.

- `port_at_0591` stalled until Gear integration, explicit pivoting, a 2 ps maximum step and [shorter batches](../configs/spaces/interface_batches.json).
- Order-dependent transmitter peaks led to 25 Ω PA input termination per arm and 50 Ω series winding resistance. The 32 Ω trial failed a singleton check. The standalone PA retains 12 Ω. Use Gear, explicit pivoting and a 3 ps limit. A FreePDK45 SS/125 °C discrepancy cleared at 1.5 ps. [Batch settings](../configs/spaces/aicircuit_batches.json)

| Source group | Published pilot | Published grid |
|---|---|---|
| Small amplifiers | `small-amps-feedback` | `small-amps-final` |
| Response circuits | `gaps-check` | `audit-responses` |
| AMPICBench | `audit-ampic-check` | `audit-ampic-grid` |
| Additional interfaces | `audit-ports-probes` | `audit-ports-pairs` |
| AICircuit | `source-rf-check` | `source-rf-grid` |

To check existing releases, use the cached upstream sources for regeneration checks.

```sh
python3 scripts/datasets.py --audit-training runs/training-audit.csv --jobs 10
python3 scripts/audit_imports.py --source-audit > runs/source-coverage.csv
python3 scripts/audit_sources.py --check
```

For replay use the `benchmarks` extra, [pinned models](../pdks/README.md) and both releases at `b342bf1` in a separate [workspace](../README.md#workspace-setup). Use fresh IDs. Omit `--download` for cached sources or `--check` to regenerate.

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
