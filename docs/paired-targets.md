# Auditing the datasets and completing the two target processes

This report describes the historical 220-topology experiment. The [current challenge](challenge.md) tests four variants and uses all other topologies for pretraining on the source processes. The released measurements and design splits are unchanged.

**All 42 categories now have test designs on both ASAP7 and FreePDK3.** The [frozen selection](../configs/spaces/paired_targets.json) adds two process cells for each of 18 existing schematics. The previous 202 topologies retain their queries and fold assignments. The [rotating study](systems.md#test-results) reports results on the expanded population.

The [subsequent audit](systems.md#data-audit) reproduces the stored totals and separates the seven internal transmitter quantities from the final circuit metrics. No stored measurements changed.

## What the audit found

The original row-by-row audit reproduced the published 169 category–process records exactly. It verified 4,775,328 observations, 1,591,776 designs, 1,485,016 geometry groups, all paired audit joins, the graph and sizing bindings, and 61,275,954 measured values. It found no reason to relabel the existing measurements. Small nonzero voltages and measurements from nonfunctional circuits still count.

Three problems affected evaluation.

- Eighteen categories had no observations on either target kit. The broader test therefore omitted 252 of 595 category–metric combinations.
- The reporting code lacked units for `gain_1khz`, `gain_at_tone`, `gain_10ghz` and `reflection_magnitude`. It mislabeled current gain, transducer gain and tuning slope. The [unit lookup](../src/anakim/dataset/joint.py) now checks all registered targets. Current gain is A/A, transducer gain and reflection magnitude are dimensionless, and tuning slope is Hz/V.
- The paired loader assumed at most ten device types. The PA and transmitter contain magnetically coupled windings. The [encoder input](../src/anakim/dataset/asap7.py) now preserves the ordered winding endpoints in a separate eleventh channel for every batch. This channel is absent from the pretraining circuits, so its use on the new targets remains an extrapolation.

The [training audit](../src/anakim/dataset/trainability.py) also verifies that each device-condition ID maps to one kit, revision, corner, temperature and voltage. It checks the model names, size units, length, eight sizes, drain and body biases and five gate voltages before ranking the curve samples.

## New HSPICE measurements

Each selected schematic reuses its parent DUT, bench, seed, eight characterized widths or fin counts and process-specific bias limits. The seven AICircuit fixtures use 24/4/4 train, validation and test designs. The eleven other fixtures use 8/2/2. We chose the schematics and froze the process-specific draws before measuring them. The [coverage table](paired-coverage.csv) gives all 36 cells. Each design has three [operating conditions](dataset.md#processes-and-operating-conditions).

| Process | Designs | Train | Validation | Test | PVT rows | Measured / eligible | Nonfunctional rows |
|---|---:|---:|---:|---:|---:|---:|---:|
| ASAP7 | 356 | 256 | 50 | 50 | 1,068 | 16,092 / 16,092 | 537 |
| FreePDK3 | 356 | 256 | 50 | 50 | 1,068 | 16,092 / 16,092 | 532 |

All 2,136 added observations completed. The current-input stages `currentport` and `currentstage` and the receiver failed every functionality check on both kits. Seven transmitter observations passed. The finite-window responses can be scored for regression. These counts do not establish functional RF performance or yield.

The [publisher](../src/anakim/dataset/benchmarks.py) appended compressed members to the existing category and audit files. We checked that each of the 84 original compressed files was identical to the corresponding prefix in the current release. Both graph catalogs, existing keys, original audit counts and balanced rosters are unchanged. Each manifest lists the new assignments under `paired_holdouts`. The historical rotating loader excludes their clusters on all source kits. Do not use the ordinary training split as a substitute for a fold-specific source selection.

### RF checks and limitations

HSPICE N-2017.12-SP2 reproduced the RC and OTA checks on all supported target corners. All 18 analytic fixture checks passed. The original FreePDK3 PA pilot changed peak voltage by 7.06 µV between standalone and batch runs for the third training row, beyond the 1 µV absolute and 0.1% relative tolerances. Three ASAP7 cold transmitter batches also needed finer sweeps. One remained order-dependent. We excluded those fixture results.

For **both target kits** the PA and transmitter use a 10 fF per-node shunt capacitance. The transient bench uses Gear integration, run level 6 and a 1 ps step limit. The PA AC bench includes the same load. The condition records carry `cshunt_f`, integration settings and the bench hash. This load changes the electrical response, so use the [older fixtures](source-audit.md#voltage-rf-and-system-targets) on SKY130 and FreePDK45 as a separate comparison. The 10 fF value is a fixture assumption, without layout extraction.

On the training-only diagnostics, larger 25 and 50 fF loads and the original step limits did not ensure timestep agreement. At 10 fF the 1 ps Gear setting agreed with 0.5 ps on all [100 probes in eight checks](paired-rf-checks.csv), including the third nominal training design and a cold training case for each circuit and kit. This samples numerical stability. Timestep convergence over every geometry remains unverified.

The final collections replayed 220 qualification attempts, comprising three standalone training measurements and two batch orders on 44 bench–process combinations. Production had 330 forward/reverse pairs and 1,548 additional isolation attempts after matrix rebuilds. Of 2,208 accepted production attempts, 2,160 had simulator warnings. Deck, row-map, listing and raw output hashes are recorded in each phase's `attempts.csv`. The pilot, isolation and timestep checks do not increase the distinct-design count. All 1,440 device samples were reused. No FineSim labels were added.

## Reproduction

For the installed releases, run the following offline.

```sh
python3 scripts/datasets.py --jobs 12 --audit-training runs/training-audit.csv
python3 scripts/audit_imports.py --paired-targets > runs/paired-coverage.csv
cmp docs/training-audit.csv runs/training-audit.csv
cmp docs/paired-coverage.csv runs/paired-coverage.csv
```

To regenerate the additions, use the current code and the two pre-extension release directories at `8eae9b0` in a separate workspace. Set `ANAKIM_WORKDIR` to that workspace. Use fresh run IDs and the [pinned local PDKs](../pdks/README.md). The published campaigns reused only attempts whose rendered inputs and row maps matched. The sequence below recomputes the final fixtures directly. Elapsed times, attempt IDs and manifest hashes will differ.

```sh
python3 scripts/qualify.py --spice-only --pdk asap7 --corners TT SS FF --run-id target-asap7
python3 scripts/qualify.py --spice-only --pdk freepdk3 --corners TT --run-id target-freepdk3
python3 scripts/check_measures.py --run-id target-fixtures
python3 scripts/check_paired_rf.py --run-id target-diagnostic --jobs 8
python3 scripts/collect_benchmarks.py --paired-targets --pilot --run-id target-pilot --jobs 8
python3 scripts/collect_benchmarks.py --paired-targets --run-id target-grid --jobs 26 \
    --settings configs/spaces/paired_batches.json
python3 scripts/datasets.py --benchmarks target-grid target-pilot --jobs 12
```
