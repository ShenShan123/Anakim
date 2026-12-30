# Anakim changelog

[Current plan](plan.md) · [Results](full-transfer.md) · [Dataset audit](dataset.md#measured-coverage)

## 2026-12-30

### Executable project checks

- Reduced the automatic guide from 957 to 252 tokens. [Blinded trials](guidance.md) measured decisions and code under different guides. The short revision matched the original on the coding probes and missed four of 54 decisions.
- Added [repository checks](../scripts/check_project.py) and [study tests](../tests/test_study_contract.py). Selecting a model now checks the identity, units, measurement counts and physical ranges of all 40 scores.
- Replayed both frozen fits on CPU. All 960 pass decisions agreed with the published GPU scores. The numerical errors differed. [Release data](dataset.md), model weights and published scores remain unchanged.

### Full performance limits and ICsprout55 balance

- All 42 categories meet the [10% full performance minimum](pretraining.md#full-performance-results) in the releases, all training partitions and both transfer studies. The [591 numerical limits](performance-limits.md) are unchanged from the proposal. LDOs rose from 3.22% to 16.01% and op-amps from 7.55% to 13.59% in the releases. The 25% original and 50% basic minimums still hold.
- [Added 201,797 HSPICE training designs](balance55.md) in 23 underrepresented categories, including [three new regulators](balance55.md#regulator-design). ICsprout55 grew from 50,655 to 252,452 designs. SKY130 retains all 334,844. Every prior design, split and support rank is unchanged.
- Of the additions, 144,946 pass every limit. The releases gained 8,112,654 measured final values, including 296,822 from observations that failed original checks. The 92,058 missing readings stay masked. [Reverse sweeps and independent waveforms](balance55.md#verification-and-reproduction) confirmed the results.
- [Pretrained both models independently](full-transfer.md) with the same seed, 48,000 updates each and unchanged evaluation IDs. At 100 supports the technology test count fell from 14/40 to 13/40. Topology stayed at 11/40. Median R² rose slightly and median MAPE increased in both studies. All 96 hidden-query checks passed.

### Strict design checks and training examples

- All 42 categories now meet the [25% strict and 50% basic minimums](pretraining.md) at all three operating points in the releases, all train partitions and both studies. No limits changed. The release sampler pass rate rose from 20.72% to 25.69% under the original checks. Multiplexers rose from 24.63% to 26.07%.
- Added [7,011 training designs](pretraining.md#sampler-and-multiplexer-measurements) and 285,246 measured final values on three existing ICsprout55 switch variants. All 221 misses occurred at SS and 125 °C. Kept their 3,052 readings, every original row, the eight target cells and all 32,768 reserved designs.
- [Retrained both models from scratch](strict-transfer.md) with the same seed and 48,000 updates. At 100 supports the frozen technology result rose from 13/40 to 14/40 and topology stayed at 11/40. Median MAPE fell for both, while relative MAE rose slightly. All 96 hidden-label checks passed.

## 2026-12-29

### Independent transfer pools and design quality

- Expanded [cross-topology pretraining](plan.md#transfer-studies) to all 42 categories on both target kits. Cross-technology excludes both kits. The [holdout table](plan.md#holdout-designs-for-both-tests) and [32,768 reserved IDs](performance/pretraining/holdouts.csv.gz) fix the same 800 maximum supports, 1,848 validation and 3,696 test designs for both models.
- Added [39,696 training designs and 1,551,312 measured final values](pretraining.md) on ICsprout55, including 11 new schematics. Of the 20 categories previously below half, 13 cleared the threshold under the original checks. Seven use relaxed performance limits for basic operation. All original flags and valid measurements remain available.
- Added a [three-point design check](pretraining.md#operating-checks) before training and independent random initialization for each study. The joint holdout stays separate.
- Trained [both models from scratch](foundations.md) for 48,000 updates each after verification. Frozen test passes were 13/40 and 11/40 at 100 examples. All 96 hidden-label checks passed.

### Regulator, reference and 55 nm circuit repairs

- Added [668 training designs and 31,966 measured final values](functional.md) while preserving the existing rows and all evaluation splits. Both direct-drive LDOs and the `current_sum` bandgap passed all 1,512 new operating-point checks on seven processes. All 168 new temperature coefficients passed the independent startup comparison. The original 42 masks remain.
- Measured functional training examples in the [seven previously empty ICsprout55 categories](functional.md#the-seven-icsprout55-categories). Ten of 420 new observations there failed at the hot, slow corner. Their 118 measured final values remain available.
- Kept the eight target cells and both transfer exclusions fixed. The earlier frozen validation and test scores predate this collection.

### Seventh process and analog coverage

- Collected [ICsprout55 across all 42 categories](icsprout55.md) and extended [four PMOS-input circuits and a current-mode bandgap](current-sum.md) on the six original processes. The two releases gained 7,456 designs, 22,368 observations and 329,221 measured final values.
- Preserved prior measurement rows and the original eight transfer cells. Checked device curves, individual and reordered runs, waveform readings and temperature sweeps. Masked 42 disputed temperature coefficients. Only 42 of 4,176 new LDO observations passed the functionality checks.
- Retrained the shared model and compared [four training mixes on validation](icsprout55.md#frozen-validation). At 100 examples the selected recipe passed 13/40 for technology on the first seed and 12/40 on the second. It passed 10/40 for topology on both. The six-process test results remain the reference.

### Sampling and device-current attention

- Ran 26 further continuations at fixed size. [Frozen test passes](transfer-study.md#test-results) rose to 13 and 12 for unseen technology and 12 and 11 for unseen topology across two seeds. Median topology MAPE improved on one seed. Deployment and the joint control are unchanged.
- Tested causal attention, single-estimator TabPFN and a separate learned calibration model. Pooled fine-tuning passed 14/40 on both seeds and both studies.
- Verified [four candidate schematics](transfer-variants.md) and audited [sizing ranges](design-ranges.md). Reducing the weight of unusual designs produced no additional validation passes. Neither release changed.

### Original single-axis studies

- Kept the eight original test cells and [separated transfer studies](plan.md#transfer-studies). Audited 959,552 cross-technology, 1,052,408 cross-topology and 1,384,936 deployment training designs. Both releases are unchanged.
- Compared 33 continued fits. Increased category sampling, the frequency of 100-example contexts and exposure to requested metrics. The [frozen deployment model](transfer.md) reduced median test MAPE from 32.44% to 27.56% on the first seed. Frozen passes were 13/40 and 10/40 across seeds.
- Exported one [single-pass predictor](architecture.md#use-the-frozen-checkpoint). Evaluated pooled support fine-tuning separately with one model per budget across all eight cells.

## 2026-12-28

### Shared predictor for all challenge circuits

- Removed the circuit-specific hybrid, standalone schematic fits and individual output corrections. The [shared predictor rule](plan.md#shared-predictor) applies to every circuit and process.
- Rebuilt the [scorecard](performance/precision/scorecard.svg). At 100 examples the frozen model passed **10/40**, up from 5. Separate fine-tuning passed **14/40**, up from 9. Both releases and the retained neural scores are unchanged.
- Condensed the project guides and reports. Preserved commands, source credits and a link to the full [early discussion](original_plan.md).

### Accuracy and measurements

- Compared 15 more pretrained fits. [HSPICE rechecks](precision.md#how-repeatable-are-the-smallest-measurements) used 400 existing support designs and stayed outside training.
- Fixed [five metrics per circuit](critical.md#frozen-protocol). Recovered 121 OTA offsets and added 513,672 source errors, reaching 591 final outputs (`1d027d3`).
- Replaced rotating evaluation with [four challenge circuits](challenge.md) on ASAP7 and FreePDK3. Pretraining now covers all 7,073 other topologies and 905,104 designs (`6636d55`).

### Report cleanup and model terminology

- Retired four superseded reports, 34 CSV exports and 15 accompanying files (`4cd4c64`). The [previous snapshot](https://github.com/ShenShan123/Anakim/tree/b4f8e7922cb6050021f4e52b32630e83a71208fa/docs) preserves them.
- Explained [which measurements are visible](plan.md#in-context-regression).

## 2026-12-27

- Added paired coverage for [18 categories](paired-targets.md) and expanded training to [larger systems](systems.md). Excluded seven transmitter diagnostics from regression (`a04466c`, `e4d3e5c`).
- Compared [support selection](plan.md#support-selection), [sizing distances and metric permutations](architecture.md#joint-graph-attention) on historical splits (`8eae9b0`, `4a7f72e`).

## 2026-12-26

- Added [hierarchical systems](modules.md), four-size candidates and loaded array port measurements (`48f962b`, `76d61de`).
- Added 2,129 [SKY130 building blocks](blocks.md) and 3,244 [source-audited schematics](source-audit.md), including RF systems (`b342bf1`, `30c278f`).

## 2026-12-23 to 2026-12-25

- Published 187 physical targets across both collections. Recovered missing measurements, tracked retuned designs separately and corrected 70,095 regression values. See [measurement provenance](measurements.md) and commits `c50a319`, `0e7f6aa` and `03eabdb`.

## 2026-12-18 to 2026-12-21

- Defined the in-context regression objective, published the six-process pilot and expanded to the original Phase 1 and Phase 5 grids (`c828212`, `76cab0e`, `3fb508e`).
- Established initial transfer baselines and a 15-category performance benchmark (`8772946`, `b3ab228`).
