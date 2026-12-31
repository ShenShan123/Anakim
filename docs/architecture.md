# Shared graph Transformer

**At 100 support designs per cell, the frozen predictor passes 13 of 40 technology comparisons and 11 of 40 topology comparisons.** Both studies trained independently from scratch on the [original rosters](performance/pretraining/). The unified dataset retains their evaluation IDs. Its expanded source population has not been scored. A pass requires MAPE ≤10% and R² ≥0.9 together for one circuit, process and metric.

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

A task fixes the circuit, process, fixture and operating point. The [encoder](../src/anakim/models/circuit.py) combines wiring and device curves with the sizing. A [shared Transformer](../src/anakim/models/metric.py) uses the measured supports and a single scalar readout for all 591 outputs. Queries see the supports and their own inputs. [Normalization](../src/anakim/training/normalization.py) uses visible outcomes only.

## Evaluation

[Kernel herding](../src/anakim/evaluation/support.py) selects the same supports by sizing for both studies. The [panel](dataset.md#cross-technology-and-cross-topology-tests) fixes which metrics are visible. At 100 supports, the eight cells cost 800 designs or 2,400 operating points.

[Scoring](../src/anakim/evaluation/paired.py) retained 51,498 test values and masked 2,694 gaps. MAE and R² include measured zeros. The 50,594 nonzero values used for MAPE include [tiny bandgap voltages](dataset.md#verification) that dominate pooled MAPE. All 96 [hidden-query checks](../tests/test_metric.py) passed.

[Pooled fine-tuning](../src/anakim/evaluation/axes.py) updates one copy across all eight cells. [Calibration](../src/anakim/evaluation/calibration.py) fits residuals on held-out supports. Both are separate baselines.

## Validation and scaling

At 100 supports the current fits passed 14 technology and 11 topology comparisons on validation. [Rank recipes](../src/anakim/evaluation/axes.py) across both complete panels by passes, then pairs passing on both kits, threshold violations and relative MAE against the support mean at the same operating point.

[Earlier validation](performance/extension/validation.json) selected `matched_both`. In a [separate scaling study](performance/challenge/forecasts.csv), the previous size’s relative MAE predicted the next size’s error more accurately than a power law in all 12 comparisons.

## Train and export

[Training schedules](performance/pretraining/sampling.csv) cover each eligible design at all three points. Both studies use seed 20261221, 48,000 updates and 24 tasks per update. [The paired variant comparison](dataset.md#transfer-accuracy-of-the-variants) holds task order and category exposure fixed.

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

Run from the repository root with `PYTHONPATH=src` and the local checkpoint for the chosen study.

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
