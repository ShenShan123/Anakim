<p align="center">
  <img src="docs/assets/anakim-cover.jpg" width="100%" alt="An Anakim giant touches a golden contact on a vast circuit, sending a turquoise sine wave across the valley.">
</p>
<h1 align="center"><img src="docs/assets/anakim-initial.svg" alt="A" height="23">nakim</h1>

Anakim predicts analog circuit performance from a circuit graph, sizing, process and operating conditions. Following [TabPFN](https://pmc.ncbi.nlm.nih.gov/articles/PMC11711098/), it uses measured [support examples](docs/plan.md#in-context-regression) to predict new designs with frozen weights.

**In [all 42 categories](docs/pretraining.md), at least 10% of designs pass every original functional check and every applicable [performance limit](docs/performance-limits.md) at all three points.** The lowest rate is 13.59% for op-amps. All categories also clear 25% strict functionality and 50% basic operation. We added [201,797 HSPICE training designs](docs/balance55.md) to bring ICsprout55 to 252,452 designs. Every previous row and holdout stays in place.

The [two models pretrained from scratch](docs/full-transfer.md) passed **13/40 cross-technology and 11/40 cross-topology** test comparisons at 100 support designs per cell. The [previous results](docs/strict-transfer.md) were 14/40 and 11/40. Median R² rose slightly and median MAPE increased in both studies. The goal is MAPE ≤10% and R² ≥0.9 together in all 40 comparisons.

[Earlier seven-process validation](docs/icsprout55.md#frozen-validation) · [Six-process test](docs/transfer-study.md) · [Deployment](docs/transfer.md) · [Use the checkpoint](docs/architecture.md#use-the-frozen-checkpoint) · [Plan](docs/plan.md) · [Changelog](docs/CHANGELOG.md)

The studies share the [four held-out variants](docs/plan.md#holdout-designs-for-both-tests), ASAP7 and FreePDK3, five metrics per circuit and 3,696 test designs. [Pretraining](docs/plan.md#transfer-studies) holds out either both processes or the four topology clusters. The deployment model uses all other topology–process combinations. Every frozen fit shares weights across circuits and predicts each metric directly. [Pooled fine-tuning and two-stage calibration](docs/transfer-study.md#calibration) are scored separately.

## Use the dataset

| Dataset files | Categories | Topologies | Distinct designs | Observations | Stored metrics | Measured values |
|---|---:|---:|---:|---:|---:|---:|
| [Phase 1 schematics](data/releases/phase1/) | 17 | 5,268 | 945,330 | 2,835,990 | 284 | 43,755,408 |
| [Phase 5 systems](data/releases/phase5/) | 25 | 1,833 | 903,786 | 2,711,358 | 314 | 28,754,430 |
| **Total** | **42** | **7,101** | **1,849,116** | **5,547,348** | **598** | **72,509,838** |

**Usage limits.** Eight Phase 1 `ampic_` adaptations use [CC BY-NC 4.0](docs/licenses/benchmarks/AMPICBench-CC-BY-NC-4.0.txt). Check [attribution and filtering](docs/source-audit.md#rights-and-attribution) before use. The [ICsprout55 preview kit](pdks/README.md#icsprout55-source-process) prohibits commercial mass-production tapeouts.

The [loader](docs/dataset.md#load-a-dataset-in-python) returns inputs, targets in physical units, validity masks and observation keys. Seven transmitter probes remain in the raw data, leaving [591 final outputs](docs/performance/pretraining/outputs.csv). Use `joint_source=True` for the separate joint control and the [pair selector](docs/dataset.md#splits-and-holdouts) for each transfer study.

Run from the project root with pandas for the first command and PyTorch for the last. The short run checks the historical graph model on CPU.

```sh
PYTHONPATH=src python3 -c 'from anakim.dataset import load_samples; print(load_samples("gainstage", scale="small", split="train").inputs.head())'
python3 scripts/datasets.py
python3 scripts/scale_performance.py --run-id joint-smoke --method graph --steps 6 --batch 2 \
    --widths 16 --seeds 17 --draws 17 --budgets 0 10
```

See [coverage](docs/dataset.md#measured-coverage), [measurement definitions](docs/measurements.md#multi-metric-performance-targets) and [numerical limits](docs/measurements.md#numerical-checks). Some transient labels depend on timestep.

## Workspace setup

Use Python 3.10+ and the [dependencies](pyproject.toml) for your task. Offline tests need no PDK or simulator. The initializer creates missing directories and preserves existing files.

```sh
python3 scripts/init_workspace.py
python3 -m unittest discover -s tests
```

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
| `docs/` | [Datasets](docs/dataset.md), [research decisions](docs/plan.md), [original discussion](docs/original_plan.md) and evidence |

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

Use a fresh run ID. A named run without a PDK checks RC alone. With a PDK it checks RC, devices and the OTA in sequence. FreePDK3 supports TT only. Limit concurrency with `--jobs`. Read the [verification protocol](docs/plan.md#simulation-checks) before scaling.

### Reproduce the five-class pilot

The [original pilot](docs/phase1-v1-audit.csv) used HSPICE V-2023.12-SP1, Python 3.11, SciPy 1.17.1 and NumPy 2.4.6. Collectors freeze candidates before measurement. Exporters check assignments, raw readings and hashes offline.

```sh
python3 scripts/prepare_ota.py --run-id ota-dc-replay --jobs 2
python3 scripts/release_ota.py --run-id ota-dc-replay
python3 scripts/prepare_transients.py --run-id transients-replay --jobs 2
python3 scripts/release_phase1.py --release pilot-replay --ota ota-dc-replay --transient transients-replay
python3 scripts/release_phase1.py --release pilot-replay --verify
```

For the original collections, run the offline checks below. See [hierarchical systems](docs/modules.md#reproduction), [blocks](docs/blocks.md#reproduction) and [source imports](docs/source-audit.md#verification-and-reproduction) for later additions.

```sh
PYTHONPATH=src python3 -c 'from anakim.dataset import observations; print(next(observations("phase1", "ota")))'
python3 scripts/audit_phase1.py --portable
python3 scripts/phase5.py --verify
```

### Trace a result

1. Find run IDs, splits and checksums in `data/releases/<release_id>/manifest.json`. Qualification runs use `runs/experiments/<run_id>/manifest.json`.
2. Resolve `condition_id` to PVT and fixture settings. Match the accepted attempt by design, condition and analysis.
3. Match `batch_id` and `row_id` to the deck, row map and measurements under `runs/<simulator>/<run_id>/`. Check instance bindings and model revision against the [provenance records](docs/measurements.md#execution-and-provenance).
