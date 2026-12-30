# Pretraining data and operating checks

**The original releases had 20 of 42 categories below 50% working designs.** The same 20 fell short in both training pools. We simulated 39,696 additional ICsprout55 designs and separated basic operation from tighter accuracy limits in seven categories. The original HSPICE measurements, flags and evaluation splits remain intact.

[Results by category](performance/pretraining/categories.csv) · [Results by category and process](performance/pretraining/processes.csv) · [New designs by circuit](performance/pretraining/reliability.csv) · [Holdouts](plan.md#holdout-designs-for-both-tests)

![Working share before collection, after new simulations and after applying the current operating limits](performance/pretraining/operation.svg)

## How to read the audit

Count a distinct design once. It must work at −40, 25 and 125 °C with its recorded process corner and supply. Missing, repeated or split observations fail verification. A timeout without evidence leaves operation unknown. Every eligible design stays in training, including valid measurements from failed circuits. The operating checks are independent of specification compliance, which remains unevaluated.

The [Phase 1](../data/releases/phase1/design_checks.csv) and [Phase 5](../data/releases/phase5/design_checks.csv) counts are by topology, process and split. In the category report, `before_working` uses the earlier draw and limits. `original_working` applies the old limits to all designs including additions. `working` applies the current checks to all designs. `added` and `added_working` isolate the new draw. The 50% decision uses the exact counts. For eligible measurements and missing masks, see [cross-technology](performance/pretraining/technology-coverage.csv) and [cross-topology](performance/pretraining/topology-coverage.csv).

| Population | Working designs | Total designs | Lowest category | Lowest rate |
|---|---:|---:|---|---:|
| Both releases | 997,155 | 1,640,308 | `opamp` | 50.13% |
| All train partitions | 894,854 | 1,459,460 | `opamp` | 50.62% |
| Cross-technology | 613,143 | 1,005,484 | `mux` | 50.65% |
| Cross-topology | 868,119 | 1,377,236 | `dac` | 53.21% |

**Thirteen categories crossed 50% with new measurements alone.** The seven in the table below still fall short under the original checks. Of 39,696 additions, 38,771 passed the original checks at all three points. The other 925 were 899 samplers and 26 multiplexers. All additions passed the basic operating checks. On the original 1,600,612 designs, relaxing the limits added 165,270 passes. No original pass was lost.

The cross-technology pool has 31 of 163 category–process pairs below 50%, including five with no working designs. The cross-topology pool has 57 of 247 below 50%, including 24 with no working designs. All 39,696 additions come from a single 55 nm process. They improve coverage unevenly across processes.

The threshold applies to each category across eligible processes. Inspect the per-process report before using a particular kit. Counts reflect deliberate sampling of promising settings and provide no estimate of manufacturing yield.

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
| Multiplexer | 8% error at the three output levels | Allow 27.5% error for the 20% and 80% inputs, leaving clearance around midrail. Require at least 24% separation from both lows and an active high branch. |

These tests permit weak followers, lossy switches and regulators with imperfect regulation. Stability margin, linearity, noise and application limits still require their own checks. All measured targets, missing-value masks and model accuracy thresholds stay unchanged.

## Additional measurements

The [draw](../configs/spaces/reliability.json) covers 21 circuits in 16 categories. All additions are frozen train rows. We used the original fixtures with new geometries, retaining the initial conditions and loading of the earlier repairs. [The sampler](../src/anakim/simulation/reliability.py) excludes every original width and rejects unbound device sizes. Geometry groups omit bias. Related circuits sharing sizes stay in one split.

- The 10 nm grid fills the gaps between the original eight [ICsprout55 widths](../pdks/README.md#icsprout55-source-process). Widths remain within 200–1,000 nm at 100 nm length. The 73 new widths yielded 2,190 independent gate-current measurements and 4,380 checks of device multiplicity. Individual and reordered sweeps agreed with printed currents.
- Six sample banks use complementary switches with [series isolation](../circuits/samplebank/series_hold_bank/dut.sp), [dummy devices](../circuits/samplebank/dummy_hold_bank/dut.sp), [a grounded midpoint during hold](../circuits/samplebank/shunted_hold_bank/dut.sp), [input filtering](../circuits/samplebank/filtered_hold_bank/dut.sp), [split storage](../circuits/samplebank/split_hold_bank/dut.sp) or [three switches](../circuits/samplebank/isolated_hold_bank/dut.sp). The same hold windows cover both sampled levels.
- The other new circuits use a [diode bias](../circuits/biasref/diode_bias/dut.sp), [clocked bias storage](../circuits/clockbank/clock_hold/dut.sp), [damped LC load](../circuits/lcstage/damped_control/dut.sp), [resistive RF feedback](../circuits/rfstage/rf_shunt/dut.sp) and [AC-coupled differential drive](../circuits/pa/ac_push_pull/dut.sp). The RF checks measure specified time windows only.
- Seven [earlier repairs](functional.md) received new width pairs. The receiver and transmitter favor larger devices to improve weak hot-corner signals. The Miller follower uses 43–49% bias and 0.47–1 pF compensation. The transmission-gate sampler and multiplexer use smaller source resistances and capacitors to settle within the existing time windows.

### Simulator evidence

HSPICE W-2024.09-SP1 passed the RC fixture and 18 analytic checks. The 37 nominal bench tests each used three individual readings, a batch and its reverse. The [21 independent traces](performance/pretraining/waveforms.csv) checked 45 readings including sampled steps, RF tone amplitudes and tank swing. Both sweep orders were checked across all three operating points. The [batch limits](../configs/spaces/reliability_solvers.json) control runtime.

All 1,236 production calls completed and contributed 119,088 operating-point observations and 1,551,312 measured final values. The 231 device checks, 185 pilot calls, 21 waveform runs and production sweeps took 1,880.4, 1,471.1, 197.0 and 40,041.3 summed simulator seconds respectively, including license checkout. These totals count accepted runs once and exclude separate analytic checks, preliminary screens and the first RC attempt that failed at license checkout. All production logs contained warnings. These include suppressed messages from protected models, auxiliary source terminations and the large DC clamp inductors in the op-amp AC bench. No accelerated labels entered the releases.

## Verification

Run these commands from the repository root. The first rebuilds the operating counts from the category tables and audit probes. The remaining checks verify support ordering, training schedules, sizing bounds and the eligible source measurements.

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

To reproduce the collection, start in a separate workspace with the [parent releases](https://github.com/ShenShan123/Anakim/tree/82904ed/data/releases), the [qualified 55 nm kit](../pdks/README.md#icsprout55-source-process) and a working HSPICE license. Use fresh IDs. The published collection reused exact pilot and sweep matches from earlier runs. Run names and elapsed time can differ.

```sh
python3 scripts/qualify.py --run-id audit-rc --spice-only
python3 scripts/check_measures.py --run-id audit-analytic
python3 scripts/characterize_icsprout55.py --infill --qualification ics55-rc-ota-local --run-id audit-widths --jobs 8
python3 scripts/characterize_icsprout55.py --infill --qualification ics55-rc-ota-local --run-id audit-parallel --parallel audit-widths
python3 scripts/collect_benchmarks.py --reliability --pilot --run-id audit-qual --jobs 8
python3 scripts/check_extension_waves.py --reliability --pilot audit-qual --run-id audit-wave --jobs 8
python3 scripts/collect_benchmarks.py --reliability --run-id audit-grid --jobs 12 \
    --settings configs/spaces/reliability_solvers.json
python3 scripts/datasets.py --reliability audit-grid audit-qual audit-widths audit-parallel \
    --audit-training runs/audit-training.csv --jobs 12
```

## Pretraining

[Both frozen models](foundations.md) were trained after the category checks passed. The [source rosters](performance/pretraining/audit.json) use the same pinned releases. [Schedule replay](performance/pretraining/sampling.csv) checks every design at each of its three points before fitting. The fixed recipe uses the earlier validation choice of device-current attention with matched task weight 12 and 90% requested-output sampling. Each independent fit uses 48,000 updates in a single schedule, matching the earlier total of 38,400 plus 9,600. The same seed controls initial weights and sampling for comparability. Each process constructs a fresh predictor with no parent checkpoint.

```sh
for axis in technology topology; do
    python3 scripts/transfer_axes.py --axis "$axis" --runs matched_both --seeds 20261221 \
        --out runs/foundations --device cuda:0
done
python3 scripts/report_foundations.py --fits runs/foundations --out runs/foundations/report --device cuda:0
```

The [scoring command](../scripts/report_foundations.py) verifies the sampled designs and the fixed panel, exports both models and evaluates frozen predictions at all six budgets. The [inference example](architecture.md#use-the-frozen-checkpoint) loads one exported checkpoint at a time.
