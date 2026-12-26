# Small and medium analog building blocks

The two [Anakim datasets](dataset.md) gained **1,540 small cores and 589 medium circuits** in eight existing categories. Every variant has a distinct transistor netlist. Each has 12 SKY130 designs, measured at FF/−40 °C, TT/25 °C and SS/125 °C at 1.8 V. The [coverage report](block-coverage.csv) counts all 25,548 designs, 76,644 observations and 879,372 eligible measurements.

| Category | Small cores | Medium variants | Functional observations | Total observations |
|---|---:|---:|---:|---:|
| `gainstage` | 853 | 129 | 20,962 | 35,352 |
| `samplebank` | 490 | 460 | 421 | 34,200 |
| `biasref` | 83 | 0 | 797 | 2,988 |
| `passbank` | 56 | 0 | 499 | 2,016 |
| `slicer` | 25 | 0 | 125 | 900 |
| `lcstage` | 21 | 0 | 20 | 756 |
| `tuning` | 10 | 0 | 12 | 360 |
| `currentstage` | 2 | 0 | 0 | 72 |
| **Total** | **1,540** | **589** | **22,836** | **76,644** |

All target slots have measurements, including those for 53,808 nonfunctional responses. Use the [response definitions](benchmarks.md#sky130-response-targets) to interpret the 500 ns window. The functionality checks describe the applied load and stimulus. They cannot establish specification compliance, native circuit yield, RF performance or steady-state operation.

## Source selection

The [importer](../src/anakim/design/blocks.py) reads the [pinned](../configs/benchmark_sources.json) transistor graphs from [Analog Circuits SKY130](https://huggingface.co/datasets/pphilip/analog-circuits-sky130/tree/5a859d4c4376b6641367b66f5b125750819f985b). It groups the 130,409 upstream rows by base circuit and discards upstream performance labels.

- [AnalogToBi](https://github.com/Seungmin0825/AnalogToBi/tree/e2033e9e5347dd0b702d24a8809de0c0f5470f87/Dataset) contributed 1,187 cores with 2–19 transistors. Each selected core passed a comparison against its [pinned Git file](../configs/block_sources.json) before adaptation. The comparison preserves device types, terminal roles, connectivity and named external ports, ignoring instance labels and internal net names.
- [OCB from CktGNN](https://github.com/zehao-dong/CktGNN) contributed 352 converted two- and three-cell amplifier cores with six or nine MOS devices. This selection limits the repeated transconductance cells to the two smallest sizes.
- [AnalogGym](https://github.com/CODA-Team/AnalogGym) contributed one seven-transistor reference through the same SKY130 conversion.

Of 15,779 candidate bases, 2,321 distinct source signatures remained after canonicalization. The [source register](block-sources.csv) records the representative base, number of matching bases, SHA-256 of its source graph JSON, and selection or exclusion reason. Exclude unsupported devices and interfaces, undriven signal inputs, dangling internal nets, missing CMOS pairs and duplicate terminal signatures across both releases. The [redistribution notices](licenses/benchmarks/NOTICE), [upstream licenses](licenses/benchmarks/LICENSES/), [AnalogToBi MIT license](licenses/benchmarks/AnalogToBi-MIT.txt) and [SkyWater license](licenses/benchmarks/SkyWater-HD-Apache-2.0.txt) accompany the adaptations.

## Adaptations and checks

The medium circuits combine the selected cores with the [SkyWater HD buffer](https://github.com/google/skywater-pdk-libs-sky130_fd_sc_hd/blob/ac7fb61f06e6470b94e8afdf7c25268f62fbd7b1/cells/buf/sky130_fd_sc_hd__buf_1.spice) from the [pinned cell library](../configs/git_sources.json). Each `_clock` variant drives two clock phases through separate four-transistor buffers. Each `_output` variant drives a four-transistor output stage through a 10 kΩ resistor with 10 kΩ local feedback across each inverter. Retain the 21–27 transistor compositions. These are Anakim variants of the upstream circuits.

Use the [shared model and passive substitutions](benchmarks.md#simulation-scope), including the release NMOS and PMOS models for the buffer. The two width controls size the core and driver together. `vb` sets exposed bias controls where present. Start from zero stored energy. Omit AnalogToBi 801's capacitor with both terminals on VOUT1, which HSPICE ignored. Give each 1 µH winding in 1182 a 1 Ω series resistance to break ideal inductor loops.

The [draw](../configs/spaces/blocks.json) shares geometry and split assignments with the earlier SKY130 response families. Each topology has eight training, two validation and two test designs. The three PVT observations stay together. The existing six-process candidate selection and joint holdouts remain fixed. This small per-topology budget cannot support a 100-example context.

HSPICE N-2017.12-SP2 ran three individual training designs and both three-design orders per topology at nominal PVT. It ran all 12 designs in both orders at each PVT. After order-sensitive readings on 642 and 1074 and automatic integration changes on 758, we repeated the pilot and all three conditions for those circuits with RUNLVL 6 and a 0.5 ns maximum timestep. The default is RUNLVL 5 and 1 ns. The final 10,645 pilot and 12,774 production runs passed the row mapping, probe and functionality checks. Of the 76,644 production pairs, 16 had unequal readings within tolerance. Two of 6,387 standalone comparisons also differed within tolerance. The limits were 0.1% relative or 1 µV, 10 pA or 10 pW absolute.

HSPICE warned about floating bulk connections on 641 topologies, nodes without a DC path on 432, singular supplies on 47 and single-connection nodes on four. Counts overlap. The shared benches can leave secondary outputs open and unused stimulus sources disconnected. Check `batch_warning_count` in the aligned audit table, `warnings` in `attempts.csv` and the deck before using a circuit as a reference design. The measurements check repeatability under the stated conditions. Numerical convergence across arbitrary timesteps remains unverified.

## Reproduction

For offline verification, run the last two commands below. To regenerate the sources, install the `benchmarks` extra and run the first command, omitting `--download` for a populated source cache. To repeat the collection, use the current code with the paired releases from commit `76d61de` in a separate [workspace](../README.md#workspace-setup), the pinned PDKs and a licensed HSPICE executable. Use fresh run IDs. Publication rejects duplicate topologies.

```sh
python3 scripts/import_git.py --blocks --download --check
python3 scripts/collect_benchmarks.py --blocks --pilot --run-id block-check --jobs 6
python3 scripts/collect_benchmarks.py --blocks --run-id block-grid --jobs 12
python3 scripts/datasets.py --benchmarks block-grid block-check --jobs 10
python3 scripts/datasets.py --audit-training runs/training-audit.csv --jobs 10
python3 scripts/audit_imports.py --blocks
```

The published campaigns are `blocks-final-pilot` and `blocks-final-grid`. The collector reused earlier runs only after matching the rendered deck, model cards and row mapping and replaying the raw results. The manifests record the source runs and the pre-simulation design hashes.
