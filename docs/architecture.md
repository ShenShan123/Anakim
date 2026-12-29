# How Anakim turns a circuit into a performance vector

**One design is one row at a specified operating point.** A task contains K simulated examples and Q designs to predict, all with the same topology, process and PVT. The predictor sees the new sizes and independent device curves. It sees measured circuit performance only for the K examples. The joint reference predicts all applicable metrics in one forward pass.

The [current frozen model](precision.md#metric-separable-graph-transformer) reuses the graph encoder and runs the shared Transformer on a separate sequence for each requested response. The geometry of the support designs and their measured values determines a second set of attention distances for each response. A single scalar readout serves all sequences. With support, average the full model and a sizing-only pass before inverse normalization. The [fine-tuning experiment](precision.md#separate-fine-tuning) starts from the joint graph shown below.

![Four paths through the graph Transformer, token Transformer, scratch PFN and TabPFN-initialized PFN](assets/model-paths.svg)

[All 591 outputs, units and training counts](performance/critical/outputs.csv) · [Global feature order](plan.md#model-inputs-and-dimensions) · [Current comparisons](precision.md) · [Original challenge](challenge.md)

## Reading the four paths

- **[Graph Transformer](../src/anakim/models/circuit.py)** counts 11 device types at each net by ten terminal roles. Add 19 port flags to get 129 inputs per net. Project to 16 values and return those messages to each device by role. Its 11 type flags and 160 neighbor values project to 32. Add the projection of the eight device inputs, apply the device network and pool by summing over devices and dividing by the square root of their count. [Compression](../src/anakim/dataset/encoding.py) retains counts of identical messages. The reference model has 24,415,224 trainable parameters.
- **[Token Transformer](../src/anakim/models/tabular.py)** encodes each scalar with a learned offset and slope. Four learned queries pool the visible tokens within a design. After attention across designs, each metric token reads the query's four memory vectors. One shared linear layer maps each decoded token to a scalar.
- **[Scratch PFN](../src/anakim/models/tabular.py)** projects four groups per design. Attention first connects groups within a row, then uses examples across rows. A learned prior row replaces the empty support prefix at K = 0. The last group provides all outputs.
- **[TabPFN-initialized PFN](../src/anakim/training/paired.py)** starts with the corresponding v2 regression encoder blocks. The adapters and readout still start randomly. All weights train on circuit episodes. The [local TabPFN control](../scripts/transfer_controls.py) instead fits a separate regressor for each metric on the target examples and has no Anakim pretraining.

The graph context lays out all 24 transformed values, then 24 standardized values, then 24 validity bits. Each PFN interleaves these three entries by metric before appending the support flag. The token model uses one triplet per visible metric.

In the [output table](performance/critical/outputs.csv), `category_index` is zero-based within the 42 flags. The first category flag is at global input index 67. Output `slot` is one-based. For example, sensor hub uses index 67 + 41 = 108 and returns 23 physical outputs. The `train_measured` column counts observed values before repeated sampling. Every final metric has source measurements. See the [historical fold counts](performance/systems/outputs.csv) for the earlier rotating comparison.

The three topology-free models use up to seven distinct MOS bindings. Each binding has the same eight device inputs as the graph model, two polarity flags and ten width-field flags. A zero MOS flag masks a padded binding. The graph uses actual device-to-net wiring. The [paired trainer](../src/anakim/training/paired.py) sets width and depth for each model size.

## From an example to a prediction

![Global input, support context, hidden queries and a 23-metric Phase 5 sensor hub output](assets/model-vectors.svg)

Consider the first SKY130 training ID in sorted order for `sys_sensorhub_direct_96`, starting with `14e0c7f0`. This circuit has 1,451 instances including passives. Its graph reduces to 24 distinct device groups and 17 net messages. At TT, 25 °C and 1.8 V the input sizes are `width = 1800` nm, `mir = 1400` nm and `rk = 40` kΩ. These are the actual vectors before support centering, rounded below. Indices start at zero here.

```text
x[0:30]     sizing         x[12] = 2.07944, x[21] = −0.27038, x[29] = −0.01907
x[30:60]    presence       x[42] = x[51] = x[59] = 1
x[60:67]    process / PVT  [0.9, 0.25, 1, 0, 1, 0, 0]
x[67:109]   category       x[108] = 1
                             All other entries are zero.

One MOS     [log width, log multiplicity, MOS, five current samples]
            [0.96346, 0, 1, 0.04448, 0.51969, 0.90018, 0.98691, 1.02442]
```

The [coordinate table](plan.md#model-inputs-and-dimensions) gives every reference value. The process vector contains VDD/2, temperature/100, length in nm/500, a fin flag, and TT, SS and FF flags. The MOS vector uses log(width / 100 nm)/3 for planar widths, log(fin count)/3 for fins, log(multiplicity)/3 and five asinh(ID / 1 pA)/20 samples.

The same design can play either role during pretraining. If it supplies an example, its physical target vector starts with measured DC gain 0.70217 V/V and three output voltages 0.54357, 0.86538 and 1.17553 V. Supply power in slot 6 is 3.88816 mW. If it is a query, every one of those values and its measurement flag is hidden. No other PVT of that design supplies an example.

| Tensor in a batch of B tasks | Shape | Purpose |
|---|---|---|
| Global input | B × (K + Q) × 109 | Coordinates, presence, process, PVT and category |
| Graph binding input | B × (K + Q) × D × 8 | D device groups padded within the batch |
| Topology-free binding input | B × (K + Q) × 7 × 20 | Distinct MOS bindings |
| Graph context | B × (K + Q) × 73 | Three 24-wide blocks followed by the support flag |
| Residuals | B × Q × 24 | Standardized predictions |
| Physical output | B × Q × M | The M named [final metrics](../src/anakim/dataset/performance.py) for the category |

### Joint graph attention

A query attends only to support rows and itself. At zero support it sees only itself. The [distance variant](../src/anakim/models/circuit.py) standardizes sizing coordinates on the support rows and drops coordinates with variance at or below 10⁻⁸. The four heads subtract 0, 0.5, 2 or 8 times the mean squared standardized distance to each support design from their attention scores. Self-attention has no distance penalty.

For the joint graph with distance bias and metric permutations, the [trainer](../src/anakim/training/paired.py) shuffles all 24 slots together on 25% of tasks with support. It uses the same permutation for every design, moving labels and validity flags together. Restore the original slot order before combining predictions.

Divide each physical measurement by its reference u. Compute s from the magnitudes of the visible ratios using the [chosen scale](challenge.md#training). The earlier graph control uses 0.2 times the arithmetic mean. Use a floor of 10⁻¹² and a fallback of one for missing or all-zero support. Let μ and σ be the [support statistics](plan.md#output-labels) of asinh(y / (u s)). A predicted residual r decodes to **u s sinh(μ + σ r)**. Unused slots never contribute to loss or scoring. The three design spreads have only one nominal label per design.

To inspect the example from the repository root, set `PYTHONPATH=src` and run the following in Python.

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


## How the selected predictions are combined

The [four-circuit hybrid](physical.md#how-the-hybrid-chooses-a-predictor) selects one predictor per circuit and support budget. The diagram below describes an earlier experiment that averaged predictions.

The [historical rotating experiment](systems.md#prediction-with-fewer-forward-passes) uses two copies of the same graph architecture, independently pretrained on the same fold. The graph-only and hybrid comparisons choose their own weights on validation. The example below shows the hybrid at 100 examples.

```mermaid
flowchart TD
    A["Support sizes and labels + query sizes"] --> G["Full graph inputs · two seeds"]
    A --> S["Sizing coordinates and support context · two seeds"]
    A --> K["Local kernel fit · one per PVT"]
    P["Topology, device curves, category and PVT"] --> G
    G --> D["Mean of two full predictions"]
    S --> M["Mean of two sizing predictions"]
    D --> B["25% full + 75% sizing"]
    M --> B
    B --> H["50% graph mixture + 50% local"]
    K --> H
    H --> O["Inverse transform and restore physical units"]
    B -->|Incomplete support for a metric| O
```

The kernel has no access to other queries or their measurements. It uses the same K examples as the neural predictor. The local coefficient is zero at five and ten examples. At zero support only the two full predictions are averaged.

## Check the implementation

The [four-circuit experiment](challenge.md#reproduction) trains one shared graph model on all source categories. The following smaller CPU check exercises the other three paths, including one short training batch. It needs the pinned local TabPFN v2 checkpoint. Each path completed the same six updates and passed 232 checks for hidden values and masks on the 58 validation topologies in fold 0. This checks input and output compatibility. It does not estimate converged accuracy.

```sh
export TABPFN_DISABLE_TELEMETRY=1
python3 scripts/paired_performance.py --run-id systems-token-check --device cpu \
    --methods tokens scratch tabpfn_init --folds 0 --depths 2 --steps 6 --batch 2 \
    --budgets 0 5 --validation-only --herding
```
