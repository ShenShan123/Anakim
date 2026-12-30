# Full performance check

**At least 10% of the designs in each category must pass every performance limit.** The [approved table](../configs/performance_limits.csv) covers all 591 final category–metric pairs. Each output has a lower bound, an upper bound or both. The [25% original and 50% basic requirements](pretraining.md) remain in force.

## What counts?

A design must pass every original functional check and every applicable numerical limit at −40, 25 and 125 °C. Every required measurement must be valid. A missing or disputed measurement prevents a pass. Count `gm_span_s`, `ref_span_v` and `tempco_ppm_c` only once, at 25 °C. Exclude the seven transmitter tank probes. Use the same category rules in the releases, all training partitions and both [transfer studies](plan.md#holdout-designs-for-both-tests). Retain failed designs and valid readings for regression.

These limits benchmark the recorded testbenches. They leave application requirements, layout and silicon validation open. They do not affect which measurements enter regression or which examples are shown to the model.

| Example | Approved inclusive limits |
|---|---|
| OTA | Gain ≥6.4 dB, gain-bandwidth product ≥370 kHz, phase margin ≥56.6°, gain margin ≥15.3 dB |
| Op-amp | Gain ≥30.5 dB, phase margin ≥45°, gain margin ≥6 dB, settling time ≤1.62 µs |
| Bandgap | Temperature coefficient ≤2,380 ppm/°C, 1 kHz supply rejection ≥28.4 dB, startup ≤365 ns |
| LDO | Loop gain ≥35.9 dB, phase margin ≥45°, gain margin ≥6 dB, absolute output error ≤2.46% of supply |
| ADC | SNDR ≥12.3 dB and SFDR ≥14.2 dB |
| Sampler | SNDR ≥14.6 dB |
| Multiplexer | Switching time ≤14.4 ns |

Each example shows only part of its category's limits. The table uses `physical` for the stated unit and `VDD` for a voltage divided by the actual supply. A `magnitude` row takes the absolute value before comparison. Signed quantities such as gain in dB keep their sign. Empty bounds mean that only the other direction is constrained. Every row has at least one bound.

## How the limits were derived

The reference consists of designs from the joint control's train partitions at [commit 19ddc9e](https://github.com/ShenShan123/Anakim/commit/19ddc9e7a7137fb84c9959a2d38ae7e72e78bcfe). Exclude both target processes, the four reserved clusters, all validation and test partitions, and the later ICsprout55 expansion. Require original functional passes and complete final measurements at all three points before calculating limits. The smallest reference group is 69 LNAs, so tail estimates for some categories rely on very few designs.

For each metric, use one worst value per design. For a minimum, use the design's lowest reading. For a maximum, use the highest. The table sets one-sided limits at the 2.5th or 97.5th percentile. For a two-sided interval, use the 1.25th and 98.75th percentiles. Round outward to three significant figures. Apply phase and gain margin floors of 45° and 6 dB, and zero floors on supply rejection and mean source and sink currents. The direction of each check follows its role in the [bench](measurements.md#multi-metric-performance-targets). A maximum on error or noise favors a smaller value. A minimum on bandwidth or gain favors a larger one.

The reference determines the bounds on individual metrics. The [audit](../src/anakim/dataset/specifications.py) separately measures how many designs meet them simultaneously. It checks the exact count of full passes times ten against the count of designs in the category, without rounding. A gain margin with no phase crossing remains missing, even for an otherwise stable circuit.

Use `Dataset.design_status(category)` to distinguish `complete` (all applicable measurements present), `within_limits` (all present and within bounds) and `full_pass` (also functional under the original checks at all three points). The design audit counts the missing and out-of-range measurements separately. The archived observation field `specification=not_run` records what the simulator campaign checked at collection time. The numerical audit runs on the saved measurements after collection.

To reproduce the numbers from the fixed directions and verify that the table has not changed, run the following from the repository root.

```sh
python3 scripts/propose_performance_limits.py --jobs 8 --out runs/proposed-limits.csv
cmp configs/performance_limits.csv runs/proposed-limits.csv
```
