# How the shared predictor works

**One graph encoder, four Transformer layers and one scalar readout serve all 591 final outputs.** The [frozen model](precision.md#metric-separable-graph-transformer) has 4.78M parameters. Each task contains K measured examples and Q queries at one topology, process and PVT. Query measurements and masks stay hidden.

## How the selected predictions are combined

For each requested metric the model runs a separate sequence with the same weights. With support, the second pass masks the physical design projection and slot embedding. Both passes use the support measurements.

```mermaid
flowchart TD
    A["Support measurements and design inputs"] --> G["Full pass"]
    A --> S["Sizing and support pass"]
    G --> M["Average transformed predictions"]
    S --> M
    M --> O["Restore physical units"]
    Z["No support · direct prediction"] --> O
```

A metric with no valid support at that PVT uses the zero-shot branch. The [protocol](plan.md#shared-predictor) excludes circuit-specific hybrids. [Fine-tuning](precision.md#separate-fine-tuning) starts from the larger joint graph and has its own score.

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

This six-update CPU check requires the pinned TabPFN v2 checkpoint. It tests compatibility and hidden labels. See the [full evaluation](precision.md#reproduction) for accuracy.

```sh
export TABPFN_DISABLE_TELEMETRY=1
python3 scripts/paired_performance.py --run-id systems-token-check --device cpu \
    --methods tokens scratch tabpfn_init --folds 0 --depths 2 --steps 6 --batch 2 \
    --budgets 0 5 --validation-only --herding
```
