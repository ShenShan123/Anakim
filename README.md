<p align="center">
  <img src="docs/assets/anakim-cover.jpg" width="100%" alt="An Anakim giant touches a golden contact on a vast circuit, sending a turquoise sine wave across the valley.">
</p>
<h1 align="center"><img src="docs/assets/anakim-initial.svg" alt="A" height="23">nakim</h1>

Anakim predicts analog circuit performance from a circuit graph, sizing, process and operating conditions. Following [TabPFN](https://pmc.ncbi.nlm.nih.gov/articles/PMC11711098/), it uses measured [support examples](docs/architecture.md#one-prediction-per-metric) to predict new designs with frozen weights.

At 100 support designs per cell, the [frozen models](docs/architecture.md#frozen-results) passed **13/40 technology and 11/40 topology comparisons**. The goal is MAPE ≤10% and R² ≥0.9 together on every comparison.

[Dataset](docs/dataset.md) · [Architecture and training](docs/architecture.md) · [Use a checkpoint](docs/architecture.md#use-the-frozen-checkpoint) · [Plan](docs/plan.md) · [Changelog](docs/CHANGELOG.md)

## Use the dataset

[One dataset](docs/dataset.md#load-a-dataset-in-python) includes every original design, the eight transfer cells and confirmed process ports. Select [qualified candidates](docs/dataset.md#seven-process-screen) for complete seven-kit coverage. Only the [transfer tests](docs/dataset.md#splits-and-holdouts) need split IDs.

**Usage limits.** Eight Phase 1 `ampic_` adaptations use [CC BY-NC 4.0](docs/licenses/benchmarks/AMPICBench-CC-BY-NC-4.0.txt). Check [attribution and filtering](docs/dataset.md#rights-and-attribution) before use. The [ICsprout55 preview kit](pdks/README.md#icsprout55-source-process) prohibits commercial mass-production tapeouts.

Run from the project root with pandas.

```sh
PYTHONPATH=src python3 -c 'from anakim.dataset import load_samples; print(load_samples("gainstage", qualified=True).inputs.head())'
python3 scripts/datasets.py
```

See the [Parquet export](docs/dataset.md#load-a-dataset-in-python), [measurement coverage](docs/dataset.md#measured-coverage) and [verification](docs/dataset.md#verification).

## Workspace setup

Use Python 3.10+ and the [dependencies](pyproject.toml) for your task. Offline tests need no PDK or simulator. Run the following commands from the repository root.

```sh
python3 scripts/init_workspace.py
python3 scripts/check_project.py
python3 -m unittest discover -s tests
```

The [study tests](tests/test_study_contract.py) need the training dependencies.

To store generated files elsewhere, set `ANAKIM_WORKDIR` to an absolute path before initialization.

```sh
export ANAKIM_WORKDIR="$HOME/Anakim-work"
python3 scripts/init_workspace.py
```

Existing files stay in place. Git ignore rules do not control cloud synchronization.

## Phase 1 qualification

Install the [pinned PDKs](pdks/README.md) and load the HSPICE license. SKY130 and GF180MCU also need ngspice for independent checks. FineSim comparison is optional.

```sh
python3 scripts/qualify.py
python3 scripts/qualify.py --run-id ota-dc --pdk sky130 gf180mcu freepdk45 asap7 --corners TT SS FF
python3 scripts/qualify.py --run-id ota-tt --pdk sky130 gf180mcu freepdk45 asap7 --finesim
```

Use a fresh run ID and follow the [verification protocol](docs/dataset.md#verification) before scaling.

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

## Trace a result

1. Find source checksums in the [unified manifest](data/releases/unified/manifest.json) and use the [process screen](docs/dataset.md#seven-process-screen) for new ports. For historical observations follow `data/releases/<release_id>/manifest.json`. Qualification runs use `runs/experiments/<run_id>/manifest.json`.
2. Resolve `condition_id` to PVT and fixture settings. Match the accepted attempt by design, condition and analysis.
3. Match `batch_id` and `row_id` to the deck, row map and measurements under `runs/<simulator>/<run_id>/`. Check instance bindings and model revision against the [release records](docs/dataset.md#design-variables).
