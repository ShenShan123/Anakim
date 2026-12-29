# Historical transfer across 220 topologies

**Including short training tasks cut median five-example MAPE from 36.25% to 10.20% on eight extra-large Phase 5 systems.** Only 84 topologies supported 100 examples. The [current four-circuit study](precision.md) uses a different population and excludes circuit-specific predictors.

[Source designs by fold](performance/systems/sources.csv) · [Model diagrams](architecture.md) · [Training records](performance/systems/transfer-fits.csv) · [Matched comparisons](performance/systems/comparison.csv) · [Physical errors](performance/systems/blend-metrics.csv.gz) · [Reproduction](#reproduction)

## Data audit

The historical [audit](training-audit.csv) covered 205 category–process rows, including [36 added cells](paired-coverage.csv). All 4,777,464 observations completed. Of these, 1,957,979 failed functionality checks. This snapshot predates the [measurement update](measurements.md#source-training-measurements-for-the-critical-metric-study).

| Collection | Distinct designs | Stored measurements | Missing eligible values | Nonfunctional rows | Failed final simulations |
|---|---:|---:|---:|---:|---:|
| Phase 1 | 819,908 | 37,266,619 | 1,714,541 | 1,044,448 | 0 |
| Phase 5 | 772,580 | 24,041,519 | 300,517 | 913,531 | 0 |

Seven transmitter tank diagnostics remained in the raw tables. Excluding those 2,688 readings left [588 final outputs](performance/systems/outputs.csv). The [two-kit test](performance/systems/transfer-coverage.csv) covered 33,776 designs, 1,347,354 measured values and 59,218 gaps.

## Which designs reached the model

Each [fold](../src/anakim/dataset/asap7.py) excluded its held-out clusters on every source kit and both predictive kits entirely. Adding 118 schematics to the previous 63 brought the union to 181. The new cells have 8, 16 or 24 train designs per process.

| Fold | Source topologies | Source designs | Source PVT rows | Phase 5 designs | Phase 5 large topologies / designs | Phase 5 extra-large topologies / designs |
|---|---:|---:|---:|---:|---:|---:|
| 0 | 132 | 455,744 | 1,367,232 | 201,504 | 24 / 2,816 | 8 / 320 |
| 1 | 142 | 457,904 | 1,373,712 | 204,288 | 15 / 2,496 | 4 / 160 |
| 2 | 88 | 453,328 | 1,359,984 | 211,616 | 15 / 2,496 | 4 / 160 |
| Distinct union | 181 | 683,488 | 2,050,464 | 308,704 | 27 / 3,904 | 8 / 320 |

Two seeds per fold trained the 24.42M [joint graph](architecture.md#joint-graph-attention) for 9,600 updates of 24 tasks. Every fourth K = 5 update used three queries instead of 32. The [episode audit](../scripts/audit_paired_sources.py) verified every training design at every PVT. Changing both source coverage and query counts prevents isolating the effect of circuit size.

### Matched five-example results

Both [previous](performance/ensemble.json) and [expanded](performance/systems/ensemble.json) ensembles used 18 passes. Exclude the transmitter from this comparison because the earlier support included internal probes.

| Matched test population | Topologies | Prior median MAPE / R² | New median MAPE / R² | Prior → new passing both |
|---|---:|---:|---:|---:|
| All except transmitter | 219 | 26.70% / 0.434 | 20.04% / 0.577 | 725 → 1,042 of 6,886 |
| Phase 5 except transmitter | 94 | 15.88% / 0.713 | 11.10% / 0.825 | 454 → 601 of 2,554 |
| Phase 5 large | 29 | 10.09% / 0.775 | 8.06% / 0.869 | 237 → 332 of 1,014 |
| Phase 5 extra-large | 8 | 36.25% / 0.088 | 10.20% / 0.822 | 1 → 60 of 308 |

## Prediction with fewer forward passes

The four-pass graph combined full and sizing-only predictions from both seeds. The historical `hybrid` column used a generic [kernel ridge fit](../src/anakim/evaluation/paired.py) with the same rule on every topology. This comparison remains for replay only. Missing support values disabled the kernel for that output.

[Validation](performance/systems/blend-validation.csv) selected [weights per budget](performance/systems/blend-policy.csv) by joint passes. Lower kernel weight, then lower sizing weight, broke ties. All methods shared [support IDs](plan.md#support-selection).

### Test results

Cells show median MAPE (%) / median R² · passes. Compare budgets only on a common roster. The final two rows exclude every extra-large system.

| Support | Eligible topologies | Defined triples | Frozen graph | Hybrid |
|---:|---:|---:|---:|---:|
| 0 | 220 | 6,906 | 100.00 / −4.934 · 8 | 100.00 / −4.934 · 8 |
| 5 | 220 | 6,906 | 20.52 / 0.572 · 1,047 | 20.52 / 0.572 · 1,047 |
| 10 | 136 | 4,095 | 24.73 / 0.697 · 954 | 24.73 / 0.697 · 954 |
| 20 | 128 | 3,847 | 22.82 / 0.761 · 974 | 21.55 / 0.787 · 987 |
| 50 | 84 | 2,244 | 8.54 / 0.958 · 1,012 | 8.13 / 0.957 · 1,046 |
| 100 | 84 | 2,244 | 7.54 / 0.967 · 1,066 | **6.71 / 0.966 · 1,133** |

[Curves by kit](performance/systems/blend-curves.csv) · [Single-model curves](performance/systems/transfer-curves.csv) · [Matched controls](performance/systems/transfer-controls.csv)

At K = 100 the kernel blend passed 482 of 1,122 pairs on both kits. Op-amp passes fell from 19 to 13 versus the previous ensemble. Near-zero ASAP7 bandgap values drove pooled MAPE to 6.14 × 10²¹%. Interpret [RF responses](paired-targets.md#rf-checks-and-limitations) within their measured windows.

## Reproduction

Use code and releases at `e4d3e5c` for matching hashes. Replaying [the comparison](../scripts/compare_systems.py) against stored results takes `docs/performance/systems` for both `--systems` and `--blend`. The prior defaults to `docs/performance`. [Prior metrics](performance/ensemble-metrics.csv.gz) · [Expanded metrics](performance/systems/ensemble-metrics.csv.gz) · [Expanded curves](performance/systems/ensemble-curves.csv) CPU replay preserved all 161,400 pass flags. [Checks](performance/systems/blend.json)

For fresh training, use new run IDs. Generate optional controls with the pinned TabPFN checkpoint or omit `--controls`.

```sh
python3 scripts/transfer_controls.py --device cuda:0 --out "${ANAKIM_WORKDIR:-$PWD}/runs/experiments/all42-controls" \
    --tabpfn-checkpoint "$HOME/.cache/tabpfn/tabpfn-v2-regressor.ckpt"
```

```sh
export OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 OMP_NUM_THREADS=1 TABPFN_DISABLE_TELEMETRY=1
r="${ANAKIM_WORKDIR:-$PWD}/runs/experiments"
out="${ANAKIM_WORKDIR:-$PWD}/runs/source-round"
mkdir -p "$out"
python3 scripts/datasets.py --jobs 12 --audit-training "$out/training-audit.csv"
python3 scripts/audit_imports.py --paired-targets > "$out/paired-coverage.csv"
cmp docs/training-audit.csv "$out/training-audit.csv"
cmp docs/paired-coverage.csv "$out/paired-coverage.csv"
python3 scripts/audit_paired_sources.py --out "$out/sources.csv" --outputs "$out/outputs.csv"
python3 -m unittest discover -s tests
for seed in 21 22
do
    python3 scripts/paired_performance.py --run-id "systems-$seed" --device cuda:0 \
        --methods distance_permuted --modes asinh_mid --depths 41 --folds 0 1 2 \
        --interval 2400 --seeds "202612$seed" --herding
done
python3 scripts/report_geometry.py --out "$out/singles" --controls "$r/all42-controls" \
    --runs "$r/systems-21" "$r/systems-22"
python3 scripts/ensemble_performance.py --device cuda:0 --out "$out/permutations" \
    --fits "$r"/systems-2[12]/distance_permuted-asinh_mid-*
python3 scripts/support_blend.py --device cuda:0 --out "$out/blend-gpu" \
    --fits "$r"/systems-2[12]/distance_permuted-asinh_mid-*
python3 scripts/compare_systems.py --systems "$out/permutations" --blend "$out/blend-gpu" \
    --out "$out/comparison.csv"
```
