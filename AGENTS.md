# Anakim

Start with the [plan](docs/plan.md) and the [audited releases](docs/dataset.md). Resolve ambiguity before coding. Wait for the user's decision on any critical change to the plan.

Aim for MAPE ≤10% and R² ≥0.9 together on each of 40 comparisons at ≤100 support designs per cell. Use one shared Transformer and one scalar readout across circuits and metrics. No ensembles or output corrections.

Keep the predictor simple. Test scaling on validation before adding capacity. Both transfer studies start from scratch with the same shared model. Report frozen predictions first. Keep the joint control and deployment separate.

Use [split_roster](src/anakim/dataset/focus.py). Technology transfer excludes both target kits. Topology transfer excludes the four clusters. Deployment excludes only the eight target cells. Train on frozen training partitions only.

Check simulation results against measurements, logs and waveforms. Preserve legal sizing bounds and document evidence for changes.

Write plainly, with conclusions first. Update the [plan](docs/plan.md) and [changelog](docs/CHANGELOG.md). Commit and push to `main` at task end.

Everything related to datasets should be recorded into `docs/dataset.md`.
