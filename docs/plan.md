# Anakim project plan

**Can one architecture transfer to a new process and to a new topology?** At a single budget of at most 100 simulated designs per cell, each study must reach MAPE ≤10% and R² ≥0.9 together on all 40 comparisons. [Frozen test results](architecture.md#frozen-results) reach 13/40 for technology and 11/40 for topology.

[Dataset and verification](dataset.md) · [Architecture and training](architecture.md) · [Changelog](CHANGELOG.md) · [Original discussion](https://github.com/ShenShan123/Anakim/blob/6fc266648b1e9f1e525492161a97b15f880c1ce6/docs/original_plan.md)

## Decisions and priorities

1. Require [30% full performance, 45% original functionality and 70% basic operation](dataset.md#design-quality) in each category for the release, the training partitions and both studies. Keep the 591 numerical limits, legal sizing bounds and valid measurements from failed designs. Add training geometries without changing the evaluation panel.
2. Prioritize [bandgap references](dataset.md#additional-bandgap-references). Compare nominal DC sweeps against independent supply ramps at the same temperatures. Check [timestep sensitivity](dataset.md#verification) in op-amp transients and near-zero bandgap readings. Keep signed, unclipped results.
3. Use the [variant audit](dataset.md#transfer-accuracy-of-the-variants) to distinguish extra wiring from repeated sampling of a category. Keep the source archive intact. Compare sampling and attention at fixed size and choose the recipe on validation. Test scaling on validation before adding capacity. Vary width and training data separately with matched budgets and episode order. Require better [forecasts](architecture.md#validation-and-scaling) before extrapolating.
4. Test fresh designs, real processes and held-out systems. Check RF behavior beyond the measured windows before drawing system-level conclusions.

## Transfer studies

Use the [frozen rosters](dataset.md#splits-and-holdouts) and the [same eight test cells](dataset.md#cross-technology-and-cross-topology-tests) for both studies. Technology transfer excludes ASAP7 and FreePDK3. Topology transfer excludes the four target clusters on every process. Train only on the frozen training rows. Keep the joint control and deployment separate.

Initialize each fit from scratch with the [same shared Transformer and scalar readout](architecture.md#one-prediction-per-metric). Report frozen predictions first, without ensembles or output corrections. Compare baselines and support-only adaptation separately. Keep language models auxiliary to pruning and functionality classification.

## Verification

- Follow the [release checks](dataset.md#verification) and [design quality thresholds](dataset.md#design-quality) before training. Verify [topology sizes and design counts](dataset.md#circuit-categories-and-topologies) against the released graphs and cells. Record dataset changes and simulation evidence in `dataset.md`.
- Use the [study tests](../tests/test_study_contract.py) to check support ordering, evaluation populations and scores. Document the recipe and results in `architecture.md`. Report undefined references and separate characterization, simulation, adaptation and inference costs.
