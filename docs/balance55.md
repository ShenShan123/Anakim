# Balancing ICsprout55 design counts

**The draw adds 201,797 distinct ICsprout55 designs in 23 underrepresented categories.** The target of 252,452 designs is the median across ASAP7, FreePDK3, FreePDK45, GF180MCU and IHP SG13G2. SKY130 keeps all 334,844 designs. The [technology totals](performance/pretraining/technologies.csv) include validation and test rows. All additions go into training.

| Process | Previous total | Current total | Train | Validation | Test |
|---|---:|---:|---:|---:|---:|
| SKY130 | 334,844 | 334,844 | 281,876 | 22,354 | 30,614 |
| GF180MCU | 252,164 | 252,164 | 226,732 | 8,586 | 16,846 |
| IHP SG13G2 | 252,164 | 252,164 | 226,732 | 8,586 | 16,846 |
| FreePDK45 | 252,452 | 252,452 | 226,948 | 8,622 | 16,882 |
| ASAP7 | 252,520 | 252,520 | 226,988 | 8,636 | 16,896 |
| FreePDK3 | 252,520 | 252,520 | 226,988 | 8,636 | 16,896 |
| ICsprout55 | 50,655 | 252,452 | 252,004 | 184 | 264 |

The five reference kits have about 227,000 train designs each. ICsprout55 has more train designs because its original validation and test partitions remain small. The [eight evaluation cells](plan.md#holdout-designs-for-both-tests) and their support order stay fixed. All additions are eligible for both studies and the joint control.

## Measurement coverage

Of the 201,797 additions, 195,284 operate at all three points, 186,820 pass the original functional checks and **144,946 (71.83%) pass every performance limit as well**. A total of 185,326 have complete readings. The [per-circuit counts](performance/pretraining/balance55.csv) include all 605,391 observations and 8,112,654 measured final values. Of these values, 296,822 come from 27,400 observations that failed the original functional checks.

The [Phase 1](../data/releases/phase1/outcomes.csv) and [Phase 5](../data/releases/phase5/outcomes.csv) tables account for all 92,058 new missing readings. OTAs account for 82,384, including 38,669 without a phase crossing. Comparator and delay windows account for 9,308 and 242 respectively. Another 122 differential chains lacked a compression point and two LDO observations lacked a recovery crossing. These values stay masked and prevent a full pass.

## Allocation and sizing

For each category, compare the ICsprout55 count with the median on the same five reference kits. The 23 positive [gaps](performance/pretraining/balance-categories.csv) sum to 230,757 designs. The other 19 categories already met or exceeded that median. We divided the available 201,797 designs roughly in proportion to the gaps. The resulting [60 circuit budgets](../configs/spaces/balance55.json) include 109,182 Phase 1 designs and 92,615 Phase 5 designs.

Two switch cells would have exceeded the coverage of the shorter deployment schedule. We moved 528 sampler draws from the original transmission gate to the series version and moved 2,605 multiplexer draws to LDOs. The [schedule checks](performance/pretraining/sampling.csv) use the original update counts and verify coverage of every design at every point. No change to the evaluation distribution or training recipe was needed.

The [sampling code](../src/anakim/simulation/balance55.py) uses intermediate widths already characterized in [ICsprout55](icsprout55.md) and the original passive component grids. It excludes the original eight widths and rebuilds earlier draws to reject repeated geometries. Width bounds are in nm, with 100 nm length throughout. Bias is a fraction of supply. It cannot create another design from an existing geometry. All three observations retain the same design ID and split.

## Regulator design

At SS and 125 °C the highest loop gain in a separate screen of 1,024 designs apiece for four existing regulators was 35.11 dB. The [LDO requirement](performance-limits.md) is 35.9 dB. The original Miller regulator reached a median of 33.60 dB. We tested eight combinations of series devices, pass-device multiplicity and compensation at the hot and cold corners, with 192 designs per combination.

The three selected circuits place transistors in series with their gates tied. This increases the effective length of the input or mirror path while retaining the characterized single-device length. Parallel copies help maintain current. We included a 5 kΩ resistor in series with the Miller capacitor to improve the cold-corner stability margin. The reference, feedback divider, supply, loads and measurement windows are unchanged. All three remain in the [Miller regulator](../circuits/ldo/miller_pass/dut.sp) family.

| Circuit | Input devices in series per branch | Mirror devices in series per branch | Pass multiplicity | Lowest measured loop gain | Lowest phase margin |
|---|---:|---:|---:|---:|---:|
| [Stacked pair](../circuits/ldo/stacked_pair/dut.sp) | 2 | 2 | 16 | 40.91 dB | 55.20° |
| [Stacked input](../circuits/ldo/stacked_input/dut.sp) | 3 | 2 | 16 | 42.33 dB | 53.59° |
| [Stacked mirror](../circuits/ldo/stacked_mirror/dut.sp) | 2 | 3 | 8 | 41.80 dB | 50.86° |

The [production draw](performance/pretraining/balance55.csv) uses 7,680 designs per new circuit, with 43–50% bias and 1–2.2 pF compensation. All 23,040 passed every original check and all 20 numerical limits at all three points. None of the 1,053 additional original Miller designs passed the full set. Two of them lacked a recovery-band crossing at −40 °C. Their recovery times remain masked. All other valid measurements stay in training. The high pass rates reflect deliberately chosen sizing ranges and provide no estimate of manufacturing yield.

## Verification and reproduction

The three-point grid uses FF at −40 °C, TT at 25 °C and SS at 125 °C, all at 1.2 V. We reused the previously characterized device curves for this revision of the [ICsprout55 preview kit](../pdks/README.md#icsprout55-source-process). The [sizing audit](design-ranges.md) uses the same legal bounds. No new characterization, fine-tuning or target simulations were needed for this collection.

- HSPICE W-2024.09-SP1 passed the RC fixture and 18 analytical readings. The four original LDO screens took 1,844 calls and 21,848.3 summed simulator seconds, including shorter repeats after matrix reordering. The eight series-device screens took 96 calls and 1,641.0 seconds. These diagnostic runs supplied no release labels.
- For the accepted grid, 261 nominal bench checks used three standalone readings, a batch and a reverse batch each. The 1,305 accepted calls took 12,463.4 summed seconds. The [60 independent waveform runs](performance/pretraining/balance-waveforms.csv) took 575.5 seconds. They reproduced 75 readings with a maximum relative difference of 0.00274%. The largest voltage difference was 24.6 µV in the six-stage delay chain.
- The final draw reused exact pilot matches. Preliminary pilots and an earlier set of 60 traces are outside the accepted totals. The regulator launcher stopped after 212 completed batch pairs. The restart retained 433 completed calls. All 24 interrupted launches were repeated in a fresh run with identical decks, row order and IDs. The manifests link each interrupted batch to its verified replacement. The interrupted launches have no accepted elapsed times or labels.
- The 4,694 accepted calls took 349,328.2 summed simulator seconds, including license checkout. All 2,347 forward and reverse batch pairs agreed within tolerance. Among 2,844,809 paired bench rows, [126 readings differed](performance/pretraining/balance-order.csv) in 21 pairs. The largest differences were 2 × 10⁻⁹ dB and 10⁻¹⁶ V. Recomputing the affected metrics preserved every mask and numerical decision. The release uses one reading per design, point and metric. No averaging or accelerated labels entered the tables.
- Every accepted production log warned about suppressed messages from protected models. Other messages include DC paths on auxiliary nodes and the large inductors in the amplifier testbenches. All accepted sweeps completed. The [run register](measurements.md#execution-and-provenance) records the engine, version, row maps, deck hashes, raw output hashes and warning counts.

Use a separate workspace with the current code and the [parent releases](https://github.com/ShenShan123/Anakim/tree/19ddc9e/data/releases). Keep the PDK local, load the HSPICE license, and use fresh run IDs. This command sequence collects the final draw directly. The published collection ran the regulator and remaining batches separately, then replayed both with `--reuse`. The [batch sizes](../configs/spaces/balance55_batches.json) are independent of worker count.

```sh
python3 scripts/qualify.py --run-id balanced-rc --spice-only
python3 scripts/check_measures.py --run-id balanced-fixtures
python3 scripts/collect_benchmarks.py --balance55 --pilot --run-id balanced-qual --jobs 12
python3 scripts/check_extension_waves.py --balance55 --pilot balanced-qual --run-id balanced-traces --jobs 8
python3 scripts/check_extension_waves.py --balance55 --pilot balanced-qual --run-id balanced-traces --verify
python3 scripts/collect_benchmarks.py --balance55 --run-id balanced-grid --jobs 24
python3 scripts/datasets.py --balance55 balanced-grid balanced-qual --jobs 12 \
    --audit-training runs/balanced-training.csv
```

Run IDs and elapsed times differ across runs. Use the pinned published manifests to reproduce the [pretraining audit](pretraining.md#verification).
