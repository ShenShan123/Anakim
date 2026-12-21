# Pretraining for familiar circuit classes

On unseen technologies, **ten simulated designs cut the previous model's supply-current MAE by 54% on real PDKs and 50% on predictive PDKs**. Most of that gain was already present with the original width, depth and update count. More support now generally helps through 100 examples.

The [parallel-load experiment](shunt.md) uses both large-model seeds below as controls and tests how well the model handles a new output stage.

## Matched results

Each entry gives **real / predictive** current MAE in **µA**. Lower is better. Each topology–process cell contributes equally. The transfer rows use ten support designs (30 simulated observations per cell), all three operating points, frozen weights and identical test IDs across models. All five classes occur in every training fold.

| Held out | Previous | Revised, original budget | Revised, larger | Second training seed | TabPFN v2 |
|---|---:|---:|---:|---:|---:|
| Process | 14.46 / 7.54 | 7.86 / 4.63 | **6.71 / 3.74** | 6.62 / 3.63 | 15.09 / 9.65 |
| Schematic | 14.55 / 8.31 | 9.80 / 5.64 | **9.16 / 5.83** | 10.17 / 6.04 | 16.29 / 10.49 |
| Schematic and process | 29.05 / 12.52 | 11.52 / 7.70 | **10.20 / 7.89** | 11.53 / 8.13 | 16.29 / 10.49 |

![Supply-current error for the previous and revised models at each budget, with TabPFN from ten examples onward](assets/pretraining.svg)

[All budgets and metrics](phase1-pretraining.csv) · [Per process](phase1-pretraining-process.csv) · [Per class](phase1-pretraining-class.csv) · [Additional support draws](phase1-pretraining-draws.csv)

The primary larger model improved over the previous recipe in 175 of 180 process cells, 51 of 60 new-schematic cells and 56 of 60 combined cells. Two further draws (seeds 101 and 102) also improved every ten-example pool mean. At 100 examples it beat TabPFN for new processes (4.78 / 2.77 vs 5.65 / 3.08 µA). TabPFN led on new schematics (5.46 / 3.16 vs 6.83 / 3.94 µA) and combined holdouts (5.46 / 3.16 vs 7.34 / 4.71 µA). The chart starts TabPFN at ten to keep the [five-example outlier](transfer.md#results) from obscuring the curves.

The improvements vary. At five examples on predictive new schematics the larger model increased error from 8.97 to 9.23 µA. On predictive combined holdouts, the smaller revised model did slightly better at ten examples. Zero-shot schematic transfer on real processes regressed for the second seed. These results cannot establish production readiness.

### Other outcomes at ten examples

For new processes, all five class-specific mean errors fell. These rows compare the previous and primary larger models.

| Quantity | Previous, real / predictive | Revised, real / predictive |
|---|---:|---:|
| OTA transconductance MAE (µS) | 23.42 / 24.15 | 12.40 / 12.55 |
| Op-amp step gain MAE | 0.311 / 0.323 | 0.189 / 0.147 |
| Reference voltage MAE (mV) | 75.25 / 31.85 | 22.11 / 10.63 |
| LDO post-step voltage MAE (mV) | 99.61 / 40.56 | 39.95 / 17.26 |
| Buck mean voltage MAE (mV) | 35.87 / 16.21 | 22.54 / 11.30 |
| Mean worst-PVT current MAE (µA) | 19.76 / 11.31 | 8.59 / 5.33 |
| Functionality F1 (higher is better) | 0.878 / 0.866 | 0.927 / 0.933 |

The combined holdout remains harder. Its step-gain error was 0.415 / 0.353, post-step LDO voltage error was 202 / 56 mV and F1 was 0.839 / 0.874. The [simulation limitations](collections.md#phase-1-candidates) apply throughout.

### One checkpoint for the known grid

A separate model trained on **all 647,640 training designs** and used no support at inference. On the 59,760 frozen test designs, MAE fell from 11.83 / 9.00 to **4.51 / 2.54 µA**. F1 rose from 0.909 / 0.913 to 0.958 / 0.965. This measures interpolation within known cells. Buck current MAE remained 16.88 / 8.73 µA. Use the excluded-fold checkpoints for transfer claims.

## What changed

The [first benchmark](transfer.md#protocol) supplies the release checksums, splits and measurement definitions. Six process models train on 539,700 designs each. The schematic model trains on 447,960 designs from the original 20 schematics. Six combined models independently exclude the ten newer schematics everywhere and one PDK everywhere, leaving 373,300 designs each. Both schematic comparisons score the same 30,720 test designs. The combined reference uses fresh fits of the original recipe. The previous whole-class scores concern a different question.

The revised [input and target transforms](../src/anakim/dataset/transfer.py) use log sizes and passive values, preserve a measured zero bias, and encode I/V and P/V² at two scales. Both estimate the same supply quantity. Decoding averages the two estimates in physical units and enforces P = VI. Power is dependent evidence. A capped weight in the [training loss](../src/anakim/training/transfer.py) gives high currents more influence.

The [decoder](../src/anakim/models/circuit.py) receives both transformed support labels and deviations standardized using visible support only. It predicts residuals in that local scale. Each episode subtracts 75% of the support design mean from the design coordinates. During pretraining with support, a single random draw per episode controls shared coordinate shifts (80%), stretches (75%) and masking of the remaining context including the graph and PVT (65%). The same transformation applies to support and queries. Evaluation uses the original context without random changes. Zero-shot tasks always retain the context.

Validation pilots on GF180MCU, FreePDK3 and the ten new schematics informed the choice of transforms, augmentation and width. The fixed test sets were already used in the previous benchmark. Treat this as a repeat comparison on those sets. There was no fine-tuning or additional simulation. The measured support cost and independent characterization are unchanged.

| Training run | Parameters | Width × layers | Updates × tasks | Summed fit seconds |
|---|---:|---:|---:|---:|
| Previous transfer | 696,996 | 128 × 4 | 4,800 × 96 | 222.9 |
| Revised control | 697,508 | 128 × 4 | 4,800 × 96 | 350.3 |
| Revised primary | 1,916,836 | 192 × 5 | 13,200 × 64 | 791.3 |
| Revised repeat | 1,916,836 | 192 × 5 | 13,200 × 64 | 727.8 |
| Known grid, previous | 696,996 | 128 × 4 | 4,800 × 96 | 14.3 |
| Known grid, revised | 1,916,836 | 192 × 5 | 26,400 × 64 | 162.4 |

Each task scores 32 query designs. Hardware was shared across overlapping jobs. Primary inference across all six budgets took 6.75, 3.14 and 2.85 summed seconds for process, schematic and combined folds respectively, excluding loading, checks and scoring. The larger run changes capacity and training volume together. See the separate [scaling study](scaling.md) for controlled comparisons.

## Reproduction

Use the [training environment and local TabPFN weights](transfer.md#reproduction) from the first benchmark. Run from the repository root with fresh IDs. The commands below use the same model names as the CSVs. The measured reference reused the original process and variant checkpoints, with the combined folds trained separately.

```sh
python3 scripts/train_transfer.py --run-id part3-both-baseline --regime familiar
python3 scripts/train_transfer.py --run-id part3-small --regime familiar --relative
for n in 1 2; do
    python3 scripts/train_transfer.py --run-id "part3-familiar-$n" --regime familiar --relative \
        --width 192 --layers 5 --batch 64 --steps 13200 --seed "$((20261220+n))"
done
python3 scripts/train_transfer.py --run-id part3-original-all --regime all
python3 scripts/train_transfer.py --run-id part3-all --regime all --relative \
    --width 192 --layers 5 --batch 64 --steps 26400
for run in part3-both-baseline part3-small part3-familiar-1 part3-familiar-2; do
    python3 scripts/evaluate_transfer.py --run-id "$run" --method familiar
done
for run in part3-all part3-original-all; do
    python3 scripts/evaluate_transfer.py --run-id "$run" --method all
done
python3 scripts/report_transfer.py --run-id part3-familiar-1 \
    --compare part3-both-baseline part3-small part3-familiar-2 \
    --baselines part3-phase1-v2 --full part3-all part3-original-all
for run in part3-familiar-1 part3-both-baseline; do
    python3 scripts/evaluate_transfer.py --run-id "$run" --method familiar --support-seed 101 102
done
for seed in 101 102; do
    python3 scripts/report_transfer.py --run-id part3-familiar-1 --compare part3-both-baseline --support-seed "$seed"
done
```

The optional `--baselines` argument points to the earlier experiment containing `trees`, `gp` and `tabpfn` scores. Omit it to compare only Anakim models. The reporter checks support and query IDs across runs. The known-grid weights are in `runs/experiments/part3-all/all/model.pt`, with their configuration and checksum alongside. Keep the `relative` flag from the manifest when preparing inputs and decoding predictions.
