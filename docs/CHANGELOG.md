# Anakim changelog

This log records changes to the datasets, training protocol and accuracy evidence. The [plan](plan.md) describes current decisions. The linked reports preserve the populations and scoring rules used in each study.

## 2026-12-28

### Report cleanup and model terminology

- Retired four superseded model reports, 34 CSV exports and 15 accompanying files. The [previous snapshot](https://github.com/ShenShan123/Anakim/tree/b4f8e7922cb6050021f4e52b32630e83a71208fa/docs) preserves them. Kept both releases and the inputs for the [historical comparison](systems.md#reproduction) and the [current challenge](challenge.md#choosing-the-variants).
- Explained [which measurements the model sees](plan.md#in-context-regression) and [how the hybrid chooses a predictor](physical.md#how-the-hybrid-chooses-a-predictor) for each circuit and support budget.

### Accuracy across all 40 comparisons

- [Evaluated 15 more pretrained fits](precision.md) on the same releases. At 100 examples, the shared scalar model passed 10 of 40 comparisons with frozen weights, up from 5. The separately fine-tuned joint graph passed 14, up from 9.
- [Combined circuit-specific fits](physical.md) with the adapted graph for 23 passes. Exploratory [op-amp power and bandgap voltage fits](precision.md#follow-up-experiments) reached 25. All 40 must pass for the goal to be met.
- [Replayed HSPICE on 400 existing support designs](precision.md#how-repeatable-are-the-smallest-measurements). Checked ordering, individual runs and waveforms. Preserved original measurement masks, nonzero denominators and support budgets.

### Five critical metrics per challenge circuit

- [Recovered 121 OTA offsets](measurements.md#source-training-measurements-for-the-critical-metric-study) and added 513,672 measured LDO, ADC and DAC errors to pretraining on the same source designs. The two releases now include 591 final category–metric pairs.
- Fixed [five supported and scored metrics per circuit](critical.md#frozen-protocol). Compared 25 pretrained fits and 58 additional inference and adaptation trials. Kept the graph backbone with sparse contexts, profile scaling, pooled physical loss and a local prediction at larger budgets.
- At 100 examples on test, [frozen joint passes](critical.md#test-results) rose from 2 to 5 of 40. The separate fine-tune passed 9. Bandgap power passed on both kits from 50 examples on both seeds.

### Four challenging circuits on two unseen processes

- Replaced rotating evaluation with a [fixed challenge](challenge.md). The earlier graph's validation errors at six budgets identify `folded_cascode`, `nested_miller`, `shunt_trim` and `pmos_input` among 24 eligible variants. Their clusters and both target kits are absent from pretraining.
- Expanded [pretraining](performance/challenge/sources.csv.gz) to all 7,073 other topologies and all 42 categories. Introduced a short-episode schedule that visits all 905,104 designs and 2,715,312 PVT observations. The two releases and all frozen design assignments remain unchanged.
- Compared six Transformer widths and six data caps with two seeds. At 100 examples, the [power-law forecasts](challenge.md#scaling) missed the largest model's relative MAE by 12–14%. The flat forecast missed by less than 1.5% on both seeds.
- Tested support-dependent scales and physical error penalties without changing the graph Transformer. The [test report](challenge.md#test-results) separates frozen predictions from local controls and the previous ensemble.

## 2026-12-27

### Larger source systems and final outputs

- Reproduced the [205 category–process checks](training-audit.csv) and [36 paired additions](paired-coverage.csv). Both release manifests and the frozen assignments remain unchanged.
- Added episodes with five examples and three queries to rotating pretraining. The [source inventory](performance/systems/sources.csv) now includes 181 schematics across the three folds, up from 63. All eight extra-large Phase 5 systems contribute. Each fit excludes its own held-out families and both predictive target processes.
- Separated seven internal transmitter tank diagnostics from final regression. The releases retain 595 category–measurement pairs for provenance. The paired predictor and public sample loader use 588 final category–metric pairs.
- Drew the [four model paths and vectors](architecture.md), including a measured 1,040-transistor sensor hub. Recorded the accuracy and evaluation goals in `cb25917`.
- Trained two seeds across three folds. With the same 18-pass ensemble at five examples, median MAPE on extra-large Phase 5 systems fell from 36.25% to 10.20%. At 100 examples on 84 eligible topologies, the [graph and local regression hybrid](systems.md) passed 1,133 of 2,244 comparisons. Op-amp accuracy declined.

### Paired coverage and model selection

- Added the [18 missing categories](paired-targets.md) on ASAP7 and FreePDK3, bringing paired evaluation to 220 topologies across 42 categories (`a04466c`).
- Compared [sizing distance and metric permutations](architecture.md#joint-graph-attention) in a 24.42M-parameter graph Transformer. The two-seed ensemble reached both median thresholds on each kit at 100 examples on the 84 eligible topologies (`4a7f72e`).
- Recorded scaling and [support selection](plan.md#support-selection) on the earlier 202-topology population (`8eae9b0`).

## 2026-12-26

- Added [hierarchical systems](modules.md), four-size candidates and loaded array port measurements (`48f962b`, `76d61de`).
- Added 2,129 [SKY130 building blocks](blocks.md) and 3,244 [source-audited schematics](source-audit.md), including RF systems (`b342bf1`, `30c278f`).

## 2026-12-23 to 2026-12-25

- Published 187 physical targets across both collections. Recovered missing measurements, tracked retuned designs separately and corrected 70,095 regression values. See [measurement provenance](measurements.md) and commits `c50a319`, `0e7f6aa` and `03eabdb`.

## 2026-12-18 to 2026-12-21

- Defined the in-context regression objective, published the six-process pilot and expanded to the original Phase 1 and Phase 5 grids (`c828212`, `76cab0e`, `3fb508e`).
- Established initial transfer baselines and a 15-category performance benchmark (`8772946`, `b3ab228`).
