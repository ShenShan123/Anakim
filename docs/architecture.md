# How the shared predictor works

**One graph encoder, four Transformer layers and one scalar readout serve all 591 final outputs.** Both the [transfer](transfer-study.md) and [deployment](transfer.md) models have 4.78M parameters. Each task contains K measured examples and Q queries at one topology, process and PVT. Query measurements and masks stay hidden.

## One prediction per metric

Initialize the [two transfer studies](plan.md#transfer-studies) independently. Share weights across circuits and metrics within each model. The graph encodes the circuit and the device inputs. For each requested metric, combine its slot embedding and design projection with support-standardized sizing, support responses and distances. The shared Transformer processes these sequences together. A single scalar readout predicts each query in transformed units. Invert signed asinh scaling to restore physical units.

A metric without valid support uses the same model’s zero-shot path. Other queries cannot influence a prediction. The [previous study](precision.md#metric-separable-graph-transformer) averaged two predictions. The current model runs the full path once, with no averaging. [Pooled fine-tuning](transfer.md#pooled-fine-tuning) updates one copy across all eight cells.

### Use the frozen checkpoint

From the repository root with `PYTHONPATH=src`, after [exporting the weights](pretraining.md#pretraining), predict two test designs. Each returned array has one row per PVT and one column per query. The interface also accepts other final metrics in the category. The original six-process exports remain usable for inference when their file hashes match the published records. The published seven-process exports also remain usable with their original hashes. New training runs must pin the [current releases](pretraining.md).

```python
from pathlib import Path
from anakim.dataset.focus import CRITICAL, focused_transfer
from anakim.evaluation.axes import load_frozen, predict_cell
from anakim.evaluation.support import herd

axis = "technology"  # use "topology" for the other independent model
model, norm = load_frozen(f"runs/foundations/report/{axis}-20261221.pt", axis=axis)
_, tasks, _ = focused_transfer(Path("data/releases"), "graph", targets_only=True, axis=axis)
cell = next(herd(tasks, 100)).cell
pred = predict_cell(model, norm, cell, cell.indices("train"), cell.indices("test")[:2],
                    CRITICAL[cell.kind])
print(cell.topology, cell.pdk, pred["supply_power_w"])
```

For [deployment](transfer.md#reproduction), use `load_frozen("runs/axes/report/frozen.pt")`. For the [earlier seven-process exports](icsprout55.md#retrain-and-score-validation), use `load_frozen("runs/ics55/model_report/technology-20261221.pt", axis="technology")`. Use `topology` in both places for the other study. Loading a checkpoint under the wrong split raises an error. The [earlier study](transfer-study.md#reproduction) used the same filenames under `runs/transfer_study/report/`.

## Transfer experiments

The [scalar graph model](../src/anakim/models/metric.py) uses four attention heads. One has no distance penalty. One uses the mean squared distance between standardized sizing coordinates. Two emphasize the sizing coordinates associated with the requested response on the support examples.

- **Device-current attention** changes the sizing head. At the three highest independent gate biases, multiply each MOS current magnitude by its parallel multiplicity. Take logs with a 1 pA floor and subtract the mean across MOS instances in that design at the same bias. Count repeated instances in compact graphs. Standardize each feature on supports, skip constant coordinates and limit the standardized coordinates to ±5. Give the resulting mean squared distance and the original sizing distance equal weight in this head. If there is no variation, keep sizing alone. The raw graph and the single readout stay in place.
- **Causal attention** limits each support token to earlier examples and itself. Queries can still attend to every support and themselves. The preprocessing still uses the whole support set. This tests an attention mask, without an autoregressive training objective.

The [learned calibration comparison](transfer-study.md#calibration) has a separate network trained on pooled support errors. It is excluded from the shared checkpoint exports.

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

The [joint reference](plan.md#model-inputs-and-dimensions) predicts 24 slots at once. Its 73 context entries are three 24-wide blocks and a support flag. The frozen scalar model instead uses six entries per response.

Queries attend to supports and themselves. Standardize sizing on supports, ignoring variances ≤10⁻⁸. The four heads subtract 0, 0.5, 2 or 8 times mean squared sizing distance. Self-attention has no penalty. The [trainer](../src/anakim/training/paired.py) permutes labels and masks together on 25% of supported tasks in the distance-and-permutation experiment.

## From an example to a prediction

![Global input, support context, hidden queries and a 23-metric Phase 5 sensor hub output](assets/model-vectors.svg)

At SKY130 TT, 25 °C and 1.8 V, sensor hub `sys_sensorhub_direct_96` has 1,451 instances, 24 device groups and 17 net messages. Design `14e0c7f0…` uses `width = 1800` nm, `mir = 1400` nm and `rk = 40` kΩ. Its [category flag](performance/critical/outputs.csv) is 67 + 41 = 108. Input indices start at zero and output slots at one.

```text
x[0:30]     sizing         x[12] = 2.07944, x[21] = −0.27038, x[29] = −0.01907
x[30:60]    presence       x[42] = x[51] = x[59] = 1
x[60:67]    process / PVT  [0.9, 0.25, 1, 0, 1, 0, 0]
x[67:109]   category       x[108] = 1
                             All other entries are zero.

One MOS     [log width, log multiplicity, MOS, five current samples]
            [0.96346, 0, 1, 0.04448, 0.51969, 0.90018, 0.98691, 1.02442]
```

As support, this design shows 0.70217 V/V DC gain in slot 1 and 3.88816 mW supply power in slot 6. As a query it contributes only design inputs. To inspect it, set `PYTHONPATH=src` and run from the root.

```python
from anakim.dataset import Dataset
from anakim.dataset.asap7 import make_cell
from anakim.dataset.performance import performance
from anakim.dataset.transfer import device_table

ds = Dataset("phase5")
top = "sys_sensorhub_direct_96"
rows = performance(ds, "sensorhub", features=True)
rows = rows[rows.topology.eq(top) & rows.pdk.eq("sky130")]
cell = make_cell(rows, "sensorhub", ds.load("graphs")[top], ds.load("models")["sky130"],
                 ds.load("conditions"), device_table(ds), "graph")
j = cell.indices("train")[0]
print(cell.ids[j], cell.x[1, j])
print(cell.devices[1, j, cell.devices[1, j, :, 2] > 0][0])
print(dict(zip(cell.metrics, cell.y[1, j])))
```

## Check the implementation

This six-update CPU check requires the pinned TabPFN v2 checkpoint. It tests compatibility and hidden labels. See the [full evaluation](transfer.md#reproduction) for accuracy.

```sh
export TABPFN_DISABLE_TELEMETRY=1
python3 scripts/paired_performance.py --run-id systems-token-check --device cpu \
    --methods tokens scratch tabpfn_init --folds 0 --depths 2 --steps 6 --batch 2 \
    --budgets 0 5 --validation-only --herding
```
