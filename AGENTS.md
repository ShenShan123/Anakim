# Anakim project guidance

Anakim is a foundation model for predicting analog circuit performance from a topology graph, design parameters, process information, and PVT conditions. The central experiment measures how many target simulations a model needs to reach a given accuracy when both the topology and the process are new.

## Where to start

Maintain the [project plan](docs/plan.md) as the record of current research decisions. The first milestone is a reproducible multi-process dataset. Consult the [original discussion](docs/original_plan.md) for historical context when tracing a research choice. It contains earlier proposals that the plan has since revised.

| Task                                                                   | Read in the plan                                |
| ---------------------------------------------------------------------- | ----------------------------------------------- |
| Choose a milestone or update the roadmap                               | Parts I and IV                                  |
| Add a process, circuit, or parameter range                             | Sections 1.1–1.3 under Phase 1                 |
| Qualify simulators, benchmark sweeps, recover rows, or extract metrics | Sections 1.4–1.5                               |
| Change the data schema, sampling budget, or evaluation splits          | Sections 1.6–1.7 and the sampling rules in 1.3 |
| Trace a measurement or audit a device binding                          | Section 1.6.1                                   |
| Align device models, batch graphs, or mask variable-length sequences   | Sections 1.6.2–1.6.3                           |
| Train models, compare transfer methods, or extend the benchmark        | Part III                                        |

## Repo Structure

Use the [repository layout](README.md#repository-layout) for path conventions and the [workspace setup](README.md#workspace-setup) when moving to a new machine.

- Keep each circuit and its testbenches together in `circuits/<class>/<topology>/`. Put reusable class-wide testbenches in `circuits/<class>/shared/` and standalone checks in `circuits/smoke/`.
- Store local PDK files in [pdks/](pdks/README.md) by process and revision. Keep portable model mappings in `configs/pdks/`, sizing bounds in `configs/spaces/`, and machine-specific paths in `configs/local/`.
- Implement reusable logic in `src/anakim/`. Keep script entry points in `scripts/` and reproducible checks in `tests/`. Run `python3 -m unittest discover -s tests` from the repository root for offline checks.
- Under the workspace root, keep source snapshots and versioned domain tables in `data/` and execution evidence in `runs/`. Pin inputs with a release manifest before training. Keep generated device characterization in `data/pdk/`.

## Preserve the experimental design

- Track the source netlist, topology cluster, PDK and model revision, testbench, simulator version, parameter configuration, and random seed for each run. Keep model adaptations reproducible and respect the redistribution terms of each source.
- Validate proposed parameter ranges against device constraints. Keep the original legal bounds available for exploration. Record why a range changed and which observations supported the change.
- Separate simulation status, circuit functionality, and specification compliance. A timeout leaves functionality unknown unless other measurements establish it. Retain valid measurements from nonfunctional designs.
- Count distinct designs separately from PVT observations. Keep a design, its near duplicates, and all their PVT observations in one split. Freeze evaluation candidates before adaptive sampling and fit preprocessing on training data only.
- For joint transfer, exclude the target topology cluster and the target process family independently from pretraining. Evaluate on their intersection. Keep support and query designs disjoint. Report results for real and predictive PDKs separately.
- The PVT grid includes SS, FF, TT, SF, and FS, 90%, 100%, and 110% of nominal VDD, and −40, 0, 25, 75, and 125 °C. Record the supported subset selected for each PDK.

## Backbone Model Preference

Three principle when designing architecture of the foundation model:

- Simplicity first, then scaling-law, the last transferability.

## Verify the work

- **Simulation changes.** Check the RC example, then compare representative single runs with batched and reordered sweeps for each engine. Match every result by run, batch and row ID. Compare FineSim SPICE against HSPICE before accepting accelerated labels in the main dataset. Keep screening results separate. Investigate missing rows, changed labels, and values outside the agreed metric tolerances before scaling up.
- **Dataset changes.** Check units, graph-to-parameter mappings, missing-value masks, duplicate groups, and split overlap. Report coverage and failure counts by circuit class and process. Keep the fixed test distribution intact when balancing training data.
- **Model changes.** Compare against a baseline using the same splits, query designs, and target simulation budget. Account separately for device characterization, pilot runs, and adaptation.
- **Documentation changes.** Keep project guidance and the English plan consistent. Recalculate affected sample counts and check links, examples, and section references.

In the handoff, distinguish measured results from estimates. State what ran, what passed, and which checks remain unverified. If HSPICE or a required model is unavailable, run the applicable offline checks and identify the missing dependency.
