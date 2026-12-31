# Anakim project plan

**Keep the full training population and the frozen test panel.** The [variant comparison](dataset.md#transfer-accuracy-of-the-variants) did not improve both validation studies. The [published frozen results](architecture.md#frozen-results) remain 13/40 for technology transfer and 11/40 for topology transfer.

Can one shared Transformer and scalar readout transfer to a new process and to a new topology? The goal in each study is MAPE ≤10% and R² ≥0.9 together on every comparison at one budget of at most 100 simulated designs per cell.

[Dataset](dataset.md) · [Training](architecture.md) · [Changelog](CHANGELOG.md) · [Original discussion](https://github.com/ShenShan123/Anakim/blob/6fc266648b1e9f1e525492161a97b15f880c1ce6/docs/original_plan.md)

## Decisions and priorities

1. The [seven-kit screen](dataset.md#results-for-every-pairing) found 92 fully confirmed topologies and 3,718 including preliminary results. Prioritize independent confirmation and unresolved cases before expanding training. Prefer full performance, then original functionality, with basic operation at all three points as the minimum. Report failed ports and proposed circuit repairs separately. Keep the engineering screen outside the audited releases and evaluation panel.
2. Preserve the [quality thresholds](dataset.md#design-quality), numerical limits, legal grids and usable measurements from failed designs. Investigate cold bandgap headroom and timestep-sensitive followers before collecting more examples.
3. Keep the source archive intact. Compare sampling and attention at fixed size on validation. Vary width and training data separately with matched budgets and episode order. Require better [forecasts](architecture.md#validation-and-scaling) before extrapolating.
4. Test fresh designs, real processes and held-out systems. Characterize RF behavior beyond the measured windows before drawing system-level conclusions.

## Transfer studies

The [study contract](../tests/test_study_contract.py) and [frozen rosters](dataset.md#splits-and-holdouts) define the two independent fits and their common panel. Report direct frozen predictions first, without ensembles or output corrections. Compare baselines and support-only adaptation separately. Keep language models auxiliary to pruning and functionality classification.

## Verification

Use the [release checks](dataset.md#verification) and [study tests](../tests/test_study_contract.py) before publishing results. Explain undefined references and report characterization, simulation, adaptation and inference costs separately.
