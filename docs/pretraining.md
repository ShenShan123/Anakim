# Pretraining data and design quality

**All 42 categories pass all three requirements in the releases, all training partitions and both transfer studies.** The lowest full performance pass rate is 13.59%. No [approved limit](performance-limits.md) was relaxed. The [ICsprout55 expansion](balance55.md) added 201,797 training designs and 8,112,654 measured final values. Every previous design and [holdout assignment](plan.md#holdout-designs-for-both-tests) stays in place.

[By category](performance/pretraining/categories.csv) · [By category and process](performance/pretraining/processes.csv) · [Before and after](performance/pretraining/full-performance.csv) · [New designs by circuit](performance/pretraining/balance55.csv) · [Technology balance](performance/pretraining/technologies.csv)

## How to read the audit

Count a distinct design once. It must pass at −40, 25 and 125 °C with its recorded process corner and supply. Missing, repeated or split operating points fail verification. A timeout without evidence leaves operation unknown. Keep all eligible train designs and all valid measurements, including those from failed circuits.

| Minimum in every category | Test at all three points | Design field |
|---|---|---|
| 10% full performance | Pass every original functional check and every applicable [numerical limit](../configs/performance_limits.csv). Missing measurements prevent a pass. Three design-wide metrics apply once at nominal PVT. | `full_pass` |
| 25% strict functionality | Pass all original, unrelaxed functional checks. | `original_working` |
| 50% basic operation | Show an operating response under the [basic checks](#operating-checks), including the previous relaxations in seven categories. | `working` |

Use [Phase 1](../data/releases/phase1/design_checks.csv) and [Phase 5](../data/releases/phase5/design_checks.csv) for counts by topology, process and split. The [audit](../src/anakim/dataset/operation.py) compares integer counts without rounding. For each threshold the shortfall is the fewest additional designs needed if every addition passes, allowing for growth of the denominator.

| Population | Designs | Full passes | Lowest full rate | Lowest strict rate | Lowest basic rate |
|---|---:|---:|---|---|---|
| Both releases | 1,849,116 | 677,426 | Op-amp 13.59% | Sampler 26.70% | Pass bank 50.86% |
| All train partitions | 1,668,268 | 627,594 | Op-amp 14.56% | Sampler 28.40% | Op-amp 56.57% |
| Cross-technology | 1,214,292 | 517,471 | Op-amp 18.17% | Sampler 29.40% | Multiplexer 55.57% |
| Cross-topology | 1,586,044 | 623,994 | Op-amp 16.68% | Sampler 28.40% | Pass bank 57.44% |

## Full performance results

With the same [591 numerical limits](performance-limits.md), only op-amps and LDOs were below 10% before the new measurements. A design with all measurements present can still fail. Across both releases 1,518,545 designs have complete readings, 690,465 satisfy the numerical limits and 677,426 also pass the original functional checks. The overall full pass rate rose from 532,480 of 1,647,319 (32.32%) to 677,426 of 1,849,116 (36.64%).

| Category | Full passes before | Full passes in new draw | Full passes now |
|---|---:|---:|---:|
| LDO | 4,834 / 149,988 (3.22%) | 23,040 / 24,093 | 27,874 / 174,081 (16.01%) |
| Op-amp | 12,012 / 159,080 (7.55%) | 12,192 / 19,078 | 24,204 / 178,158 (13.59%) |

Phase margin was the most common missed limit in both categories among originally functional joint-control training designs. [Three new Miller regulator variants](balance55.md#regulator-design) improved hot-corner loop gain. Of the new op-amps, 3,212 two-stage Miller, 5,708 nulling-resistor and 3,272 split-source designs passed. All 5,000 new push-pull examples missed the 1 kHz supply rejection limit. Their valid measurements stay available.

![Full performance rates in all 42 categories and four populations](performance/pretraining/full-performance.svg)

The minimum applies by category across eligible processes. In the [process breakdown](performance/pretraining/processes.csv), 62 of 247 release pairs are below 10%, including 41 with zero full passes. All 42 categories on ICsprout55 alone reach 10%. The lowest rate there is 1,134 of 10,774 differential chains (10.53%). This is targeted sampling, so the rates cannot estimate manufacturing yield or performance beyond the recorded testbenches.

## Sampler and multiplexer measurements

This earlier round established the 25% original functional minimum before the [technology expansion](balance55.md). Only samplers and multiplexers fell short. The table compares the draws immediately before and after those 7,011 designs, using the same limits. Neither category contains a held-out cluster, so their all-train and cross-topology counts coincide.

| Population | Sampler before | Sampler after | Multiplexer before | Multiplexer after |
|---|---:|---:|---:|---:|
| Both releases | 16,118 / 77,784 (20.72%) | 21,393 / 83,259 (25.69%) | 19,162 / 77,784 (24.63%) | 20,677 / 79,320 (26.07%) |
| All train partitions | 13,641 / 63,924 (21.34%) | 18,916 / 69,399 (27.26%) | 16,299 / 63,924 (25.50%) | 17,814 / 65,460 (27.21%) |
| Cross-technology | 8,486 / 43,940 (19.31%) | 13,761 / 49,415 (27.85%) | 10,189 / 43,940 (23.19%) | 11,704 / 45,476 (25.74%) |
| Cross-topology | 13,641 / 63,924 (21.34%) | 18,916 / 69,399 (27.26%) | 16,299 / 63,924 (25.50%) | 17,814 / 65,460 (27.21%) |

The [draw](../configs/spaces/strict_switches.json) used three existing circuits on ICsprout55 for the first time. Short tracking windows favor smaller capacitors and source resistances. Higher leakage resistance helps retain charge. The series sampler uses a smaller maximum capacitor because its two switches increase path resistance. All values come from the [existing passive grids](../configs/spaces/phase5-v3.json) and 73 previously characterized widths at 100 nm length. We kept all three new cells in train.

| Circuit | Strict passes | Designs | Settings |
|---|---:|---:|---|
| [Dummy-switch sampler](../circuits/sampler/dummy_hold/dut.sp) | 3,195 | 3,285 | 0.1–1.6 kΩ source, 0.1–0.4 pF storage, 5–20 MΩ leakage |
| [Series sampler](../circuits/sampler/series_hold/dut.sp) | 2,080 | 2,190 | 0.1–1.6 kΩ source, 0.1–0.2 pF storage, 5–20 MΩ leakage |
| [T-switch multiplexer](../circuits/mux/t_switch_mux/dut.sp) | 1,515 | 1,536 | 0.1–0.8 kΩ source, 0.025–0.1 pF storage, 160–1,280 kΩ load |

**All 221 misses occurred at SS, 125 °C and 1.2 V.** Each of the 200 failing samplers exceeded 5% acquisition error. Of those, 166 also exceeded 5% hold error. None failed the 2% droop check. All used widths of 210–310 nm with the largest capacitor in their draw. The 21 multiplexers exceeded the 8% level error limit. All passed the branch check. The [original measurement code](../src/anakim/performance/interfaces.py) compares voltage errors with these fractions of supply.

### Switch verification

HSPICE W-2024.09-SP1 passed the RC check and 18 analytic readings. A preliminary screen measured the first 400 training designs per circuit at all three points. The 18 screening calls took 193.1 summed simulator seconds. All timing totals below include license checkout and exclude the initial RC attempt that failed to connect to the license server. We simulated these designs again with the complete draw and counted them once. The screen contributed no release labels.

- All 16 nominal benches passed three standalone runs, a batch and its reverse. The 80 calls took 589.3 seconds. Three separate waveform runs took 21.2 seconds. The [seven reconstructed voltages](performance/pretraining/switch-waveforms.csv) matched within 0.72 nV.
- The [production batches](../configs/spaces/strict_switches_solvers.json) used 246 calls and 8,200.2 summed seconds. All 109,773 bench rows agreed exactly between orders. Each job warned about suppressed protected-model messages. Six also warned of low free memory. All completed with matching row IDs and readings. No new device characterization or accelerated simulation was needed.

The 21,033 new observations contain all 285,246 eligible final measurements. The releases retain all 3,052 measurements from the 221 observations that failed an original check. The screen and the production run gave the same functionality flag at all 3,600 shared points.

## Operating checks

All 42 categories retain their original observation-level `functionality` column for replay. Use [`Dataset.design_status`](../src/anakim/dataset/phases.py) for the current design decision. For 35 categories it requires three original passes. For the seven below, the [operating checks](../src/anakim/dataset/operation.py) permit lower accuracy while testing for the intended response. Voltage percentages refer to the actual supply. The training distributions informed these limits. They are screening choices for this collection.

| Category | Original limit | Current operating check |
|---|---|---|
| Op-amp | 5% tracking error, step gain 0.7–1.3, 2% late ripple | Track the 60% and 70% levels within 10%. Gain must be 0.3–2. Late ripple must stay within 7.5% and within the observed step. A flat or reversed response fails. |
| LDO | Both levels within 5% of the 70% target, 3% ripple | Both levels within 12% of the target, at most 12% load shift and 6% ripple. This checks regulation under the load step. |
| Buck | Each of five cycle means within 7.5% of midrail | Allow 10% error in each cycle. Retain positive input power, at least 60% switch swing and at most 20% ripple. |
| Differential | Step gain at least 1 | Accept attenuation down to 0.4. Retain stage activity, output sign reversal, correct polarity and 2% rail clearance. |
| Converter | Output ratio 0.40–0.52 | Allow 0.375–0.52 for loaded conversion. Retain positive input power, 10% ripple and 2% settling limits. |
| Sampler | 5% acquisition and hold errors, 2% droop | Require track and held high at or above midrail and held low at or below it, inside the rails. Retain at least half the applied 50% step, with at most 7.5% droop. |
| Multiplexer | 8% error at the three output levels, high branch above midrail | Allow 27.5% error for the 20% and 80% inputs, leaving clearance around midrail. Require at least 24% separation from both lows and an active high branch. |

These tests permit weak followers, lossy switches and regulators with imperfect regulation. Stability margin, linearity, noise and application limits still require their own checks. All measured targets, missing-value masks and model accuracy thresholds stay unchanged.

## Additional measurements

Before the switch campaign, an earlier draw targeted 20 categories below 50% operation. Thirteen crossed 50% with new measurements alone. The seven above needed relaxed checks to reach 50% in that draw. After the latest expansion, converters reach 53.37% on the original checks. The other six still need the basic checks for the 50% requirement. Of 39,696 earlier additions, 38,771 passed the original checks at all three points. The other 925 were 899 samplers and 26 multiplexers. All passed the basic checks.

![Strict and basic pass rates for the 20 categories originally below 50%](performance/pretraining/operation.svg)

In the chart and [category report](performance/pretraining/categories.csv), “Before” uses the original limits on the 1,600,612 designs before the three targeted draws. The `added`, `added_working`, `added_original` and `added_full` counts cover all three together. “Strict” applies the original checks to all designs. “Basic” uses the relaxed checks in the seven categories above. No original pass was lost.

The [earlier draw](../configs/spaces/reliability.json) covers 21 circuits in 16 categories. All additions are frozen train rows. We used the original fixtures with new geometries, retaining the initial conditions and loading of the earlier repairs. [The sampler](../src/anakim/simulation/reliability.py) excludes every original width and rejects unbound device sizes. Geometry groups omit bias. Related circuits sharing sizes stay in one split.

- The 10 nm grid fills the gaps between the original eight [ICsprout55 widths](../pdks/README.md#icsprout55-source-process). Widths remain within 200–1,000 nm at 100 nm length. The 73 new widths yielded 2,190 independent gate-current measurements and 4,380 checks of device multiplicity. Individual and reordered sweeps agreed with printed currents.
- Six sample banks use complementary switches with [series isolation](../circuits/samplebank/series_hold_bank/dut.sp), [dummy devices](../circuits/samplebank/dummy_hold_bank/dut.sp), [a grounded midpoint during hold](../circuits/samplebank/shunted_hold_bank/dut.sp), [input filtering](../circuits/samplebank/filtered_hold_bank/dut.sp), [split storage](../circuits/samplebank/split_hold_bank/dut.sp) or [three switches](../circuits/samplebank/isolated_hold_bank/dut.sp). The same hold windows cover both sampled levels.
- The other new circuits use a [diode bias](../circuits/biasref/diode_bias/dut.sp), [clocked bias storage](../circuits/clockbank/clock_hold/dut.sp), [damped LC load](../circuits/lcstage/damped_control/dut.sp), [resistive RF feedback](../circuits/rfstage/rf_shunt/dut.sp) and [AC-coupled differential drive](../circuits/pa/ac_push_pull/dut.sp). The RF checks measure specified time windows only.
- Seven [earlier repairs](functional.md) received new width pairs. The receiver and transmitter favor larger devices to improve weak hot-corner signals. The Miller follower uses 43–49% bias and 0.47–1 pF compensation. The transmission-gate sampler and multiplexer use smaller source resistances and capacitors to settle within the existing time windows.

### Simulator evidence

For the earlier draw, HSPICE W-2024.09-SP1 passed the RC fixture and 18 analytic checks. The 37 nominal bench tests each used three individual readings, a batch and its reverse. The [21 independent traces](performance/pretraining/waveforms.csv) checked 45 readings including sampled steps, RF tone amplitudes and tank swing. Both sweep orders were checked across all three operating points. The [batch limits](../configs/spaces/reliability_solvers.json) control runtime.

All 1,236 production calls completed and contributed 119,088 operating-point observations and 1,551,312 measured final values. The 231 device checks, 185 pilot calls, 21 waveform runs and production sweeps took 1,880.4, 1,471.1, 197.0 and 40,041.3 summed simulator seconds respectively, including license checkout. These totals count accepted runs once and exclude separate analytic checks, preliminary screens and the first RC attempt that failed at license checkout. All production logs contained warnings. These include suppressed messages from protected models, auxiliary source terminations and the large DC clamp inductors in the op-amp AC bench. No accelerated labels entered the releases.

## Verification

Run these commands from the repository root. The first rebuilds all three pass counts from the category tables and audit probes. The remaining checks verify support ordering, training schedules, sizing bounds and the eligible source measurements.

```sh
out=runs/pretraining-checks
mkdir -p "$out"
python3 scripts/datasets.py --audit-training "$out/training.csv" --jobs 12
python3 scripts/report_extension.py --out "$out"
python3 scripts/propose_performance_limits.py --jobs 8 --out "$out/limits.csv"
cmp configs/performance_limits.csv "$out/limits.csv"
python3 scripts/audit_design_ranges.py --out "$out/ranges.csv"
python3 scripts/audit_transfer_variants.py > "$out/variants.csv"
for axis in joint technology topology; do
    python3 scripts/audit_focus.py --critical --axis "$axis" --out "$out/$axis"
    cmp "$out/$axis/queries.json" docs/performance/challenge/queries.json
done
python3 -m unittest discover -s tests
```

For the latest collection, see [ICsprout55 reproduction](balance55.md#verification-and-reproduction). To reproduce the earlier switch collection, start in a separate workspace with the [parent release data](https://github.com/ShenShan123/Anakim/tree/3447eeb/data/releases), the [switch collection scripts](https://github.com/ShenShan123/Anakim/tree/19ddc9e), the [qualified ICsprout55 kit](../pdks/README.md#icsprout55-source-process) and a working HSPICE license. Use fresh run IDs. The published grid used 20 jobs. Exact simulator times can differ.

```sh
python3 scripts/qualify.py --run-id audit-rc --spice-only
python3 scripts/check_measures.py --run-id audit-analytic
python3 scripts/collect_benchmarks.py --strict-switches --pilot --run-id audit-qual --jobs 12
python3 scripts/check_extension_waves.py --strict-switches --pilot audit-qual --run-id audit-wave --jobs 3
python3 scripts/check_extension_waves.py --strict-switches --pilot audit-qual --run-id audit-wave --jobs 3 --verify
python3 scripts/collect_benchmarks.py --strict-switches --run-id audit-grid --jobs 20 \
    --settings configs/spaces/strict_switches_solvers.json
python3 scripts/datasets.py --strict-switches audit-grid audit-qual --jobs 12 \
    --audit-training runs/audit-training.csv
```

The [earlier collection procedure](https://github.com/ShenShan123/Anakim/blob/3447eeb/docs/pretraining.md#verification) covers the 39,696 designs and the device characterization. Each publication records its own run IDs and times. The training scripts require the published manifest hashes.

## Pretraining

[Both frozen models](full-transfer.md) were trained after the category checks passed. The [source rosters](performance/pretraining/audit.json) use the same pinned releases. [Schedule replay](performance/pretraining/sampling.csv) checks every design at each of its three points before fitting. The fixed recipe uses the earlier validation choice of device-current attention with matched task weight 12 and 90% requested-output sampling. Each independent fit uses 48,000 updates in a single schedule, matching the earlier total of 38,400 plus 9,600. The same seed controls initial weights and sampling for comparability. Each process constructs a fresh predictor with no parent checkpoint.

```sh
for axis in technology topology; do
    python3 scripts/transfer_axes.py --axis "$axis" --runs matched_both --seeds 20261221 \
        --out runs/full-transfer --device cuda:0
done
python3 scripts/report_foundations.py --fits runs/full-transfer --out runs/full-transfer/report --device cuda:0
```

The [scoring command](../scripts/report_foundations.py) verifies the sampled designs and the fixed panel, exports both models and evaluates frozen predictions at all six budgets. The [inference example](architecture.md#use-the-frozen-checkpoint) loads one exported checkpoint at a time.
