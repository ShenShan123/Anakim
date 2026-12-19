<p align="center">
  <img src="docs/assets/anakim-cover.jpg" width="100%" alt="An Anakim giant touches a golden contact on a vast circuit, sending a turquoise sine wave across the valley.">
</p>
<h1 align="center"><img src="docs/assets/anakim-initial.svg" alt="A" height="23">nakim</h1>

Anakim aims to build a **large pretrained foundation model for analog circuit performance regression**. Given a circuit’s topology, design parameters, fabrication process and operating conditions, the model will predict quantities such as gain in dB, bandwidth in Hz and power in watts.

Inspired by [TabPFN](https://pmc.ncbi.nlm.nih.gov/articles/PMC11711098/), Anakim will use simulated designs as examples at prediction time. Our central experiment asks how far a few examples can take us when both the topology and the process are new. For instance, can ten simulated amplifier designs help predict the performance of an eleventh **without updating the model’s weights**?

The [proposed regressor](docs/plan.md#shared-predictor) uses a graph neural network (GNN) to encode circuit topology. A shared Transformer combines the graph features with numerical inputs and simulated examples. A linear layer predicts each metric directly, with no language modeling or text generation. Circuit functionality is an auxiliary classification task.

**Current milestone** — build a reproducible dataset for OTAs, voltage-output op-amps, bandgap references, LDOs and synchronous buck converters. The repository contains the [research plan](docs/plan.md), a [pilot configuration](configs/pilot.json), a [standalone RC sweep](circuits/smoke/rc_sweep.sp), and a Python package skeleton. The dataset pipeline and model training are planned work.

## Repository layout

Keep reusable inputs and code in the repository. Keep large generated files in the [workspace](#workspace-setup). The directory names below are relative to the repository root.

```text
Anakim/
├── README.md                 Project entry point and directory conventions
├── AGENTS.md                 Instructions for contributors using agents
├── pyproject.toml            Python package metadata
├── docs/
│   ├── assets/               README cover and Anakim logo
│   ├── plan.md               Current research plan
│   ├── simulation-sources.md Simulator capabilities and sources for the pilot
│   └── original_plan.md      Archived discussion in Chinese
├── configs/
│   ├── pilot.json            Circuit classes, PDK pools, PVT grid, sampling budgets
│   ├── pdks/                 Device mappings, model sections, and corner aliases
│   └── spaces/               Bounds and constraints for each topology and PDK
├── circuits/                 Circuit templates and testbenches by class and topology
│   ├── ota/                  Operational transconductance amplifiers
│   ├── opamp/                Voltage-output op-amps
│   ├── bandgap/              Bandgap references
│   ├── ldo/                  Low-dropout regulators
│   ├── buck/                 Synchronous buck converters
│   └── smoke/                Standalone simulator checks
├── pdks/                     Local PDK files by process and revision
├── src/anakim/               Python modules
├── scripts/                  Entry points for repeatable tasks
└── tests/                    Offline tests and small reproducible fixtures
```

### Where a new circuit goes

Keep the circuit template and its testbenches side by side in `circuits/<class>/<topology>/`. Use `dut.sp` for connectivity and `tb_<analysis>.sp` for stimuli, loads, and measurements. Put a bench shared by several topologies in `circuits/<class>/shared/`. Only the circuit template contributes to the topology graph.

For example, the planned five-transistor OTA on SKY130 would use these files.

| Proposed path | Contents |
|---|---|
| `circuits/ota/ota_5t/dut.sp` | Parameterized circuit with an explicit port order |
| `circuits/ota/ota_5t/topology.json` | Source revision, terminal roles, and matched groups |
| `circuits/ota/ota_5t/tb_open_loop_ac.sp` | Bias, load, AC stimulus, and measurement commands |
| `configs/pdks/sky130.json` | Model aliases, pin mapping, units, and supported corners |
| `configs/spaces/ota_5t/sky130.json` | Legal bounds, sampling ranges, steps, and parameter relationships |

Save local process files under [pdks/](pdks/README.md). Git tracks the directory layout and ignores installed libraries. Use `configs/local/` for machine-specific paths. The six PDKs in the pilot are candidates for compatibility checks. The candidate PVT grid is broader than the three points budgeted per design.

### Python modules

| Under `src/anakim/` | Responsibility |
|---|---|
| `topology/` | Parse netlists, identify duplicates, and produce canonical graphs. |
| `pdk/` | Resolve device and corner mappings and build characterization tables. |
| `design/` | Validate sizing constraints, bind instances, prune ranges, and sample designs. |
| `simulation/` | Render batches for qualified simulators, run them, and reconcile rows and retries. |
| `performance/` | Extract metrics and distinguish simulation status, basic function, and specification compliance. |
| `dataset/` | Validate joins, freeze splits, assemble releases, and batch variable-length inputs. |
| `models/`, `training/`, `evaluation/` | Pretrain the circuit regressor and measure how prediction error changes with the number of simulated examples. |

## Workspace setup

Run these commands from the repository root with Python 3. They use the standard library and require no simulator.

```sh
python3 scripts/init_workspace.py
python3 -m unittest discover -s tests
```

The initializer creates missing directories and preserves existing files. By default it creates `data/` and `runs/` in the repository. To keep large runs outside a synced folder, set an absolute workspace path in your shell before initialization.

```sh
export ANAKIM_WORKDIR="$HOME/Anakim-work"
python3 scripts/init_workspace.py
```

This selects a separate storage location. Existing files stay where they are. Git ignore rules do not control iCloud synchronization.

```text
<workspace>/
├── data/
│   ├── sources/              Original inputs by source and revision
│   ├── topology/             Versioned templates, instances, nets, and edges
│   ├── design/               Candidate designs, bindings, and parameter values
│   ├── pdk/                  Device catalog and independent characterization
│   ├── performance/          Conditions, attempts, labels, and metric values
│   └── releases/             Manifests, split assignments, and quality reports
└── runs/
    ├── hspice/               Rendered decks, row maps, measurements, logs, waveforms
    └── experiments/          Config snapshots, checkpoints, predictions, and scores
```

The [simulation plan](docs/plan.md#14-accelerate-simulation-without-changing-the-benchmark) uses HSPICE as the reference and proposes testing FineSim on the same candidates. The initializer creates `runs/hspice/`. Future runners will create sibling directories such as `runs/finesim/` on demand.

### Trace a result

The [data model](docs/plan.md#161-keep-four-independently-verifiable-datasets) defines the keys. Use these paths as the pipeline is implemented.

1. Open `data/releases/<release_id>/manifest.json` to identify the four domain versions, their checksums, and the split assignments. Each version lives under `data/<domain>/<version>/`.
2. In `performance/`, look up `condition_id` for the actual PVT combination and testbench settings. Find the accepted attempt by design, condition and analysis. Follow its artifact path to `runs/<simulator>/<run_id>/<batch_id>/`. Match `row_id` in `rows.csv` to the deck and raw output.
3. Use the design's instance bindings to check its topology and PDK model. Keep the release ID and split ID with each training or evaluation run under `runs/experiments/<experiment_id>/`.
