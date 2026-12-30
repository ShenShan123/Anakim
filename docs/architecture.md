# How the shared predictor works

**One graph encoder, four Transformer layers and one scalar readout serve all 591 final outputs.** Both the [transfer](full-transfer.md) and [deployment](transfer.md) models have 4.78M parameters. Each task contains K measured examples and Q queries at one topology, process and PVT. Query measurements and masks stay hidden.

## One prediction per metric

[The graph encoder](../src/anakim/models/circuit.py) combines the wiring and device inputs. Each metric has a slot that identifies the requested output. The [scalar predictor](../src/anakim/models/metric.py) combines that slot with the design and six values per measured example. It predicts in transformed units. [Decoding](../src/anakim/training/normalization.py) restores physical units.

A metric without a valid example uses the same model’s zero-shot path. [Isolation tests](../tests/test_metric.py) vary other queries and hidden outcomes. [Pooled fine-tuning](transfer.md#pooled-fine-tuning) updates one copy across all eight cells.

### Use the frozen checkpoint

After [exporting weights](pretraining.md#pretraining), run from the repository root with `PYTHONPATH=src`. Each array has one row per operating point and one column per query.

```python
from pathlib import Path
from anakim.dataset.focus import CRITICAL, focused_transfer
from anakim.evaluation.axes import load_frozen, predict_cell
from anakim.evaluation.support import herd

axis = "technology"  # use "topology" for the other independent model
model, norm = load_frozen(f"runs/full-transfer/report/{axis}-20261221.pt", axis=axis)
_, tasks, _ = focused_transfer(Path("data/releases"), "graph", targets_only=True, axis=axis)
cell = next(herd(tasks, 100)).cell
pred = predict_cell(model, norm, cell, cell.indices("train"), cell.indices("test")[:2],
                    CRITICAL[cell.kind])
print(cell.topology, cell.pdk, pred["supply_power_w"])
```

[`load_frozen`](../src/anakim/evaluation/axes.py) checks the split and release hashes. Earlier exports work only with their published file hashes. See [deployment](transfer.md#reproduction), [earlier independent fits](foundations.md) and [six-process results](transfer-study.md#reproduction).

## Transfer experiments

The four attention heads use no distance penalty, sizing distance or two estimates of which coordinates matter to the response. [`drive_distance` and `metric_geometry`](../src/anakim/models/metric.py) implement two variations.

- Device-current attention gives sizing distance and relative current distance equal weight when current varies across supports.
- Causal attention limits each support to itself and earlier examples. Preprocessing still sees the full support set.

[Calibration](transfer-study.md#calibration) is a separate baseline.

## Reading the four paths

![Four paths through the graph Transformer, token Transformer, scratch PFN and TabPFN-initialized PFN](assets/model-paths.svg)

| Reference model | Encoding |
|---|---|
| [Joint graph](../src/anakim/models/circuit.py) | Encode terminal roles, device types and ports into 16 features per net, then 32 per device. Add sizing and device curves. Sum valid devices and divide by √D. Concatenate 109 global features. |
| [Token Transformer](../src/anakim/models/tabular.py) | Pool scalar tokens with four learned queries, then decode a metric token per output. |
| Scratch PFN | Group features, attend within and across designs and use a learned prior row at K = 0. |
| [TabPFN-initialized PFN](../src/anakim/training/paired.py) | Start from v2 encoder blocks with new adapters and readout. Train on circuit tasks. The [local TabPFN baseline](../scripts/transfer_controls.py) fits only on target examples. |

Only the graph receives connectivity. The other paths use up to seven MOS bindings, each with eight device inputs, two polarity flags and ten sizing-field flags.

### Joint graph attention

The [joint reference](../src/anakim/models/circuit.py) predicts 24 slots at once. Its 73 context entries are three 24-wide blocks and a support flag. The frozen scalar model instead uses six entries per response.

Queries attend to supports and themselves. Standardize sizing on supports, ignoring variances ≤10⁻⁸. The four heads subtract 0, 0.5, 2 or 8 times mean squared sizing distance. Self-attention has no penalty. The [trainer](../src/anakim/training/paired.py) permutes labels and masks together on 25% of supported tasks in the distance-and-permutation experiment.

## From an example to a prediction

![Global input, support context, hidden queries and a 23-metric Phase 5 sensor hub output](assets/model-vectors.svg)

[The sensor hub test](../tests/test_study_contract.py) rebuilds design `14e0c7f0…` from Phase 5 at SKY130 TT, 25 °C and 1.8 V. It checks the graph, all 109 global inputs, the first MOS device’s eight inputs and two physical outputs against the released data. For a support example the model sees 0.70217 V/V gain and 3.88816 mW supply power. For a query it sees neither.

```sh
python3 -m unittest discover -s tests -p test_study_contract.py
```

## Check the implementation

This six-update CPU check requires the pinned TabPFN v2 checkpoint. It tests compatibility and hidden labels. See the [full evaluation](transfer.md#reproduction) for accuracy.

```sh
export TABPFN_DISABLE_TELEMETRY=1
python3 scripts/paired_performance.py --run-id systems-token-check --device cpu \
    --methods tokens scratch tabpfn_init --folds 0 --depths 2 --steps 6 --batch 2 \
    --budgets 0 5 --validation-only --herding
```
