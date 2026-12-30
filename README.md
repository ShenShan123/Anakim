<p align="center">
  <img src="docs/assets/anakim-cover.jpg" width="100%" alt="An Anakim giant touches a golden contact on a vast circuit, sending a turquoise sine wave across the valley.">
</p>
<h1 align="center"><img src="docs/assets/anakim-initial.svg" alt="A" height="23">nakim</h1>

Anakim predicts analog circuit performance from a circuit graph, sizing, process and operating conditions. Following [TabPFN](https://pmc.ncbi.nlm.nih.gov/articles/PMC11711098/), it uses measured [support examples](docs/architecture.md#one-prediction-per-metric) to predict new designs with frozen weights.

At 100 support designs per cell, the [frozen models](docs/architecture.md#frozen-results) passed **13/40 technology and 11/40 topology comparisons**. The goal is MAPE ≤10% and R² ≥0.9 together on every comparison.

[Dataset](docs/dataset.md) · [Architecture and training](docs/architecture.md) · [Use a checkpoint](docs/architecture.md#use-the-frozen-checkpoint) · [Plan](docs/plan.md) · [Changelog](docs/CHANGELOG.md)

## Use the dataset

[The two audited releases](docs/dataset.md#audited-releases) cover 7,109 topologies and 2,310,184 designs at three operating points each. All 42 categories meet the [30%, 45% and 70% design quality thresholds](docs/dataset.md#design-quality). See the [sixteen bandgap schematics](docs/dataset.md#additional-bandgap-references) and the [variant audit](docs/dataset.md#transfer-accuracy-of-the-variants).

**Usage limits.** Eight Phase 1 `ampic_` adaptations use [CC BY-NC 4.0](docs/licenses/benchmarks/AMPICBench-CC-BY-NC-4.0.txt). Check [attribution and filtering](docs/dataset.md#rights-and-attribution) before use. The [ICsprout55 preview kit](pdks/README.md#icsprout55-source-process) prohibits commercial mass-production tapeouts.

The [loader](docs/dataset.md#load-a-dataset-in-python) returns inputs, physical targets, validity masks and observation keys. The [study selector](docs/dataset.md#splits-and-holdouts) determines which cells contribute to pretraining.

Run from the project root with pandas.

```sh
PYTHONPATH=src python3 -c 'from anakim.dataset import load_samples; print(load_samples("gainstage", scale="small", split="train").inputs.head())'
python3 scripts/datasets.py
```

See [measurement coverage](docs/dataset.md#measured-coverage) and [timestep sensitivity](docs/dataset.md#verification).

## Workspace setup

Use Python 3.10+ and the [dependencies](pyproject.toml) for your task. Offline tests need no PDK or simulator. The initializer creates missing directories and preserves existing files.

```sh
python3 scripts/init_workspace.py
python3 scripts/check_project.py
python3 -m unittest discover -s tests
```

The [project check](scripts/check_project.py) checks repository paths, local links, section references and example syntax. The [study tests](tests/test_study_contract.py) need the training dependencies.

To store generated files elsewhere, set `ANAKIM_WORKDIR` to an absolute path before initialization.

```sh
export ANAKIM_WORKDIR="$HOME/Anakim-work"
python3 scripts/init_workspace.py
```

Existing files stay in place. Git ignore rules do not control cloud synchronization.

## Repository layout

| Location | Contents |
|---|---|
| `circuits/<class>/<topology>/` | DUT and testbenches. Put shared benches in `<class>/shared/` and standalone checks in `circuits/smoke/`. |
| `configs/` | [Pilot grid](configs/pilot.json), `pdks/` mappings, `spaces/` bounds and ignored `local/` paths |
| `pdks/<process>/<revision>/` | [Local model libraries](pdks/README.md) |
| `src/anakim/` | Reusable Python modules |
| `scripts/` and `tests/` | Entry points and offline checks |
| `data/releases/` | Phase 1 and Phase 5, one table per category |
| `data/{sources,topology,design,pdk,performance}/` | Snapshots, graphs, sizing, device curves and simulation records |
| `runs/` | Simulator artifacts, experiment manifests, checkpoints and scores |
| `docs/` | [Datasets](docs/dataset.md), [model and results](docs/architecture.md), [research decisions](docs/plan.md) and evidence |

### Where a new circuit goes

Use `dut.sp` for graph connectivity and `tb_<analysis>.sp` for stimuli, loads and measurements. The SKY130 OTA illustrates the layout.

| Path | Contents |
|---|---|
| `circuits/ota/ota_5t/dut.sp` | Parameterized circuit with an explicit port order |
| `circuits/ota/ota_5t/tb_dc.sp` | Bias, output clamp, differential stimulus and measurements |
| `configs/pdks/sky130.json` | Revision, model aliases, units and corner files |
| `configs/spaces/ota_5t/sky130.json` | Fixed qualification cases, pilot widths and bias ranges |

### Python modules

| Under `src/anakim/` | Responsibility |
|---|---|
| `topology/` | Parse netlists, identify duplicates, and produce canonical graphs. |
| `pdk/` | Resolve device and corner mappings and build characterization tables. |
| `design/` | Validate sizing constraints, bind instances, prune ranges, and sample designs. |
| `simulation/` | Render batches for qualified simulators, run them, and reconcile rows and retries. |
| `performance/` | Extract metrics and distinguish simulation status, basic function, and specification compliance. |
| `dataset/` | Validate joins, freeze splits, assemble the two datasets, and batch variable-length inputs. |
| `models/`, `training/`, `evaluation/` | Pretrain the circuit regressor and measure how prediction error changes with the number of simulated examples. |

### Phase 1 qualification

Install the [pinned PDKs](pdks/README.md) and load the HSPICE license. SKY130 and GF180MCU also need ngspice for independent checks. FineSim comparison is optional.

```sh
python3 scripts/qualify.py
python3 scripts/qualify.py --run-id ota-dc --pdk sky130 gf180mcu freepdk45 asap7 --corners TT SS FF
python3 scripts/qualify.py --run-id ota-tt --pdk sky130 gf180mcu freepdk45 asap7 --finesim
```

Use a fresh run ID. A named run without a PDK checks RC alone. With a PDK it checks RC, devices and the OTA in sequence. FreePDK3 supports TT only. Limit concurrency with `--jobs`. Read the [verification protocol](docs/dataset.md#verification) before scaling.

### Reproduce the five-class pilot

The [original pilot](docs/phase1-v1-audit.csv) used HSPICE V-2023.12-SP1, Python 3.11, SciPy 1.17.1 and NumPy 2.4.6. Collectors freeze candidates before measurement. Exporters check assignments, raw readings and hashes offline.

```sh
python3 scripts/prepare_ota.py --run-id ota-dc-replay --jobs 2
python3 scripts/release_ota.py --run-id ota-dc-replay
python3 scripts/prepare_transients.py --run-id transients-replay --jobs 2
python3 scripts/release_phase1.py --release pilot-replay --ota ota-dc-replay --transient transients-replay
python3 scripts/release_phase1.py --release pilot-replay --verify
```

For the original collections, run the offline checks below. For current releases, use the [dataset audit](docs/dataset.md#verification).

```sh
PYTHONPATH=src python3 -c 'from anakim.dataset import observations; print(next(observations("phase1", "ota")))'
python3 scripts/audit_phase1.py --portable
python3 scripts/phase5.py --verify
```

### Trace a result

1. Find run IDs, splits and checksums in `data/releases/<release_id>/manifest.json`. Qualification runs use `runs/experiments/<run_id>/manifest.json`.
2. Resolve `condition_id` to PVT and fixture settings. Match the accepted attempt by design, condition and analysis.
3. Match `batch_id` and `row_id` to the deck, row map and measurements under `runs/<simulator>/<run_id>/`. Check instance bindings and model revision against the [release records](docs/dataset.md#design-variables).
