# Anakim project plan v0.36

**A large pretrained foundation model for analog circuit performance regression**

Anakim aims to predict continuous quantities such as gain, bandwidth and power from a circuit graph, design parameters, device characteristics and operating conditions. Inspired by [TabPFN](https://pmc.ncbi.nlm.nih.gov/articles/PMC11711098/), the model will use a few simulated examples to predict new designs with its weights fixed.

**Phases 2–4.** Score [five critical metrics](critical.md#frozen-protocol) on [one challenging variant per category](challenge.md) for OTA, op-amp, bandgap and LDO. Keep ASAP7 and FreePDK3 unseen throughout pretraining. Train on all other topologies in the two releases, including source-only circuits. Keep the [220-topology study](systems.md) as a historical comparison. See the [model diagrams](architecture.md) and [changelog](CHANGELOG.md).

[Repository layout](../README.md#repository-layout) · [Original discussion](https://chatgpt.com/share/6b25f0fe-2534-83ea-a845-ec5ec1a6ec3d) · [Archived notes](original_plan.md)

## Part I. Research objective and roadmap

**How many target simulations does Anakim need to reach MAPE ≤ 10% and R² ≥ 0.9 when both the topology and the fabrication process are new?** Require [all 40 circuit–metric–process comparisons](precision.md#decision-rule-and-measurement-budget) to pass both thresholds at a budget of at most 100 simulated designs per target topology and process. Report individual scores and both-kit passes at every tested budget. Track the cost of every additional operating condition.

| Phase | Decision |
|---|---|
| 1. Dataset | Use the audited schematics and systems. Keep the frozen design partitions and the four selected test topologies fixed. |
| 2. Baselines | How well do tabular and graph models perform at the same budget? |
| 3. Pretraining | How does prediction error change with model size and data coverage? |
| 4. Transfer | How much do simulated examples help on unseen topologies and processes? |
| 5. Extension | Does transfer hold for larger analog and mixed-signal systems? |

## Part II. Phase 1 — Dataset construction

The [dataset guide](dataset.md) defines the two releases. The [measurement reference](measurements.md) covers fixtures, units, numerical checks and reproduction. The [source audit](source-audit.md) records selection decisions and license terms for the seven original sources.

### 1.1 Validate processes before allocating the simulation budget

Report real processes (SKY130, GF180MCU, IHP SG13G2) separately from predictive kits (FreePDK45, ASAP7, FreePDK3). Pin the [model revisions](../pdks/README.md) and verify MOS curves and a common OTA before using a kit.

The [pilot grid](../configs/pilot.json) proposes 75 combinations of five corners, three supply levels and five temperatures. Each released design has three [measured conditions](measurements.md#processes-and-operating-conditions) at nominal VDD. They pair FF with −40 °C, TT with 25 °C and SS with 125 °C. FreePDK3 uses TT throughout. This pairing limits conclusions about independent temperature and corner effects.

### 1.2 Curate topologies and balance the dataset

Keep each [DUT with its benches](../README.md#where-a-new-circuit-goes). Deduplicate by device type, terminal roles and net connectivity. Cluster related schematics and sizes before splitting. Use new HSPICE labels for adapted designs. Reserve Analog Design Bench for evaluation. The eight AMPICBench adaptations have [noncommercial terms](source-audit.md#rights-and-attribution).

Freeze the population before scoring test outcomes. The selections overlap.

| Population | Designs | Purpose |
|---|---:|---|
| [Full releases](dataset.md#read-the-complete-collections) | 1,592,488 | Topology diversity. Of 7,077 topologies, 202 cover all six processes and 220 cover both target kits. |
| [Joint pretraining](performance/challenge/sources.csv.gz) | 905,104 | Train rows for 7,073 topologies in all 42 categories on the four source processes. |
| [Challenge test](challenge.md#choosing-the-variants) | 3,696 | Four variants on two new processes, with 1,848 separate validation designs. |
| [Historical benchmark](dataset.md#balanced-circuit-scales) | 27,648 | Fixed multi-metric comparison across 32 topologies and four transistor-count tiers. |
| [Four-size candidates](dataset.md#four-size-design-candidates) | 5,760 | Compare 16 topologies per size, including hierarchical systems with at least 1,000 transistors. |

### 1.3 Prune the design space with an LLM agent and sample adaptively

An LLM may propose ranges and matching constraints during data preparation. Validate them against the PDK, keep the original legal bounds and record the evidence behind a change. Freeze validation and test designs before adaptive sampling. Keep each design, near duplicates and all PVT siblings together. Use training observations alone for pruning, balancing and fitting preprocessing.

The [OTA pilot](../configs/spaces/ota_5t/) used scrambled Sobol draws on eight characterized sizes per process. Of 256 designs per cell, 32 were test and 16 validation. The first 106 training results guided the other 102 draws. The [transient classes](../configs/spaces/transient.json) froze all 256 upfront. The [4,096-design grid](../configs/spaces/collection.json) retained earlier assignments. The [additional targets](paired-targets.md) use 8/2/2 or 24/4/4 training, validation and test designs per topology and process.

### 1.4 Accelerate simulation without changing the benchmark

Use HSPICE as the reference. Check the [RC sweep](../circuits/smoke/rc_sweep.sp) and [analytic fixtures](../scripts/check_measures.py). Compare independent runs with forward and reordered batches. Match run, batch and row IDs, verify masks and functionality, and apply [metric-specific tolerances](measurements.md#add-or-reproduce-metrics). Preserve rejected attempts and retry disputed rows. Use independent starts (`ICSWEEP=0`). Compare FineSim SPICE with HSPICE before accepting accelerated labels. Keep screening data separate.

### 1.5 Determine functionality and collect metrics

Record simulation status, functionality and specification compliance independently. A timeout leaves function unknown without other evidence. Keep valid measurements on nonfunctional designs. Specification checks remain `not_run`.

#### 1.5.1 Complete the final performance metrics

Use [one table per category](dataset.md#multi-metric-performance-targets) and its aligned audit table. Add metrics through [the publisher](../scripts/datasets.py), preserving existing design and condition keys. A measured zero is valid. Mask undefined crossings and record [why each value is missing](measurements.md#measurement-outcomes). Keep [retuned measurements](measurements.md#retuning-designs) attached to their actual settings.

#### 1.5.2 Missing design variables

The fixed lengths, tied widths, loads and ideal blocks limit transfer claims. Future sweeps could vary matched-group lengths, bias, compensation, supply, temperature and load independently. Native bipolar models, mismatch, switching energy and [transient convergence](measurements.md#numerical-checks) remain open. Keep these limitations with results from the current grid.

### 1.6 Separate the four data domains and align variable-length inputs

#### 1.6.1 Keep four independently verifiable datasets

Each phase packages four domains. Use [the joins](dataset.md#read-the-complete-collections) to trace an observation keyed by `(design_id, condition_id)`.

| Domain | Verify |
|---|---|
| Topology | Source netlist, topology ID, cluster, instances, ports and terminal roles |
| Design | Topology and process revision, sizing, instance bindings, units, seed and geometry group |
| PDK | Supported conditions, model revision, polarity and independent device curves |
| Performance | Actual corner, supply and temperature, testbench, simulator build, [attempt and raw row](../README.md#trace-a-result) |

#### 1.6.2 Align by meaning and identity

Bind each instantiated MOS to its sizing fields and device curve by device condition, model and single-device width. Keep multiplicity separate. Check units and cardinality after every join. Pass the actual PVT values to the predictor.

#### 1.6.3 Pad within a batch and mask by purpose

Pad graphs and sequences within a batch. Separate padding, feature availability, attention and target validity. Hide query outcomes and their masks from the predictor. Verify that padding, unused device models and hidden labels cannot change predictions.

### 1.7 Pilot size and criteria for scaling up

The original pilot measured 7,680 designs at 23,040 operating points. The audited releases now contain **4,777,464 observations**. The [training audit](training-audit.csv) verified 1,592,488 designs in 1,485,728 geometry groups and 62,194,903 of 64,209,840 eligible measurements. There were no failed final simulations. Of the completed observations, 1,957,979 failed a functionality check.

| Release | Categories | Topologies | Designs | PVT observations |
|---|---:|---:|---:|---:|
| [Phase 1](../data/releases/phase1/manifest.json) | 17 | 5,257 | 819,908 | 2,459,724 |
| [Phase 5](../data/releases/phase5/manifest.json) | 25 | 1,820 | 772,580 | 2,317,740 |

Keep the [frozen splits](dataset.md#splits-and-holdouts). Before comparing models, verify the pinned files, graph bindings, coverage and absence of support/query overlap. Report the simulation budget in distinct designs and count PVT observations separately.

## Part III. Phases 2–5 — Modeling, transfer, and validation

**Multi-metric experiment.** The source population covers 591 final category–metric pairs across 42 categories. Use [five outputs per circuit](critical.md#frozen-protocol) for both the target examples and scoring. This gives 20 circuit–metric pairs and 40 comparisons per budget. The earlier [full-output study](challenge.md) used 72 outputs and 144 comparisons. Seven of the 598 stored pairs are [internal transmitter diagnostics](dataset.md#multi-metric-performance-targets). The earlier [accuracy study](accuracy.md) covered 343 in 24 categories. The historical benchmark covered 239 combinations in 19 categories. Report mean absolute error (MAE) in each metric's physical unit, mean absolute percentage error (MAPE) and R². Include measured supply power where modeled. Score only the registered physical targets. Keep intermediate probes, status, functionality and training loss outside the accuracy comparison. Retain valid measurements from nonfunctional designs.

**Implementation.** [Audit both releases](critical.md#reproduction), then use the [current reproduction commands](precision.md#reproduction) to compare [shared scalar](../scripts/metric_performance.py) and [joint](../scripts/paired_performance.py) training on the same designs. The [report](../scripts/report_precision.py) selects the frozen and adapted recipes on validation before scoring test. The [historical commands](systems.md#reproduction) describe the three rotating folds. Exact historical scores require the earlier commit and its pinned metrics.

### Joint holdout

Reserve ASAP7 and FreePDK3 across all topologies. Exclude every target topology and its cluster on all processes. Keep each design and its three PVT observations together. Only frozen train designs in a target cell may supply examples at inference.

The [validation ranking](performance/challenge/difficulty.csv) uses the historical graph's validation predictions across both kits and all six support budgets. Choose the most difficult of the six fully eligible variants per category by the [joint error criterion](challenge.md#choosing-the-variants). Freeze the four winners before any new training. No test score enters the ranking.

| Category | Test topology | Train pool for support per kit | Validation per kit | Test per kit | Metrics |
|---|---|---:|---:|---:|---:|
| OTA | `folded_cascode` | 3,328 | 256 | 512 | 5 |
| Op-amp | `nested_miller` | 3,328 | 256 | 512 | 5 |
| Bandgap | `shunt_trim` | 3,628 | 156 | 312 | 5 |
| LDO | `pmos_input` | 3,328 | 256 | 512 | 5 |

The [loader](../src/anakim/dataset/focus.py) includes the frozen train rows of every other topology on every available source kit. SKY130 covers all 7,073, FreePDK45 covers 207, and GF180MCU and IHP SG13G2 each cover 198. This gives 7,676 cells, 905,104 distinct designs and 2,715,312 observations. The [coverage audit](performance/critical/coverage.csv) counts 34,724,469 measured final values, including [121 recovered OTA offsets and 513,672 additional transient labels](measurements.md#source-training-measurements-for-the-critical-metric-study). Use the [noncommercial research terms](source-audit.md#rights-and-attribution) for the eight AMPICBench adaptations. The historical holdouts `cascode_reference` and `nmos_pass` now supply source examples. Never evaluate a checkpoint trained under a previous split on newly held-out circuits.

Keep the following historical reports separate.

- **Rotating paired study.** Rotate 115 clusters through three folds to cover 220 topologies, 17,264 validation designs and 33,776 test designs. Its [source roster](performance/systems/sources.csv) used 132, 142 and 88 source schematics across folds 0, 1 and 2 respectively.
- **Fixed scaling holdout.** For the historical scaling comparison, use all 63 long-episode source schematics on four source kits. This leaves 157 joint target topologies in 64 clusters across both predictive kits, with 5,504 validation and 10,256 test designs. Keep those targets fixed for normalization, data and parameter studies. The rotating holdout includes these designs.
- **Balanced benchmark.** Use 24 source schematics on four processes, with 12,672 train designs and 38,016 observations. Each tier contributes six source schematics and two held-out schematics. Hold out `nmos_pass`, `equalized_latch` and all three sizes of both the degenerated linearizer and the two-stage flash bank. The 16 intersections have 64 validation and 128 test designs. Report the [roster](scale-topologies.csv) and per-scale scores.
- **Original test distribution.** Also score the same model on the 30 original intersections with 4,704 validation and 9,408 test designs. These use the largest frozen test split in each original category, breaking ties alphabetically. The reports overlap on 32 simple test designs. Keep them separate.
- **Historical single-output comparison.** The original topology holdout used 667,584 training designs from 45 schematics. Its stricter family holdout trained three independent models with whole groups of related categories withheld. The superseded single-output reports and their CSV exports remain in Git history at `8eae9b0`.

#### All ASAP7 topologies

For historical replay, the [cross-validation loader](../src/anakim/dataset/asap7.py) covers 220 measured ASAP7 topologies in 115 clusters and 42 categories. Preserve the 202 historical assignments and append the [18 additional clusters](paired-targets.md) last. Each topology contributes its complete frozen validation and test splits to one of three folds. This gives 8,632 validation and 16,888 test designs on each kit. Rotate whole clusters. Exclude the fold's clusters on every process and both test processes across all clusters. Keep the original and balanced target clusters out of every fit.

The original 63 long-episode source schematics contribute 42 per fold. The [revised selection](performance/systems/sources.csv) adds 118 schematics across folds with 8, 16 or 24 train designs per source process. The union covers 683,488 distinct training designs on SKY130, GF180MCU, IHP SG13G2 and FreePDK45. Use every eligible train design and all three PVTs. Exclude the held-out clusters before sampling training episodes. Evaluate zero and five examples on all 220 targets. At ten examples, report the 136 eligible topologies separately. At 20 the count is 128. At 50 and 100 it is 84.

### Phase 2. Establish comparable baselines

Compare [TabPFN](https://github.com/PriorLabs/TabPFN), Gaussian processes and tree models on fixed topologies. Fit single-output baselines separately for each valid metric using the same support designs, queries and simulation budget. Compare joint training against the existing scalar model on the first metric and against independent scalar fits on the additional metrics. Record total fitting cost separately from the number of simulated designs.

### Phase 3. Joint pretraining

#### In-context regression

Sample tasks defined by topology, PDK revision and testbench. Provide the simulated support designs, their valid measurements and a new query design. Vary the number of examples, including zero. Train on the query's valid targets. At evaluation, freeze the weights and verify that hidden query outcomes cannot affect predictions.

#### Shared predictor

The [selected frozen model](precision.md#metric-separable-graph-transformer) has a device–net GNN and four width-336 Transformer blocks. Apply the same scalar readout to each requested metric. With support, encode two randomly sampled output slots per training task and all five requested slots at evaluation. Use the original 24-slot indices and return predictions to those positions. Each response has its own support statistics and attention distances. At zero support use slot embeddings to decode all outputs.

The [joint reference regressor](../src/anakim/models/circuit.py) uses a small device–net GNN and one shared decoder-only Transformer. Use one shared linear readout with 24 regression slots per query. The category selects the [ordered metrics](#output-labels). Mask unassigned slots and measurements without a defined crossing. Keep the classifier outside this benchmark.

```mermaid
flowchart TD
    G["Device types, terminals, nets and ports"] --> E["Topology GNN"]
    E --> J["Bind devices and pool · 32"]
    X["Sizing and independent LUT · 8 per device"] --> J
    J --> D["Design projection · 141 → W"]
    C["Design, process, PVT and category · 109"] --> D
    S["Visible examples · 73 → W"] --> T["Shared Transformer · 4 layers"]
    D --> T
    T --> R["Shared linear readout · W → 24"]
    R --> Y["Seven to 24 named metrics in physical units"]
```

See the [architecture and vector diagrams](architecture.md). Compare two [topology-free backbones](../src/anakim/models/tabular.py) on the same design IDs. The scratch model initializes upstream TabPFN v2 feature and item attention layers at random, with circuit feature groups and a joint regression head. The pure Transformer uses source tokens for design variables, PVT and independent device characterizations. It encodes visible support measurements and decodes a target token per metric with a shared scalar readout. Both receive the same drawn widths and multiplicities through [MOS bindings](../src/anakim/dataset/encoding.py). Only the graph model receives connectivity.

#### Model inputs and dimensions

Retain the [joint loader’s](../src/anakim/dataset/endpoints.py) graph and design inputs. Let B be the number of tasks, K the support count, Q the query count and T = K + Q. Use B = 24 and cycle K through 0, 5, 10, 20, 50 and 100. Use Q = 32 in the 320 long cells. For a 9,600-update run, use Q = 3 on 965 of the 1,600 K = 5 updates to cover all 7,356 short cells. Each of their 61,760 train designs appears at every PVT. A short task uses eight distinct designs. Each task has one topology, one process and one PVT. The current study uses 109 global features including 42 category flags and an 11-channel device type axis. The tenth channel is for diodes and the eleventh preserves magnetic coupling in the PA and transmitter. D and N denote device and net counts. The older 19-category benchmark used B = 96, nine device types and 86 global inputs. The [conversion](../src/anakim/dataset/encoding.py) groups equal net messages and devices with equal typed neighborhoods and sizing bindings, retaining counts. The long and short source pools use at most 82 and 53 device groups respectively. Zero device types mask padding before pooling.

| Tensor | Shape | Contents in order |
|---|---|---|
| Device types | B × D × 11 | One-hot NMOS, PMOS, R, C, L, Q, V, E, G, D, K. Hierarchical instances use the leaf type. |
| Incidence | B × D × 10 × N | Net connections by drain, gate, source, body, +, −, collector, base, emitter and control. |
| External ports | B × N × 19 | Flags for `vdd vss out ip im bias vref strain op om vin a b b0 b1 b2 track sel rst`. |
| Device inputs | B × T × D × 8 | Per MOS, log(width / width unit)/3, log(multiplicity)/3, MOS flag and five independent gate-sweep samples as asinh(ID / 1 pA)/20. Width unit is 100 nm or one fin. Match the single-device curve by PVT, model and drawn width. Other devices have eight zeros. |
| Global features | B × T × 109 | 30 design coordinates, 30 presence flags, seven process/PVT values and a 42-way one-hot category in `TARGETS` order. |
| Support context | B × K × 73 | 24 scaled values, 24 standardized values, 24 measurement-valid flags and one support flag. Append 73 zeros per query before projection. |
| Applicable metrics | B × 24 | Known from the category, slot order and requested PVT. Design spans apply only in the nominal task. |
| Output | B × Q × 24 | Scaled residuals from one linear layer. Decode only applicable metrics into named, physical values. |
| Query validity | B × Q × 24 | Valid measured targets for loss and scoring only. Never pass this mask to the predictor. |

The first 20 coordinates use the dataset units. For `vb`, use 6 × (bias fraction − 0.32). For the next 19, take the natural log of the value divided by its fixed reference, in this order.

| Coordinates | Reference values in the same order |
|---|---|
| `ccpf rbk kptat luh cpf gainfb` | 1 pF, 500 kΩ, 20, 100 µH, 400 pF, 1 |
| `rtk rlk av gmu damp rk slope` | 10 kΩ, 20 kΩ, 10 V/V, 30 µS, 1, 5 kΩ, 4 |
| `flypf outpf rsk leakmeg cff outff` | 10 pF, 40 pF, 1 kΩ, 2 MΩ, 32 fF, 32 fF |

The last ten coordinates are `inp mir tail drive sink biasw branch highw loww width`. Use log(effective size / length) − 1.3 with length in nm. Include the OTA row multiplicities. Multiply fin counts by 15 for this numerical feature only. Absent coordinates and their flags are zero. The seven process/PVT values are VDD in V divided by 2, temperature in °C divided by 100, length in nm divided by 500, a fin flag and TT, SS, FF indicators. Identifiers, solver metadata and circuit measurements are excluded from these 109 features.

The 8,928-parameter GNN maps 129 net inputs (10 × 11 + 19) to 16 features and 171 device inputs (10 × 16 + 11) to 32. Add the eight-feature device projection, apply the shared device network, sum over valid devices and divide by √D using the unpadded count. Concatenate the resulting 32 values with the 109 global inputs. With support, subtract 0.75 times the support mean from the 30 coordinates. Training also perturbs coordinates and masks context by task. Evaluation uses deterministic inputs.

Project the 141 values to width W and add the projected support context. The four decoder layers use four attention heads and a 3W hidden feed-forward layer. A T × T mask allows each token to attend to the support prefix and itself. Hide all metrics for every query and all its PVT siblings together. Never use one measured query metric to predict another.

#### Output labels

Use [`FINAL_TARGETS`](../src/anakim/dataset/performance.py) for the [slot order and units](performance/critical/outputs.csv). `Dataset.targets(category)` preserves the stored columns for audit. Both models have 42 categories, 591 final category–metric pairs and 109 global features. All categories fit the same 24-slot registry. The tensor shapes in the preceding table describe the joint reference. The [graph encoder inputs](../src/anakim/dataset/transfer.py) add a tenth device channel for diodes and an eleventh for magnetic coupling. The four coupling endpoints preserve winding order.

Read the [metric definitions](measurements.md#multi-metric-performance-targets) and the [loaded RF fixtures](source-audit.md#voltage-rf-and-system-targets) before interpreting errors. Score `gm_span_s`, `ref_span_v` and `tempco_ppm_c` only on nominal rows. The [original intersections](../src/anakim/dataset/endpoints.py) and [scale holdouts](scale-topologies.csv) stay fixed. Report them separately from experiments that add categories or change the training population.

**Scaling and decoding.** Divide each target by a fixed reference. Voltages use the applied VDD and dimensionless ratios use 1.

| Quantity | Reference | Quantity | Reference |
|---|---:|---|---:|
| Transconductance and its span | 10⁻⁴ S | Slew rate | 10⁷ V/s |
| Logarithmic gains, margins, rejection and distortion | 40 dB | Resistance | 10⁴ Ω |
| Phase | 90° | Current | 10⁻⁵ A |
| Tuning slope | 100 MHz/V | Reflection magnitude | 1 |
| Frequencies and conversion rate | 100 MHz | Spot noise, strain noise | 10⁻⁶ V/√Hz, 10⁻⁶ /√Hz |
| Power | 10⁻⁴ W | Integrated noise | 10⁻⁴ V |
| Times for op-amp, bandgap, LDO, buck, converter and filter | 1 µs | Nonlinearity and overshoot | 10% |
| Other times | 1 ns | Temperature coefficient | 10³ ppm/°C |
| Code metrics | 4 LSB | Supply sensitivity of delay | 1 ns/V |

Noise, slew rate, output resistance and several times span many decades. Keep the fixed physical input transforms above. For the [original paired study](paired-scaling.md#normalization), let x denote the target divided by its physical reference. For each task and metric compute s as the mean absolute x over observed support values, floored at 10⁻¹². Use s = 1 if the support is missing or all zero. Encode as asinh(x / s) and decode with s × sinh before restoring physical units. The historical signed logarithm sign(x) × log(1 + |x|) remains a control.

Compute the mean and population variance of each scaled metric separately over its valid support entries. The standardized value is the deviation from that mean divided by √(variance + 0.001²). With no valid support for a metric, use mean zero and scale one. Fill invalid support values and standardized values with zero and clear their validity flags. Decode each predicted residual with its own scale, mean and physical reference. Preserve signed outputs and measured zeros.

**Training and validation.** Use masked smooth L1 loss on standardized errors. Average over valid queries for each metric, then over applicable metrics with observations in the task, then over tasks. Skip and count tasks with no usable targets. The loss and the score must be invariant to changes in padding. For design-level spreads, use only the nominal task for the direct prediction and loss. Supply spreads only for support designs with three measured conditions. Count each spread once per design. A query needs no simulated values at any condition.

Before training, pin the ordered schema, units, derivations and masks with the dataset manifests and split. Require a matching schema when loading a checkpoint. On a fixture with nonzero errors, verify that each valid output receives gradients and each masked target contributes zero. Replace all hidden labels and validity masks independently and require identical predictions. Check examples with partially missing support, a valid zero, zero support and nonfunctional designs. Test that the same design cannot appear in both support and query at different PVTs.

#### Scaling experiment

Keep the GNN small while varying Transformer size and the number of distinct training designs. Compare validation error at matched compute and support budgets. Test whether a scaling law fits the measured curves before extrapolating. Let the results guide investment in additional simulations or model capacity.

For the [challenge sweeps](challenge.md#scaling), keep all 7,676 cells. Cap train designs per cell at 132, 264, 528, 1,056, 2,112 and all available, yielding 104,000 to 905,104 designs. Preserve every short cell at all caps. Vary capacity by Transformer width alone at full data. Use 9,600 AdamW updates, peak learning rate 0.0002 and matched episode orders within each seed and cap. Compare validation forecasts for a reserved largest scale against carrying the previous point forward.

**Challenge scaling result.** Both seeds improved the 100-example validation MAE ratio through width 768. At width 1,536 the change was small and the direction differed across seeds. Carrying the width-768 value forward forecast relative MAE and MAPE more accurately than a fitted power law at every budget. Keep the 24.42M-parameter graph as the reference. Revisit model size after improving transfer on the four circuits.

The [historical scaling experiment](paired-scaling.md) held 252 source cells fixed across 33,264–677,088 designs. Use the same ordered circuit episodes at each scale across backbones. Compare trainable parameter counts within 3% at roughly 1.25M, 2.44M and 7.1M. Distinguish the [TabPFN-initialized circuit encoder](paired-scaling.md#matching-the-models) from random initialization and from frozen, local TabPFN. Use AdamW for 9,600 updates, a peak learning rate of 0.0002 and resumable checkpoints every 600 updates. Compare the largest validation point with a forecast from the smaller scales and a flat forecast. Keep test results out of model selection.

The historical [balanced sweep](performance.md#frozen-benchmark-and-scaling) varied the number of schematics per tier and used both fixed updates and matched estimated arithmetic. Its width and data effects apply to that training population.

**Historical paired result.** The graph encoder led on ten-example MAE. The [fixed scaling study](paired-scaling.md#scaling-the-graph-model) found a 15.0% drop in test MAE ratio from 1.27M to 7.09M graph parameters at 677,088 training designs. Increasing designs on the same source schematics gave much smaller changes. R² and MAPE did not improve consistently. Across [all 202 topologies](performance.md#all-202-topologies-across-both-predictive-processes), the small graph model led on five-example MAE ratio and scratch PFN led on median MAPE and R².

**Earlier multi-metric result.** On [ASAP7 alone](performance.md#how-accuracy-changes-with-width), each graph size increase improved ten-example validation and test MAE. At five examples the graph model plateaued near width 384 and the validation-selected scratch TabPFN at width 256 scored best among neural backbones. The [balanced training study](performance.md#results-on-the-two-benchmark-holdouts) favored increased schematic coverage over a wider model. No single decreasing law predicted all settings.

**Historical single-output result.** Across 120 fits, all 57,600 hidden-label checks passed. At ten support designs and 4,800 updates the 1.55M model scored 0.209 times the ten-example support-mean MAE on the topology holdout and 1.018 times on the family holdout, using a geometric mean across cells. At 10.84M parameters the scores rose to 0.231 and 1.089. The historical validation forecasts give little support for extrapolating a decreasing power law. Prioritize more independent schematics and larger test partitions.

### Phase 4. Few-shot adaptation and evaluation

**Current comparison.** The [frozen model](precision.md#test-results) uses 4,776,209 parameters, 38,400 updates, sign-sensitive asinh scaling and the pooled physical objective. With support, average one full prediction and one using sizing geometry and examples alone in transformed units. Keep the 24,415,224-parameter joint graph for [separate fine-tuning](precision.md#separate-fine-tuning) with mixed support prefixes and up to 512 updates per target. Use the [all-output validation rule](precision.md#decision-rule-and-measurement-budget) at K = 100. Prefer joint passes and then both-kit passes. Extra training to 76,800 steps did not improve the count.

**Accuracy.** At K = 100, the same 10 of 40 comparisons passed with frozen weights on both seeds, including bandgap power from K = 10 and OTA power at K = 100 on both kits. First-seed median MAPE rose from 39.94% to 41.12% while R² improved from 0.798 to 0.845. Fine-tuning passed 14 with medians 13.94% and 0.945. A [circuit-specific hybrid](physical.md) passed 23, then [25 with op-amp power and bandgap reference fits](precision.md#follow-up-experiments). These local fits assume the target schematic is known. No method passed all 40. Retain the original unclipped scores and keep [solver checks](precision.md#numerical-sensitivity) separate from training.

**Previous model.** Keep one topology GNN, four shared Transformer layers and one linear readout. Use [distance-biased attention and training-time metric permutations](geometry.md#model-and-selection). In [the critical-metric experiment](critical.md#what-worked-on-validation), mask half of supported source tasks down to five randomly chosen outputs. Use support-only profile likelihood to select the asinh scale. Pool the physical error penalties by output before applying their logarithms. For K above 20, average the full context prediction with a second pass on the nearest 20 examples in the original context’s transformed units. Keep target adaptation separate.

**Previous validation decision.** Rank all six budgets together and require K = 100 median MAPE, median R² and relative MAE to match or improve upon the same-data control. No architectural addition passed all checks alone. The [selected frozen recipe](critical.md#adding-changes-one-at-a-time) uses the original 24.42M parameters. Use all 591 final outputs for pretraining, and only the five specified measurements for each target. Preserve the complete registered tables, including missing and nonfunctional observations.

**Previous critical metrics.** The [frozen test](critical.md#test-results) improved from 56.15% median MAPE and 0.448 median R² to 39.94% and 0.798 at K = 100. Five of 40 comparisons passed. Bandgap supply power passed on both kits starting at K = 50, replicated on both seeds. [Fine-tune separately](critical.md#adaptation) on random partitions of the measured support. Use 3, 6, 13, 32 and 64 full-model updates at the positive budgets and the complete context at inference. At K = 100 this reached 29.56% and 0.870 with nine passes. Near-zero ASAP7 references still dominate pooled MAPE. No op-amp metric passed on either kit.

**Previous full-output outcome.** The [selected recipe](challenge.md#training) uses `distance_physical` and `asinh_min` at 9,600 updates. At K = 100 it reduced median test MAPE from 146.28% to 59.31% and improved joint passes from 11 to 14 of 144 versus the previous graph. Median R² fell from 0.754 to 0.564. MAE improved on only 40 comparisons. The separate 38,400-update fit reached 53.93% and 0.623. Local TabPFN passed 19 comparisons. The goal remains open.

**Accuracy decision.** Use [kernel herding](accuracy.md#support-selection-and-local-baselines) on the target train input pool alone. Match support prefixes and queries across all methods. Keep these eight cells fixed at every budget. Count comparisons passing both thresholds and topology–metric pairs passing on both kits. Report pooled MAPE as well as medians. Compare with the [historical graph ensemble](systems.md#prediction-with-fewer-forward-passes) only on the same four variants. The earlier 84-topology and 220-topology aggregates describe different populations.

Compare frozen-weight predictions at 0, 5, 10, 20, 50 and 100 support designs on fixed queries. Evaluate fine-tuning and training from scratch separately. Report MAE, MAPE, R², valid counts and missing counts by category, PDK and named metric. Only MAPE excludes measured zeros. Leave R² undefined for constant or singleton targets. For per-condition metrics include worst-PVT MAE. Keep the first-slot comparison separate to detect regressions on prior tasks.

For a summary curve, divide each metric’s MAE by the support-mean MAE at the same PVT on the same split, pooling errors over valid observations first. For the paired study use a five-design reference for zero and five examples and a ten-design reference at higher budgets. Average log ratios over metrics within each topology, then over topologies within category–PDK cells, then across cells, and exponentiate. Report any zero or undefined reference error separately in physical units and disclose the resulting coverage. Keep the comparison set fixed across scales. Account for device characterization, simulations, inference and adaptation when comparing cost at a target error.

### Phase 5. Build complex analog and mixed-signal design collections

Use the [Phase 5 systems](dataset.md#circuit-taxonomy) to test transfer across shared blocks and [hierarchical sizes](modules.md). Exclude the block family and target process independently. The new [receiver and transmitter](source-audit.md#what-changed) have very few functional responses. Report their finite-window regression results separately from validated system performance. Restrict commercial-process experiments to authorized environments.

## Part IV. Immediate priorities

1. Preserve the [critical metrics and eight cells](critical.md#frozen-protocol) as a matched benchmark. Require 40 of 40 passes. Keep frozen, fine-tuned and schematic-specific results separate. Confirm cross-kit power results on independent designs and real target processes.
2. Prioritize the [15 remaining misses](precision.md#remaining-misses), particularly op-amp step response, bandgap reference voltage and LDO load regulation. Investigate solver sensitivity before collecting further transient labels. Keep measured zeros, small denominators and nonfunctional observations in the audit. Require physical MAE and R² alongside unclipped MAPE.
3. Compare additional measured supervision at fixed episode order and identical context sampling. The [sparse replay](critical.md#actual-pretraining-supervision) establishes a net increase in distinct training labels. Its accuracy effect still needs a controlled comparison. Revisit scaling only after improving transfer on these circuits.
