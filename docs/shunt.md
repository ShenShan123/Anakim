# Learning supply current from a few simulations

When both the schematic and process were new, **ten examples reduced supply-current MAE from 10.49 to 10.07 µA on real processes and from 6.53 to 4.95 µA on predictive processes** with parallel-load augmentation. The reductions were 4.0% and 24.2% at the same training and simulation budgets. Each pool improved in all six comparisons across two training seeds and three support draws.

## How many examples help?

Mean supply-current error in µA on the combined holdout, with equal weight per schematic–process cell. Lower is better. On predictive processes the augmented model first went below 5 µA at ten examples. The previous recipe needed 100 among the tested budgets. Neither model reached that threshold on real processes.

| Processes | Training | 0 | 5 | 10 | 20 | 50 | 100 |
|---|---|---:|---:|---:|---:|---:|---:|
| Real | Previous | 30.76 | 12.85 | 10.49 | 9.01 | 7.83 | 7.31 |
| Real | With load | 32.75 | 12.48 | 10.07 | 8.38 | 7.24 | 6.76 |
| Predictive | Previous | 24.33 | 10.34 | 6.53 | 5.54 | 5.17 | 4.90 |
| Predictive | With load | 22.38 | 6.66 | 4.95 | 4.24 | 3.89 | 3.74 |

**The gain is concentrated in the push-pull op-amp.** At ten examples, 14 of 30 real cells and 17 of 30 predictive cells improved. All six push-pull cells improved, including FreePDK3 from 48.78 to 10.65 µA. Across the other nine schematics, real MAE rose from 10.38 to 10.59 µA and predictive MAE changed from 4.84 to 4.83 µA. Five of six nested Miller cells regressed. See the [60 cell means](phase1-shunt-cells.csv).

The model also improved step-gain MAE from 0.435 / 0.343 to 0.408 / 0.297 and mean worst-PVT current MAE from 13.41 / 10.00 to 12.86 / 7.30 µA at ten examples (real / predictive). Functionality F1 changed from 0.845 / 0.869 to 0.840 / 0.875. The [full results](phase1-shunt.csv) include all metrics, budgets, training seeds and support draws.

**When to use it.** Consider `--shunt` for new schematics with support, especially complementary output stages. Holding out only schematics reduced ten-example MAE from 9.34 / 5.57 to 8.97 / 4.63 µA. Holding out only processes changed it from 6.46 / 3.85 to 6.45 / 4.07 µA. Keep the previous recipe available for known schematics and zero-shot prediction.

## Original support draw

At ten examples on the combined holdout, the first training seed reduced supply-current MAE from 10.20 to 9.79 µA on real PDKs and from 7.89 to 5.46 µA on predictive PDKs. The second seed went from 11.53 to 10.21 µA and from 8.13 to 5.12 µA. For comparison, the [archived baselines](transfer.md#protocol) on these same support and query designs scored 16.29 / 10.49 µA for TabPFN v2, 20.88 / 12.53 µA for the Gaussian process and 21.19 / 12.50 µA for Extra Trees.

## Training change

The original four op-amp schematics connect the output sink gate to the bias source. The [push-pull stage](../circuits/opamp/push_pull/dut.sp) connects both output gates to the first stage. Its supply current can remain substantial even at low tail bias. Ten examples have to convey this change when pretraining has never seen that output stage.

With [`--shunt`](../src/anakim/training/transfer.py), each op-amp task with support has a 35% chance of receiving a synthetic load across the supply. The same rule applies to every support and training query design in that task.

- Take the existing relative log sizes for the driver and sink, denoted by `d` and `s`. Sample `a` uniformly from 0 to 1 and `b` uniformly from −1 to 4.
- Compute a conductance of `exp(b + a × d + (1 − a) × s)` µS. Doubling both widths doubles this conductance.
- Add the corresponding current and power to the two supply targets, preserving `P = VI`. An ideal parallel load on a fixed supply leaves the step response and functionality unchanged.

This is training augmentation. It creates no new measured designs. Zero-support training tasks retain the measured targets. Inference uses the original graph, independent device curves and measured support, with the weights frozen. No additional model, input or optimization step is needed.

## Comparison

The [previous recipe](pretraining.md#what-changed) and the augmented recipe use the same 1,916,836 parameters, 13,200 updates, 64 tasks per update and 32 queries per task. Each training seed has six process folds, one schematic fold and six combined folds. Combined folds exclude all ten new schematics across processes and the target process across schematics. The 30,720 test designs come from their intersection. The process-only comparison uses all 59,760 test designs. These tests retain the five familiar circuit classes.

Each support design costs three PVT observations. Ten examples cost 30 observations per cell, or 1,800 across the 60 combined cells. The 1,440 independent device measurements and the pilot simulations already included in the releases were reused. No additional circuit simulations or target fine-tuning ran. The [solver limitations](measurements.md#numerical-checks) still apply.

The comparison pairs seeds 20261221 and 20261222 with the original ascending-ID support order and two permutations seeded 101 and 102. All methods use identical queries. Each result averages MAE over the three conditions, then equally over cells within each process pool. We average scores across the six seed and support combinations. Each prediction uses one checkpoint. The repetitions share test designs and are correlated.

The [scaling study](scaling.md#model-width-and-compute) had already identified the FreePDK3 push-pull error. We inspected circuit connections and training summaries, then compared changes to design coordinates, device-curve features, target augmentation and loss smoothing on validation data. We kept the original loss and restricted augmentation to op-amps. This comparison revisits the earlier test sets and needs replication on independent schematics.

The 26 augmented fits took 1,273.7 summed training seconds on shared RTX 5090s. This excludes exploratory pilots and a separate check that disabling augmentation reproduced the original first-seed schematic checkpoint byte for byte. Jobs overlapped, so times depend on scheduling. The [fit record](phase1-shunt-fits.csv) lists checkpoints and training times for both recipes.

On the original draw, inference across all three comparisons and six budgets took 11.74 and 8.14 summed seconds for the two new seeds, excluding loading, checks and scoring. Replacing every query outcome with NaN left predictions unchanged in all 10,800 augmented cell–budget checks across draws and seeds. We recomputed scores from saved predictions for both recipes and the three tabular baselines.

## Reproduction

Use the [training environment](transfer.md#reproduction) and the two `part3-familiar` runs from [pretraining](pretraining.md#reproduction). For the same tabular comparisons, pass the run ID containing the original tree, GP and TabPFN v2 scores to `--baselines`. Use fresh output directories for new runs.

```sh
for n in 1 2; do
    run="part3-shunt-$n"
    python3 scripts/train_transfer.py --run-id "$run" --regime familiar --relative --shunt \
        --width 192 --layers 5 --batch 64 --steps 13200 --seed "$((20261220+n))"
    python3 scripts/evaluate_transfer.py --run-id "$run" --method familiar
    python3 scripts/evaluate_transfer.py --run-id "$run" --method familiar --support-seed 101 102
done
python3 scripts/evaluate_transfer.py --run-id part3-familiar-2 --method familiar --support-seed 101 102
python3 scripts/report_transfer.py --run-id part3-shunt-1 \
    --compare part3-familiar-1 part3-shunt-2 part3-familiar-2 --baselines part3-phase1-v2
for seed in 101 102; do
    python3 scripts/report_transfer.py --run-id part3-shunt-1 \
        --compare part3-familiar-1 part3-shunt-2 part3-familiar-2 --support-seed "$seed"
done
```

The [reporter](../scripts/report_transfer.py) verifies support IDs, query IDs, PVT keys and budget coverage. Concatenate the `comparison.csv` files in `scores`, `scores-101` and `scores-102` under `runs/experiments/part3-shunt-1/`, labeling the draws `default`, `101` and `102`. The tabular baselines appear on the default draw only. The files use original units, with `core` for real and `expansion` for predictive PDKs.

For the cell comparison, select `metric=idd_a` and `support=10` in each run and draw's `variants_technology/scores.csv`. Average MAE by schematic, process and recipe over the two seeds, three draws and three conditions. The `familiar` column gives the previous recipe and `shunt` the augmented one.
