# Anakim project plan v0.37

**How many simulations does a frozen model need when both the circuit topology and process are new?** The goal is MAPE ≤10% and R² ≥0.9 on each of 40 comparisons at a single budget of at most 100 designs per topology and process.

[Current results](precision.md) · [Architecture](architecture.md) · [Datasets](dataset.md) · [Changelog](CHANGELOG.md) · [Early proposals](original_plan.md)

## Decisions and priorities

- **Frozen transfer is the primary result.** At 100 examples the model passed 10/40 on both seeds. Separate fine-tuning passed 14/40. Use one [shared predictor](#shared-predictor) across all circuits.
- **Improve transfer before increasing capacity.** The [30 frozen misses](precision.md#remaining-misses) include all ten op-amp comparisons. Investigate transient convergence, bandgap reference voltages near zero and LDO load regulation. Keep unclipped scores and [solver rechecks](precision.md#numerical-sensitivity) separate.
- **Isolate the value of new labels.** Repeat [sparse supervision](critical.md#actual-pretraining-supervision) at identical episode order and context sampling. More distinct labels are confirmed. Their accuracy effect remains open.
- **Check generalization.** Confirm power results on independent designs and real processes. Extend to [Phase 5 systems](modules.md) with block families and target processes held out independently. Report finite-window RF responses separately from verified system performance.

## Joint holdout

Exclude ASAP7 and FreePDK3 from pretraining everywhere. Exclude the four target clusters on every process. The [validation ranking](challenge.md#choosing-the-variants) chose one of six eligible variants per class before scoring. Both examples and queries use the [same five metrics per class](critical.md#frozen-protocol).

| Category | Test topology | Train pool for support per kit | Validation per kit | Test per kit | Metrics |
|---|---|---:|---:|---:|---:|
| OTA | `folded_cascode` | 3,328 | 256 | 512 | 5 |
| Op-amp | `nested_miller` | 3,328 | 256 | 512 | 5 |
| Bandgap | `shunt_trim` | 3,628 | 156 | 312 | 5 |
| LDO | `pmos_input` | 3,328 | 256 | 512 | 5 |

The eight cells have 1,848 validation and 3,696 test designs. Use frozen train partitions of **all 7,073 other topologies** on available source processes, including source-only circuits.

| Source coverage | Count |
|---|---:|
| SKY130 / FreePDK45 / GF180MCU / IHP SG13G2 topologies | 7,073 / 207 / 198 / 198 |
| Topology–process cells | 7,676 |
| Distinct designs / PVT observations | 905,104 / 2,715,312 |
| Measured final values | 34,724,469 |

Pin the [roster](performance/challenge/sources.csv.gz), [coverage](performance/critical/coverage.csv) and [split fingerprints](performance/challenge/queries.json). Respect [source restrictions](source-audit.md#rights-and-attribution). The [rotating study](systems.md) used 220 target topologies and three folds. Its checkpoints and holdouts are for historical replay.

## In-context regression

**Visible examples** are the K simulated support designs. For example, show ten folded-cascode OTAs on ASAP7 with their available transconductance, gain, gain-bandwidth product, phase margin and supply power. Predict an eleventh from its inputs. Hide every query measurement and validity flag at all three operating points.

Each task fixes topology, PDK revision, fixture and PVT. Train on valid query targets. During frozen evaluation keep weights fixed and verify that changing hidden labels and masks leaves predictions unchanged.

### Support selection

[Kernel herding](../src/anakim/evaluation/support.py) orders each target's training designs using only standardized sizing coordinates. It favors representative designs while reducing similarity to those already selected. Give every method the same first K designs for K = 0, 5, 10, 20, 50 and 100. Keep queries fixed. At K = 100 the cost is 800 distinct designs and 2,400 PVT observations.

## Shared predictor

**Exclude circuit-specific hybrids.** Building a new predictor for each schematic defeats the transfer test. Never route predictions by topology or substitute a hand-built fit for any output. Keep the model numerical. Functionality is auxiliary. Language models may help prune the design space during data preparation.

1. Bind each MOS instance to its sizing and independent gate-sweep curve. Encode topology with a device–net GNN.
2. Use the [4,776,209-parameter frozen model](precision.md#metric-separable-graph-transformer). Share four width-336 Transformer layers and a scalar readout across metrics. With support, train on two sampled slots and evaluate the five requested slots. Average full and sizing-only predictions before inverse scaling. At zero support use the full model once.
3. Report [fine-tuning](precision.md#separate-fine-tuning) separately. Reset the 24,415,224-parameter joint graph to its pretrained checkpoint for each budget and target. Apply the same update rule everywhere.

### Model inputs and dimensions

For B tasks, K examples, Q queries and T = K + Q, D and N count device and net groups. The joint reference uses the following layout. The [scalar model](../src/anakim/models/metric.py) encodes six context values per example for each metric.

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

In the joint reference, **73 → W** projects one row of measurements and flags to Transformer width W. Add it to the projected design vector of 32 graph features and 109 global inputs. A query attends to the support prefix and itself. Keep padding, feature presence, attention and label masks separate.

The first coordinate is 6 × (`vb` − 0.32). Encode the next 19 as log(value / reference).

| Coordinates | Reference values in the same order |
|---|---|
| `ccpf rbk kptat luh cpf gainfb` | 1 pF, 500 kΩ, 20, 100 µH, 400 pF, 1 |
| `rtk rlk av gmu damp rk slope` | 10 kΩ, 20 kΩ, 10 V/V, 30 µS, 1, 5 kΩ, 4 |
| `flypf outpf rsk leakmeg cff outff` | 10 pF, 40 pF, 1 kΩ, 2 MΩ, 32 fF, 32 fF |

The last ten coordinates are `inp mir tail drive sink biasw branch highw loww width`. Use log(effective size / length) − 1.3 with length in nm. Include the OTA row multiplicities. Multiply fin counts by 15 for this numerical feature only. Absent coordinates and their flags are zero. The seven process/PVT values are VDD in V divided by 2, temperature in °C divided by 100, length in nm divided by 500, a fin flag and TT, SS, FF indicators. Identifiers, solver metadata and circuit measurements are excluded from these 109 features.

### Output labels

Use [`FINAL_TARGETS`](../src/anakim/dataset/performance.py) for the [591 final outputs and units](performance/critical/outputs.csv). Score `gm_span_s`, `ref_span_v` and `tempco_ppm_c` once per design at nominal PVT. Preserve valid zeros, signs and missing masks.

Divide each target by its reference. Use VDD for voltages and 1 for dimensionless ratios.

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

Use [signed asinh scaling](../src/anakim/training/normalization.py) for the frozen model. Compute means and population variances on valid supports per metric. Standardize with √(variance + 0.001²). For an absent metric use zero mean and unit scale. Set missing context entries to zero and clear their flags. Invert scaling for reporting.

## Evaluation and scaling

Choose one checkpoint and inference rule per experiment on the full validation panel. Compare the frozen predictor with zero-shot, support mean, trees, Gaussian processes and fixed-topology TabPFN. Report fine-tuning and training from scratch independently.

- Report per-metric physical MAE, worst-PVT MAE, MAPE, R², measured counts and gaps by category and kit. Only MAPE excludes exact zeros. Leave R² undefined for constant or singleton targets.
- Count simultaneous passes and pairs passing on both kits. Report pooled MAPE alongside medians. Keep the first output separate to spot regressions.
- Normalize MAE to the support mean at the same PVT, using five reference designs for K ≤5 and ten otherwise. Pool valid errors first, then average log ratios over metrics, topologies and category–process cells in turn. Exponentiate and disclose undefined or zero references.
- Account separately for device characterization, pilots, target simulations, inference and adaptation. Verify masks, valid gradients, padding invariance and disjoint support/query groups before comparing fits.

### Scaling experiment

Keep the GNN small. Test Transformer width and training data separately at matched budgets and episode order. The [challenge sweep](challenge.md#scaling) capped designs per cell at 132, 264, 528, 1,056, 2,112 and all available, retaining short cells. Both seeds improved through width 768. At 1,536 the trend differed by seed. Carrying forward the previous value beat power-law forecasts. Require better held-out validation forecasts before extrapolating.

## Data and simulation

Start with the [two audited releases](dataset.md). Preserve split assignments and geometry groups. Pin schema, units, derivations and masks with the manifests. Use [the audit](critical.md#reproduction) before [training](precision.md#reproduction).

### Sampling and coverage

Deduplicate by device type, terminal role and connectivity. Freeze evaluation designs before adaptive sampling. Keep PVT siblings and near duplicates together. Fit preprocessing on train rows alone. Validate range proposals against device constraints, retain original legal bounds and document evidence for changes.

The [OTA pilot](../configs/spaces/ota_5t/) used scrambled Sobol draws on eight characterized sizes per process. Of 256 designs per cell, 32 were test and 16 validation. The first 106 training results guided the other 102 draws. The [transient classes](../configs/spaces/transient.json) froze all 256 upfront. The [4,096-design grid](../configs/spaces/collection.json) retained earlier assignments. The [additional targets](paired-targets.md) use 8/2/2 or 24/4/4 training, validation and test designs per topology and process.

### Simulation checks

- Pin [process revisions](../pdks/README.md). Separate real and predictive kits. Verify RC, [analytic fixtures](../scripts/check_measures.py), transistor curves and a common OTA. The [pilot grid](../configs/pilot.json) has 75 possible PVT combinations. The [releases](measurements.md#processes-and-operating-conditions) use three at nominal VDD.
- Compare single runs with batched and reversed sweeps by run, batch and row ID. Use HSPICE as reference. Verify FineSim SPICE before accepting accelerated labels. Separate screening and resolve missing or out-of-tolerance results.
- Record simulation status, functionality and compliance independently. Retain valid values from nonfunctional designs. Keep intermediate probes in the audit. Add final metrics through [scripts/datasets.py](../scripts/datasets.py).
- Fixed lengths, tied widths, ideal blocks and loads limit transfer. Check independent sizing, bias, compensation, PVT and load sweeps for [numerical stability](measurements.md#numerical-checks).

### Traceability

| Domain | Verify |
|---|---|
| Topology | Source netlist, topology ID, cluster, instances, ports and terminal roles |
| Design | Topology and process revision, sizing, instance bindings, units, seed and geometry group |
| PDK | Supported conditions, model revision, polarity and independent device curves |
| Performance | Actual corner, supply and temperature, testbench, simulator build, [attempt and raw row](../README.md#trace-a-result) |

Check units and join cardinality. Match device condition, model and single-device width before applying multiplicity. Supply actual PVT to the predictor.
