<p align="center">
  <img src="docs/assets/anakim-cover.jpg" width="100%" alt="An Anakim giant touches a golden contact on a vast circuit, sending a turquoise sine wave across the valley.">
</p>
<h1 align="center"><img src="docs/assets/anakim-initial.svg" alt="A" height="23">nakim</h1>

Anakim aims to build a **large pretrained foundation model for analog circuit performance regression**. Given a circuit’s topology, design parameters, fabrication process and operating conditions, the model will predict quantities such as gain in dB, bandwidth in Hz and power in watts.

Inspired by [TabPFN](https://pmc.ncbi.nlm.nih.gov/articles/PMC11711098/), Anakim will use simulated designs as examples at prediction time. Our central experiment asks how far a few examples can take us when both the topology and the process are new. For instance, can ten simulated amplifier designs help predict the performance of an eleventh **without updating the model’s weights**?

The [proposed regressor](docs/plan.md#shared-predictor) uses a graph neural network (GNN) to encode circuit topology. A shared Transformer combines the graph features with numerical inputs and simulated examples. A linear layer predicts each metric directly, with no language modeling or text generation. Circuit functionality is an auxiliary classification task.

**Phase 1.** The [30-topology collection](docs/collections.md#phase-1-candidates) contains 737,280 candidates across six processes. Of these, 323,040 designs have 969,120 HSPICE observations. Use [phase1-v2](data/releases/phase1-v2/) and the [phase1-v3 supplement](data/releases/phase1-v3/) together. The [pilot](data/releases/phase1-v1/) is already in v2.

**Phase 5.** The [hierarchical systems](docs/collections.md#phase-5-systems) include a sensor interface, differential chain, filter, ADC, DAC and switched-capacitor converter. Their [separate release](data/releases/phase5-v1/) contains 1,152 designs and 3,456 observations. See the [research plan](docs/plan.md) for scope and limitations.

**Transient accuracy is provisional.** Replays at fixed settings passed after recovery. Tighter settings changed 188 of 2,880 sampled labels in [v2](docs/expansion.md#sensitivity-to-solver-settings) and 237 of 4,320 in the [v3 supplement](docs/collections.md#numerical-checks). Buck converters showed the largest shifts.

## Use the dataset

Start with the compressed [OTA](data/releases/phase1-v2/ota.csv.gz), [op-amp](data/releases/phase1-v2/opamp.csv.gz), [bandgap](data/releases/phase1-v2/bandgap.csv.gz), [LDO](data/releases/phase1-v2/ldo.csv.gz) or [buck](data/releases/phase1-v2/buck.csv.gz) table. Each has one row per design and condition. The [data guide](docs/dataset.md) describes the measurements and [coverage.csv](data/releases/phase1-v2/coverage.csv) reports failures and costs by topology and process. The pilot remains available as plain CSV. For the additional designs, use the [candidate and observation tables](data/releases/phase1-v3/) and the [reproduction guide](docs/collections.md#reproduction). Verify Phase 1 with Python 3.10+ and Phase 5 with the [pinned sampling dependencies](pyproject.toml). These checks run without a PDK or simulator.

```sh
python3 scripts/phase5.py --release phase5-v1 --verify
python3 scripts/audit_phase1.py --release phase1-v3 --portable
python3 scripts/audit_phase1.py --release phase1-v2 --portable
python3 scripts/audit_phase1.py --release phase1-v1 --portable
```

## Repository layout

Keep reusable inputs and code in the repository. Keep large generated files in the [workspace](#workspace-setup). The directory names below are relative to the repository root.

```text
Anakim/
├── README.md                 Project entry point and directory conventions
├── AGENTS.md                 Instructions for contributors using agents
├── pyproject.toml            Python package metadata
├── data/releases/            Pilot and expanded data, manifests and split assignments
├── docs/
│   ├── assets/               README cover and Anakim logo
│   ├── plan.md               Current research plan
│   ├── dataset.md            Pilot data guide and measurement definitions
│   ├── collections.md        Phase 1 additions and hierarchical Phase 5 benches
│   ├── expansion.md          Expansion audit, sizing decisions and reproduction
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
│   ├── sensor/, differential/, filter/  Analog chains and baseband systems
│   ├── adc/, dac/, converter/           Mixed-signal and power converters
│   └── smoke/                Standalone simulator checks
├── pdks/                     Local PDK files by process and revision
├── src/anakim/               Python modules
├── scripts/                  Entry points for repeatable tasks
└── tests/                    Offline tests and small reproducible fixtures
```

### Where a new circuit goes

Keep the circuit template and its testbenches side by side in `circuits/<class>/<topology>/`. Use `dut.sp` for connectivity and `tb_<analysis>.sp` for stimuli, loads, and measurements. Put a bench shared by several topologies in `circuits/<class>/shared/`. Only the circuit template contributes to the topology graph.

The first OTA uses these files on SKY130.

| Path | Contents |
|---|---|
| `circuits/ota/ota_5t/dut.sp` | Parameterized circuit with an explicit port order |
| `circuits/ota/ota_5t/tb_dc.sp` | Bias, output clamp, differential stimulus and measurements |
| `configs/pdks/sky130.json` | Revision, model aliases, units and corner files |
| `configs/spaces/ota_5t/sky130.json` | Fixed qualification cases, pilot widths and bias ranges |

Save local process files under [pdks/](pdks/README.md). Git tracks the directory layout and ignores installed libraries. Use `configs/local/` for machine-specific paths. Each PDK has a pinned model mapping. The candidate PVT grid is broader than the three points budgeted per design.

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

Run these commands from the repository root. The initializer and release verification use the standard library. The offline tests require the [pilot dependencies](pyproject.toml) for scrambled Sobol sampling and run without a simulator or PDK.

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

### Phase 1 qualification

Use Python 3.10+ and the [pinned model files](pdks/README.md). Activate the `anakim` Conda environment on this machine. The inventory uses only the standard library. A simulation requires HSPICE on `PATH` with its license environment loaded. SKY130 and GF180MCU also require ngspice for independent device checks. The optional comparison uses `finesim -spice`.

```sh
python3 scripts/qualify.py
python3 scripts/qualify.py --run-id ota-dc --pdk sky130 gf180mcu freepdk45 asap7 --corners TT SS FF
python3 scripts/qualify.py --run-id ota-tt --pdk sky130 gf180mcu freepdk45 asap7 --finesim
```

Choose a fresh run ID for each invocation. Without `--pdk`, a named run checks only the RC sweep. With a PDK, the runner checks RC, device curves and then the OTA. It starts with one job at a time. Set `--jobs` to bound concurrent conditions when resources permit. Failed checks exit nonzero and preserve raw evidence. See the [measurement protocol](docs/plan.md#14-accelerate-simulation-without-changing-the-benchmark).

For a qualification run, open `runs/experiments/<run_id>/manifest.json`. The run ID versions each table. Look up a condition in `data/performance/<run_id>/conditions.json`, then open `<condition_id>.json` beside it. Each observation points to its independent HSPICE attempt. Device checks live under `data/pdk/<run_id>/`, the graph under `data/topology/<run_id>/`, and sizing and model bindings under `data/design/<run_id>/`. The runner snapshots the source inputs in `data/sources/<run_id>/`. Qualification produces no training release or split.

### Reproduce the five-class pilot

For the 20-topology run, follow the [expanded release instructions](docs/expansion.md#reproduction) after preparing the pilot.

The published data used HSPICE V-2023.12-SP1, Python 3.11, SciPy 1.17.1 and NumPy 2.4.6. Run the [qualification checks](#phase-1-qualification) for the installed PDKs first. FreePDK3 supplies only TT. Use the default TT check on that kit. The collectors use the [sampling and split rules](docs/plan.md#13-prune-the-design-space-with-an-llm-agent-and-sample-adaptively) and require HSPICE. Both release commands run offline. Choose fresh IDs for a replay.

```sh
python3 scripts/prepare_ota.py --run-id ota-dc-replay --jobs 2
python3 scripts/release_ota.py --run-id ota-dc-replay
python3 scripts/prepare_transients.py --run-id transients-replay --jobs 2
python3 scripts/release_phase1.py --release pilot-replay --ota ota-dc-replay --transient transients-replay
python3 scripts/release_phase1.py --release pilot-replay --verify
```

The OTA collector checks all six PDKs, freezes candidates, runs RC and device checks, then measures the OTA. The transient collector freezes all four remaining classes before it starts the RC check and the transient benches. The exporter verifies source checksums, regenerates candidate assignments and checks each measurement against its raw HSPICE output and replay. It rejects incomplete collections. Neither command overwrites an existing result.

The intermediate OTA release under `data/releases/<run_id>/` contains the following files. The combined release keeps the five class tables together with shared device, condition, split and provenance files.

| File | Use |
|---|---|
| `observations.csv` | One row per design and condition. Inputs include the three device sizes, bias fraction `vb`, process, corner, temperature and supply. The DC targets are `gm_s`, `idd_a` and `supply_power_w`. |
| `device_curves.csv` | Join by `condition_id`, model and size using each design's instance bindings. Each polarity has five gate-bias samples. |
| `splits.json` | One assignment per design with its geometry group. All three observations inherit that split. |
| `manifest.json` | Domain versions, checksums, sampling environment, coverage and failures by process and condition. |

Use `size_unit` to distinguish nm from fin counts. Multiply `vb` by `vdd_v` to recover tail gate voltage. The [DC bench](circuits/ota/ota_5t/tb_dc.sp) measures supply power as VDD × IDD. Keep query measurements, functionality, status, warnings, sampling stage and artifact metadata out of model inputs. All released DC metrics are present, including those on nonfunctional designs. Specification checks remain `not_run`. Review the [FreePDK45 model sensitivity](docs/simulation-sources.md#freepdk45-dc-sensitivity) before combining predictions across simulators.

### Trace a result

The [data model](docs/plan.md#161-keep-four-independently-verifiable-datasets) defines the keys.

1. Open `data/releases/<release_id>/manifest.json` to identify the OTA and transient run IDs, checksums and coverage. Use `splits.csv` for design assignments. The original workspace retains `data/<domain>/<run_id>/` and the simulator artifacts.
2. In `performance/`, look up `condition_id` for the actual PVT combination and testbench settings. Find the accepted attempt by design, condition and analysis. Follow its artifact path to `runs/<simulator>/<run_id>/<batch_id>/`. Match `row_id` in `rows.csv` to the deck and raw output.
3. Use the design's instance bindings to check its topology and PDK model. Keep the release ID and split ID with each training or evaluation run under `runs/experiments/<experiment_id>/`.
