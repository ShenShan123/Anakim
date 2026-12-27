# Anakim project plan v0.28

**A large pretrained foundation model for analog circuit performance regression**

Anakim aims to predict continuous quantities such as gain, bandwidth and power from a circuit graph, design parameters, device characteristics and operating conditions. Inspired by [TabPFN](https://pmc.ncbi.nlm.nih.gov/articles/PMC11711098/), the model will use a few simulated examples to predict new designs with its weights fixed.

**Next milestone.** Build and train the [shared predictor](#shared-predictor) against the [frozen joint holdout](#joint-holdout). The [final source audit](source-audit.md) closes dataset construction for this round. Pin both manifests before fitting a model and report the training population used for each result.

[Repository layout](../README.md#repository-layout) · [Original discussion](https://chatgpt.com/share/6b25f0fe-2534-83ea-a845-ec5ec1a6ec3d) · [Archived notes](original_plan.md)

## Part I. Research objective and roadmap

**How many target simulations does Anakim need to reach a given error when both the topology and the fabrication process are new?** The initial goal is 10–100 simulated target designs. Track the cost of every additional operating condition.

| Phase | Decision |
|---|---|
| 1. Dataset | Use the audited schematics and systems. Keep their evaluation populations fixed. |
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

Choose the population before looking at outcomes. The selections overlap.

| Population | Designs | Purpose |
|---|---:|---|
| [Full releases](dataset.md#read-the-complete-collections) | 1,591,776 | Topology diversity. Only 202 of 7,077 topologies cover all six processes. |
| [Historical benchmark](dataset.md#balanced-circuit-scales) | 27,648 | Fixed multi-metric comparison across 32 topologies and four transistor-count tiers. |
| [Four-size candidates](dataset.md#four-size-design-candidates) | 5,760 | Compare 16 topologies per size, including hierarchical systems with at least 1,000 transistors. |

### 1.3 Prune the design space with an LLM agent and sample adaptively

An LLM may propose ranges and matching constraints during data preparation. Validate them against the PDK, keep the original legal bounds and record the evidence behind a change. Freeze validation and test designs before adaptive sampling. Keep each design, near duplicates and all PVT siblings together. Use training observations alone for pruning, balancing and fitting preprocessing.

The [OTA pilot](../configs/spaces/ota_5t/) used scrambled Sobol draws on eight characterized sizes per process. Of 256 designs per cell, 32 were test and 16 validation. The first 106 training results guided the other 102 draws. The [transient classes](../configs/spaces/transient.json) froze all 256 upfront. The [4,096-design grid](../configs/spaces/collection.json) retained earlier assignments. The latest imports use 8/2/2 or 24/4/4 training, validation and test designs per topology and process.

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

The original pilot measured 7,680 designs at 23,040 operating points. The audited releases now contain **4,775,328 observations**. The [training audit](training-audit.csv) verified 1,591,776 designs in 1,485,016 geometry groups and 61,275,954 of 63,291,012 eligible measurements. There were no failed final simulations. Of the completed observations, 1,956,910 failed a functionality check.

| Release | Categories | Topologies | Designs | PVT observations |
|---|---:|---:|---:|---:|
| [Phase 1](../data/releases/phase1/manifest.json) | 17 | 5,257 | 819,596 | 2,458,788 |
| [Phase 5](../data/releases/phase5/manifest.json) | 25 | 1,820 | 772,180 | 2,316,540 |

Keep the [frozen splits](dataset.md#splits-and-holdouts). Before comparing models, verify the pinned files, graph bindings, coverage and absence of support/query overlap. Report the simulation budget in distinct designs and count PVT observations separately.

## Part III. Phases 2–5 — Modeling, transfer, and validation

**Multi-metric experiment.** Predict seven to 21 metrics jointly for each of the 19 frozen benchmark categories. Together these categories have 239 ordered targets. Report mean absolute error (MAE) for every metric in its physical unit. Include measured supply power where modeled. Score only the registered physical targets. Keep intermediate probes, status, functionality and training loss outside the accuracy comparison. Retain valid measurements from nonfunctional designs.

**Implementation status.** The [measured benchmark](endpoint-scaling.md) predicts one scalar per category. The [multi-metric runner](../scripts/benchmark_performance.py) fits on the balanced selection and evaluates two query sets. The historical scores do not establish multi-output accuracy. Keep the [first transfer study](transfer.md), [pretraining changes](pretraining.md), [parallel-load experiment](shunt.md) and [earlier scaling study](scaling.md) as historical baselines.

The following six-step smoke test checks data loading, coverage and masking. It changes hidden query outcomes at zero and ten support designs in the 16 balanced and 30 original joint holdouts and checks that predictions stay identical. Use a longer training run for accuracy comparisons.

```sh
python3 scripts/benchmark_performance.py --run-id verify-performance --device cuda \
  --width 16 --steps 6 --batch 4 --budgets 0 10 --local gp trees tabpfn \
  --tabpfn-checkpoint "$HOME/.cache/tabpfn/tabpfn-v2-regressor.ckpt"
```

All 60 hidden-label checks passed on the initial 187-target release, before the measurement recovery described in [the audit](measurements.md#measurement-outcomes). At both support budgets the shared model scored all 357,333 measured test values. With ten support designs, the Gaussian process, trees and TabPFN also scored all 357,333. TabPFN emitted two overflow warnings while preprocessing and returned finite scores. The per-condition support mean scored 357,225 because four metric and PVT combinations lacked a measured support value.

The scale-balanced CPU smoke test used six steps, width 16, batch size two and support counts of zero and ten. On the expanded targets all 92 hidden-label checks passed. The regressor scored all 4,882 measured values on the 128-design scale test and all 358,131 original test values at each budget. The ten-design mean baseline scored 4,880 and 358,023. On the earlier schema the Gaussian process and trees covered all 3,154 measured scale-test values and all 358,131 original test values at ten support designs. The smoke tests check coverage and masking. Accuracy comparisons require longer training.

The [training and TabPFN dependencies](../pyproject.toml) and a [checksum-matched checkpoint](../src/anakim/evaluation/transfer.py) are required for this comparison. The runner writes a manifest, model and per-metric `scores.csv` and `scale_scores.csv` under `runs/experiments/<run-id>/`.

### Joint holdout

Reserve ASAP7 and FreePDK3 across all topologies. Exclude every target topology and its cluster on all processes. Keep each design and its three PVT observations together. Only frozen train designs in a target cell may supply examples at inference.

- **Balanced benchmark.** Use 24 source schematics on four processes, with 12,672 train designs and 38,016 observations. Each tier contributes six source schematics and two held-out schematics. Hold out `nmos_pass`, `equalized_latch` and all three sizes of both the degenerated linearizer and the two-stage flash bank. The 16 intersections have 64 validation and 128 test designs. Report the [roster](scale-topologies.csv) and per-scale scores.
- **Original test distribution.** Also score the same model on the 30 original intersections with 4,704 validation and 9,408 test designs. These use the largest frozen test split in each original category, breaking ties alphabetically. The reports overlap on 32 simple test designs. Keep them separate.
- **Historical single-output comparison.** The original topology holdout used 667,584 training designs from 45 schematics. Its stricter [family holdout](endpoint-scaling.md) trained three independent models with whole groups of related categories withheld. Reproduce these experiments with the single-output loader.

### Phase 2. Establish comparable baselines

Compare [TabPFN](https://github.com/PriorLabs/TabPFN), Gaussian processes and tree models on fixed topologies. Fit single-output baselines separately for each valid metric using the same support designs, queries and simulation budget. Compare joint training against the existing scalar model on the first metric and against independent scalar fits on the additional metrics. Record total fitting cost separately from the number of simulated designs.

### Phase 3. Joint pretraining

#### In-context regression

Sample tasks defined by topology, PDK revision and testbench. Provide the simulated support designs, their valid measurements and a new query design. Vary the number of examples, including zero. Train on the query's valid targets. At evaluation, freeze the weights and verify that hidden query outcomes cannot affect predictions.

#### Shared predictor

Keep the [regressor’s](../src/anakim/models/circuit.py) small device–net GNN and one shared decoder-only Transformer. Use one shared linear readout with 24 regression slots per query. The category selects the [ordered metrics](#output-labels). Mask unassigned slots and measurements without a defined crossing. Keep the classifier outside this benchmark.

```mermaid
flowchart TD
    G["Device types, terminals, nets and ports"] --> E["Topology GNN"]
    E --> J["Bind devices and pool · 32"]
    X["Sizing and independent LUT · 8 per device"] --> J
    J --> D["Design projection · 118 → W"]
    C["Design, process, PVT and bench · 86"] --> D
    S["Visible examples · 73 → W"] --> T["Shared Transformer · 4 layers"]
    D --> T
    T --> R["Shared linear readout · W → 24"]
    R --> Y["Seven to 24 named metrics in physical units"]
```

#### Model inputs and dimensions

Retain the [joint loader’s](../src/anakim/dataset/endpoints.py) graph and design inputs. Let B be the number of tasks, K the support count, Q the query count and T = K + Q. Use B = 96, Q = 32 and K cycling through 0, 5, 10, 20, 50 and 100. Each task has one topology, one process and one PVT. D and N denote device and net counts. The source grid pads to D = 860 and N = 518. The combined target grid reaches D = 1,012 and N = 637. Zero device types mask padding before pooling.

| Tensor | Shape | Contents in order |
|---|---|---|
| Device types | B × D × 9 | One-hot NMOS, PMOS, R, C, L, Q, V, E, G. Hierarchical instances use the leaf type. |
| Incidence | B × D × 10 × N | Net connections by drain, gate, source, body, +, −, collector, base, emitter and control. |
| External ports | B × N × 19 | Flags for `vdd vss out ip im bias vref strain op om vin a b b0 b1 b2 track sel rst`. |
| Device inputs | B × T × D × 8 | Per MOS, log(width / width unit)/3, log(multiplicity)/3, MOS flag and five independent gate-sweep samples as asinh(ID / 1 pA)/20. Width unit is 100 nm or one fin. Match the single-device curve by PVT, model and drawn width. Other devices have eight zeros. |
| Global features | B × T × 86 | 30 design coordinates, 30 presence flags, seven process/PVT values and a 19-way one-hot category in `BALANCED` order. |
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

The last ten coordinates are `inp mir tail drive sink biasw branch highw loww width`. Use log(effective size / length) − 1.3 with length in nm. Include the OTA row multiplicities. Multiply fin counts by 15 for this numerical feature only. Absent coordinates and their flags are zero. The seven process/PVT values are VDD in V divided by 2, temperature in °C divided by 100, length in nm divided by 500, a fin flag and TT, SS, FF indicators. Identifiers, solver metadata and circuit measurements are excluded from these 86 features.

The 8,544-parameter GNN maps 109 net inputs (10 × 9 + 19) to 16 features and 169 device inputs (10 × 16 + 9) to 32. Add the eight-feature device projection, apply the shared device network, sum over valid devices and divide by √D using the unpadded count. Concatenate the resulting 32 values with the 86 global inputs. With support, subtract 0.75 times the support mean from the 30 coordinates. Training also perturbs coordinates and masks context by task. Evaluation uses deterministic inputs.

Project the 118 values to width W and add the projected support context. The four decoder layers use four attention heads and a 3W hidden feed-forward layer. A T × T mask allows each token to attend to the support prefix and itself. Hide all metrics for every query and all its PVT siblings together. Never use one measured query metric to predict another.

#### Output labels

The [target registry](../src/anakim/dataset/performance.py) and `Dataset.targets(category)` define the slot order. The 19-category benchmark uses 86 global features. The full collection has 42 categories, 595 category–metric pairs and 109 global features. All categories fit the same 24-slot readout. The [graph encoder inputs](../src/anakim/dataset/transfer.py) add a tenth device channel for diodes and an eleventh for magnetic coupling. The four coupling endpoints preserve winding order.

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

Noise, slew rate, output resistance and several times span many decades. Compare a signed logarithmic transform against these linear units before the next scaling run.

Compute the mean and population variance of each scaled metric separately over its valid support entries. The standardized value is the deviation from that mean divided by √(variance + 0.001²). With no valid support for a metric, use mean zero and scale one. Fill invalid support values and standardized values with zero and clear their validity flags. Decode each predicted residual with its own scale, mean and physical reference. Preserve signed outputs and measured zeros.

**Training and validation.** Use masked smooth L1 loss on standardized errors. Average over valid queries for each metric, then over applicable metrics with observations in the task, then over tasks. Skip and count tasks with no usable targets. The loss and the score must be invariant to changes in padding. For design-level spreads, use only the nominal task for the direct prediction and loss. Supply spreads only for support designs with three measured conditions. Count each spread once per design. A query needs no simulated values at any condition.

Before training, pin the ordered schema, units, derivations and masks with the dataset manifests and split. Require a matching schema when loading a checkpoint. On a fixture with nonzero errors, verify that each valid output receives gradients and each masked target contributes zero. Replace all hidden labels and validity masks independently and require identical predictions. Check examples with partially missing support, a valid zero, zero support and nonfunctional designs. Test that the same design cannot appear in both support and query at different PVTs.

#### Scaling experiment

Keep the GNN small while varying Transformer size and the number of distinct training designs. Compare validation error at matched compute and support budgets. Test whether a scaling law fits the measured curves before extrapolating. Let the results guide investment in additional simulations or model capacity.

Repeat the [endpoint scaling protocol](endpoint-scaling.md) with the new targets. Recompute parameter counts and matched-compute budgets for the 73-input support projection and 24-output readout. Sweep nested design counts at W = 192 and widths 96, 128, 192, 256, 384 and 512 at the largest data budget. Compare both 4,800 updates and matched estimated arithmetic. Fit a power law to the smaller validation scales and forecast the largest. Report each test curve without using test outcomes for tuning.

**Historical single-output result.** Across 120 fits, all 57,600 hidden-label checks passed. At ten support designs and 4,800 updates the 1.55M model scored 0.209 times the ten-example support-mean MAE on the topology holdout and 1.018 times on the family holdout, using a geometric mean across cells. At 10.84M parameters the scores rose to 0.231 and 1.089. The [validation forecasts](endpoint-scaling.md#does-a-power-law-predict-the-next-scale) give little support for extrapolating a decreasing power law. Prioritize more independent schematics and larger test partitions.

### Phase 4. Few-shot adaptation and evaluation

Compare frozen-weight predictions at 0, 5, 10, 20, 50 and 100 support designs on fixed queries. Evaluate fine-tuning and training from scratch separately. Report MAE, valid counts and missing counts by category, PDK and named metric. For per-condition metrics include worst-PVT MAE. Keep the first-slot comparison separate to detect regressions on prior tasks.

For a summary curve, divide each metric’s MAE by its own ten-support mean-predictor MAE on the same split. Average log ratios within each category–PDK cell, then across cells, and exponentiate. This gives equal weight to categories with different metric counts. Report any zero or undefined reference error separately in physical units and disclose the resulting coverage. Keep the comparison set fixed across scales. Account for device characterization, simulations, inference and adaptation when comparing cost at a target error.

### Phase 5. Build complex analog and mixed-signal design collections

Use the [Phase 5 systems](dataset.md#circuit-taxonomy) to test transfer across shared blocks and [hierarchical sizes](modules.md). Exclude the block family and target process independently. The new [receiver and transmitter](source-audit.md#what-changed) have very few functional responses. Report their finite-window regression results separately from validated system performance. Restrict commercial-process experiments to authorized environments.

## Part IV. Immediate priorities

1. Pin the [two manifests](#17-pilot-size-and-criteria-for-scaling-up), target order, units and masks. Exercise the [shared predictor](#shared-predictor) on mixed-size graphs with zero, partial and complete support. Require unchanged predictions when hidden query labels change.
2. Establish zero-shot and matched-support baselines on the [joint holdout](#joint-holdout), including TabPFN on fixed topologies. Report per-metric errors in physical units, separating real and predictive processes.
3. Train the shared multi-metric model. Compare model width and distinct training designs at matched compute, then measure how many support simulations reach each target error. Keep fine-tuning separate. Limit each task to budgets its training split can supply.
