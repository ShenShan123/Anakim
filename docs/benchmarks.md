# Initial benchmark imports

**1,530 topologies added 25,020 designs and 75,060 observations.** HSPICE measured [988,995 of 1,057,392 eligible values](benchmark-coverage.csv) after confirming 123 input ranges. Only 17,799 observations passed functionality, including five of 1,152 LDO cases. These draws measure response across the sampled space. Yield and specification compliance remain unknown.

| Process group | Distinct designs | Observations | Eligible values | Measured | Missing | Nonfunctional observations | Rejected attempts |
|---|---:|---:|---:|---:|---:|---:|---:|
| Real | 21,468 | 64,404 | 838,224 | 800,757 | 37,467 | 49,902 | 530 |
| Predictive | 3,552 | 10,656 | 219,168 | 188,238 | 30,930 | 7,359 | 22 |
| **Total** | **25,020** | **75,060** | **1,057,392** | **988,995** | **68,397** | **57,261** | **552** |

## Inputs and selection

Use [pinned inputs](../configs/benchmark_sources.json), the [circuit register](benchmark-circuits.csv) and [SKY130 register](sky130-circuits.csv). Upstream measurements are for audit only. All labels here come from new simulations.

| Source | Download and selection |
|---|---|
| [LOADBench](https://zenodo.org/records/21759759) | All 101 combined circuit and testbench files, reduced models and 707 circuit sidecars. The ZIP reader skips simulation-history CSVs and nested archives. Seventeen amplifiers meet the size rule. |
| [AnalogGym](https://github.com/CODA-Team/AnalogGym/tree/0a9d1390ade361e2b4a2d33181e22367edbb8afc) | Complete repository. Keep 17 amplifiers, two regulators and the PLL charge pump. Use the Spectre definition for Qu_LEC because its SPICE file is empty. The second regulator is under design variables. The PLL library requires Cadence. Three voltage references are available through the SKY130 collection. |
| [Analog Circuits SKY130](https://huggingface.co/datasets/pphilip/analog-circuits-sky130) | Both configurations, including failed cases. Group 130,409 observations into 63,354 base circuits. Of 3,210 large bases, 1,681 repeat connectivity, 18 have direct AnalogGym implementations and 18 lack a supported port or device mapping. Keep 1,493. |
| [AICircuit](https://github.com/AvestimehrResearchGroup/AICircuit/tree/eaf803a6b17151bd44b7ec1bbcc36a8a8897d751) | Complete repository. All 11 Spectre netlist views across nine circuits contain at most 18 transistors. |
| [Analog Design Bench](https://huggingface.co/datasets/Arcadia-2026/analog-design-bench) | Complete [repository](https://github.com/Arcadia-1/analog-design-bench) and task metadata. Twenty-nine of 50 reference DUTs meet the size rule. The authors reserve this benchmark for evaluation. Keep its CC BY-NC 4.0 solutions and 275 reference metrics in the local source area only. |

Count flattened MOS and bipolar instances, excluding fixtures, unused cells, fingers and multiplicity. Keep ≥20 devices. Exactly 20 lies outside the size tiers. Compare polarity, terminal roles and connectivity across both phases after substitution. SKY130 model names take precedence over type labels.

## Simulation scope

| Source and category | Topologies | Processes | Designs per cell | Train / validation / test |
|---|---:|---:|---:|---:|
| LOADBench and AnalogGym op-amps | 34 | 6 | 32 | 24 / 4 / 4 |
| AnalogGym LDOs | 2 | 6 | 32 | 24 / 4 / 4 |
| AnalogGym charge pump | 1 | 6 | 32 | 24 / 4 / 4 |
| SKY130 response measurements | 1,493 | SKY130 only | 12 | 8 / 2 / 2 |

The [benchmark](../configs/spaces/benchmarks.json) and [SKY130](../configs/spaces/sky_circuits.json) draws share geometry partitions across families. Keep `family_group_id` and clusters intact.

- Preserve DUT wiring and substitute release models, lengths and widths. Use the [full amplifier and LDO metrics](measurements.md#phase-1-targets). The basic regulator uses a 100/400 kΩ divider. Probe the active regulator at the feedback gate.
- Drive pumps with individual and simultaneous 10 ns pulses into a midrail meter. Record signed steering currents, mismatch, idle and overlap currents, recovery, means and power. Both steady directions must exceed 1 nA.
- SKY130 uses `width` for NMOS, `mir` for PMOS and `vb` for exposed bias. Normalize fixed passives to 10 kΩ, 1 pF and 1 µH. Use DUT junction models and a 10 kΩ PNP base resistor in `sky_at_0753`. Ninety circuits with operating-point failures use [zero initial energy](../configs/spaces/startup.json) at all PVTs.

### SKY130 response targets

Apply a step at 100 ns. Average voltage over 70–95, 200–240 and 450–500 ns. Record extrema over 100–500 ns, final 50 ns ripple, voltage change, initial/final supply current and mean power. Positive current denotes draw. External controls lie outside the meter.

| Category | DUTs | Additional measurements |
|---|---:|---|
| `gainstage` | 185 | First-output step gain for a 0.1 VDD input change |
| `passbank` | 394 | Regulation and droop under a load conductance change from 5 to 15 µS |
| `biasref` | 244 | Line regulation from 95 to 100 percent of nominal supply |
| `samplebank` | 378 | Step gain and hold error after a 0.25 to 0.75 VDD input transition |
| `clockbank` | 29 | Peak absolute feedthrough during complementary clock reversal |
| `lcstage` | 249 | Gain from the first control input with all other controls fixed |
| `slicer` | 9 | Decision margin at the first output across a polarity reversal |
| `tuning` | 4 | Output peak-to-peak swing after a control step |
| `currentstage` | 1 | Output current and change into a 10 kΩ load |

Use the [conversion rules](../src/anakim/performance/benchmarks.py) for signs and masks. No tuning or clock-bank response and only 12 sample-bank responses passed functionality. The 500 ns window cannot establish steady-state or RF performance.

## Confirmed input ranges

HSPICE initially measured 988,872 values. [Point checks](../data/releases/phase1/follower_points.csv.gz) recovered 123 op-amp ranges, including three valid zeros. The remaining 68,397 gaps reflect unmet measurement criteria.

| Topology | SKY130 | GF180MCU | FreePDK45 |
|---|---:|---:|---:|
| `ag_peng_iac` | 62 | 14 | 4 |
| `ag_peng_tcfc` | 36 | 0 | 0 |
| `lb_threestagea_a1_1_6` | 0 | 0 | 7 |
| **Total** | **98** | **14** | **11** |

Require [two solves](../src/anakim/simulation/followers.py) within 0.1% or 1 µV. Reject raised minimum conductance. The register holds 5,166 accepted readings and 411 rejected attempts. Join by design, condition and sample. [Interpolate](../src/anakim/dataset/followers.py) the longest interval tracking within 2% VDD. Leave independent swing and functionality unchanged.

## Training grid alternatives

Of 4,366 affected training designs, [retuning](measurements.md#retuning-designs) found complete alternatives for 1,175, partial improvements for 2,465 and none for 726. Keep alternative settings and original masks separate.

## Source attribution

The LOADBench adaptations are based on [the Zenodo record](https://doi.org/10.5281/zenodo.21759759) by M. Leibl et al., [publication](https://doi.org/10.1145/3831599.3840321), under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Retain the [AnalogGym license](licenses/benchmarks/AnalogGym-BSD-3-Clause.txt), [SKY130 notice](licenses/benchmarks/NOTICE), [Apache license](licenses/benchmarks/LICENSE) and [component licenses](licenses/benchmarks/LICENSES/). The sizing, models, stimulus and measurements described here are Anakim adaptations.

## Reproduction

Start from the [array expansion](measurements.md#reproduce-the-expansion) with [pinned models](../pdks/README.md), HSPICE and the `benchmarks` extra. Use the final command alone to audit an expanded checkout. Continue with [point recovery and Git circuits](git-circuits.md#reproduction).

```sh
python3 scripts/import_circuits.py --download
python3 scripts/collect_benchmarks.py --run-id imported-pilot --pilot --jobs 6
python3 scripts/collect_benchmarks.py --run-id imported-grid --jobs 12 --settings configs/spaces/benchmark_retries.json
python3 scripts/collect_benchmarks.py --run-id sky-pilot --sky --pilot --jobs 6
python3 scripts/collect_benchmarks.py --run-id sky-grid --sky --jobs 12
python3 scripts/datasets.py --benchmarks sky-grid sky-pilot --jobs 6
python3 scripts/datasets.py --benchmarks imported-grid imported-pilot --jobs 6
python3 scripts/datasets.py --audit-training runs/training-audit.csv --jobs 6
```

For interruptions, supply a fresh ID and previous IDs via `--reuse`. Apply [retry settings](../configs/spaces/benchmark_retries.json) only at the named test, PVT and zero-based draw offset. Keep stimuli and draws fixed. Isolate unresolved rows. Accept late worker output only after clean completion and row-level replay.
