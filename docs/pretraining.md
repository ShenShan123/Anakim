# Pretraining data and operating checks

**All 42 categories meet both minimums in all four populations.** At least 25% of designs pass every original check at all three points, and at least 50% pass the basic operating checks. We added 7,011 ICsprout55 training designs. Of these, 6,790 passed strictly and all 7,011 operated. No limit, earlier measurement or [holdout design](plan.md#holdout-designs-for-both-tests) changed.

[Results by category](performance/pretraining/categories.csv) · [By category and process](performance/pretraining/processes.csv) · [New designs by circuit](performance/pretraining/switches.csv) · [Earlier additions](performance/pretraining/reliability.csv)

## How to read the audit

Count each distinct design once. It must pass at −40, 25 and 125 °C with its recorded process corner and supply. Missing, repeated or split observations fail verification. A timeout without evidence leaves operation unknown. Every eligible training design stays in the pool, including valid measurements from failed circuits.

- **Strict** requires three original `functional` flags. This is `original_working` in [Phase 1](../data/releases/phase1/design_checks.csv) and [Phase 5](../data/releases/phase5/design_checks.csv). Application-specific limits remain unevaluated, with `specification=not_run`.
- **Basic** requires three operating responses. The `working` count uses [relaxed performance limits](#operating-checks) in seven categories.
- The [audit](../src/anakim/dataset/operation.py) compares exact counts in each category. The `strict_fraction` and `working_fraction` columns report the rates. The `strict_shortfall` and `shortfall` columns give the minimum number of additional passing designs needed if every addition passes. The denominator grows with each added design.

| Population | Total designs | Strict passes | Lowest strict rate | Basic passes | Lowest basic rate |
|---|---:|---:|---|---:|---|
| Both releases | 1,647,319 | 837,750 | Sampler 25.69% | 1,004,166 | Op-amp 50.13% |
| All train partitions | 1,466,471 | 755,660 | Mux 27.21% | 901,865 | Op-amp 50.62% |
| Cross-technology | 1,012,495 | 521,896 | Mux 25.74% | 620,154 | DAC 51.22% |
| Cross-topology | 1,384,247 | 733,799 | Mux 27.21% | 875,130 | DAC 53.21% |

The minimums apply across eligible processes in each category. In [cross-technology](performance/pretraining/technology-coverage.csv), 25 of 163 category–process pairs fall below 25% strict and 31 fall below 50% basic. In [cross-topology](performance/pretraining/topology-coverage.csv), the counts are 46 and 57 of 247. Five and 24 pairs respectively have zero strict passes. Both rounds of targeted sampling used a single 55 nm process. These rates describe the selected designs and cannot estimate manufacturing yield.

## Sampler and multiplexer measurements

Only samplers and multiplexers fell below the new strict minimum. The table compares the previous draw with the expanded one under identical checks. Neither category contains a held-out cluster, so their all-train and cross-topology counts coincide.

| Population | Sampler before | Sampler now | Multiplexer before | Multiplexer now |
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

Before the switch campaign, an earlier draw targeted 20 categories below 50% operation. Thirteen crossed 50% with new measurements alone. The seven above still need the relaxed checks to reach 50%. Of 39,696 earlier additions, 38,771 passed the original checks at all three points. The other 925 were 899 samplers and 26 multiplexers. All passed the basic checks.

![Strict and basic pass rates for the 20 categories originally below 50%](performance/pretraining/operation.svg)

In the chart and [category report](performance/pretraining/categories.csv), “Before” uses the original limits on the 1,600,612 designs before either targeted draw. The `added`, `added_working` and `added_original` counts cover both draws together. “Strict” applies the original checks to all designs. “Basic” uses the relaxed checks in the seven categories above. No original pass was lost.

The [earlier draw](../configs/spaces/reliability.json) covers 21 circuits in 16 categories. All additions are frozen train rows. We used the original fixtures with new geometries, retaining the initial conditions and loading of the earlier repairs. [The sampler](../src/anakim/simulation/reliability.py) excludes every original width and rejects unbound device sizes. Geometry groups omit bias. Related circuits sharing sizes stay in one split.

- The 10 nm grid fills the gaps between the original eight [ICsprout55 widths](../pdks/README.md#icsprout55-source-process). Widths remain within 200–1,000 nm at 100 nm length. The 73 new widths yielded 2,190 independent gate-current measurements and 4,380 checks of device multiplicity. Individual and reordered sweeps agreed with printed currents.
- Six sample banks use complementary switches with [series isolation](../circuits/samplebank/series_hold_bank/dut.sp), [dummy devices](../circuits/samplebank/dummy_hold_bank/dut.sp), [a grounded midpoint during hold](../circuits/samplebank/shunted_hold_bank/dut.sp), [input filtering](../circuits/samplebank/filtered_hold_bank/dut.sp), [split storage](../circuits/samplebank/split_hold_bank/dut.sp) or [three switches](../circuits/samplebank/isolated_hold_bank/dut.sp). The same hold windows cover both sampled levels.
- The other new circuits use a [diode bias](../circuits/biasref/diode_bias/dut.sp), [clocked bias storage](../circuits/clockbank/clock_hold/dut.sp), [damped LC load](../circuits/lcstage/damped_control/dut.sp), [resistive RF feedback](../circuits/rfstage/rf_shunt/dut.sp) and [AC-coupled differential drive](../circuits/pa/ac_push_pull/dut.sp). The RF checks measure specified time windows only.
- Seven [earlier repairs](functional.md) received new width pairs. The receiver and transmitter favor larger devices to improve weak hot-corner signals. The Miller follower uses 43–49% bias and 0.47–1 pF compensation. The transmission-gate sampler and multiplexer use smaller source resistances and capacitors to settle within the existing time windows.

### Simulator evidence

For the earlier draw, HSPICE W-2024.09-SP1 passed the RC fixture and 18 analytic checks. The 37 nominal bench tests each used three individual readings, a batch and its reverse. The [21 independent traces](performance/pretraining/waveforms.csv) checked 45 readings including sampled steps, RF tone amplitudes and tank swing. Both sweep orders were checked across all three operating points. The [batch limits](../configs/spaces/reliability_solvers.json) control runtime.

All 1,236 production calls completed and contributed 119,088 operating-point observations and 1,551,312 measured final values. The 231 device checks, 185 pilot calls, 21 waveform runs and production sweeps took 1,880.4, 1,471.1, 197.0 and 40,041.3 summed simulator seconds respectively, including license checkout. These totals count accepted runs once and exclude separate analytic checks, preliminary screens and the first RC attempt that failed at license checkout. All production logs contained warnings. These include suppressed messages from protected models, auxiliary source terminations and the large DC clamp inductors in the op-amp AC bench. No accelerated labels entered the releases.

## Verification

Run these commands from the repository root. The first rebuilds the strict and basic counts from the category tables and audit probes. The remaining checks verify support ordering, training schedules, sizing bounds and the eligible source measurements.

```sh
out=runs/pretraining-checks
mkdir -p "$out"
python3 scripts/datasets.py --audit-training "$out/training.csv" --jobs 12
python3 scripts/report_extension.py --out "$out"
python3 scripts/audit_design_ranges.py --out "$out/ranges.csv"
python3 scripts/audit_transfer_variants.py > "$out/variants.csv"
for axis in joint technology topology; do
    python3 scripts/audit_focus.py --critical --axis "$axis" --out "$out/$axis"
    cmp "$out/$axis/queries.json" docs/performance/challenge/queries.json
done
python3 -m unittest discover -s tests
```

To reproduce the switch collection, start in a separate workspace with the [parent release data](https://github.com/ShenShan123/Anakim/tree/3447eeb/data/releases), the current scripts, the [qualified ICsprout55 kit](../pdks/README.md#icsprout55-source-process) and a working HSPICE license. Use fresh run IDs. The published grid used 20 jobs. Exact simulator times can differ.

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

[Both frozen models](strict-transfer.md) were trained after the category checks passed. The [source rosters](performance/pretraining/audit.json) use the same pinned releases. [Schedule replay](performance/pretraining/sampling.csv) checks every design at each of its three points before fitting. The fixed recipe uses the earlier validation choice of device-current attention with matched task weight 12 and 90% requested-output sampling. Each independent fit uses 48,000 updates in a single schedule, matching the earlier total of 38,400 plus 9,600. The same seed controls initial weights and sampling for comparability. Each process constructs a fresh predictor with no parent checkpoint.

```sh
for axis in technology topology; do
    python3 scripts/transfer_axes.py --axis "$axis" --runs matched_both --seeds 20261221 \
        --out runs/strict-transfer --device cuda:0
done
python3 scripts/report_foundations.py --fits runs/strict-transfer --out runs/strict-transfer/report --device cuda:0
```

The [scoring command](../scripts/report_foundations.py) verifies the sampled designs and the fixed panel, exports both models and evaluates frozen predictions at all six budgets. The [inference example](architecture.md#use-the-frozen-checkpoint) loads one exported checkpoint at a time.
