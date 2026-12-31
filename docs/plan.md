# Anakim project plan

**Use the [unified dataset](dataset.md) and select [split IDs](dataset.md#splits-and-holdouts) only for the two transfer tests.** Retain all original circuits, including failures and the eight target cells. The [published frozen results](architecture.md#frozen-results) remain 13/40 for technology transfer and 11/40 for topology transfer.

Can one shared Transformer and scalar readout transfer to a new process and to a new topology? The goal in each study is MAPE ≤10% and R² ≥0.9 together on every comparison at one budget of at most 100 simulated designs per cell.

[Dataset](dataset.md) · [Training](architecture.md) · [Changelog](CHANGELOG.md) · [Original discussion](https://github.com/ShenShan123/Anakim/blob/6fc266648b1e9f1e525492161a97b15f880c1ce6/docs/original_plan.md)

## Decisions and priorities

1. Prioritize [unresolved cells](dataset.md#results-for-every-pairing) with one kit left and topologies close to the [seven-process screen](dataset.md#seven-process-screen). Keep sizing on the registered fixtures and identify any repaired circuits separately.
2. Preserve the [quality thresholds](dataset.md#design-quality), numerical limits, legal grids and usable measurements from failed designs. Check [partial measurements](dataset.md#measured-coverage) against the original stimulus and window. Resolve conflicting operating points and timestep-sensitive responses before accepting replacement values.
3. Keep the original rosters and scores reproducible. Evaluate new populations independently. Compare sampling and attention at fixed size on validation. Vary width and training data separately with matched budgets and episode order. Require better [forecasts](architecture.md#validation-and-scaling) before extrapolating.
4. Test fresh designs, real processes and held-out systems. Characterize RF behavior beyond the measured windows before drawing system-level conclusions.

## Transfer studies

The [study contract](../tests/test_study_contract.py) preserves both published fits and their common panel. Use the full unified population before applying either transfer exclusion. Keep performance-selected candidates out of test selection. Report direct frozen predictions first, without ensembles or output corrections. Compare baselines and support-only adaptation separately. Keep language models auxiliary to pruning and functionality classification.

## Verification

Use the [release checks](dataset.md#verification) and [study tests](../tests/test_study_contract.py) before publishing results. Explain undefined references and report characterization, simulation, adaptation and inference costs separately.
