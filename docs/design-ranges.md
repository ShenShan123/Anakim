# Unusual inputs in pretraining

**All 1,641,044 eligible training designs on the seven processes fit the configured ranges.** The [expanded sizing audit](performance/pretraining/ranges.csv) flags 166,116 in the outer group defined below. Of their observations, 43.04% were nonfunctional, compared with 33.42% elsewhere. The cutoff sets the approximate group size. The releases cannot establish how often these settings occur in production designs.

The [new regulator, reference and 55 nm training draws](functional.md) use a subset of the characterized widths and legal bias and compensation settings. The [later draws](pretraining.md) use independently characterized intermediate widths at 10 nm intervals on ICsprout55. The [201,797 new designs](balance55.md) stay on this grid. The new regulators use the [original compensation levels](../configs/spaces/transient.json). Earlier designs and bounds are unchanged. This sizing report uses the original per-point flags. The separate design audit requires operation at all three points.

### Earlier six-process study

All 1,384,936 eligible training designs in the [earlier transfer experiments](transfer-study.md) fit the configured ranges. Some legal settings frequently fail the circuit's functionality check. Bandgaps with high reference weights stand out.

The [counts by category and process](performance/transfer_study/ranges.csv) cover all 42 categories. The [four source pools](plan.md#transfer-studies) overlap. Each excludes the same eight target cells, including their train rows.

| Pretraining pool | Designs | Outer group | Nonfunctional observations, outer / rest | Missing final values, outer / rest |
|---|---:|---:|---:|---:|
| Joint | 905,104 | 92,261 | 49.21% / 39.92% | 3.34% / 2.46% |
| Cross-technology | 959,552 | 97,709 | 50.16% / 41.34% | 3.88% / 2.87% |
| Cross-topology | 1,052,408 | 107,045 | 48.69% / 39.80% | 3.74% / 2.94% |
| Deployment | 1,384,936 | 140,426 | 48.91% / 38.84% | 3.72% / 2.83% |

The [outer group](../src/anakim/dataset/ranges.py) measures distance from each topology and process's training average. Standardize the [30 sizing coordinates](plan.md#model-inputs-and-dimensions) by population standard deviation, skipping variances ≤10⁻⁸. Sum the squared coordinates and flag positive distances at or above the 90th percentile. Keep ties together and skip cells with no variation in distance. The cutoff sets the group's approximate size by construction. Count each design once, then inspect all three operating points. Missing rates use eligible final values, including nominal-only metrics once per design.

### Which settings merit review?

| Category | Cross-technology nonfunctional, outer / rest | Cross-topology nonfunctional, outer / rest |
|---|---:|---:|
| OTA | 18.10% / 38.56% | 13.88% / 33.60% |
| Op-amp | 69.71% / 59.58% | 65.43% / 52.59% |
| Bandgap | 54.46% / 23.91% | 54.82% / 28.28% |
| LDO | 58.46% / 55.17% | 52.29% / 45.42% |

- **Bandgap weights.** The [expanded grid](../configs/spaces/collection.json) added `kptat` values from 24 to 200 to the [original 4–18 range](../configs/spaces/transient.json). This coefficient multiplies a bipolar voltage difference in the [supply-limited summer](../circuits/bandgap/shunt_trim/dut.sp). The additions account for 39,698 of 86,384 cross-technology bandgap designs and 48,655 of 107,808 cross-topology designs. Nonfunctional observations reach 55.95% and 68.44% respectively, versus 2.31% and 0.085% at the original settings. These rates also reflect the process and topology mix.
- **Width ratios.** The widest sizing variable is at least ten times the narrowest in 61.52% of cross-technology OTAs and 62.38% of cross-topology OTAs. This comparison includes adjustable OTA multiplicities and excludes fixed schematic factors. The same rule flags zero cross-technology op-amps, bandgaps or LDOs. It would mainly change the OTA mix.

Keep valid measurements from nonfunctional designs. The outer group includes 3,762,976 measured final values for cross-technology and 4,252,778 for cross-topology. [Reducing their loss weight](transfer-study.md#do-unusual-designs-hurt) produced no extra validation passes in either study.

### Reproduce the audit

Run `python3 scripts/audit_design_ranges.py --out runs/design-ranges.csv`. The [script](../scripts/audit_design_ranges.py) verifies the pinned releases and device sweeps, checks drawn widths against characterized sizes and checks OTA multiplicity, bias and each remaining input against the [sampling configurations](../configs/spaces/). It uses the combined permitted levels for each category and process. The check covers individual input limits and OTA width–multiplicity pairings. It does not establish layout feasibility or compliance with circuit specifications.
