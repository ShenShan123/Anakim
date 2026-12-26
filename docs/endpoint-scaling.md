# Scaling final circuit performance on ASAP7 and FreePDK3

**Larger models did not consistently improve transfer.** At ten examples, the 1.55M-parameter model achieved 0.209 times the support-mean error with related schematics available and 1.018 times that error when their families were withheld. Both comparisons exclude the two test PDKs and all 15 selected schematics from pretraining.

![Scaling curves by PDK and exclusion protocol, with validation fits](assets/endpoint-scaling.svg)

[MAE by category and training size](assets/endpoint-data.svg) · [MAE by category and model size](assets/endpoint-parameters.svg) · [Physical errors](endpoint-cells.csv) · [Aggregate curves](endpoint-curves.csv) · [Validation forecasts](endpoint-forecasts.csv) · [120 fits](endpoint-fits.csv)

## What the curves measure

The [plan](plan.md#output-labels) lists the 15 fixed test schematics and the final performance label for each. **Each prediction is a single physical quantity.** The support examples contain only that endpoint. The model sees no intermediate measurements. Circuit functionality never filters queries. The [category plots](#category-errors) show MAE in the indicated units.

For each topology–PDK cell, average absolute error over the frozen queries and their three PVTs, then average over the three support draws and two training seeds. Divide that MAE by the MAE of predicting the mean of ten support outcomes separately at each PVT, averaged over the same draws. Take the geometric mean of these ratios, weighting every cell equally. A score of 1 matches this reference. Keep the ten-design denominator fixed even for zero support and other budgets. It enters reporting only. Each split uses its own reference. The [cell table](endpoint-cells.csv) also reports the average of each trial’s worst PVT MAE.

Use the **family holdout** to assess transfer beyond shared subcircuits. The **topology holdout** measures a new full schematic within a familiar category. Both exclude every selected topology across all processes and every ASAP7 and FreePDK3 circuit across all topologies. The family folds additionally exclude related categories. These settings have different training sets and sizes. Their performance gap cannot isolate the effect of any one block.

## Measured scaling

The reference model has 1,552,993 parameters and 4,800 updates. At ten support designs, it beat TabPFN on **28 of 30** test cells when other schematics in the category were available. Both ADC cells favored TabPFN. With related families excluded it beat TabPFN only on the ASAP7 filter and beat the support mean on 11 cells. For example, ASAP7 bandgap reference MAE was 10.9 mV with related variants and 134.2 mV without them. TabPFN achieved 31.8 mV. The category panels below show the full range of outcomes.

| Test method at ten designs | ASAP7 | FreePDK3 | Both |
|---|---:|---:|---:|
| Family holdout, 1.55M | 1.015 | 1.021 | 1.018 |
| Family holdout, 10.84M | 1.053 | 1.126 | 1.089 |
| Topology holdout, 1.55M | 0.224 | 0.195 | 0.209 |
| Topology holdout, 10.84M | 0.241 | 0.222 | 0.231 |
| Support mean | 1.000 | 1.000 | 1.000 |
| Gaussian process | 0.626 | 0.589 | 0.607 |
| Extra Trees | 0.618 | 0.569 | 0.593 |
| TabPFN v2 | 0.493 | 0.478 | 0.486 |

**Training data.** At fixed width and updates, increasing the training set from 25,920 to 667,584 designs changed ten-example test error from 0.2085 to 0.2090 on the topology holdout. Increasing from 25,920 to 384,000 changed it from 1.003 to 1.018 on the family holdout. Neither series improved monotonically. Data density varied within a fixed set of schematics.

**Capacity and compute.** At the same 4,800 updates, increasing the parameter count from 402,913 to 10,844,513 raised test error from 0.953 to 1.089 on the family holdout and from 0.215 to 0.231 on the topology holdout. At about 297 TFLOP, width 96 received 16,404 updates and width 512 received 732. The corresponding topology errors were 0.183 and 0.513. Every fixed-update fit sampled every eligible design. Ten compute-controlled fits missed some. The largest shortfall was 1,095 of 667,584 designs. The [fit table](endpoint-fits.csv) gives actual counts and estimated FLOPs.

**Support.** Moving from zero to ten examples reduced the reference model’s error from 2.293 to 1.018 on the family holdout and from 0.747 to 0.209 on the topology holdout. At 100 examples the respective scores were 0.929 and 0.115, compared with 0.115 for TabPFN. The [curves](endpoint-curves.csv) include every support budget and individual seed scores. The aggregate first averages cell MAEs across seeds, so it can differ from the mean of two geometric means.

## Does a power law predict the next scale?

Fit `E(x) = A (x / x_min)^(-α)` by least squares on log validation error versus log scale. Use the first four data sizes or the first five parameter counts. Reserve the largest point for a forecast and compare with repeating the previous observation. Positive α means decreasing error. These are **validation** results at ten support designs across both PDKs. The plotted test measurements play no role in fitting.

| Holdout | Sweep | α | Log R² | Forecast | Observed | Forecast error | Repeat previous |
|---|---|---:|---:|---:|---:|---:|---:|
| Family | Training designs | 0.0116 | 0.312 | 1.002 | 1.053 | 4.86% | 2.90% |
| Family | Parameters, fixed updates | −0.0306 | 0.718 | 1.105 | 1.114 | 0.76% | 1.38% |
| Family | Parameters, matched compute | −0.0187 | 0.284 | 1.060 | 1.031 | 2.77% | 0.29% |
| Topology | Training designs | 0.0095 | 0.182 | 0.215 | 0.221 | 2.63% | 1.68% |
| Topology | Parameters, fixed updates | 0.0008 | 0.002 | 0.227 | 0.251 | 9.37% | 7.47% |
| Topology | Parameters, matched compute | −0.2041 | 0.835 | 0.366 | 0.529 | 30.77% | 31.62% |

The power law beat the previous-scale forecast in 48 of 108 comparisons across support budgets, holdouts, sweeps and PDK groupings. These comparisons share queries. The [forecast table](endpoint-forecasts.csv) also includes a nonnegative error-floor fit. There is little evidence for a reliable decreasing law in these ranges. The next experiment should prioritize independent circuit families and larger frozen test samples in the six small categories.

## Experimental design

Read [Phase 1 and Phase 5](dataset.md#read-the-complete-collections) once each. All four portable release checks passed. The [loader](../src/anakim/dataset/endpoints.py) pins the manifests and checks graph signatures, group uniqueness, design assignments and conditions. Choose the largest frozen test partition in each category, using alphabetical topology order to break ties. Freeze the same choices on both PDKs before fitting. Never use an earlier checkpoint.

| Partition | Cells | Distinct designs | Design–PVT observations |
|---|---:|---:|---:|
| Complete datasets | 360 | 1,474,560 | 4,423,680 |
| Eligible source train, topology holdout | 180 | 667,584 | 2,002,752 |
| Source train per family fit at full scale | 116, 120 or 124 | 384,000 | 1,152,000 |
| Target validation | 30 | 4,704 | 14,112 |
| Target test | 30 | 9,408 | 28,224 |
| Support at ten per cell, per draw | 30 | 300 | 900 |

These populations overlap across experiments. The signal-chain and converter categories from the first six Phase 5 benches have only **16 test and eight validation designs per cell**. Each other category has 512 test and 256 validation designs per cell. All three observations of each design stay together. Target support is drawn only from the corresponding frozen train partition. This experiment reused the existing circuit data, pilot and 1,440 independent LUT measurements, of which 480 characterize the two target processes. It ran no new simulation and made zero weight updates during evaluation.

**Sampling.** Use per-cell permutations of source train indices, seeded by training seed and a cell design hash. Extend the same prefixes through 25,920, 51,840, 103,680 and 207,360 designs, then the full budget. Divide the total evenly across eligible cells in stable order, using all available training designs for the topology maximum. In the [family folds](plan.md#joint-holdout) the amplifier, input-pair and switch exclusions leave 120, 116 and 124 source cells respectively. These folds pool predictions from distinct models, each evaluated only on its excluded categories.

**Training.** Retain the [shared predictor](plan.md#model-inputs-and-dimensions) and vary only Transformer width and the projections that depend on it. Train with AdamW and a one-cycle schedule peaking at 0.0008. For each task use smooth L1 loss with transition 0.05 on the prediction error in scaled units, divided by the support sample standard deviation floored at 0.01 when examples are present. Fixed-update fits use 4,800 updates of 96 tasks × 32 queries. Compute controls round to complete cycles of six support budgets and target 296.7 TFLOP per fit. The [estimate](../src/anakim/training/scaling.py) covers dense attention and main projections including 37 padded device slots. It excludes the static graph pass, optimizer and elementwise operations.

**Evaluation.** Take the final checkpoint for every configuration. Training seeds 20261221 and 20261222 share evaluation draws 17, 29 and 43. Each draw gives nested support prefixes of 5, 10, 20, 50 and 100 target designs. Score zero support once per model. Only same-PVT examples are visible to each neural query. Local Gaussian process, Extra Trees and TabPFN v2 regressors fit all three PVTs of the same support designs. They use the varying global features and support-only label standardization. All methods score the same test IDs. TabPFN’s inverse power transform emitted eight overflow warnings. All 1,350 per-condition TabPFN scores were finite and retained.

**Verification and cost.** All 57,600 cell, split, budget and draw checks returned bit-identical predictions after changing all hidden labels from missing to a sentinel. The 120 fits took 2,021.2 summed training seconds and 83.3 evaluation seconds including label checks and scoring on shared RTX 5090s. Runs overlapped. Fitting and scoring the test baselines took 2.6 seconds for Gaussian processes, 19.8 for Extra Trees and 148.2 for TabPFN. Timings exclude data and checkpoint loading.

**Limits.** These results concern two predictive PDKs and one selected schematic per category. The support sets, PVTs and training seeds are repeated evaluations of the same circuits. They are not independent samples of new circuit families. ASAP7 changes temperature and corner together. FreePDK3 uses TT throughout. [Transient solver sensitivity](measurements.md#numerical-checks) remains unresolved. The category indicator for an excluded family has no positive training examples. The family evaluation therefore also tests an unfamiliar bench and target definition.

## Category errors

Test MAE for the 1.55M-parameter reference at ten support designs. Each pair lists **ASAP7 / FreePDK3**. The two protocols use their respective maximum data budgets.

| Final outcome | Unit | Family holdout | Topology holdout |
|---|---|---:|---:|
| OTA · transconductance | µS | 40.8 / 83.8 | 17.9 / 8.39 |
| Op-amp · step gain | V/V | 0.529 / 0.158 | 0.253 / 0.104 |
| Bandgap · reference | mV | 134 / 152 | 10.9 / 5.37 |
| LDO · load regulation | mV | 52 / 57.2 | 34 / 36.2 |
| Buck · ripple | mV | 34.3 / 25.6 | 23.8 / 16.7 |
| Sensor · step gain | V/V | 8 / 10.1 | 0.949 / 1.41 |
| Differential · step gain | V/V | 6.28 / 6.46 | 1.77 / 2.17 |
| Filter · passband gain | V/V | 0.187 / 0.218 | 0.0268 / 0.0261 |
| ADC · max code error | LSB | 0.0762 / 0.561 | 0.00625 / 0.0629 |
| DAC · max output error | LSB | 0.0745 / 0.287 | 0.0424 / 0.0597 |
| Converter · voltage ratio | V/V | 0.0361 / 0.0349 | 0.00368 / 0.00406 |
| Sampler · hold error | mV | 87.3 / 92.6 | 15.7 / 21.4 |
| Mux · max output error | mV | 63 / 99 | 14.7 / 15.2 |
| Comparator · margin | mV | 203 / 218 | 27.7 / 43.6 |
| Delay · rise deficit | ns | 2.26 / 2.4 | 0.315 / 0.384 |

![Physical MAE for all 15 circuit categories by number of training designs](assets/endpoint-data.svg)

![Physical MAE for all 15 circuit categories by parameter count](assets/endpoint-parameters.svg)

## Reproduction

Use the [training environment and local TabPFN checkpoint](transfer.md#reproduction) with Matplotlib 3.11.2. Run the [phase audits](../README.md#use-the-dataset) first. Choose a fresh run ID. Each group trains independently and can run on a separate GPU with `--device cuda:N`.

```sh
for group in topology amplifiers pairs switches; do
    python3 scripts/scale_endpoints.py --run-id joint15 --group "$group"
done
python3 scripts/evaluate_endpoints.py --run-id joint15 --baselines runs/experiments/tabpfn/tabpfn-v2-regressor.ckpt
python3 scripts/evaluate_endpoints.py --run-id joint15
python3 scripts/report_endpoints.py --run-id joint15
```

The [trainer](../scripts/scale_endpoints.py) saves manifests, source partitions, model weights, training histories and checksums under `runs/experiments/joint15/`. The [evaluator](../scripts/evaluate_endpoints.py) verifies each partition and checkpoint, changes hidden labels and saves condition-level errors. The [reporter](../scripts/report_endpoints.py) checks coverage and writes four CSV tables and the three figures as SVG and PNG files to the run directory.
