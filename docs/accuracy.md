# Reaching 10% MAPE and 0.9 R² on unseen circuits

This report uses the 202-topology roster and code at `8eae9b0`. The [expanded holdout](paired-targets.md) preserves those queries and adds 18 categories. See the [original ensemble](geometry.md), [expanded source folds](systems.md) and [current challenge](challenge.md) for subsequent experiments.

**Use the 24.42M graph model and test kernel herding for choosing the support designs.** On the 21 fixed topologies with enough simulations for every budget, this combination first met both test medians at 20 designs per topology and process. Each predictive kit separately met both test medians at 50. The broader rotating test still missed the MAPE goal at 100. FreePDK3, op-amps, OTAs and LDOs deserve the next experiments.

[Test and validation curves](performance/accuracy-curves.csv) · [Selected support results](performance/accuracy-herding.csv) · [Fit records](performance/accuracy-fits.csv) · [Previous study](paired-scaling.md) · [Reproduction](#reproduction)

## What counts as success

The goal is **MAPE ≤ 10% and R² ≥ 0.9** for a named physical metric on an unseen topology and process. This report follows the [existing scoring rules](paired-scaling.md#reading-physical-errors). A triple is one topology, one PDK and one metric. Each triple pools eligible query observations across PVTs. Score design spreads once. Compute MAE in physical units, MAPE on all nonzero measurements without clipping, and R² against the query mean. Keep negative R² and leave constant or singleton R² undefined. Keep finite measurements from nonfunctional circuits.

The two reported medians follow the project convention and can describe different triples. **Passing both** counts triples meeting both inequalities among those where both are defined. For random support, average each triple's scores over draws 17, 29 and 43 before thresholding. Also count triples that passed on every draw. Zero support runs once. Kernel herding is deterministic. There is no averaging of predictions across draws or extra simulation budget available to a single prediction.

The [paired holdouts](paired-scaling.md#two-joint-holdouts) overlap. Each excludes the target topology cluster across all processes and both predictive target kits across all topologies. A fixed fit uses 63 source schematics and 677,088 training designs. The rotating evaluation combines predictions from three independent fits with 42 source schematics each. Its queries cover every eligible topology once. Only target train designs can enter support. No target weight updates were made.

## How much support helps

The 24,415,032-parameter graph model uses width 768, four Transformer blocks, one shared readout, physical sizing and device inputs, and [support-scaled asinh](paired-scaling.md#normalization). These test curves hold the roster constant at the topologies eligible for 100 support designs. The fixed comparison has 9,504 query designs in 17 clusters, the rotating comparison has 33,024 in 68 clusters. The fourth column counts the triples passing both tests with kernel herding.

| Population | Support per cell | Random median MAPE / R² | Kernel herding passing both | Kernel herding median MAPE / R² |
|---|---:|---:|---:|---:|
| Fixed 21 | 0 | 81.29% / −0.083 | 1 / 530 | 81.29% / −0.083 |
| | 5 | 23.30% / 0.736 | 118 / 530 | 19.86% / 0.821 |
| | 10 | 14.32% / 0.903 | 191 / 530 | 11.19% / 0.936 |
| | 20 | 10.84% / 0.945 | 234 / 530 | **8.78% / 0.959** |
| | 50 | 8.48% / 0.966 | 270 / 530 | **7.58% / 0.974** |
| | 100 | 7.33% / 0.975 | 285 / 530 | **6.81% / 0.978** |
| Rotating 84 | 0 | 103.05% / −0.302 | 7 / 2,244 | 103.05% / −0.302 |
| | 5 | 34.70% / 0.605 | 333 / 2,244 | 28.69% / 0.723 |
| | 10 | 23.83% / 0.806 | 606 / 2,244 | 18.56% / 0.879 |
| | 20 | 18.00% / 0.880 | 723 / 2,244 | 15.43% / 0.917 |
| | 50 | 14.36% / 0.924 | 814 / 2,244 | 13.39% / 0.938 |
| | 100 | 13.32% / 0.941 | 850 / 2,244 | **12.66% / 0.946** |

![Test medians and fraction passing both thresholds at fixed topology coverage, by predictive process and support policy](performance/accuracy.svg)

**Process differences matter.** With kernel herding, fixed-21 test MAPE at 20 designs was 7.85% on ASAP7 and 10.51% on FreePDK3. At 50, the values were 6.41% and 8.88% with R² of 0.981 and 0.965. FreePDK3 validation MAPE was still 10.13% at 50. For a budget selected by requiring both kits to clear both medians on validation, use **100** on this roster. This is 300 PVT observations per cell, 4,200 designs and 12,600 observations across 42 cells. The smallest passing budget between measured points is unknown.

| Rotating 84 with 100 designs per cell | Validation median MAPE / R² | Test median MAPE / R² | Test passing both |
|---|---:|---:|---:|
| ASAP7 | 9.05% / 0.964 | 9.86% / 0.961 | 477 / 1,122 |
| FreePDK3 | 16.20% / 0.929 | 15.34% / 0.932 | 373 / 1,122 |
| Combined | 12.10% / 0.950 | 12.66% / 0.946 | 850 / 2,244 |

Only **324 of 1,122 topology–metric pairs** passed both thresholds on **both kits**. One topology, `string_tree_6b`, passed every metric on both. At this budget 478 triples passed only R², 165 passed only MAPE and 751 failed both. The three random draws produced test median MAPEs of 12.97%, 13.50% and 13.13% individually. Of the 820 triples passing on draw-averaged scores, 766 passed on all three draws.

### Why the full population is harder

The [eligible results](performance/accuracy-herding.csv) below use every topology that supports each budget. The last two columns estimate the extra **support alone** needed to offer that budget to all 202 on both kits, using the frozen train counts in [Phase 1](../data/releases/phase1/cells.csv) and [Phase 5](../data/releases/phase5/cells.csv). Sum max(0, K − train) across cells and multiply by three for PVT rows. This assumes enough legal distinct new designs and excludes retries and additional independent queries. No new simulations were run.

| K | Rotating topologies | Test designs | Median MAPE / R² | Passing both | Extra designs | Extra PVT rows |
|---:|---:|---:|---:|---:|---:|---:|
| 5 | 202 | 33,676 | 38.29% / 0.142 | 484 / 6,426 | 0 | 0 |
| 10 | 129 | 33,384 | 36.16% / 0.540 | 645 / 3,875 | 292 | 876 |
| 20 | 121 | 33,320 | 33.55% / 0.647 | 730 / 3,627 | 1,816 | 5,448 |
| 50 | 84 | 33,024 | 13.39% / 0.938 | 814 / 2,244 | 8,600 | 25,800 |
| 100 | 84 | 33,024 | 12.66% / 0.946 | 850 / 2,244 | 20,400 | 61,200 |

Two effects explain why simply reading down this table overstates the benefit of support.

1. The 118 topologies lost by K = 50 have only 8, 16 or 24 train designs per kit and two or four test designs. In the original [7.09M ten-example result](performance.md#matched-models-on-677088-source-designs), 34 imported op-amps from one `compensated` cluster supply 1,428 of the 2,300 registered triples but only 272 of the 9,864 test designs. With the new 24.42M model and herding, only 1 of their 1,293 defined triples passes at ten examples. Taking more PVT measurements of four geometries cannot establish precise performance across sizes.
2. The [training loader](../src/anakim/dataset/asap7.py) needs 100 support plus 32 queries per source cell. The fixed 63 schematics cover 19 of the 24 target categories and at most 21 of the [24 output slots](../src/anakim/dataset/performance.py). No fixed source category directly trains slots 22–24. Across both kits, 184 registered five-example triples use these slots in `gainbank`, `powergate`, `currentdac` and `sensorhub`. The fifth unseen category is `chargepump`. Increasing Transformer width leaves this gap intact.

## Where the errors come from

At 100 designs with herding, the rotating test includes 1,309,089 measured values, 56,463 missing values and 1,299,815 nonzero MAPE denominators. **Pooled MAPE is 2.88 × 10²²%.** Two ASAP7 `shunt_trim` triples, `ref_v` and `ref_span_v`, contribute over 99.99% of the total absolute percentage error. The [original report](paired-scaling.md#reading-physical-errors) documents a nonzero span near 10⁻²⁶ V. Retain such values. The median describes a typical triple. It cannot certify a 10% mean across all observations.

The errors extend beyond small denominators. With herding the rotating test gives **6/240** simultaneous passes for OTAs, **17/252** for op-amps and **26/228** for LDOs. Their median R² values are 0.780, 0.745 and 0.746. Together these classes contribute 671 of 1,394 failures. On FreePDK3 alone, none of the 126 op-amp triples passes. In comparison, 147 of 156 resistor-DAC triples pass. See [named physical results](performance/accuracy-herding-metrics.csv.gz) and the [measurement definitions](measurements.md#multi-metric-performance-targets).

| Rotating test at K = 100 | Kit | MAE | Worst-PVT MAE | MAPE | R² |
|---|---|---:|---:|---:|---:|
| Cascode reference voltage | FreePDK3 | 5.55 mV | 5.82 mV | 0.97% | 0.998 |
| Four-stage rising delay | ASAP7 | 76.49 ps | 79.19 ps | 5.71% | 0.996 |
| Nested Miller gain | ASAP7 | 15.75 dB | 22.85 dB | 77.82% | 0.708 |
| NMOS pass load regulation | FreePDK3 | 30.37 mV | 43.78 mV | 105.59% | 0.178 |

## Capacity and training duration

All fits use seed 20261221. At 9,600 updates, the new widths share the exact ordered circuit episodes and schedule within each fold. The [fit records](performance/accuracy-fits.csv) include the episode digests. We chose width 768 on fixed validation before running that width across the rotating folds. It led both medians and joint counts at 20, 50 and 100 support designs among the three equal-update fits. We also ran one longer fixed fit from scratch, with a new episode plan and the schedule stretched to 38,400 updates.

| Parameters | Updates | Fixed 21 at 100, validation MAPE / R² | Test MAPE / R² | Test passing both | Test passing every draw |
|---|---:|---:|---:|---:|---:|
| 7,088,156 | 9,600 | 8.91% / 0.957 | 8.72% / 0.966 | 243 | 230 |
| 24,415,032 | 9,600 | 7.52% / 0.972 | 7.33% / 0.975 | 275 | 257 |
| 97,186,872 | 9,600 | 8.27% / 0.966 | 8.03% / 0.972 | 258 | 248 |
| 24,415,032 | 38,400 | 7.13% / 0.976 | 6.71% / 0.980 | 271 | 259 |

With **random** support, training longer improved the 20-example test medians from 10.84% / 0.945 to 9.44% / 0.957, though FreePDK3 MAPE remained 10.12% and the combined validation MAPE was 10.65%. The long run and the 97.19M run have similar estimated arithmetic costs (8.67 and 8.53 PFLOP). These estimates count projections, attention and backpropagation using the [benchmark convention](../src/anakim/training/joint.py) with 109 global features and 82 device groups. They omit optimizer and memory costs. Wall times reflect shared GPU use. The experiment leaves the optimal training duration of the largest model open.

On the rotating 84 at K = 100, moving from 7.09M to 24.42M raised the random-support joint pass rate from 33.51% to 36.54%. The paired change is **+3.03 percentage points**, with a [95% cluster bootstrap interval](performance/accuracy-intervals.csv) of +1.54 to +4.79. Resample 68 topology clusters 5,000 times, retaining both kits, both widths and all metrics within each cluster. This measures sensitivity to the cluster mix. It excludes training-seed and new-process uncertainty.

## Support selection and local baselines

The [selection code](../src/anakim/evaluation/support.py) uses the candidate train designs' varying sizing coordinates only, standardized on that pool. It sees no query coordinates, target labels or validity flags. Each selected design supplies all three PVTs. Prefixes are nested and never repeat a design.

- [Greedy input sampling](https://arxiv.org/pdf/1808.04245#page=3) starts at the candidate nearest the centroid, then takes the design farthest from its nearest selected neighbor.
- [Kernel herding](https://arxiv.org/pdf/1203.3472#page=3) balances representativeness and diversity. For the next index j starting at one, maximize j times the candidate's mean similarity to the entire train pool minus its summed similarity to the preceding selections. Use exp(−squared distance / (2d)), with d varying coordinates. This is a finite-pool adaptation without replacement.

We selected herding on fixed validation. The [control table](performance/accuracy-support.csv) compares medians on the common fully scored triples at each budget. All methods within a row group use the same prefix and identical validation designs. The local [TabPFN v2](https://www.nature.com/articles/s41586-024-08328-6) and Matérn GP fit each output separately, using all three conditions. TabPFN was run on draw 17 only. The support mean is PVT-specific. Gaps in local coverage reduce the common set. The main neural results above include all measured values.

| Fixed validation method | 10 designs, 523 triples | 20 designs, 527 triples | 50 designs, 527 triples | 100 designs, 528 triples |
|---|---:|---:|---:|---:|
| Random 17, support mean | 123.97% / −0.017 | 141.64% / −0.005 | 148.93% / −0.005 | 154.43% / −0.002 |
| Random 17, GP | 54.51% / 0.502 | 35.58% / 0.700 | 15.45% / 0.864 | 9.38% / 0.934 |
| Random 17, local TabPFN | 32.78% / 0.658 | 16.58% / 0.820 | 7.82% / 0.944 | 7.11% / 0.960 |
| Random 17, graph | 14.22% / 0.910 | 10.99% / 0.943 | 8.15% / 0.966 | 7.35% / 0.974 |
| Greedy, graph | 16.70% / 0.877 | 11.94% / 0.938 | 7.59% / 0.969 | 7.33% / 0.975 |
| Herding, graph | 11.77% / 0.924 | 9.48% / 0.956 | 7.47% / 0.971 | 7.04% / 0.975 |

The graph model led local TabPFN at ten and twenty supports on both medians. TabPFN had lower median MAPE on random support at 50 and 100, while the graph model retained higher median R². At 100, the greedy GP attained 6.55% / 0.964 and passed 251 common triples, versus 271 for the greedy graph. Keep these controls in the next round. TabPFN emitted inverse-transform overflow warnings. Its scored and measured counts agree at every budget. [Control measurements](performance/accuracy-support-metrics.csv.gz) · [Fitting and prediction costs](performance/accuracy-support.json)

## What prior work establishes

| Evidence | Implication for Anakim |
|---|---|
| [FALCON, NeurIPS 2025, §5](https://arxiv.org/pdf/2505.21923#page=8) reports 9.09% sample-level mean relative error and average R² of 0.972 on 19 represented topologies. On the excluded RVCO it reports 30.4% relative error before and 0.9% after updating the output head on about 30,000 instances. | The headline pair of numbers is attainable under a different distribution and aggregation. Keep adaptation costs explicit. |
| [ZeroSim, Tables III–V](https://arxiv.org/pdf/2511.07658#page=7) reports 9.0% in-distribution and 14.3% unseen-topology MAPE for SKY130 amplifiers. Device-masked parameter injection and metric queries improved their transfer ablations. | Test richer topology–sizing interactions. Single-PDK results leave joint process transfer open. |
| [ACCFormer, IJCAI 2026, §4](https://ijcai.org/proceedings/2026/0720.pdf#page=5) uses two circuit types and retains 1,000 target-process samples per topology. Target DC-gain R² is 0.9889 for the five-transistor OTA and 0.8197 for the two-stage op-amp. Its loss averages MAE and MSE. | A metric can transfer well on one circuit and fail on another. Test metric-conditioned attention and keep reporting each topology. |
| [Hakhamaneshi et al., §§IV–V](https://arxiv.org/pdf/2203.15913#page=6) transfer DC-voltage pretraining to gain and resistance with fine-tuning. [Device lookup tables](https://www.mdpi.com/2079-9292/12/13/2780) sample multiple bias axes. | Investigate source-only operating-point supervision and independent device curves. Never require a simulated operating point for a query. |
| [TabDPT, NeurIPS 2025](https://proceedings.neurips.cc/paper_files/paper/2025/hash/fc0e3f908a2116ba529ad0a1530a3675-Abstract-Conference.html) scales model and data together and studies retrieval in training and inference. | Test matched context selection in pretraining. Its fitted exponents cannot forecast analog transfer from just 63 source schematics. |

None of these comparisons establishes the joint target on unseen topology clusters and unseen PDKs with 10–100 examples and frozen weights.

## Next experiments

Keep the 24.42M, 9,600-update model as the control. The following are proposals, with no assumed accuracy gain.

1. **Train for both errors.** The [current loss](../src/anakim/training/transfer.py) is smooth L1 on support-standardized transformed residuals. [MAPE weights absolute error by inverse target magnitude](https://arxiv.org/abs/1605.02541), which would give the tiny reference spans enormous influence. In source episodes, retain the existing loss and separately test two auxiliary terms on decoded physical predictions. For error e, test mean |e| / max(|y|, τ) and mean (e / s)², then their combination. Use a positive metric-specific τ from verified numerical resolution or a source-train-only calibration and s = max(support standard deviation, τ), falling back to a source scale when support is insufficient. Give each valid metric and task equal weight. Start with weights 0.1 for each added term. Select on validation, check gradient and overflow behavior, and keep the **reported** MAPE exact. The squared term targets large errors. On any fixed nonconstant query set R² ≥ 0.9 requires RMSE ≤ 0.3163 times the population standard deviation of the measurements.
2. **Give each output physical meaning and source supervision.** The [graph encoder](../src/anakim/models/circuit.py) passes device types to nets, adds sizing and LUT features to returning messages, then pools all devices. Test a second terminal-aware pass carrying sizes and curves before pooling. Separately replace ordinal-only output conditioning with metric queries encoding quantity, unit, bench, sign constraints and nominal-only status. Use the same Transformer and a single shared linear map. Revalidate the [graph compression](../src/anakim/dataset/encoding.py) against dense messages and gradients because neighborhoods identical before sizing can differ afterwards.
3. **Expand independent source coverage.** Sample shorter episodes where K + Q fits the source train pool, for example 5 + 3 for eight designs and 10 + 14 for 24. Apply cluster, source-rights and PDK exclusions first. A held-out family such as `compensated` stays excluded even on SKY130. Add genuinely different amplifier, OTA and LDO families and test the benefit separately from increasing designs per family. Train with both random and herded support episodes. Extra target support cannot replace independent validation and query geometries.
4. **Measure process sensitivity.** Each [current device curve](../data/releases/phase1/device_curves.csv) has five gate biases at one drain bias, one body bias and one channel length per kit. Pilot three drain biases at the same five gate biases, model, width and condition, checking legal ranges first. This would require 4,320 device points across the six kits, 2,880 additional points if the existing 1,440 can be reused. Test drain conductance, transconductance and independently characterized capacitances as separate additions. Keep all characterization costs separate from target designs.

For each change, hold queries, budgets, source episodes and compute comparable. Repeat the best validation candidates with multiple training seeds. Use the rotating 84 at K = 20 and 100 for development, tracking the worse kit, simultaneous passes and worst-PVT errors. Keep the 202-topology K = 5 comparison visible. Before increasing model size again, require improved validation coverage of both thresholds and check that physical errors did not regress on the hard categories. Reserve new independent clusters and queries for confirmation. Add a real-PDK transfer study with its family independently excluded. The current results cover predictive kits only and use three coupled operating conditions at nominal VDD.

## Reproduction

The ten [fits](performance/accuracy-fits.csv) used one shared RTX 4090, Python 3.10, PyTorch 2.6.0+cu124, NumPy 2.2.6, SciPy 1.15.3 and pandas 2.2.3. Controls and reporting used pandas 2.3.3, scikit-learn 1.6.1 and TabPFN 2.2.1. Fit time summed to 1,406.3 seconds and paired evaluation to 119.0 seconds. Jobs overlapped. The [local comparison](performance/accuracy-support.json) includes 2,118 TabPFN fits. The trainer saw no empty tasks. All 16,680 paired, 504 control and 2,532 [herding checks](performance/accuracy-herding-checks.json) passed both hidden-value and hidden-mask perturbations. The graph models reuse the two [pinned datasets](dataset.md), the same 1,440 device points and no additional pilot runs.

Use the [training dependencies](../pyproject.toml) and the checksum-pinned local v2 checkpoint. Run at the repository root, using fresh run IDs on another machine. The commands use the default seed, 24 tasks per update, 32 queries per task and a peak learning rate of 0.0002. The tier numbers 12, 41 and 165 select graph widths 412, 768 and 1,536. All have four Transformer blocks. Preserve the older `paired27` directory.

```sh
export TABPFN_DISABLE_TELEMETRY=1 OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1
python3 -m unittest discover -s tests
run_accuracy_fit() {
    python3 scripts/paired_performance.py --device cuda:0 --methods graph --modes asinh --draws 17 29 43 "$@"
}
run_accuracy_fit --run-id accuracy-fixed --depths 12 41 165 --folds -1
run_accuracy_fit --run-id accuracy-rotating --depths 12 41 --folds 0 1 2
run_accuracy_fit --run-id accuracy-duration --depths 41 --folds -1 --steps 38400

r="${ANAKIM_WORKDIR:-$PWD}/runs/experiments"
fixed="$r/accuracy-fixed/graph-asinh-d41-n0-f-1-s9600-b24-20261221"
python3 scripts/validate_support.py --fit "$fixed" --device cuda:0 --out "$r/accuracy-support" \
    --tabpfn-checkpoint "$HOME/.cache/tabpfn/tabpfn-v2-regressor.ckpt"
python3 scripts/validate_support.py --herding --device cuda:0 --out "$r/accuracy-herding" \
    --fit "$fixed" "$r"/accuracy-rotating/graph-asinh-d41-n0-f[012]-s9600-b24-20261221
python3 scripts/report_accuracy.py --out docs/performance --support "$r/accuracy-support" \
    --herding "$r/accuracy-herding" --runs "$r/accuracy-fixed" "$r/accuracy-rotating" "$r/accuracy-duration"
```

In the [random-support metrics](performance/accuracy-metrics.csv.gz) and [herding metrics](performance/accuracy-herding-metrics.csv.gz), filter by population, parameters, steps, split and support before counting triples. `common100` holds the 100-eligible roster fixed across budgets. In the [category summary](performance/accuracy-categories.csv) and curves, choose `cohort=eligible` to restore every available topology at a given K. `joint_n` counts triples with both scores defined. `passed` and `passed_all_draws` distinguish the draw average and repeatability. The original [MAE scaling study](performance.md) remains separate.

This check reproduces the simultaneous count on both kits from the portable table.

```python
import pandas as pd

scores = pd.read_csv("docs/performance/accuracy-herding-metrics.csv.gz")
test = scores.query("population == 'rotating' and split == 'test' and support == 100")
passed = test.mape.le(10) & test.r2.ge(0.9)
pairs = test.assign(passed=passed).pivot(index=["topology", "metric"], columns="pdk", values="passed")
assert pairs.shape == (1122, 2) and pairs.notna().all().all()
assert passed.sum() == 850 and pairs.all(axis=1).sum() == 324
```
