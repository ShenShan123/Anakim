# Accuracy across all 40 critical comparisons

**The 40/40 target remains open.** At 100 examples per topology and process, frozen in-context prediction passed **10/40**, up from 5. Separate fine-tuning passed **14/40**, up from 9. The [circuit-specific hybrid](physical.md#how-the-hybrid-chooses-a-predictor) passed **23/40**. The [exploratory follow-up](#follow-up-experiments) reached **25/40** with local models of op-amp power and bandgap voltage. Each success requires MAPE ≤ 10% and R² ≥ 0.9 on the same output. Eight of the remaining fifteen misses are op-amp metrics.

[Scorecard including follow-up](performance/precision/extra/scorecard.svg) · [All original errors](performance/precision/metrics.csv.gz) · [First passing budgets](performance/precision/budgets.csv) · [Validation experiments](#validation-experiments) · [Simulator audit](#how-repeatable-are-the-smallest-measurements) · [Reproduction](#reproduction)

## Test results

The first seed uses the models and routing fixed on validation. The [curves](performance/precision/curves.csv) include the repeat seed, separate results by process, pooled error and raw coverage. The [category results](performance/precision/categories.csv) disaggregate by circuit. Each cell below gives **joint passes / median MAPE / median R²**.

| Examples per cell | Frozen graph | Fine-tuned graph | Hybrid with circuit fits |
|---:|---:|---:|---:|
| 0 | 0 / 315.50% / −0.273 | 0 / 264.33% / −0.283 | 0 / 264.33% / −0.283 |
| 5 | 0 / 101.95% / 0.196 | 1 / 120.40% / 0.211 | 8 / 54.34% / 0.433 |
| 10 | 2 / 73.82% / 0.551 | 1 / 77.14% / 0.528 | 9 / 25.98% / 0.730 |
| 20 | 4 / 55.11% / 0.701 | 3 / 40.37% / 0.743 | 11 / 22.81% / 0.889 |
| 50 | 7 / 39.21% / 0.810 | 10 / 26.79% / 0.881 | 19 / 9.90% / 0.964 |
| 100 | **10** / 41.12% / 0.845 | **14** / 13.94% / 0.945 | **23** / 5.65% / 0.985 |

![All 40 comparisons on the frozen, tuned, circuit-specific and hybrid models at 100 designs](performance/precision/scorecard.svg)

- **Frozen.** On both seeds, bandgap power passed on both processes from K = 10. OTA power passed on both at K = 100 and at K = 50 on the repeat. At K = 100 the previous five successes were retained and five were added. Relative MAE fell from 0.242 to 0.189. MAE improved on 36 comparisons, MAPE on 26 and R² on 33. First-seed median MAPE nevertheless rose from 39.94% to 41.12% and also rose between K = 50 and 100. The second seed reached 36.46% and 0.856.
- **Fine-tuned.** At K = 100, the same nine successes as before and five more passed. OTA transconductance, GBW and power, bandgap power and LDO line regulation passed on both processes. MAE improved on 39 comparisons, MAPE on 35 and R² on 38. The repeat reached 14.89% and 0.942. Five-example median MAPE worsened from 112.32% to 120.40%.
- **Hybrid.** At K = 100 the validation count was 26. The test count was 23, including nine pairs on both kits. The gains over fine-tuning came from the OTA and bandgap. Both neural seeds passed the same 23 comparisons. The circuit fits use the same data on each repeat, so the two hybrid results share those predictions. At K = 50 both medians met the thresholds but 21 individual comparisons failed.
- **Baselines.** The [matched local comparison](performance/precision/controls.csv) reuses the [prior estimates](critical.md#test-results) on identical IDs and measurement masks. At K = 100 the support mean passed zero, trees two, the original Gaussian process three and TabPFN v2 four. The new anisotropic kernel passed 12, with median MAPE 38.19% and median R² 0.913. The [schematic-specific models](physical.md) alone passed 23, with 5.36% and 0.977. These methods fit the target circuit separately. All comparisons use the full panel at K ≥ 10.

### Absolute and percentage error

| First circuit output, K = 100 | Frozen MAE, ASAP7 / FreePDK3 | Fine-tuned MAE | Hybrid MAE |
|---|---:|---:|---:|
| OTA transconductance, µS | 3.570 / 1.272 | 1.392 / 1.027 | 1.343 / 0.284 |
| Op-amp step gain, V/V | 0.189 / 0.059 | 0.178 / 0.054 | 0.178 / 0.054 |
| Bandgap reference, mV | 66.38 / 77.48 | 29.98 / 20.30 | 0.235 / 0.411 |
| LDO load regulation, mV | 24.53 / 15.74 | 18.37 / 9.93 | 18.37 / 9.93 |

Unclipped pooled test MAPE at 100 examples was **5.70 × 10²²%** frozen, **1.87 × 10¹⁵%** after fine-tuning and **37,113%** with the original hybrid. A small absolute error can dwarf the smallest recorded nonzero values. The hybrid's ASAP7 step gain alone contributes 34,727 percentage points. The smallest nonzero FreePDK3 reference magnitude was 6.09 × 10⁻¹⁰ V. Its circuit fit missed the percentage target despite 0.411 mV MAE and R² of 0.999969.

**A concrete limit for nonnegative predictors.** On the released ASAP7 reference test panel, 96 of 768 nonzero readings are negative. Predicting any nonnegative voltage incurs a relative error of at least one on each. This gives a **12.50% lower bound on MAPE** for that class of predictors even with perfect predictions on all other examples. Of 936 measured voltages, 168 are exact zeros and 113 nonzero magnitudes are below 10⁻²⁰ V, all at −40 °C. The physical estimator achieved 14.92% MAPE and 0.999993 R². A signed estimator can, in principle, improve upon this bound. The result is specific to the released labels and the nonnegative output constraint.

## Decision rule and measurement budget

The objective is **40 of 40**, requiring MAPE ≤ 10% and R² ≥ 0.9 together on each of the [five outputs per circuit](critical.md#frozen-protocol) on both predictive kits. One K for the entire panel must be at most 100. The [same 3,696 test and 1,848 validation designs](performance/challenge/queries.json), ordered support prefixes, 905,104 source designs, 591 final training outputs and two release manifests remain fixed. No additional characterization enters the predictor. We reuse the 1,440 independent device samples and all 42 source categories. At K = 100, the eight target cells cost 800 distinct support designs or 2,400 PVT observations. No evaluation query was simulated during this work.

Keep both test processes and each target cluster out of pretraining. Supply the five named outcomes on supports only. Retain every valid outcome from nonfunctional designs. Include zeros in MAE and R² and exclude only exact zeros from MAPE. Keep undefined crossings masked and evaluate the bandgap temperature coefficient once per design. The 40 comparisons use 51,498 measured test values, with 2,694 gaps. Each of 50,594 nonzero values enters pooled MAPE. The use of a familiar challenge panel limits conclusions about fresh topologies.

**Selection.** On the 20261221 validation fits at K = 100, maximize joint passes. Break ties with the number of circuit–metric pairs passing on both kits, then the geometric mean over *all* 40 of max(1, MAPE / 10, (1 − R²) / 0.1), with MAPE in percent. Break remaining ties by relative MAE and candidate name. A candidate must have a repeat checkpoint and match or improve its previous method's K = 100 validation median MAPE, median R², relative MAE and pass count. Use the same rule for frozen and adapted neural candidates independently. Reserve 20261222 for replication. Apply the selected recipes at every support budget. The earlier [five-output report](critical.md#model-selection) used medians within cells and ranked all budgets together.

Use the [validation records](performance/precision/ranking.csv) to inspect changes individually. The [selection](performance/precision/selection.json) fixes the inference choices before test. The [training evidence](performance/precision/fits.csv) pins checkpoints, coverage and order. All error tables retain physical units and masks. Reference error is PVT-specific MAE of the five-example mean for K = 0 or 5 and the ten-example mean thereafter. The zero-shot predictor receives no measured example. At K = 0 and 5 this ratio covers 39 comparisons, then 40.

## Metric-separable graph Transformer

[The model](../src/anakim/models/metric.py) shares the device–net GNN, design projection, four width-336 Transformer blocks and scalar readout across all source categories. The base model contains 4,776,209 parameters. It uses the [original training deck](challenge.md#training), AdamW with a peak learning rate of 0.0004 and the [pooled objective](critical.md#target-transforms-and-training-losses). At zero support the Transformer sees each design independently. Before the scalar readout, add a learned embedding for each output slot and apply SiLU. All measured outputs receive supervision.

For K > 0, draw two slots uniformly without replacement among those with a finite support value. Each slot defines a separate scalar prediction task, reusing the same designs and graph encoding. The choice uses no query labels. If both slots have no usable query target, the task contributes no loss. The pilot with seed 20261221 skipped two of 230,400 tasks. The 38,400-update fit skipped none. At evaluation, gather the five fixed slots by category, predict each with the same weights and return them in their original positions. Use the zero-shot branch for a slot with no observed example at that PVT.

Let z be the support-standardized transformed response and x the standardized sizing vector, with tied coordinates suppressed. For the geometry features limit each x to ±5 and center x² on support to give q. Calculate a = mean(z x) and b = mean(z q) across valid examples. The row projection uses x, q, a x and b q. Each coordinate's second distance weight is proportional to 0.08 + a² + 0.25 b², normalized over the varying coordinates. One attention head is unrestricted, one uses −2 times ordinary mean squared standardized distance and the other two use −2 and −8 times the weighted sum of squared distances. Keep query-to-query attention masked and self penalties zero. Query tokens also include [local support statistics and linear attention](critical.md#graph-transformer-variants) computed for this output.

Support tokens encode z, its magnitude, asinh and sign of the transformed target, validity and a support bit. Add the physical design projection and 0.15 times the slot embedding. Mask their sum on half the supported training tasks. Decode predicted deviations with the support mean, scale and physical units of that metric. Both model branches share the same Transformer and linear readout.

The ratio ablation changes geometry alone. Use log size ratios for input and mirror versus tail, drive versus sink, sink versus tail, and branch versus bias. Where the relevant quantities exist, replace the log compensation coordinate by its difference with log tail size and add log bias size to log bias resistance. Retain the unmodified inputs in the physical design path. The kernel ablation uses a masked Matérn-5/2 predictor on standardized support labels. Combine ordinary and weighted squared distances in a 1:3 ratio, with length scale 1.5 and ridge 0.001. Use at most min(2K, 32) conjugate-gradient iterations. The scalar estimate enters the query token and is added to the predicted residual. The correction is a local solve with frozen neural weights. Test it separately from the direct metric predictor and in combination with ratio features.

The homogeneous variant applies the same four-class geometry rules on source and target. Its physical projection and all graph bindings see the original sizing. For the relative geometry, take input/tail and mirror/tail in the OTA, op-amp and LDO. Suppress absolute tail size in the OTA. In the op-amp, replace drive, tail and compensation by their ratios to sink, omitting the raw sink coordinate. In the LDO use compensation over input size. In the bandgap add log bias size to log bias resistance and suppress the raw bias size. The other source classes retain their original coordinates.

Let t, s, b, r and c be the exponentials of the original tail, sink, bias, branch and compensation coordinates. Set w to t for OTA gm, GBW and power, to t / c for op-amp GBW, to t + 3s for op-amp power and to b + 2r for bandgap power. Other outputs use one. Divide w by its geometric mean on the K support inputs at the same PVT. For the usual transformed label a, model asinh(sinh(a)/w), restoring asinh(w sinh(prediction)) before loss or inverse normalization. No query measurement enters the scaling. This tests approximate device-size homogeneity with the original physical objective.


## Validation experiments

We trained ten scalar models and two longer joint models. The [direct predictions](performance/precision/pretraining.csv.gz) cover all six budgets on 14 checkpoints, including two previous joint controls. Each 38,400-update fit sees the same 905,104 source designs as a 9,600-update fit. The longer fit repeats long tasks more often and keeps the 965 short updates. This tests training time at fixed coverage. The scalar model is smaller than the joint reference, so these comparisons mix architecture, capacity and optimizer settings.

The [inference sweep](performance/precision/validation.csv.gz) has 10,120 per-output rows at K = 100. We ran 124 frozen settings and measured 129 fine-tuning checkpoints. Eight checkpoints recur in longer trajectories, leaving 245 distinct combinations of checkpoint and inference settings. Training and inference pilots used validation only. The table shows the first seed. Counts in the pairs column require both kits to pass for the same metric. MAPE and R² here are medians across all 40 comparisons.

| Frozen model or change | Passes / 40 | Pairs / 20 | MAPE | R² | Relative MAE |
|---|---:|---:|---:|---:|---:|
| Joint, 9,600 updates, direct | 5 | 1 | 40.89% | 0.801 | 0.273 |
| Joint, 38,400 updates, direct | 6 | 1 | 30.17% | 0.805 | 0.222 |
| Scalar, 9,600 updates, profile scale | 5 | 1 | 34.64% | 0.784 | 0.243 |
| Scalar, minimum scale | 5 | 1 | 29.25% | 0.779 | 0.249 |
| Scalar, signed scale | 5 | 1 | 29.32% | 0.828 | 0.230 |
| Signed scale with ratio features | 6 | 1 | 29.94% | 0.825 | 0.238 |
| Signed scale with kernel residual | 6 | 1 | 30.49% | 0.822 | 0.244 |
| Signed scale with both | 6 | 1 | 38.98% | 0.809 | 0.254 |
| Signed scale with homogeneous features | 5 | 1 | 27.33% | 0.848 | 0.225 |
| Signed scale, 38,400 updates, direct | 7 | 1 | 37.40% | 0.850 | 0.207 |
| Add sizing-only pass | **10** | **2** | **30.29%** | **0.864** | **0.188** |
| Add nearest 20 to direct only | 9 | 2 | 38.38% | 0.841 | 0.199 |
| Combine sizing and nearest 20 | 9 | 2 | 32.74% | 0.850 | 0.191 |
| Then restrict extrapolation | 8 | 1 | 32.60% | 0.831 | 0.195 |

**Frozen decision.** The [signed scale](../src/anakim/training/normalization.py) widens the linear part of asinh for sign changes and zeros. With any support, average the usual transformed prediction and one with the physical projection and slot embedding masked. Invert the transform after averaging. At K = 0 use the direct prediction. The nearest-context step from the earlier model worsened this combination. We dropped both kernel variants. Their direct validation scores were sensitive to running a single target cell versus grouping cells. The largest relative differences in per-output MAE were 31.21% and 21.11% for the kernel and ratio plus kernel respectively. The pass decisions agreed. For the other scalar models the maximum difference was below 0.00016%.

### Separate fine-tuning

[Fit a fresh copy](../src/anakim/evaluation/refinement.py) for each kit, circuit and positive K. At each update randomly order the K supports four times. Keep each design and its PVT siblings in the same partition. Treat the first part as context and the remainder as temporary queries during tuning. Cycle the prefix length through floor(K/4), floor(K/2), K − floor(K/4) and K − floor(K/4). Use all K for the final prediction. No validation or test design contributes to a gradient.

| Model and adaptation at K = 100 | Passes | Pairs | MAPE | R² | Relative MAE |
|---|---:|---:|---:|---:|---:|
| Joint, 9,600 pretrained updates, fixed prefix, 512 steps at 10⁻⁵ | 11 | 2 | 17.95% | 0.911 | 0.148 |
| Joint, mixed prefixes, 256 steps at 2 × 10⁻⁵ | 11 | 3 | 16.20% | 0.924 | 0.154 |
| Also expose other PVTs in the context | 9 | 1 | 15.90% | 0.925 | 0.157 |
| Also fit the other PVT outputs | 10 | 2 | 16.81% | 0.914 | 0.166 |
| Scalar, 38,400 pretrained updates, mixed prefixes, 256 steps at 2 × 10⁻⁵ | 15 | 5 | 15.78% | 0.944 | 0.125 |
| Joint, 38,400 pretrained updates, same tuning | 16 | 6 | 14.58% | 0.935 | 0.118 |
| Extend to 512 steps | 14 | 5 | 12.73% | 0.947 | 0.113 |
| Extend to 1,024 steps | 14 | 5 | 12.16% | 0.946 | 0.110 |
| Reduce to 10⁻⁵, 512 steps, profile scale | **16** | **6** | **12.98%** | **0.944** | **0.116** |
| Same with signed scale | 16 | 6 | 12.00% | 0.946 | 0.116 |

**Adaptation decision.** Use the 24,415,224-parameter joint graph checkpoint with sparse contexts during pretraining. Update all parameters on the pooled loss with AdamW at 10⁻⁵, zero weight decay and gradient norm limit 1. The profile scale gave a lower geometric mean violation than the signed scale, 8.56 versus 11.40. Use round(512 × (K/100)¹·⁵) updates, giving 0, 6, 16, 46, 181 and 512. At K = 0 this arm evaluates its own pretrained model. No inference-time weights carry over between budgets.

**Circuit-specific controls.** The [local estimators](physical.md) use only the allowed K designs but also encode prior knowledge of these four schematics. The anisotropic kernel passed 12 comparisons and the specialized models passed [25 on validation](performance/precision/local-validation.csv.gz) at K = 100. The latter passed ten OTA, nine bandgap, one op-amp and five LDO comparisons. A separate hybrid uses the shunt model with any support and the folded OTA model from K = 20. Use the tuned joint graph everywhere else. The rule is shared by the two kits and covers whole circuits. Its results describe local adaptation to known schematics.

## Follow-up experiments

These checks began after the test comparison above. The [follow-up script](../scripts/extend_precision.py) uses validation to decide whether to run an additional test. Interpret any additional test as exploratory on a familiar panel. The locked comparison remains available in full.

1. **Training duration.** Keep the two-pass frozen inference rule. Require more validation passes without reducing either the pair count or median R², or increasing median MAPE or relative MAE. Apply the rule to each seed. [Doubling pretraining again](performance/precision/extra/length.json) to 76,800 updates gave 10 and 9 validation passes. The original 38,400-update runs gave 10 on each seed. The homogeneous model after 38,400 updates had 10 passes and 34.25% median MAPE. No additional frozen result advanced to test.
2. **Two fine-tuned seeds.** Average the two predictions before inverse transformation. The [validation result](performance/precision/extra/ensemble.json) improved median MAPE to 12.67%, median R² to 0.950 and relative MAE to 0.109. Joint passes stayed at 16. Keep the single checkpoint.
3. **Op-amp power.** At 100 examples, fit a [nonlinear current model](../src/anakim/evaluation/nested.py) by PVT. Start with a bias trend for one tail and four effective sink widths. Fit a fifth-degree bias dependence and smooth corrections for headroom and the drive/sink, input/tail and mirror/tail width ratios with robust relative loss. Fit a bounded log-power increment for large tail/sink ratios at intermediate bias. That correction is empirical. The validation search included 38,880 combinations of fits, shapes, gates and regularization on ASAP7. Use the same rounded settings on both kits. Only consider this change if both [validation power scores](performance/precision/extra/power-validation.csv) pass. They reached 9.91% / 0.959 and 5.67% / 0.988. Both test comparisons passed, with 9.76% / 0.964 on ASAP7 and 6.17% / 0.985 on FreePDK3. This adds the ASAP7 pass. The margin is narrow and needs fresh confirmation.
4. **LDO power.** Use the [load-step window](../circuits/ldo/pmos_feedback/tb_tran.sp) to motivate a [settling approximation](../src/anakim/evaluation/regulator.py). Fit a cubic trend for log tail current with a headroom correction and a transition in log current divided by gate capacitance. Use a 17 µS load including the feedback network. Average power with the fine-tuned prediction. Require both validation passes and improved worst-kit R². Both [MAPEs](performance/precision/extra/regulator-validation.csv) fell, to 3.66% and 2.27%, but the lower R² fell from 0.914 to 0.907. We did not apply this change on test.

5. **Bandgap reference.** The [signed estimator](#can-a-signed-prediction-recover-the-cold-reference-residual) improves MAPE in the cold clamped region. Apply it near the low rail as well. Fit all parameters on the same 100 measured supports. At each PVT, take the largest absolute difference between the physical prediction and its measured support voltage. If a predicted voltage is within a multiple of this difference from zero, estimate the signed residual from geometry matches with local fallback. Use zero if fewer than four nonzero support measurements have a physical prediction of zero. [Compare six multiples](performance/precision/extra/reference-validation.csv) by mean validation MAPE. Require lower MAPE on each kit than the original hybrid and R² of at least 0.9 on both. Choose the smaller multiplier for ties. A factor of two gave 12.88% and 0.69%. Absolute validation errors rose slightly on both kits. This changes predictions only. On test, MAPE fell to 13.12% and 0.36%, adding FreePDK3. The supporting data and error denominators are unchanged.
6. **Two further checks.** With the [same supports and validation queries](performance/precision/extra/targeted-validation.csv), try signed scaling for LDO power using the joint model and mixed prefixes. Separately fit [OTA gain uncertainty](../src/anakim/evaluation/physical.py) from five held-out folds of the support prefix. Divide the median absolute out-of-fold residual by 0.67449. Predict zero dB inside a selected multiple of this scale. Require lower MAPE and joint passes on both validation kits for each change, plus better worst-kit R² for power. Both qualified. The [signed power trial](performance/precision/extra/hybrid_signed.csv) reduced ASAP7 test R² to 0.894. [Adding a half-scale gain threshold](performance/precision/extra/hybrid_gain.csv) changed ASAP7 gain MAPE to 11.81% and increased FreePDK3 MAPE to 6.88%. Neither step added a test pass. Keep the earlier stage with the same pass count and fewer computations.

### Remaining misses

The [first follow-up](performance/precision/extra/power-stack.csv) replaced only op-amp power in the hybrid. The validation count rose from 26 to 27. The test count rose from 23 to 24. With the [additional reference estimate](performance/precision/extra/reference-stack.csv), validation stayed at 27 and test reached **25/40**. ASAP7 passed 12 and FreePDK3 passed 13. The two kits shared **10/20 passing pairs**. Median MAPE was 4.46%, median R² was 0.985 and relative MAE was 0.0397. Pooled MAPE remained 34,865%. These results include repeated evaluation on the same test panel. The [scorecard](performance/precision/extra/scorecard.svg) shows every result. The table below includes all 15 misses. A check mark means both thresholds passed.

| Circuit and metric | ASAP7 MAPE / R² | FreePDK3 MAPE / R² |
|---|---:|---:|
| OTA gain | 12.20% / 0.993 | ✓ |
| Op-amp step gain | 1,143,871% / 0.430 | 3,882% / 0.392 |
| Op-amp gain | 48.36% / 0.933 | 49.60% / 0.939 |
| Op-amp GBW | 31.71% / 0.710 | 28.37% / 0.880 |
| Op-amp phase margin | 86.41% / 0.791 | 40.51% / 0.721 |
| Bandgap reference voltage | 13.12% / 0.999993 | ✓ |
| LDO load regulation | 109.80% / 0.536 | 51.20% / 0.713 |
| LDO dropout | ✓ | 32.01% / 0.774 |
| LDO PSRR at 1 kHz | ✓ | 113.10% / 0.970 |
| LDO supply power | 4.04% / 0.89558 | ✓ |

## Numerical sensitivity

### Can a signed prediction recover the cold reference residual?

**The lowest validation MAPE for this diagnostic was 12.75%.** The original comparison retained the [physical clamp](physical.md#shunt-trimmed-bandgap). The exploratory follow-up above extends this correction to both kits. This diagnostic uses only the [100 fixed supports](performance/challenge/queries.json) and 156 validation designs for ASAP7 `shunt_trim`. The [script](../scripts/audit_signed.py) checks the design IDs and constructs each candidate forecast before loading validation outcomes. It requires no new simulations. Only the −40 °C reference predictions that the physical model sets to zero can change. All other voltages remain fixed. The [audit](performance/precision/signed-audit.json) counts 49 such support outputs, of which 34 are nonzero, and 77 such validation outputs, of which 54 are nonzero. Validation MAPE uses all 379 nonzero readings across the three PVTs. The 89 measured zeros still enter MAE and R².

The [signed fits](performance/precision/signed-validation.csv) estimate a voltage or a voltage per unit PTAT weight. The latter tests whether the residual follows the ideal summer's PTAT term. For a scalar prediction, MAPE is minimized by the weighted median of the nonzero readings with weights 1/|y|. For a residual proportional to the PTAT weight k, use y/k and weights k/|y|, then multiply by the query's k. Local fits use log bias resistance, log bias width and log branch width. We tried Gaussian distance weights at four widths, linear least absolute deviations with inverse-magnitude weights, weighted Extra Trees and exact geometry matches.

| Validation estimate | Overall MAPE |
|---|---:|
| Physical zero clamp | 14.75% |
| Signed median of nonzero support readings | 78.84% |
| MAPE-weighted support median | 15.13% |
| Affine fit to log sizing, minimizing MAPE | 17.89% |
| PTAT-normalized weighted Extra Trees | 19.21% |
| PTAT-normalized local median, Gaussian width 0.7 | 14.53% |
| PTAT rescaling on seven exact matches, zero elsewhere | 12.91% |
| Same exact matches, local median elsewhere | 12.75% |

The last row combines the two most useful validation choices. It is an exploratory result. The changes are too small to affect the displayed MAE of 0.217 mV or R² of 0.999994.

**Constant-prediction bound.** Let C be the 54 nonzero readings in the predicted cold clamp. Even with perfect predictions everywhere else, any single signed constant c contributes at least the minimum of (100 / 379) × Σᵢ∈C |c − yᵢ| / |yᵢ| to overall MAPE. The minimizing validation weighted median is +2.1194 × 10⁻²⁷ V. Checking every observed breakpoint independently gives the same **13.98465 percentage points**. With the other physical predictions unchanged, the optimum is 14.49022%. The validation oracle is diagnostic only. This bound concerns one shared constant on that fixed subset. A feature-dependent rule can do better, as the exact matches show.

### How repeatable are the smallest measurements?

We replayed the 100 fixed training supports on both kits for `shunt_trim` and `nested_miller`. The 400 designs cover 1,200 distinct PVT rows. No query was simulated. The [audit](../scripts/audit_precision.py) checks the support fingerprints, circuit and fixture hashes, MOS revisions, sweep maps and raw measurements. The installed HSPICE N-2017.12-SP2 differs from the V-2023.12-SP1 used for the released transients. The archived PSRR already used the installed version. Keep all rechecks separate from training data.

With the original fixtures, `base` uses the default transient solver. `limited` adds only DELMAX=1 ns. `tight` retains the limit and uses run level 5. `fine` and `half` use run level 6 with 0.5 ns and 0.25 ns respectively. For AC, `base` uses the released balance controls, `tight` and `fine` add 0.1 V and 0.05 V Newton step limits. All 78 reverse sweeps and all 78 first-row singletons matched their forward measurements and masks exactly for the named metrics. Ten extra waveform runs repeated two illustrative supports at each transient setting. Their measurements matched their batch rows. The 244 HSPICE jobs consumed 482.2 summed simulator seconds across 15,688 row visits with repetitions. All 117 warnings concern the unsupported FreePDK3 model parameter `prwg`. The RC check and 18 analytic fixture comparisons passed separately.

- **ASAP7 bandgap.** The release has 244 nonzero reference voltages, 27 of them negative. A nonnegative predictor would already incur at least 100 × 27/244 = 11.07% MAPE on this support panel. The [ideal summer](../circuits/bandgap/shunt_trim/dut.sp) clips its output to [0, VDD] before a passive RC. All 34 nonzero reference magnitudes below 10⁻²⁰ V occur at −40 °C. Their recorded extrema straddle zero. Assigning them exactly zero would contribute 13.93% MAPE. The default replay had 16.52 µV MAE and 417.70% MAPE against the release. On cold support 86 the released mean was −1.26 × 10⁻²⁵ V. The replay gave 9.73 × 10⁻²⁴ V and the 1 ns limit gave 1.21 × 10⁻²⁶ V. The printed summer samples were zero throughout the 800 ns to 1 µs measurement interval.
- **Op-amp.** Compared with the release, the 0.25 ns replay gave step-gain MAPE / R² of 15.80% / 0.878 on ASAP7 and 13.35% / 0.840 on FreePDK3. At fixed run level 6 the two finest settings were closer, at 2.46% / 0.996 and 1.84% / 0.995 respectively. On cold ASAP7 support 40 the gain changed from +2.34 to −0.81. Its 0.25 ns output ranged from 0.062 to 0.777 V over the final 100 ns.
- **Stable controls.** FreePDK3 bandgap reference MAPE remained under 0.01% between the release and each replay. The 1 kHz PSRR on both kits retained all original masks and differed by under 0.000006% MAPE.

**A bound for solver robustness.** For one prediction per input, the larger MAPE across two runs is at least any convex combination of the two MAPEs. Write aᵢ and bᵢ for their measurements, n and m for their separate nonzero counts. At weight λ on the first run, each jointly nonzero row contributes at least 100 |aᵢ − bᵢ| min(λ/(n|aᵢ|), (1 − λ)/(m|bᵢ|)). Other rows can contribute zero. The [calculation](../src/anakim/evaluation/precision.py) maximizes this sum at a breakpoint. Default vs 1 ns on ASAP7 bandgap gives n = 247, m = 246, λ = 0.991339 and **at least 14.43% MAPE on one of the two runs**, even allowing signed predictions. This supports a numerical sensitivity diagnosis only for these supports and solver settings. It gives no impossibility result for a single fixed set of released queries.

![Measured HSPICE traces on two reused support designs](performance/precision/solver/waveforms.svg)

The dotted 0.49 V line marks the final op-amp follower input. Inspect the [waveform samples](performance/precision/solver/waveforms.csv.gz), [raw measurements](performance/precision/solver/readings.csv), [precision comparison](performance/precision/solver/precision.csv) and [run hashes and versions](performance/precision/solver/checks.csv) together.

## Cost and verification

The primary experiments added 12 pretrained fits taking 1,198.2 summed training seconds on RTX 4090 GPUs. The three additional duration and homogeneity runs took 894.3 summed seconds. These timings exclude input preparation. Each new fit passed 48 hidden-label checks. We verified coverage and episode hashes by seed and length. Metrics without usable query observations are masked in the loss. The [fit records](performance/precision/fits.csv) and [duration checks](performance/precision/extra/length.json) include counts of empty sampled tasks.

The 153 validation trajectories covered 2,024 hidden-label checks. Together they took 1,412.5 seconds fitting copies on the support and 91.3 seconds evaluating them. The [final run](performance/precision/evaluation.json) passed 192 neural and 80 local hidden-label checks. On the first seed, all six budgets across all eight targets took 3.75 seconds for frozen scoring and 74.04 seconds tuning 40 copies plus 1.50 seconds scoring. The two local methods spent 2.86 and 28.28 CPU seconds fitting and predicting, excluding the duplicate leakage checks. Hybrid results reuse measured predictions. Parallel timings are sums across workers. The additional support replays are a simulator audit and never enter a predictor. No new pilot or characterization jobs contributed data.

## Reproduction

Run from the repository root with the [workspace setup](../README.md#workspace-setup). First reproduce the [source audit](critical.md#reproduction). The local control scores and previous frozen and adapted results are in the repository at commit `1d027d3`. The [primary report](../scripts/report_precision.py) verifies release hashes, frozen target IDs and herding prefixes, source membership and episode order, checkpoint contracts, score hashes, units, masks and denominators. Its default mode uses validation only. Add `--test` for the complete evaluation and the portable frozen state in the output directory. The weights are stored locally under the same noncommercial research restrictions as the training inputs.

```bash
export OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 OMP_NUM_THREADS=1 TABPFN_DISABLE_TELEMETRY=1
root="${ANAKIM_WORKDIR:-$PWD}"
out="$root/runs/precision-replay"
r="$root/runs/experiments"
mkdir -p "$out"
metric_fit() {
    python3 scripts/metric_performance.py --run-id precision-metric --device cuda:0 \
        --objective pooled --metrics 2 --depth 8 "$@"
}
metric_fit
metric_fit --seed 20261222
metric_fit --mode asinh_profile
metric_fit --mode asinh_min
metric_fit --steps 38400 --interval 4800
metric_fit --steps 38400 --interval 4800 --seed 20261222
for variant in ratio kernel ratio_kernel homogeneous
do
    metric_fit --backbone "$variant"
done
joint_fit() {
    python3 scripts/paired_performance.py --device cuda:0 --critical --herding --validation-only \
        --methods distance_physical --depths 41 --modes asinh_profile --contexts sparse \
        --objectives pooled --seeds 20261221 20261222 "$@"
}
joint_fit --run-id critical-stack --steps 9600 --interval 2400
joint_fit --run-id precision-duration --steps 38400 --interval 4800
fits=("$r/critical-stack" "$r/precision-metric" "$r/precision-duration")
python3 scripts/refine_performance.py --fits "${fits[@]}" --device cuda:0 --out "$out/sweep" \
    --groups views joint metric duration extended frozen prefixes long plateau
python3 scripts/report_precision.py --fits "${fits[@]}" --sweep "$out/sweep" \
    --out "$out/report" --device cuda:0 --test
```

The original run split groups across three GPUs. For the separate follow-ups, each stage uses the committed comparison tables from the preceding stage, with the same support and query IDs. Each additional test is conditional on its validation check.

```bash
for seed in 20261221 20261222
do
    python3 scripts/metric_performance.py --run-id precision-length --device cuda:0 \
        --steps 76800 --interval 9600 --seed "$seed"
done
python3 scripts/metric_performance.py --run-id precision-length --device cuda:0 \
    --backbone homogeneous --steps 38400 --interval 4800
for group in length ensemble power regulator reference targeted
do
    python3 scripts/extend_precision.py --group "$group" --device cuda:0 --out "$out/extra" --test
done
python3 scripts/audit_signed.py --out "$out/signed"
python3 -m unittest discover -s tests
```

To repeat the HSPICE audit, use the local licensed simulator and model configuration. The second command reads the completed job directory offline. Solver revisions, warning counts and run times may differ on other machines.

```bash
META_QUEUE=1 python3 scripts/audit_precision.py --out "$out/solver" --jobs 8 --plot
python3 scripts/audit_precision.py --out "$out/solver" --jobs 8 --plot --verify
```
