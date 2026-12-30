# Anakim project plan v0.45

**Can the same architecture transfer to a new process and to a new topology?** At one budget of at most 100 simulated designs per cell, each model should meet both accuracy goals on every comparison. The [latest frozen fits](full-transfer.md) pass 13 of 40 for technology and 11 of 40 for topology. The [previous fits](strict-transfer.md) passed 14 and 11.

[Audited releases](dataset.md) · [Checks and training](pretraining.md#verification) · [Architecture](architecture.md) · [Changelog](CHANGELOG.md) · [Original discussion](original_plan.md)

## Decisions and priorities

1. Check [numerical sensitivity](precision.md#numerical-sensitivity) of op-amp transients and near-zero bandgap values. Keep signed, unclipped results. The [training audit](../src/anakim/dataset/operation.py) checks [three quality thresholds](pretraining.md#how-to-read-the-audit) by category. A failed design can still supply valid measurements.
2. Compare [sampling and attention](transfer-study.md#validation) at fixed size. Select one recipe on validation. Vary model width and data separately at matched budgets and episode order. Require better [validation forecasts](challenge.md#scaling) before extrapolating.
3. Check fresh designs, real processes and [held-out systems](modules.md). A finite RF observation window alone cannot establish system performance.

## Transfer studies

A cell is one topology on one process. [`split_roster`](../src/anakim/dataset/focus.py) selects available cells. [`training_cells`](../src/anakim/training/paired.py) selects frozen train rows. [The trainer](../scripts/transfer_axes.py) independently initializes each single-axis fit. The [audit](performance/pretraining/audit.json) records counts for all four populations.

| Study | What stays unseen during training |
|---|---|
| [Technology](performance/pretraining/technology.csv.gz) | Both target kits. All four variants occur on the five source kits, including ICsprout55. |
| [Topology](performance/pretraining/topology.csv.gz) | The four clusters. All seven processes contribute. |
| [Joint control](performance/pretraining/sources.csv.gz) | Both kits and all four clusters. |
| [Deployment](transfer.md) | Only the eight target cells. Both axes are familiar. |

### Holdout designs for both tests

The [fixed panel](../src/anakim/dataset/focus.py) crosses four variants with ASAP7 and FreePDK3. Each contributes five outputs per kit. Both studies reserve the same 27,224 support candidates, 1,848 validation designs and 3,696 tests. [These tests](../tests/test_study_contract.py) reconstruct the split and prefix fingerprints from the [ordered design records](performance/pretraining/holdouts.csv.gz) and replay the published scores.

## Joint holdout

The [control roster](performance/pretraining/coverage.csv) covers all 42 categories on the five source kits wherever available. Earlier studies using continuations or [rotating holdouts](systems.md) are historical comparisons. Keep their checkpoints separate.

## In-context regression

Each task fixes the topology, process, fixture and operating point. A support design reveals measured outcomes. A query reveals inputs only. [Isolation tests](../tests/test_metric.py) change hidden labels and masks and check that predictions stay fixed.

### Support selection

[Kernel herding](../src/anakim/evaluation/support.py) orders training designs by sizing alone. Methods share the [same prefixes](performance/challenge/queries.json) including zero support. At the largest budget the eight cells cost 800 designs or 2,400 operating points.

## Shared predictor

The [scalar graph model](architecture.md#one-prediction-per-metric) predicts physical quantities directly. Keep language models in design-space pruning and functionality classification auxiliary. Compare [pooled fine-tuning](transfer.md#pooled-fine-tuning), generic baselines and [calibration](transfer-study.md#calibration) separately.

### Model inputs and dimensions

[`make_cell`](../src/anakim/dataset/asap7.py) binds device geometry and independent current curves to graph instances at actual process, supply and temperature. [Coordinates, presence flags and units](../src/anakim/dataset/endpoints.py) determine the input layout. See the [worked example](architecture.md#from-an-example-to-a-prediction) and [joint reference](architecture.md#joint-graph-attention).

### Output labels

[Final slots](performance/pretraining/outputs.csv) exclude intermediate probes and identify nominal-only targets. [Normalization](../src/anakim/training/normalization.py) fits input statistics on training designs and response statistics on visible supports. [Inference](../src/anakim/evaluation/axes.py) reverses the transformation.

## Evaluation and scaling

[Scoring](../src/anakim/evaluation/paired.py) excludes exact zeros only from percentage error. Constant or singleton targets have undefined R². [Selection](../scripts/refine_performance.py) uses the full validation panel. The [report](../scripts/report_foundations.py) checks populations, compares against the support mean at the same operating point and keeps [individual scores](performance/full_transfer/metrics.csv.gz) alongside [summaries](performance/full_transfer/curves.csv). Report undefined references and separate characterization, simulation, adaptation and inference costs.

## Data and simulation

[The dataset builder](../scripts/datasets.py) maintains one table per category in each [audited release](dataset.md). Freeze evaluation groups before adaptive sampling. Keep near duplicates and all operating points together. Preserve [legal bounds](design-ranges.md), [source rights](source-audit.md#rights-and-attribution) and [process restrictions](../pdks/README.md).

### Simulation checks

Use the [pilot grid](../configs/pilot.json), [qualification fixtures](../scripts/qualify.py) and [analytic checks](../scripts/check_measures.py). Compare singles, batches and reversed sweeps by run, batch and row. Check FineSim against HSPICE before accepting accelerated labels. Investigate missing or inconsistent readings using the [raw evidence](../README.md#trace-a-result), [measurement rules](measurements.md#numerical-checks) and [waveform checks](balance55.md#verification-and-reproduction).
