# Anakim changelog

[Plan](plan.md) · [Dataset](dataset.md) · [Model and results](architecture.md)

## 2026-12-31

- Confirmed 491 more cells and qualified 119 more topologies, including the [first transmitter](dataset.md#results-for-every-pairing). Added 706 designs while retaining earlier sizes. The [category table](dataset.md#circuit-categories-and-topologies) covers all 2,338,094 designs and 7,109 topologies.
- Recovered [26,081 missing values](dataset.md#measured-coverage) across 642 partial ports. Completed 272 designs and rechecked the historical masks. Preserved the [original releases](dataset.md#audited-releases), holdout IDs and published predictions.
- Unified the 42 categories and all eight transfer cells in [one catalog](dataset.md). Removed partition labels from ordinary samples. Use [design IDs](dataset.md#splits-and-holdouts) for the two transfer tests. Kept the source tables and frozen scores intact.
- Tuned all 41,444 [missing process pairs](dataset.md#seven-process-screen). Confirmed 27,044 of those cells. Of 3,989 topologies with seven working kits, 3,657 qualified. Preserved originals, failures and gaps.

- Kept the full training set after [12 matched fits](dataset.md#transfer-accuracy-of-the-variants). Removing 47,064 training designs lowered technology validation by one pass and tied topology validation. Both studies kept the original test panel.
- Audited [all 49,763 process pairs](dataset.md#seven-process-screen) and separated engineering trials from the frozen releases. Confirmed [417 of 462 originally measured cells](dataset.md#asap7-and-freepdk3-tuning) on ASAP7 and FreePDK3, including all eight test cells. The [cold supply sweep](dataset.md#cold-bandgap-headroom) ruled out a strict pass across the configured grid for the eight additional references on both target kits.
- Screened 270,308 legal settings with HSPICE. Of 7,109 topologies, [3,718 showed basic operation across all seven kits](dataset.md#results-for-every-pairing), including 92 with confirmed evidence. Kept failed and incomplete trials separate.
- Reviewed the [document and rule inventory](performance/guidance/review.csv) before editing. Added byte counts and change checks to the [project checker](../scripts/check_project.py), removed duplicate guidance and added [offline tests](../tests/test_process_screen.py).

## 2026-12-30

- Retrained the [shared predictor](architecture.md#frozen-results) from scratch on each expanded source roster. At 100 supports the same 13 technology and 11 topology comparisons passed. Packed variable-size training cells and reassigned final-budget tasks to cover all eligible designs without adding updates.
- Added 461,068 HSPICE training designs and raised the [category minimums](dataset.md#design-quality) by 20 percentage points to 30% full performance, 45% original functionality and 70% basic operation. All 42 categories passed. Kept the 591 numerical limits, previous measurements and evaluation partitions fixed.
- Doubled [bandgap coverage](dataset.md#additional-bandgap-references) to sixteen schematics. Measured the eight new circuits on seven processes and checked all 28,672 designs against independent temperature startups. Masked 79 disputed coefficients.
- Traced [6,273 variants](dataset.md#why-four-categories-have-so-many-variants) in four categories. Across 66 independent fits on the previous release, the extra SKY130 variants gave [mixed transfer results](dataset.md#transfer-accuracy-of-the-variants). Retained all the original measurements.
- Documented [process coverage](dataset.md#process-technologies), [all 42 circuit categories](dataset.md#circuit-categories-and-topologies) and [both transfer tests](dataset.md#cross-technology-and-cross-topology-tests). Added a [reproducible inventory](dataset/scales/topologies.csv) with sizes and design counts for all 7,101 topologies. Replaced five link-only pages with a [guide to the original netlist references](dataset.md#netlist-references).
- Consolidated release documentation in [dataset.md](dataset.md) and model reports in [architecture.md](architecture.md). Refreshed the [scale tables](dataset/scales/), grouped [simulation checks](dataset/checks/) and moved the [historical comparison inputs](performance/systems/prior/) beside their study. The [previous snapshot](https://github.com/ShenShan123/Anakim/tree/6fc266648b1e9f1e525492161a97b15f880c1ce6/docs) preserves the retired reports. Release rows, splits, weights and current scores are unchanged.
- Added [project checks](../scripts/check_project.py) and [study tests](../tests/test_study_contract.py). CPU replay reproduced all 960 GPU pass decisions. The [guidance experiment](../scripts/replay_guidance.py) retains its [scored inputs](performance/guidance/).
- Added 7,011 switch designs and then 201,797 ICsprout55 designs. All 42 categories now meet the three [design quality thresholds](dataset.md#design-quality). Independent frozen fits passed 13/40 technology and 11/40 topology comparisons after the expansion.

## 2026-12-29

- Separated technology, topology, joint and deployment populations. Switched both transfer studies to independent initialization with a shared recipe.
- Added ICsprout55 across all 42 categories, repaired regulators and bandgaps, and measured 39,696 training designs at intermediate widths. Preserved existing evaluation assignments.

## 2026-12-26 to 2026-12-28

- Added hierarchical systems, SKY130 blocks, imported circuits and paired target measurements. Excluded transmitter tank probes from regression.
- Fixed the eight target cells and five metrics per circuit. Adopted a shared scalar predictor and removed circuit-specific corrections.

## 2026-12-18 to 2026-12-25

- Defined in-context regression, released the six-process pilot and built Phase 1 and Phase 5. Added physical measurements, tracked retuned designs separately and verified corrected readings.
