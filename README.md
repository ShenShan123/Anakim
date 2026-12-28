<p align="center">
  <img src="docs/assets/anakim-cover.jpg" width="100%" alt="An Anakim giant touches a golden contact on a vast circuit, sending a turquoise sine wave across the valley.">
</p>
<h1 align="center"><img src="docs/assets/anakim-initial.svg" alt="A" height="23">nakim</h1>

Anakim aims to build a **large pretrained foundation model for analog circuit performance regression**. Given a circuit’s topology, design parameters, fabrication process and operating conditions, the model will predict quantities such as gain in dB, bandwidth in Hz and power in watts.

Inspired by [TabPFN](https://pmc.ncbi.nlm.nih.gov/articles/PMC11711098/), Anakim uses simulated designs as examples at prediction time. Our central experiment asks how far a few examples can take us when both the topology and the process are new. For instance, can ten simulated amplifier designs help predict the performance of an eleventh **without updating the model’s weights**?

**[Current joint transfer results](docs/precision.md)** · [Architecture and vectors](docs/architecture.md) · [Data audit](docs/critical.md#measurements-and-coverage) · [Changelog](docs/CHANGELOG.md)

We test [four challenging variants](docs/challenge.md#choosing-the-variants) on **ASAP7 and FreePDK3**. The frozen test split contains **3,696 designs** on `folded_cascode` (OTA), `nested_miller` (op-amp), `shunt_trim` (bandgap) and `pmos_input` (LDO). This round uses [five critical metrics per circuit](docs/critical.md#frozen-protocol) for both the measured examples and scoring. That gives 40 comparisons at each budget.

**The goal is 40 of 40 comparisons at 100 examples or fewer.** At 100 examples per topology and kit, [frozen prediction](docs/precision.md#test-results) passed **10/40**, up from 5. Bandgap power passed on both kits from ten examples. Median R² improved from 0.798 to 0.845, while median MAPE rose from 39.94% to 41.12% on the first seed. Separate support-only fine-tuning passed **14/40**, up from 9. Adding circuit-specific fits reached **23/40**. [Exploratory power and voltage fits](docs/precision.md#follow-up-experiments) raised this to **25/40**. The [remaining misses](docs/precision.md#remaining-misses) include op-amp dynamics and numerically sensitive reference voltages.

Pretraining uses all **7,073 other topologies**, 905,104 designs and 34,724,469 final measurements on the four source processes. The [measurement update](docs/measurements.md#source-training-measurements-for-the-critical-metric-study) added 513,793 source labels. The [selected frozen model](docs/precision.md#metric-separable-graph-transformer) has 4.78M parameters and shares a graph encoder, four Transformer layers and one scalar readout across metrics. [All 40 scores](docs/performance/precision/extra/scorecard.svg) · [Validation results](docs/precision.md#validation-experiments) · [Reproduction](docs/precision.md#reproduction) · [Earlier five-metric study](docs/critical.md) · [Original challenge](docs/challenge.md)

The [previous rotating experiment](docs/systems.md) covered 220 test topologies. Its 7.54% median MAPE and 0.967 median R² at 100 examples describe 84 eligible topologies. The current challenge uses a different population. Compare models on the [same four circuits](docs/precision.md#test-results).

The earlier [paired scaling study](docs/paired-scaling.md) tests joint transfer on **FreePDK3 and ASAP7**, covering 202 topologies and 33,676 frozen test designs. It compares the [graph model](src/anakim/models/circuit.py), [token Transformer and PFNs](src/anakim/models/tabular.py) with matched circuit data and similar trainable parameter counts. A fixed subset of 139 target topologies permits a sweep from 33,264 to 677,088 source designs. The [plan](docs/plan.md#model-inputs-and-dimensions) defines the inputs and multi-output readout. The [dataset guide](docs/dataset.md#multi-metric-performance-targets) defines the metrics for all 42 categories.

**[Accuracy targets and support selection](docs/accuracy.md)** · [Models through 97.19M parameters](docs/performance/accuracy-curves.csv) · [Test results with kernel herding](docs/performance/accuracy-herding.csv)

**[Paired results](docs/performance.md)** · [Scaling curves](docs/performance/paired-curves.csv) · [MAE, MAPE and R² by metric](docs/performance/paired-metrics.csv.gz) · [Training and resume](docs/paired-scaling.md#reproduction-and-resume)

**[Earlier ASAP7-only report](docs/performance/asap7.html)** · [By topology](docs/performance/asap7-topologies.csv) · [By category](docs/performance/asap7-categories.csv) · [Model size and support budgets](docs/performance/asap7-curves.csv)

Open the HTML report locally to compare model widths and support budgets. Select a topology to see every metric in physical units.

## Use the dataset

The [dataset guide](docs/dataset.md) explains how to [load both datasets](docs/dataset.md#load-a-dataset-in-python), interpret [design variables](docs/dataset.md#design-variables) and calculate [performance targets](docs/dataset.md#multi-metric-performance-targets).

Use `from anakim.dataset import load_samples` to load a category from either release. For example, `load_samples("samplebank", scale="medium", split="train", pdk="sky130")` returns aligned inputs, physical targets, a measurement mask and design keys. The [seven-source audit](docs/source-audit.md) adds 3,244 topologies, including RF circuits and current-input stages.

**Noncommercial use.** The eight Phase 1 `ampic_` adaptations carry [CC BY-NC 4.0](docs/licenses/benchmarks/AMPICBench-CC-BY-NC-4.0.txt). See [attribution and filtering](docs/source-audit.md#rights-and-attribution) before training or redistributing.

Use `Dataset.balanced_candidates(category)` for **16 variants and 1,440 distinct designs at each of four sizes**, from small circuits through extra-large systems with at least 1,000 transistors. Each phase contributes eight variants and 720 designs per size across six processes. Pass `joint_source=True` for the subset eligible for pretraining after the topology and process exclusions. The [four-size selection and full counts](docs/dataset.md#four-size-design-candidates) identify the measured population and its frozen partitions.

The [historical scale benchmark](docs/dataset.md#balanced-circuit-scales) uses eight topologies per scale spanning 4–883 transistors. Its loader is `Dataset.balanced(category)`. The [hierarchical circuits](docs/modules.md) include eight additional linearizer, shunt, resistor DAC and sensor-hub schematics with 24 designs per process. Array and system targets cover the measured DC output and power curves, loaded output impedance and spot noise.

| Dataset files | Categories | Topologies | Distinct designs | Observations | Stored metrics | Measured values |
|---|---:|---:|---:|---:|---:|---:|
| [Phase 1 schematics](data/releases/phase1/) | 17 | 5,257 | 819,908 | 2,459,724 | 284 | 37,710,584 |
| [Phase 5 systems](data/releases/phase5/) | 25 | 1,820 | 772,580 | 2,317,740 | 314 | 24,484,319 |
| **Total** | **42** | **7,077** | **1,592,488** | **4,777,464** | **598** | **62,194,903** |

The model uses [591 final category–metric pairs](docs/performance/critical/outputs.csv). The raw totals include [seven transmitter diagnostics](docs/dataset.md#multi-metric-performance-targets). The complete tables contain **96.86%** of [eligible measurements](docs/dataset.md#measured-coverage). Each blank has a recorded [outcome](docs/measurements.md#measurement-outcomes). Rechecking 263 disputed timing values recovered 249 numeric labels.

The [retuning audit](docs/measurements.md#retuning-designs) links missing metrics to the settings that produced them. On the historical grid, [35 shared settings](docs/measurements.md#targeted-parameter-optimization) covered the remaining 224,677 physical gaps. The initial imports also have [123 newly confirmed op-amp input ranges](docs/benchmarks.md#confirmed-input-ranges) and measured training alternatives for 3,640 designs. Each setting keeps its own measurements and design ID.

The [paired trainer](scripts/paired_performance.py) excludes ASAP7 and FreePDK3 independently of the [held-out topology clusters](docs/plan.md#joint-holdout). Use `joint_source=True` with `load_samples` to select the same source rows. See the [current training commands](docs/critical.md#reproduction) and [historical commands](docs/systems.md#reproduction). The short example below checks the historical graph model on CPU.

```sh
PYTHONPATH=src python3 -c 'from anakim.dataset import load_samples; print(load_samples("gainstage", scale="small", split="train").inputs.head())'
python3 scripts/datasets.py
python3 scripts/scale_performance.py --run-id joint-smoke --method graph --steps 6 --batch 2 \
    --widths 16 --seeds 17 --draws 17 --budgets 0 10
```

The first command uses pandas. The second verifies both datasets offline. The benchmark also requires PyTorch. See the [simulation instructions](docs/measurements.md#add-or-reproduce-metrics) before adding metrics.

For a [row-by-row training audit](docs/measurements.md#observation-audit-and-corrections), run `python3 scripts/datasets.py --audit-training runs/training-audit.csv`. The [report](docs/training-audit.csv) counts corrected values, usable targets, missing measurements and nonfunctional observations by category and process.

**Transient accuracy is provisional.** Smaller timesteps changed some measurements and functionality labels. Review the [numerical limits](docs/measurements.md#numerical-checks) before interpreting results.

Run these checks from the repository root. The row stream and the Phase 1 audit use the standard library. The Phase 5 audit also needs the [sampling dependencies](pyproject.toml). The two audits replay the original collection records. All three run offline without a simulator or PDK.

```sh
PYTHONPATH=src python3 -c 'from anakim.dataset import observations; print(next(observations("phase1", "ota")))'
python3 scripts/audit_phase1.py --portable
python3 scripts/phase5.py --verify
```

## Repository layout

Keep reusable inputs and code in the repository. Keep large generated files in the [workspace](#workspace-setup). The directory names below are relative to the repository root.

```text
Anakim/
├── README.md                 Project entry point and directory conventions
├── AGENTS.md                 Instructions for contributors using agents
├── pyproject.toml            Python package metadata
├── data/releases/            The Phase 1 and Phase 5 datasets, one folder each
├── docs/
│   ├── assets/               README cover and Anakim logo
│   ├── plan.md               Current research plan
│   ├── CHANGELOG.md          Research decisions and measured milestones
│   ├── architecture.md       Model diagrams and example vectors
│   ├── dataset.md            Phase readers, design variables and performance metrics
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
│   ├── sampler/, mux/, comparator/, delay/  Sampling, routing, decision and timing circuits
│   ├── linearizer/, shunt/   Offset differential pairs and shunt arrays
│   ├── flash/, rdac/         Threshold banks and resistor-string DACs
│   ├── currentport/, voltageamp/, rfstage/  Loaded circuit responses
│   ├── lna/, mixer/, pa/, vco/, receiver/, transmitter/  RF stages and systems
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
| `dataset/` | Validate joins, freeze splits, assemble the two datasets, and batch variable-length inputs. |
| `models/`, `training/`, `evaluation/` | Pretrain the circuit regressor and measure how prediction error changes with the number of simulated examples. |

## Workspace setup

Run these commands from the repository root. The initializer and dataset verification use the standard library. The offline tests require the [pilot dependencies](pyproject.toml) for scrambled Sobol sampling and run without a simulator or PDK.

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
│   └── releases/             The Phase 1 and Phase 5 datasets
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

For the original grids, the [Phase 1 collector](scripts/expand_phase1.py) extends the pilot and the [Phase 5 collector](scripts/phase5.py) measures the original systems. Follow the [hierarchical collection instructions](docs/modules.md#reproduction) for the 56 larger schematics and the [block collection instructions](docs/blocks.md#reproduction) for the SKY130 cores and driven circuits. Follow the [final source audit](docs/source-audit.md#verification-and-reproduction) for the remaining imports.

The five-class pilot used HSPICE V-2023.12-SP1, Python 3.11, SciPy 1.17.1 and NumPy 2.4.6. The [Git circuit campaign](docs/git-circuits.md#reproduction) used HSPICE N-2017.12-SP2. Run the [qualification checks](#phase-1-qualification) for the installed PDKs first. FreePDK3 supplies only TT. Use the default TT check on that kit. The collectors use the [sampling and split rules](docs/plan.md#13-prune-the-design-space-with-an-llm-agent-and-sample-adaptively) and require HSPICE. Both release commands run offline. Choose fresh IDs for a replay.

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

Use `size_unit` to distinguish nm from fin counts. Multiply `vb` by `vdd_v` to recover tail gate voltage. The [DC bench](circuits/ota/ota_5t/tb_dc.sp) measures supply power as VDD × IDD. Keep query measurements, functionality, status, warnings, sampling stage and artifact metadata out of model inputs. All released DC metrics are present, including those on nonfunctional designs. Specification checks remain `not_run`. Review the [FreePDK45 model warning](docs/measurements.md#numerical-checks) before combining predictions across simulators.

### Trace a result

The [data model](docs/plan.md#161-keep-four-independently-verifiable-datasets) defines the keys. For the Phase 1 and Phase 5 datasets, use the [provenance guide](docs/measurements.md#execution-and-provenance). The steps below trace the pilot.

1. Open `data/releases/<release_id>/manifest.json` to identify the OTA and transient run IDs, checksums and coverage. Use `splits.csv` for design assignments. The original workspace retains `data/<domain>/<run_id>/` and the simulator artifacts.
2. In `performance/`, look up `condition_id` for the actual PVT combination and testbench settings. Find the accepted attempt by design, condition and analysis. Follow its artifact path to `runs/<simulator>/<run_id>/<batch_id>/`. Match `row_id` in `rows.csv` to the deck and raw output.
3. Use the design's instance bindings to check its topology and PDK model. Keep the release ID and split ID with each training or evaluation run under `runs/experiments/<experiment_id>/`.
