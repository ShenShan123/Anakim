# Phase 1 transfer benchmark

This page records the first experiment. See [revised pretraining](pretraining.md) for the subsequent comparisons within familiar classes and [scaling](scaling.md) for controlled data and model sweeps.

**Ten simulated designs helped most when the model had seen the circuit class before.** At that budget, the frozen regressor beat TabPFN on average supply-current error for a new process and for new variants within familiar classes. When the entire class was new, even a support mean gave lower error on average. At 100 designs TabPFN beat the frozen model in every comparison below.

These are measurements from one training seed and one nested support sequence per target. They describe the released HSPICE measurements. The [timestep and model limitations](collections.md#phase-1-candidates) still apply.

## Results

Supply-current mean absolute error (MAE) in **µA**. Each entry gives **real / predictive** process results. Each column uses the same 59,760 test designs at three operating points. A cell is one topology on one process. Each cell contributes equally to its pool.

| Training exclusion or comparator | 0 designs | 5 | 10 | 20 | 50 | 100 |
|---|---:|---:|---:|---:|---:|---:|
| New process | 26.44 / 17.21 | 15.51 / 8.54 | 14.46 / 7.54 | 13.95 / 7.58 | 13.16 / 7.83 | 13.06 / 7.80 |
| New topology class | 87.23 / 40.07 | 62.66 / 28.53 | 61.29 / 27.14 | 59.47 / 25.91 | 56.46 / 24.41 | 55.23 / 23.73 |
| Both new | 82.57 / 42.40 | 59.78 / 28.98 | 57.17 / 27.60 | 53.73 / 26.31 | 49.91 / 23.96 | 47.38 / 22.25 |
| Support mean | — | 30.53 / 26.20 | 32.34 / 26.71 | 36.14 / 24.97 | 33.55 / 26.79 | 33.83 / 26.66 |
| Extra Trees | — | 23.20 / 14.94 | 17.94 / 11.87 | 14.52 / 8.20 | 11.37 / 6.50 | 9.41 / 5.62 |
| Gaussian process | — | 23.66 / 15.12 | 18.64 / 11.83 | 15.32 / 8.94 | 12.01 / 6.66 | 10.01 / 5.14 |
| TabPFN v2 | — | 19,449.94 / 20.27 | 15.09 / 9.65 | 11.93 / 7.75 | 7.34 / 3.79 | 5.65 / 3.08 |

![Supply-current errors at six support budgets. The two panels have different vertical scales.](assets/transfer.svg)

**Five-design outlier.** TabPFN extrapolated far outside the transformed support range for the GF180MCU nulling-resistor op-amp. Inverting the transform produced a maximum prediction of 647.75 A. The largest measured query was 359.48 µA. An isolated fit reproduced the predictions exactly. The table retains this result. Median cell MAE for that entire real-process column was 16.14 µA for TabPFN.

**Cross-technology transfer.** At ten designs the model improved over zero-shot in 83 of 90 real and 88 of 90 predictive cells. It beat TabPFN in 60 and 49 cells respectively. The average advantage over TabPFN disappeared by 20 designs for real processes and 50 for predictive ones. Check the [individual processes](phase1-transfer-process.csv) before choosing a method. For example, at ten designs TabPFN beat the model on GF180MCU and ASAP7.

**Cross-topology transfer.** The main test removes all six related schematics in the target class, following the [family holdout guidance](expansion.md#topology-and-sizing-choices). This also removes the class bench and its unique third target. A separate [within-class diagnostic](phase1-transfer-variants.csv) holds out the ten schematics added after v2 across all six processes. It uses the other 20 schematics across the complete releases. On exactly those 30,720 test designs the comparison is as follows.

| Context at pretraining | Zero-shot MAE (µA) | 10 designs | 100 designs |
|---|---:|---:|---:|
| Familiar class, new schematic | 22.80 / 17.40 | 14.55 / 8.31 | 14.06 / 7.69 |
| Entire class held out | 94.07 / 41.29 | 66.35 / 28.09 | 60.87 / 25.16 |
| TabPFN v2 | — | 16.29 / 10.49 | 5.46 / 3.16 |

**Joint transfer.** At ten designs, current MAE improved over zero-shot in 81 real and 85 predictive cells. Only 11 and nine cells beat TabPFN. Buck converters contributed the largest errors, averaging 187.69 / 71.92 µA. At the same budget the graph model without attention scored 76.24 / 41.89 µA. Removing the independent device curves and retraining the full architecture gave **50.74 / 23.44 µA**, better than the full model at this budget. With zero support the curves helped on average. These comparisons have different source populations across regimes and a single seed. They do not establish that removing process data generally improves transfer.

[Pool results](phase1-transfer.csv) · [By circuit class](phase1-transfer-class.csv) · [By PDK](phase1-transfer-process.csv) · [Matched new schematics](phase1-transfer-variants.csv)

The CSVs use original units. `core` denotes real PDKs and `expansion` predictive PDKs. Each cell MAE averages all its test designs and conditions. `mean_worst_pvt_mae` averages each cell's largest condition MAE. FreePDK3 uses TT at all temperatures. Functionality F1 pools observation counts at a 0.5 cutoff and appears once alongside current. At ten designs, joint worst-condition current MAE was 65.28 / 36.26 µA and functionality F1 was 0.364 / 0.376. Compare 19.76 / 11.31 µA and 0.878 / 0.866 for a new process alone.

## Protocol

The [loader](../src/anakim/dataset/transfer.py) verifies the pinned [v2, v3 and v4 releases](dataset.md#read-the-complete-collections), unique designs and geometry groups, split assignments and aligned PVT rows. The 180 cells contain 647,640 training, 29,880 validation and 59,760 test designs. Every fit starts from fresh weights. No validation or test design enters training. The schedule is fixed, with no checkpoint selection.

| Experiment | Fits | Source cells per fit | Distinct training designs per fit | Test cells per fit |
|---|---:|---:|---:|---:|
| Technology | 6 | 150 | 539,700 | 30 |
| Topology class | 5 | 144 | 518,112 | 36 |
| Joint | 30 | 120 | 431,760 | 6 |
| Within-class diagnostic | 1 | 120 | 447,960 | 60 |

For joint transfer, exclude the class everywhere and the process everywhere. Score only their intersection. For each target cell, take the first *k* train designs in ascending design ID order and every frozen test design as queries. The three PVT observations stay together. No IDs, split, warnings, status, selection information or query measurements enter the predictor. Existing OTA train draws include adaptive sampling, so the support data reflect that policy. The original OTA and its multiplicity extension use the same physical stimulus. A query sees support measurements at its own PVT only.

The [shared model](../src/anakim/models/circuit.py) has 696,996 parameters. A device–net GNN sends typed messages through terminal roles and external ports. It binds each device to its size, multiplicity and five independent single-device currents, then pools masked device tokens. A four-layer, four-head, width-128 decoder combines these features with design inputs, bench settings, PVT and measured examples. Its mask lets each query see the prefix and itself. No query can see another query. A shared linear readout predicts three metrics and an auxiliary functionality logit.

Supply current and power are common to all benches. Power equals current times VDD in the data and provides dependent evidence. The third output is OTA transconductance (S), op-amp step gain, bandgap reference (V), LDO post-step voltage (V) or buck mean output (V). All selected targets are defined, including on failed designs. Other metrics, including the partly undefined buck ratio, are outside this run. Current, power and transconductance use `asinh(1e6 × value) / 3`. Voltages use fractions of VDD. The model learns residuals from the transformed support mean, with zero offset at zero support. It uses smooth L1 loss plus 0.1 times binary cross-entropy. Fixed unit conversions require no fitted global statistics.

Each [training run](../src/anakim/training/transfer.py) uses seed 20261221, 4,800 AdamW updates, a one-cycle schedule peaking at 0.0008, 96 tasks per update and 32 distinct queries per task. Support counts cycle through the six budgets. The graph comparison removes all decoder blocks, leaving graph and design features and the regression support-mean offset. The device comparison zeros the five curve entries during both training and evaluation.

The [local baselines](../src/anakim/evaluation/transfer.py) use the same designs. The support mean is per PVT in physical units. Extra Trees (64 trees), a Matérn-3/2 Gaussian process and TabPFN v2 (two estimators, current only) pool the three PVTs of the support designs as tabular rows. Their varying inputs and any fitted scaling come from support alone. They use the same transformed targets. They do not receive device curves. All comparisons reuse the support and query IDs across budgets and methods. Replacing every query outcome with NaN left predictions unchanged in all 5,760 neural cell–budget checks. Repeating the ASAP7 process holdout produced a byte-identical checkpoint.

## Cost and limits

Each target design costs three circuit observations. The 10-design budget consumes 30 observations per cell or 5,400 across the grid. Query measurements are scoring evidence only. The benchmark reused existing simulations, including the pilot already in v2, and all 1,440 independent device points (240 per PDK). No new circuit or device simulation ran. The earlier sampling and qualification costs remain in the [collection record](plan.md#17-pilot-size-and-criteria-for-scaling-up).

Measured training times summed over fits were 70.7 seconds for technology, 77.9 for topology, 527.7 for joint, 24.4 for the variant diagnostic, 221.8 for graph-only joint and 530.1 without curves. Runs overlapped on shared RTX 5090 GPUs. Frozen predictions required zero optimization steps. Timing all 180 cells and six budgets gave 7.9, 9.5 and 8.5 seconds for technology, topology and joint inference respectively. Over the five positive budgets, local fitting plus prediction took 0.16 seconds for means, 8.35 for GP, 53.52 for trees and 277.37 for TabPFN. Timings exclude data loading, checkpoint loading, scoring, intervention checks and file output. Concurrency, hardware and output counts differ.

This first Phase 1 benchmark leaves multi-seed uncertainty, support resampling, size and data scaling, fine-tuning, neural training from scratch on target examples and Phase 5 system transfer open. It measures schematic simulation error at the recorded solver settings.

## Reproduction

Use Python 3.11 in a dedicated Conda environment with the [training and TabPFN extras](../pyproject.toml). This run used Python 3.11.18, PyTorch 2.16.0+cu132, NumPy 2.4.6, SciPy 1.17.1, pandas 2.3.3, scikit-learn 1.6.1 and TabPFN 2.2.1. The scripts use `ANAKIM_WORKDIR` or the repository root. Use fresh experiment IDs. For TabPFN, put the [pinned regressor](https://huggingface.co/Prior-Labs/TabPFN-v2-reg/resolve/02a44705ff7790b50cded404bc59adb94da456a1/tabpfn-v2-regressor.ckpt) in the path below. Evaluation checks its SHA-256 before loading.

```sh
python3 scripts/train_transfer.py --run-id transfer
python3 scripts/train_transfer.py --run-id transfer --regime variants
python3 scripts/train_transfer.py --run-id graph --regime joint --layers 0
python3 scripts/train_transfer.py --run-id no-lut --regime joint --no-lut
for method in technology topology joint variants mean trees gp; do
    python3 scripts/evaluate_transfer.py --run-id transfer --method "$method"
done
python3 scripts/evaluate_transfer.py --run-id transfer --method tabpfn \
    --checkpoint runs/experiments/tabpfn/tabpfn-v2-regressor.ckpt
python3 scripts/evaluate_transfer.py --run-id graph --method joint
python3 scripts/evaluate_transfer.py --run-id no-lut --method joint --no-lut
python3 scripts/report_transfer.py --run-id transfer --graph-run graph --no-lut-run no-lut --variants
```

To split independent fits between two GPUs, run training twice with `--shards 2`, using `--shard 0` and `--shard 1` on different devices. Each folder in `runs/experiments/<run-id>/` contains a fold manifest, `training.json` with loss history and checksum, and `model.pt` weights. Under `scores/<method>/` the NPZ files store IDs, device conditions, budgets and physical predictions ordered by budget, condition, design and output. The last output is functionality probability. TabPFN stores only current. The [reporter](../scripts/report_transfer.py) checks matched IDs and writes `transfer.csv`, `class.csv`, `process.csv` and `variants.csv`.
