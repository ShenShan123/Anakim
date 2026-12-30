# Transfer before the sampler and multiplexer additions

**With 100 simulated designs per cell, cross-technology passed 13 of 40 test comparisons and cross-topology passed 11.** These results precede the [7,011 new training designs](pretraining.md#sampler-and-multiplexer-measurements). See the [matched comparison](strict-transfer.md) for the updated results. Each pass requires MAPE ≤10% and R² ≥0.9 on the same metric and process.

[Data quality](pretraining.md) · [Holdout designs](plan.md#holdout-designs-for-both-tests) · [Per-metric results](performance/foundations/metrics.csv.gz) · [All budgets](performance/foundations/curves.csv) · [Checkpoints and hashes](performance/foundations/evaluation.json)

## Test results

Each model used the same 3,696 queries at three operating points. Of 54,192 eligible values, 51,498 were measured. Keep the 2,694 missing readings masked. MAPE uses the 50,594 nonzero readings. The table shows medians over the 40 comparisons, with both metrics calculated in physical units.

| Support per cell | Technology passes | Median MAPE | Median R² | Topology passes | Median MAPE | Median R² |
|---:|---:|---:|---:|---:|---:|---:|
| 0 | 0 | 255.58% | .021 | 0 | 353.74% | −.361 |
| 5 | 1 | 79.49% | .550 | 2 | 116.45% | .105 |
| 10 | 3 | 54.10% | .734 | 3 | 68.58% | .483 |
| 20 | 4 | 31.74% | .836 | 4 | 49.15% | .683 |
| 50 | 8 | 24.16% | .902 | 6 | 30.77% | .797 |
| 100 | 13 | 19.71% | .942 | 11 | 30.46% | .836 |

Both models passed the same 11 comparisons at 100 supports. The extra technology passes were on the ASAP7 folded-cascode OTA. Transconductance and gain-bandwidth product had MAPE of 8.13% and 8.87%, compared with 11.78% and 11.70% for topology transfer. All four R² scores exceeded .95.

| Circuit | Technology on ASAP7 | Technology on FreePDK3 | Topology on ASAP7 | Topology on FreePDK3 |
|---|---:|---:|---:|---:|
| OTA | 3/5 | 3/5 | 1/5 | 3/5 |
| Op-amp | 0/5 | 1/5 | 0/5 | 1/5 |
| Bandgap | 1/5 | 1/5 | 1/5 | 1/5 |
| LDO | 3/5 | 1/5 | 3/5 | 1/5 |

Four category–metric pairs passed on both kits for technology transfer and two for topology transfer. The op-amp and bandgap passes were all supply power. [Breakdown by category and kit](performance/foundations/categories.csv)

**Pooled MAPE is dominated by near-zero bandgap references.** At 100 examples it was 1.15 × 10²²% for technology and 6.58 × 10²²% for topology. Of 936 measured ASAP7 reference voltages, 168 were exactly zero and 113 had nonzero magnitude below 1 µV. The smallest nonzero magnitude was 6.15 × 10⁻²⁷ V. The corresponding physical MAEs over all 936 were 13.98 mV and 69.18 mV. We preserved the [unclipped scores](precision.md#numerical-sensitivity).

## Matched checks and limitations

- Each model starts from random weights and uses the same [4,776,209-parameter architecture](architecture.md), [training recipe](pretraining.md#pretraining) and seed 20261221. The eight support pools and queries stayed outside both runs. The two training pools share exactly the same design IDs in 7,751 cells.
- Frozen validation at 100 supports passed 12/40 for technology and 11/40 for topology. Both passed all 48 hidden-label checks across six budgets. Replacing hidden outcomes and reversing the availability masks left predictions unchanged.
- For [baseline comparison](performance/foundations/controls.csv) we verified the original support and query hashes and reused the [published scores](performance/critical/local-metrics.csv.gz). With 100 supports, fixed-topology TabPFN passed 4/40, Gaussian processes 3/40, trees 2/40 and the support mean 0/40. No fine-tuning or averaging was used.
- Each run used 1,152,000 tasks. One technology task and three topology tasks lacked a valid query value among the sampled metrics and contributed no loss. Training visited all eligible designs at all three points. The [fit records](performance/foundations/fits.csv) report 247.5 seconds per fit on RTX 4090 GPUs, excluding data preparation and restarts. After an interruption, topology training resumed at update 43,200 with the saved optimizer, random states and schedule. Frozen evaluation took 2.0 and 1.7 seconds respectively. [Characterization and collection costs](pretraining.md#simulator-evidence) are separate.
- These are single-seed results. The two runs have different source pools. The [previous six-process results](transfer-study.md) also used different initialization and training data. This experiment cannot isolate the effect of any one change.

## Reproduction

Use the [original code, data and commands](https://github.com/ShenShan123/Anakim/blob/3447eeb/docs/pretraining.md#verification). The locally exported files are `runs/foundations/report/technology-20261221.pt` and `runs/foundations/report/topology-20261221.pt`. The [prediction example](architecture.md#use-the-frozen-checkpoint) shows the required split argument. The repository holds measurements, code, results and hashes. Run directories stay local.
