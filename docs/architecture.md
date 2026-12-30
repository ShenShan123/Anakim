# Shared graph Transformer

**At 100 support designs per cell, the frozen predictor passes 13 of 40 technology comparisons and 11 of 40 topology comparisons.** Both studies use the same architecture and train independently from scratch. A pass requires MAPE ≤10% and R² ≥0.9 together for one circuit, process and metric.

[Prediction](#one-prediction-per-metric) · [Training](#train-and-export) · [Inference](#use-the-frozen-checkpoint) · [Dataset and holdouts](dataset.md#splits-and-holdouts)

## Frozen results

| Supports per cell | Technology passes | Median MAPE | Median R² | Topology passes | Median MAPE | Median R² |
|---:|---:|---:|---:|---:|---:|---:|
| 0 | 0 | 214.56% | −0.010 | 0 | 287.63% | −0.394 |
| 5 | 2 | 93.06% | 0.556 | 3 | 105.09% | 0.146 |
| 10 | 3 | 54.52% | 0.683 | 3 | 68.85% | 0.403 |
| 20 | 7 | 34.82% | 0.838 | 4 | 42.59% | 0.713 |
| 50 | 8 | 26.92% | 0.904 | 8 | 32.25% | 0.821 |
| 100 | 13 | 20.40% | 0.947 | 11 | 31.77% | 0.865 |

At 100 supports, four circuit–metric pairs passed on both kits in the technology study and two in the topology study. Among [matched baselines](performance/full_transfer/controls.csv), TabPFN passed 4 of 40 comparisons, Gaussian processes 3, trees 2 and the support mean 0.

The [larger training set](dataset.md#design-quality) left all 80 pass decisions at 100 supports unchanged. Relative to the [previous fits](performance/full_transfer/prior.json), technology median MAPE fell from 22.74% to 20.40% and median R² rose from 0.946 to 0.947. Topology median MAPE fell from 32.02% to 31.77% and median R² fell from 0.871 to 0.865. Only supply power passed for `shunt_trim` on either kit in either study. These comparisons use one seed and a reused test panel. The added designs and task order changed together.

[Scores by budget](performance/full_transfer/curves.csv) · [By category](performance/full_transfer/categories.csv) · [Per comparison](performance/full_transfer/metrics.csv.gz) · [Checkpoint and score hashes](performance/full_transfer/evaluation.json)

Use [full_transfer](performance/full_transfer/) for current results and [pretraining](performance/pretraining/) for the matching training data audit. Other report directories retain inputs for replay, controls and earlier checkpoint verification.

## One prediction per metric

Each task fixes topology, process, fixture and operating point. A support example reveals measured outcomes. A query reveals only its inputs. All 591 outputs share **one graph encoder, four Transformer layers of width 336 and one scalar readout**. Each model has 4,776,209 parameters and predicts directly without ensembles or output corrections.

1. The [graph encoder](../src/anakim/models/circuit.py) pools wiring, device types, sizes, multiplicities and five current samples into 32 features. Each design adds [109 global inputs](../src/anakim/dataset/endpoints.py) covering 30 sizing values, 30 presence flags, seven process and operating features and 42 category flags.
2. A [slot](performance/pretraining/outputs.csv) identifies the requested metric within a category. The [predictor](../src/anakim/models/metric.py) encodes each visible response with its standardized value, magnitude, transformed value and sign, validity and a support flag.
3. Queries attend to supports and themselves. One head has no distance penalty. One combines sizing and relative device-current distances when currents vary. Two emphasize sizes associated with the visible response. With no valid support for a metric, the model uses its zero-shot path.
4. The readout returns one scalar. [Decoding](../src/anakim/training/normalization.py) reverses the signed asinh transform and restores physical units. Response scales use visible supports only.

## Evaluation

[Kernel herding](../src/anakim/evaluation/support.py) orders support designs by sizing alone. Both studies use [identical prefixes](performance/challenge/queries.json) on the eight [held-out cells](dataset.md#splits-and-holdouts). At the maximum budget that costs 800 designs or 2,400 operating points. Only the [five requested measurements](../src/anakim/dataset/focus.py) per circuit are visible on supports and scored on queries.

| Circuit | Five outputs |
|---|---|
| OTA | Transconductance, gain, gain-bandwidth product, phase margin, supply power |
| Op-amp | Step gain, gain, gain-bandwidth product, phase margin, supply power |
| Bandgap | Reference voltage, temperature coefficient, line regulation, 1 kHz supply rejection, supply power |
| LDO | Load regulation, line regulation, dropout, 1 kHz supply rejection, supply power |

[Scoring](../src/anakim/evaluation/paired.py) retains 51,498 test values and masks 2,694 gaps. MAE and R² include measured zeros. MAPE uses the 50,594 nonzero values, including [tiny bandgap voltages](dataset.md#verification) that dominate pooled MAPE. R² is undefined for constant or singleton targets. All 96 [hidden-query checks](../tests/test_metric.py) passed.

Keep joint control and deployment separate. [Pooled fine-tuning](../src/anakim/evaluation/axes.py) updates one copy across all eight cells. [Calibration](../src/anakim/evaluation/calibration.py) fits residuals on held-out supports. Both are separate baselines.

## Validation and scaling

At 100 supports the current fits passed 14 technology and 11 topology comparisons on validation. [Rank recipes](../src/anakim/evaluation/axes.py) across both complete panels by passes, then pairs passing on both kits, threshold violations and relative MAE against the support mean at the same operating point.

[Earlier validation](performance/extension/validation.json) selected `matched_both`. In a [separate scaling study](performance/challenge/forecasts.csv), the previous size’s relative MAE predicted the next size’s error more accurately than a power law in all 12 comparisons.

## Train and export

The [trainer](../scripts/transfer_axes.py) uses seed 20261221, 48,000 updates and 24 tasks per update. In the four target categories, [sampling weights](../src/anakim/training/paired.py) favor cells with at least 132 designs. Those matching the target topology or process get weight 12, others get 2. All remaining cells get 1.

In these four categories, tasks with supports have a 90% chance of restricting labels to the five requested outputs. The trainer samples up to two visible metrics per supported task. Large cells can require more tasks to cover their new training designs. At the final support budget, the [scheduler](../src/anakim/training/paired.py) assigns just enough tasks from cells with spare capacity to cover designs unseen at each operating point. The update budget stays fixed. [Schedules](performance/pretraining/sampling.csv) cover every eligible training design at all three points.

The training grid packs inputs, device features and targets with the same design offsets. This avoids padding every cell to the largest cell. [Tests](../tests/test_paired.py) verify exact input and target agreement with the padded representation. The [variant study](dataset.md#transfer-accuracy-of-the-variants) uses the previous release and trainer.

Run after [dataset verification](dataset.md#verification) with the training dependencies and a CUDA device. Use a fresh output directory for a new run.

```sh
for axis in technology topology; do
    python3 scripts/transfer_axes.py --axis "$axis" --runs matched_both --seeds 20261221 \
        --out runs/quality30/fits --device cuda:0
done
python3 scripts/report_foundations.py --fits runs/quality30/fits --out runs/quality30/fits/report --device cuda:0
```

The [report](../scripts/report_foundations.py) verifies both training runs before test scoring. [Training](performance/full_transfer/fits.csv) took 248.3 and 246.5 seconds on separate RTX 4090 GPUs. Frozen evaluation took 2.1 and 1.7 seconds. These times exclude data preparation and [simulation](performance/pretraining/cost.csv).

## Use the frozen checkpoint

Run from the repository root with `PYTHONPATH=src`. Weights stay local. [`load_frozen`](../src/anakim/evaluation/axes.py) checks the axis and release hashes. Earlier exports must match their published file hashes. Each output has three operating-point rows and one column per query.

```python
from pathlib import Path
from anakim.dataset.focus import CRITICAL, focused_transfer
from anakim.evaluation.axes import load_frozen, predict_cell
from anakim.evaluation.support import herd

axis = "technology"  # or "topology"
model, norm = load_frozen(f"runs/quality30/fits/report/{axis}-20261221.pt", axis=axis)
_, tasks, _ = focused_transfer(Path("data/releases"), "graph", targets_only=True, axis=axis)
cell = next(herd(tasks, 100)).cell
pred = predict_cell(model, norm, cell, cell.indices("train"), cell.indices("test")[:2],
                    CRITICAL[cell.kind])
print(cell.topology, cell.pdk, pred["supply_power_w"])
```

[Study tests](../tests/test_study_contract.py) reconstruct a Phase 5 sensor hub input and replay the published curves offline without checkpoints.
