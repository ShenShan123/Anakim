# Anakim project guidance

Anakim aims to build a **large pretrained foundation model for analog circuit performance regression**. The primary experiment uses TabPFN-style in-context learning. Given a few simulated target designs, the pretrained regressor predicts continuous metrics for new designs with its weights fixed. Measure how many target simulations it needs to reach a given error when both the topology and the process are new.

## Goal

Train an extremely large and powerful analog foundation model lowering the MAPE <= 10%, R^2 >= 0.9 when predicting the final circuit perfomrance of the unseen analog topologies cross different technologies. We allow in-context learning or few-shot fine-tuning for the transfer learning. Research this topic to satisfy the accuracy expectation. 

## Where to start

Maintain the [project plan](docs/plan.md) as the record of current research decisions. The two audited datasets are the starting point for model construction and training. Consult the [original discussion](docs/original_plan.md) for historical context when tracing a research choice. It contains earlier proposals that the plan has since revised.

| Task                                                                   | Read in the plan                                                                                           |
| ---------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------- |
| Choose a milestone or update the roadmap                               | Parts I and IV                                                                                             |
| Add a process, circuit, or parameter range                             | Sections 1.1–1.3 under Phase 1                                                                            |
| Qualify simulators, benchmark sweeps, recover rows, or extract metrics | Sections 1.4–1.5                                                                                          |
| Change the data schema, sampling budget, or evaluation splits          | Sections 1.6–1.7 and the sampling rules in 1.3                                                            |
| Trace a measurement, its PVT combination or a device binding           | Section 1.6.1                                                                                              |
| Align device models, batch graphs, or mask variable-length sequences   | Sections 1.6.2–1.6.3                                                                                      |
| Work with the complete Phase 1 and Phase 5 datasets                    | [Dataset joins](docs/dataset.md#read-the-complete-collections) and [verification](README.md#use-the-dataset) |
| Check source coverage, reuse terms, or the RF fixtures                 | [Final source audit](docs/source-audit.md)                                                                  |
| Train models, compare transfer methods, or extend the benchmark        | Part III                                                                                                   |

## Repo Structure

Use the [repository layout](README.md#repository-layout) for path conventions and the [workspace setup](README.md#workspace-setup) when moving to a new machine.

- Keep each circuit and its testbenches together in `circuits/<class>/<topology>/`. Put reusable class-wide testbenches in `circuits/<class>/shared/` and standalone checks in `circuits/smoke/`.
- Store local PDK files in [pdks/](pdks/README.md) by process and revision. Keep portable model mappings in `configs/pdks/`, sizing bounds in `configs/spaces/`, and machine-specific paths in `configs/local/`.
- Implement reusable logic in `src/anakim/`. Keep script entry points in `scripts/` and reproducible checks in `tests/`. Run `python3 -m unittest discover -s tests` from the repository root for offline checks.
- Under the workspace root, keep source snapshots and versioned domain tables in `data/` and execution evidence in `runs/`. Pin inputs with the dataset manifest before training. Keep generated device characterization in `data/pdk/`.
- There are two datasets, `data/releases/phase1/` and `data/releases/phase5/`, with one table per category. Add new metrics to them as columns through [scripts/datasets.py](scripts/datasets.py). Never create dataset versions or layers that loaders must choose between.

## Preserve the experimental design

- Keep Analog Design Bench solutions out of training. The eight `ampic_` adaptations are for noncommercial research under CC BY-NC 4.0. See the [source credits and filter](docs/source-audit.md#rights-and-attribution).
- Select topologies from each type of circuit categories using ASAP7 and FreePDK3 as test circuits and tesh technologies. MUST cover each type of circuits in the test set. The design topologies for testing cannot be overlapped with those in the pre-training set, but they can be the same category (cluster). The remaining designs and technologies are in the training/validation set.
- Collect full performance metrics for each circuit category. Becuase the productive version of the foundation model will be directly used for different types of analog circuits, we want build the datasets with full performance metrics. Do NOT use intermediate metrics as final circuit performance metrics.
- Track the source netlist, topology cluster, PDK and model revision, testbench, simulator version, parameter configuration, and random seed for each run. Keep model adaptations reproducible and respect the redistribution terms of each source.
- Validate proposed parameter ranges against device constraints. Keep the original legal bounds available for exploration. Record why a range changed and which observations supported the change.
- Separate simulation status, circuit functionality, and specification compliance. A timeout leaves functionality unknown unless other measurements establish it. Retain valid measurements from nonfunctional designs.
- Count distinct designs separately from PVT observations. Keep a design, its near duplicates, and all their PVT observations in one split. Freeze evaluation candidates before adaptive sampling and fit preprocessing on training data only.
- The [pilot grid](configs/pilot.json) includes SS, FF, TT, SF, and FS, 90%, 100%, and 110% of nominal VDD, and −40, 0, 25, 75, and 125 °C. Record supported conditions in `pdk/` and the actual corner, voltage and temperature for each `condition_id` in `performance/`. Supply the selected PVT values as model inputs.

## Predictor design

Rank design choices by simplicity first, predictable scaling with model and data size second, and transferability third. Follow the [shared predictor](docs/plan.md#shared-predictor) and [in-context regression protocol](docs/plan.md#in-context-regression).

- Keep the GNN for topology. Bind sizing and independent device characteristics to the correct instances. Use one shared Transformer and one linear readout across metrics.
- Train on numerical regression targets and report errors in the original units. Treat functionality classification as auxiliary. Keep language modeling and text generation outside the predictor. The LLM agent in Phase 1 assists with design-space pruning during data preparation.
- During in-context evaluation, supply measured values only for support designs. Keep query outcomes hidden and model weights fixed. Report fine-tuning separately.

## Verify the work

- **Simulation changes.** Check the RC example and the [analytic fixtures](scripts/check_measures.py), then compare representative single runs with batched and reordered sweeps for each engine. Match every result by run, batch and row ID. Compare FineSim SPICE against HSPICE before accepting accelerated labels in the main dataset. Keep screening results separate. Investigate missing rows, changed labels, and values outside the agreed metric tolerances before scaling up.
- **Dataset changes.** Check units, graph-to-parameter mappings, missing-value masks, duplicate groups, and split overlap. Report coverage and failure counts by circuit class and process. Keep the fixed test distribution intact when balancing training data.
- **Model changes.** Compare against zero-shot prediction and applicable baselines, including TabPFN for fixed topologies. Match support and query designs across methods at each budget. Verify that changing hidden query labels leaves predictions unchanged. Account separately for device characterization, pilot runs, and adaptation.
- **Documentation changes.** Keep project guidance and the English plan consistent. Recalculate affected sample counts and check links, examples, and section references.

In the handoff, distinguish measured results from estimates. State what ran, what passed, and which checks remain unverified. If HSPICE or a required model is unavailable, run the applicable offline checks and identify the missing dependency.
