# Transfer to new technologies and new topologies

See the [single-axis study](transfer-study.md) for the comparison of circuit sampling, device-current attention, unusual sizing and two-stage calibration. Both reports use the [six-process code and data](https://github.com/ShenShan123/Anakim/tree/7d96b98fea3594b36e8b616d10ca1d0bbe54247f). The [seven-process validation](icsprout55.md#frozen-validation) covers the expanded releases.

**The frozen deployment model reduced median test MAPE from 32.44% to 27.56% at 100 examples.** It passed 13/40 comparisons on the first seed and 10/40 on the repeat. The 40/40 goal remains open. The original two single-axis studies each passed the same ten comparisons consistently across seeds.

[Use the checkpoint](architecture.md#use-the-frozen-checkpoint) · [Data audit](#data-audit) · [Validation](#validation) · [Reproduction](#reproduction)

## Test results

At K = 100, the joint control passed 8/40 with median MAPE of 46.13% and median R² of 0.850. It used the same number of additional updates and the [original joint sources](plan.md#joint-holdout). The uniform column below uses each expanded source pool at the same update count. These controls and the selected model use one forward pass.

| Pretraining split | Uniform MAPE / R² | Selected frozen MAPE / R² | Frozen passes, first / repeat | After pooled fine-tuning MAPE / R² | Tuned passes, first / repeat |
|---|---:|---:|---:|---:|---:|
| Cross-technology | 34.05% / .867 | 26.04% / .890 | 10 / 11 | 14.76% / .957 | 14 / 13 |
| Cross-topology | 37.98% / .840 | 34.06% / .853 | 11 / 10 | 16.28% / .958 | 14 / 14 |
| Deployment | 32.44% / .859 | 27.56% / .884 | 13 / 10 | 14.43% / .958 | 14 / 13 |

MAPE and R² are medians on the first seed. The uniform fits each passed 10/40 on both seeds. The selected frozen model lowered median MAPE and improved median R² in all six comparisons against uniform sampling. Only ten passes held across both seeds for each split. The three additional first-seed deployment passes were ASAP7 OTA transconductance and GBW, and FreePDK3 op-amp power.

| Frozen deployment | 0 | 5 | 10 | 20 | 50 | 100 |
|---|---:|---:|---:|---:|---:|---:|
| Passes out of 40 | 0 | 0 | 3 | 6 | 8 | 13 |
| Median MAPE | 236.40% | 92.02% | 68.61% | 47.14% | 29.04% | 27.56% |
| Median R² | −.119 | .289 | .599 | .790 | .860 | .884 |

Each comparison is one topology, metric and process. A pass requires **MAPE ≤10% and R² ≥0.9 together**. The [five outputs per circuit](critical.md#frozen-protocol) and the [ordered design IDs](performance/challenge/queries.json) are identical in all studies. K = 100 costs 800 distinct support designs, or 2,400 operating points. Each frozen prediction uses only the supports in its own cell. Pooled fine-tuning has access to the full set of 800.

[All budgets and both seeds](performance/axes/curves.csv) · [Per category and kit](performance/axes/categories.csv) · [Physical errors, worst operating point and valid counts](performance/axes/metrics.csv.gz) · [Matched local baselines](performance/axes/controls.csv)

### Remaining errors

The deployment model passed 6/10 OTA, 1/10 op-amp, 2/10 bandgap and 4/10 LDO comparisons on the first seed. Median errors hide a severe tail. Pooled MAPE was **4.24 × 10²²%** frozen and **2.90 × 10²¹%** after pooled updates. Tiny nonzero reference voltages dominate. Keep the original denominators and consult the [solver and waveform checks](precision.md#numerical-sensitivity) before attributing all of this error to transfer.

| First output at K = 100 | Frozen deployment MAE, ASAP7 / FreePDK3 | Pooled fine-tuning MAE |
|---|---:|---:|
| OTA transconductance | 2.73 / 1.20 µS | 2.07 / 0.65 µS |
| Op-amp step gain | 0.186 / 0.055 V/V | 0.176 / 0.045 V/V |
| Bandgap reference | 41.20 / 40.47 mV | 13.06 / 11.23 mV |
| LDO load regulation | 17.37 / 12.91 mV | 16.19 / 11.00 mV |

These are the original, previously evaluated queries. Accuracy on fresh circuits, independent corner and temperature combinations and production processes remains unverified. Prioritize timestep-converged op-amp and bandgap labels and new load sweeps. Test extra training designs near the edges of the technology ranges on a separately frozen panel before changing the current support policy.

## Data audit

The [offline checks](dataset.md#measured-coverage) reproduced the release counts and [class and process report](training-audit.csv). They verified model revisions, device curves, instance bindings, units, nominal-only targets and validity masks. All 1,592,488 designs have three observations. The 1,485,728 geometry groups stay within splits. Replaying the measurement arithmetic found no inconsistencies. No simulations or release changes were needed.

| Source population | Topology–process cells | Train designs | Measured final values | Missing final values |
|---|---:|---:|---:|---:|
| [Joint control](performance/critical/coverage.csv) | 7,676 | 905,104 | 34,724,469 | 907,067 |
| Cross-technology | 7,692 | 959,552 | 37,362,101 | 1,143,291 |
| Cross-topology | 7,800 | 1,052,408 | 42,192,503 | 1,312,513 |
| Deployment | 8,124 | 1,384,936 | 53,768,266 | 1,615,742 |

- **Cross-technology** adds 54,448 designs from `folded_cascode`, `nested_miller`, `shunt_trim` and `pmos_input` on SKY130, FreePDK45, GF180MCU and IHP SG13G2. Both target processes are absent from pretraining.
- **Cross-topology** adds 147,304 designs on ASAP7 and FreePDK3. These include seven other OTAs, 41 other op-amps, six other bandgaps and eight other LDOs per kit. All four target clusters stay out on every process.
- **Deployment** uses all available train partitions across 42 categories except the eight target cells. Both axes are familiar. Its scores measure transfer to new combinations. All fits share one architecture across circuits and one inference rule per experiment.

[Counts by class, process and split](performance/axes/coverage.csv) retain valid results from nonfunctional designs. The 1,848 validation designs provide 25,747 measured values and 1,349 gaps. The 3,696 test designs provide 51,498 measured values and 2,694 gaps. Of the measured test values, 31,142 come from nonfunctional observations. Exclude the 904 exact zeros only from MAPE. Never expose query values or masks, including those at other operating points.

### Distribution coverage

The [sizing check](performance/axes/sizing.csv) compares each design coordinate with its minimum and maximum in the same source category. In cross-technology, **2,440 of 3,696** test designs fall outside at least one range. Cross-topology and deployment each have one such design. With the 100 selected supports in each cell, 36 test designs lie outside the support ranges. These bounds measure coordinate coverage only. They cannot establish coverage of interactions or operating regimes.

## Validation

Start from the [38,400-update checkpoint](precision.md#metric-separable-graph-transformer). Continue for 9,600 updates using only the allowed sources for each study. Use 24 tasks per update, AdamW, 5% warm-up and cosine decay from a peak of 0.00008. Every trial starts from the same checkpoint for that seed. Consecutive rows below add one change to the training recipe at a fixed update count.

First seed at K = 100. Entries give **passes / median MAPE (%) / median R²**.

| Pretraining change | Cross-technology | Cross-topology | Deployment |
|---|---:|---:|---:|
| Uniform long-cell sampling | 10 / 29.42 / .861 | 10 / 32.98 / .841 | 10 / 26.41 / .872 |
| Give the four categories four times the sampling weight | 10 / 25.36 / .881 | 10 / 33.09 / .862 | 10 / 25.47 / .869 |
| Increase K = 100 frequency | 11 / 23.64 / .881 | 10 / 28.49 / .868 | 10 / 24.59 / .880 |
| Also emphasize requested outputs | **11 / 21.24 / .894** | **10 / 31.45 / .867** | **11 / 22.29 / .885** |

- **Category mix.** Weight cells with at least 132 training designs. Keep all short cells on the five-example schedule. The four categories’ share of deployment training tasks rose from 25.51% to 54.79%. Weighting alone missed 6,849 eligible deployment designs during continuation.
- **Support lengths.** Change the repeating sequence from 0, 5, 10, 20, 50, 100 to 0, 5, 10, 20, 50, 100, 100, 100. This restored coverage of every training design and operating point on both seeds and all three splits. A sampled row can be context or a query. Two sampled output slots per supported task limit actual supervision.
- **Metric mix.** In half the supported tasks from the four categories, sample two available slots from the five requested metrics. In the rest, sample from all supported final metrics. Apply each mask to supports and queries together. This increased the total pass count but raised cross-topology median MAPE compared with the preceding step.
- **Normalization and architecture.** Retain signed asinh scaling and the full design projection. Test profile, minimum and fifth-percentile scales, smaller design projections and centering on supports. The 24.42M joint graph with profile scaling passed 8, 8 and 10 on the three panels. It used a different decoder and learning rate, so the comparison cannot isolate parameter count.

[33 continued fits and actual task counts](performance/axes/fits.csv) · [202 single-pass validation settings across the three panels](performance/axes/screen.csv)

Rank settings shared by all three panels on seed 20261221. Sum passes, then pairs passing on both kits. Break ties with the geometric mean of max(1, MAPE% / 10, (1 − R²) / 0.1), then relative MAE. Use the same recipe everywhere. Report seed 20261222 independently. Neither seeds nor model outputs are averaged. The [selected recipe](performance/axes/selection.json) improved median MAPE, median R² and relative MAE over uniform sampling on both seeds in all three panels.

## Pooled fine-tuning

Reset one copy of the selected checkpoint per budget. Shuffle the K supports independently within each cell, keeping all three operating points of each design together. In every update, include every cell and PVT. Cycle through prefix lengths ⌊K/4⌋, ⌊K/2⌋, K − ⌊K/4⌋ and K − ⌊K/4⌋. Compute the pooled loss on the remainder. At inference restore all K supports.

[Validation](performance/axes/pooled.csv) compared fixed and mixed prefixes, learning rates 0.00002 and 0.00005 and lengths through 2,048 steps. The selected 1,024-step mixed schedule at 0.00005 passed 16/40 in each study. At smaller budgets multiply steps by (K/100)¹·⁵ and round to the nearest integer. K = 0 uses the unmodified frozen model.

## Cost and verification

The 33 continuation fits took 1,678.4 summed GPU seconds on RTX 4090s, excluding [common pretraining](precision.md#cost-and-verification). The selected first-seed deployment continuation took 48.8 seconds. Frozen scoring across six budgets took 1.74 seconds including repeated hidden-label checks. Jointly updating on the supports added 34.47 seconds across those budgets. The [timings](performance/axes/cost.csv) separate adaptation from scoring. All runs reused the 1,440 device-characterization samples and existing simulations. No new pilot or HSPICE cost was incurred.

All 960 final checks passed after replacing hidden query values and reversing their masks. The [evaluation record](performance/axes/evaluation.json) pins the manifests, split and weight hashes. Historical local baselines use identical support and query IDs. At K = 100, support mean, trees, GP and fixed-topology TabPFN passed 0, 2, 3 and 4 comparisons. They contribute no predictions to the model.

## Reproduction

Run from the [workspace](../README.md#workspace-setup). Use the same versions as the [parent study](precision.md#reproduction). The weights inherit the [noncommercial input restrictions](source-audit.md#rights-and-attribution). The commands write checkpoints under `runs/`. The frozen deployment export is `runs/axes/report/frozen.pt` for the default workspace.

```bash
export OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 OMP_NUM_THREADS=1 TABPFN_DISABLE_TELEMETRY=1
out="${ANAKIM_WORKDIR:-$PWD}/runs/axes"
mkdir -p "$out"
python3 scripts/datasets.py --audit-training "$out/training.csv"
for axis in technology topology deployment
do
    python3 scripts/audit_focus.py --critical --axis "$axis" --out "$out/$axis"
done
```

If the original joint checkpoints are absent, prepare them first.

```bash
for seed in 20261221 20261222
do
    python3 scripts/metric_performance.py --device cuda:0 --run-id precision-metric \
        --steps 38400 --interval 4800 --seed "$seed"
done
python3 scripts/paired_performance.py --device cuda:0 --critical --herding --validation-only \
    --methods distance_physical --depths 41 --modes asinh_profile --contexts sparse \
    --objectives pooled --seeds 20261221 --run-id precision-duration --steps 38400 --interval 4800
```

Run the matched control, continue on each source pool, then validate. The extra technology trial changes only the metric mix.

```bash
train_axis() {
    python3 scripts/transfer_axes.py --device cuda:0 --out "$out/fits" "$@"
}
train_axis --axis joint --runs uniform
for axis in technology topology deployment
do
    runs=(uniform balanced combined long focused profile wide)
    if [ "$axis" = technology ]; then runs+=(critical); fi
    train_axis --axis "$axis" --runs "${runs[@]}" --seeds 20261221
    train_axis --axis "$axis" --runs uniform long focused --seeds 20261222
    python3 scripts/report_axes.py --fits "$out/fits" --device cuda:0 --out "$out/screen" \
        --axis "$axis" --runs "${runs[@]}"
done
python3 scripts/report_axes.py --fits "$out/fits" --device cuda:0 --out "$out/pooled" \
    --axis technology topology deployment --runs focused --seeds 20261221 20261222 --adapt
python3 scripts/report_axes.py --fits "$out/fits" --device cuda:0 --out "$out/report" \
    --screen "$out/screen" --pooled "$out/pooled" --audit "$out" --test
python3 -m unittest discover -s tests
```
