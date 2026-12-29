# Completing coverage on both target processes

**ASAP7 and FreePDK3 cover all 42 categories.** Adding [18 schematics on both kits](../configs/spaces/paired_targets.json) extended the [historical study](systems.md) from 202 to 220 topologies. The [current benchmark](plan.md#joint-holdout) uses four.

## New HSPICE measurements

All [36 cells](paired-coverage.csv) reused the parent DUT, fixture, seed and process-specific size grid. Freeze 24/4/4 train/validation/test designs per AICircuit fixture and 8/2/2 for the other eleven fixtures.

| Process | Designs | Train | Validation | Test | PVT rows | Measured / eligible | Nonfunctional rows |
|---|---:|---:|---:|---:|---:|---:|---:|
| ASAP7 | 356 | 256 | 50 | 50 | 1,068 | 16,092 / 16,092 | 537 |
| FreePDK3 | 356 | 256 | 50 | 50 | 1,068 | 16,092 / 16,092 | 532 |

All 2,136 observations completed. Neither current-input stage nor the receiver passed functionality on either kit. Seven transmitter observations passed. Retain the finite-window measurements and flag functionality separately.

## Audit

The [publisher](../src/anakim/dataset/benchmarks.py) preserved all 84 original compressed file prefixes, keys, graphs and balanced rosters. The [audit](../src/anakim/dataset/trainability.py) checks device conditions, models, units and bias grids. The loader now records gain and reflection units and an eleventh device type for magnetic coupling.

### RF checks and limitations

The original FreePDK3 PA pilot differed by 7.06 µV between single and batch runs. A cold ASAP7 transmitter sweep depended on row order. Those readings were excluded.

Both target kits now use **10 fF per PA and transmitter node**, Gear integration, run level 6 and a 1 ps step limit. PA AC uses the same load. All [100 diagnostic probes](paired-rf-checks.csv) agreed at 1 and 0.5 ps. Convergence over every geometry remains unverified. Keep [older source fixtures](source-audit.md#voltage-rf-and-system-targets) separate because the added load changes response.

HSPICE N-2017.12-SP2 passed RC, OTA and 18 analytic checks. The collection included 220 qualification attempts, 330 forward/reverse pairs and 1,548 isolated attempts. Of 2,208 accepted production attempts, 2,160 carried warnings. See each release's `attempts.csv`.

## Reproduction

Check the installed releases offline.

```sh
python3 scripts/datasets.py --jobs 12 --audit-training runs/training-audit.csv
python3 scripts/audit_imports.py --paired-targets > runs/paired-coverage.csv
cmp docs/training-audit.csv runs/training-audit.csv
cmp docs/paired-coverage.csv runs/paired-coverage.csv
```

To replay, point `ANAKIM_WORKDIR` to a separate workspace with both pre-extension releases at `8eae9b0`. Use [pinned models](../pdks/README.md) and fresh run IDs. Attempt IDs, timings and manifest hashes will differ.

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
