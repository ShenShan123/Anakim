# SKY130 building blocks

**2,129 topologies contributed 25,548 designs and 76,644 observations.** HSPICE measured all [879,372 eligible values](block-coverage.csv). Retain the 53,808 nonfunctional observations. The [500 ns response](benchmarks.md#sky130-response-targets) tests a particular stimulus and load. Steady-state behavior and yield remain unverified.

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

## Source selection

The [importer](../src/anakim/design/blocks.py) grouped [Analog Circuits SKY130](https://huggingface.co/datasets/pphilip/analog-circuits-sky130/tree/5a859d4c4376b6641367b66f5b125750819f985b) graphs by base circuit and discarded upstream labels. The [register](block-sources.csv) records 2,321 distinct signatures from 15,779 candidate bases, their hashes and exclusion reasons.

- [AnalogToBi](https://github.com/Seungmin0825/AnalogToBi/tree/e2033e9e5347dd0b702d24a8809de0c0f5470f87/Dataset) supplied 1,187 cores checked against [pinned netlists](../configs/block_sources.json) by terminal role, type, wiring and external ports.
- [OCB](https://github.com/zehao-dong/CktGNN) supplied 352 two- or three-cell amplifiers. [AnalogGym](https://github.com/CODA-Team/AnalogGym) supplied one reference.

Retain [NOTICE](licenses/benchmarks/NOTICE), [upstream licenses](licenses/benchmarks/LICENSES/), [AnalogToBi MIT](licenses/benchmarks/AnalogToBi-MIT.txt) and [SkyWater Apache 2.0](licenses/benchmarks/SkyWater-HD-Apache-2.0.txt).

## Adaptations and checks

The 589 medium variants add [SkyWater buffers](../configs/git_sources.json) to clock phases or an output with 10 kΩ input and feedback resistors. Core and driver share sizing. Apply the [standard substitutions](benchmarks.md#simulation-scope). Drop circuit 801's shorted capacitor. Add 1 Ω per winding in 1182 to break ideal loops.

Each [draw](../configs/spaces/blocks.json) uses 8/2/2 train/validation/test designs at three PVTs. HSPICE N-2017.12-SP2 passed 10,645 pilot and 12,774 production runs. For order sensitivity or integration changes on 642, 1074 and 758, raise RUNLVL from 5 to 6 and reduce maximum step from 1 to 0.5 ns. Differences stayed within 0.1% or 1 µV, 10 pA or 10 pW. Warnings included floating bulks on 641 topologies and absent DC paths on 432.

## Reproduction

For offline checks use the last two commands. Regeneration needs the `benchmarks` extra. Replay against `76d61de` in a separate [workspace](../README.md#workspace-setup) with HSPICE, pinned PDKs and fresh IDs. Published runs were `blocks-final-pilot` and `blocks-final-grid`.

```sh
python3 scripts/import_git.py --blocks --download --check
python3 scripts/collect_benchmarks.py --blocks --pilot --run-id block-check --jobs 6
python3 scripts/collect_benchmarks.py --blocks --run-id block-grid --jobs 12
python3 scripts/datasets.py --benchmarks block-grid block-check --jobs 10
python3 scripts/datasets.py --audit-training runs/training-audit.csv --jobs 10
python3 scripts/audit_imports.py --blocks
```
