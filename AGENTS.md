# Anakim project guidance

**Pretrain two analog circuit regressors independently from scratch.** At ≤100 simulated support designs per topology and process, aim for MAPE ≤10% and R² ≥0.9 on the same metric in all 40 comparisons. Measure unseen technology and unseen topology separately on the same designs. Use the same shared architecture in both studies. Retain the joint holdout as a separate control.

## Working agreement

- Start with the [current plan](docs/plan.md) and the two audited datasets. Use the [original discussion](docs/original_plan.md) for history.
- Resolve ambiguity with the user before coding. Wait for their decision on critical departures from the plan.
- Check simulation results against measurements, logs and simulated waveforms.
- Maintain the plan and [changelog](docs/CHANGELOG.md). Commit and push to `main` at the end of each task.
- Use concise and easy-to-follow language to write all documents. Structure each doc from a summary/conclusion to details. No jargon, explain key concepts.

## Predictor design

- Prioritize simplicity, predictable model and data scaling, then transferability. Test scaling on validation before increasing capacity.
- Use a [shared predictor](docs/plan.md#shared-predictor). Bind sizing and independent device characteristics to GNN instances. Share one Transformer and one linear readout across metrics. Exclude ensembles, averaged predictions, circuit-specific models and hand-built output corrections. Fine-tune one copy on pooled support when testing adaptation.
- Regress numerical targets in physical units. Functionality classification is auxiliary. Keep language modeling and text generation outside the predictor. The Phase 1 LLM helps prune the design space.
- Evaluate [frozen in-context learning](docs/plan.md#in-context-regression) first. Reveal measured outcomes only for support designs. Report fine-tuning and generic baselines separately.

## Experiments

Keep [the same eight cells](docs/plan.md#transfer-studies) out of every pretraining run. They are `folded_cascode` (OTA), `nested_miller` (op-amp), `shunt_trim` (bandgap) and `pmos_input` (LDO) on ASAP7 and FreePDK3. Use only frozen train partitions.

- **Joint control.** Exclude both kits and all four clusters. Use every other available topology across the five source processes, including ICsprout55, and all 42 categories.
- **Cross-technology.** Use every available topology on SKY130, FreePDK45, GF180MCU, IHP SG13G2 and ICsprout55, including the four target variants. Exclude ASAP7 and FreePDK3 everywhere.
- **Cross-topology.** Use all 42 categories on all seven processes wherever available. Exclude the four clusters everywhere. Score only the same eight target cells as cross-technology.
- **Deployment.** Use every available cell except the eight targets. Report this separately. Both axes are familiar.

- Before training, verify the [design audit](docs/pretraining.md). In each category, at least 50% of distinct designs must operate, 25% must pass every original check and 10% must also meet [all final performance limits](docs/performance-limits.md). Require all three points, checking design-wide metrics once at nominal. Apply the three minimums separately to the releases, all train partitions, cross-technology and cross-topology. Retain the original per-point checks and disclose any relaxed limits.
- Collect every final performance metric. Exclude intermediate probes. Separate simulation status, functionality and specification compliance. Timeouts leave functionality unknown without other evidence. Retain valid measurements from nonfunctional designs.
- Freeze evaluation candidates before adaptive sampling. Group near duplicates and all PVT observations of a design in one split. Count designs and observations separately. Fit preprocessing on training data only.
- Validate ranges against device constraints. Preserve legal bounds and document evidence for changes.
- Record netlist, cluster, PDK and model revision, testbench, simulator version, parameters and seed. Keep adaptations reproducible and respect redistribution terms.
- The [pilot grid](configs/pilot.json) crosses SS/FF/TT/SF/FS, 90/100/110% nominal VDD and −40/0/25/75/125 °C. Record supported conditions in `pdk/` and actual PVT per `condition_id` in `performance/`. Supply actual PVT to the model.

## Repository

Follow the [layout](README.md#repository-layout) and [workspace setup](README.md#workspace-setup). Keep DUTs and benches together, shared benches by class, PDK libraries local and machine paths in `configs/local/`. Keep source snapshots and versioned domain tables in `data/`, characterization in `data/pdk/` and run evidence in `runs/`.

Use only `data/releases/phase1/` and `data/releases/phase5/` for training. Pin manifests. Add metrics as columns through [scripts/datasets.py](scripts/datasets.py), one table per category. Never introduce selectable dataset versions or layers.

## Verification

Run `python3 -m unittest discover -s tests` from the repository root.

- **Simulation.** Check RC and [analytic fixtures](scripts/check_measures.py). Match single, batched and reordered results by run, batch and row ID for each engine. Compare FineSim SPICE against HSPICE before accepting accelerated labels. Separate screening. Investigate missing rows, label changes and tolerance failures before scaling.
- **Data.** Check units, graph bindings, masks, duplicate groups and split overlap. Report coverage and failures by class and process. Preserve the test distribution during training balance.
- **Model.** Match support and query IDs across budgets and methods, including zero-shot and applicable baselines such as fixed-topology TabPFN. Verify hidden query labels cannot change predictions. Separate characterization, pilot and adaptation costs.
- **Docs.** Align this guide and the English plan. Recalculate affected counts and check links, examples and section references.

In handoffs distinguish measurements from estimates. State what ran, passed and remains unverified. If HSPICE or a model is missing, run applicable offline checks and identify the dependency.
