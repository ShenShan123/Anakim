# Anakim project plan v0.10

**A large pretrained foundation model for analog circuit performance regression**

Anakim aims to predict continuous quantities such as gain, bandwidth and power from a circuit graph, design parameters, device characteristics and operating conditions. Inspired by [TabPFN](https://pmc.ncbi.nlm.nih.gov/articles/PMC11711098/), the model will use a few simulated examples to predict new designs with its weights fixed.

The first milestone is a reproducible multi-process dataset. The [pilot configuration](../configs/pilot.json) gives starting values. Sampling, simulation and training strategies can change as evidence accumulates. Record what changed, why and how it affected coverage, accuracy or cost. The budgets below are estimates.

[Repository layout](../README.md#repository-layout) · [Original discussion](https://chatgpt.com/share/6b25f0fe-2534-83ea-a845-ec5ec1a6ec3d) · [Archived notes](original_plan.md)

## Part I. Research objective and roadmap

**How many target simulations does Anakim need to reach a given error when both the topology and the fabrication process are new?** The initial goal is 10–100 simulated target designs. Track the cost of every additional operating condition.

| Phase | Decision |
|---|---|
| 1. Dataset | Which circuits, processes and measurements are reproducible enough to scale? |
| 2. Baselines | How well do tabular and graph models perform at the same budget? |
| 3. Pretraining | How does prediction error change with model size and data coverage? |
| 4. Transfer | How much do simulated examples help on unseen topologies and processes? |
| 5. Extension | Does transfer hold for larger analog and mixed-signal systems? |

## Part II. Phase 1 — Dataset construction

### 1.1 Validate processes before allocating the simulation budget

| Pool | Candidate process design kits (PDKs) |
|---|---|
| Core · real processes | [SKY130](https://github.com/google/skywater-pdk-libs-sky130_fd_pr/blob/main/models/sky130.lib.spice), [GF180MCU](https://github.com/google/globalfoundries-pdk-libs-gf180mcu_fd_pr/blob/main/models/ngspice/sm141064.ngspice), [IHP SG13G2](https://github.com/IHP-GmbH/IHP-Open-PDK) |
| Expansion · predictive processes | [FreePDK45](https://eda.ncsu.edu/freepdk/freepdk45/), [ASAP7](https://asap.asu.edu/), [FreePDK3](https://github.com/ncsu-eda/FreePDK3) |

Pin [local PDK revisions](../pdks/README.md), model checksums, device mappings and license terms. Check device curves and a common OTA before qualifying each topology, analysis and operating range. Record unsupported combinations and reasons. Report real and predictive processes separately.

### 1.2 Curate topologies and balance the dataset

Start with one topology in each of the [five circuit classes](#15-determine-functionality-and-collect-metrics). Aim for about 20% of distinct designs per class, spread across supported process families and topology clusters. Report gaps and the cost of each class.

Use [LOADBench](https://zenodo.org/records/21759759) and [AnalogGym](https://github.com/CODA-Team/AnalogGym) as sources of candidate netlists, constraints and testbenches. Keep each circuit [with its testbenches](../README.md#where-a-new-circuit-goes). Check provenance, reuse rights and measurement definitions.

The fifth pilot topology is a **closed-loop synchronous buck converter** (`buck/synchronous_pwm`). Include the voltage-mode PWM controller, gate drivers, switching pair and LC output filter. It shares regulation tests with the LDO and adds switching behavior. Record any behavioral blocks and measure transient cost before expanding coverage.

Deduplicate device–net graphs using device types, terminal roles and external connections. Keep distinct sizings and source mappings. Group near duplicates before splitting. Limit dense clusters while preserving extremes, rare failures and both sides of the functional boundary.

### 1.3 Prune the design space with an LLM agent and sample adaptively

Use an LLM agent during dataset preparation to propose parameter bounds and matching relationships. Validate units, geometry, integer constraints and voltage limits against each PDK. Keep the full legal range, evidence for changes, configuration version and seed.

Freeze evaluation candidates before adaptation. Start with broad coverage, then explore sparse regions and functional boundaries. Use the pilot sampling fractions as a starting point. Recheck constraints and duplicates after rounding. Widen bounds if full-range probes uncover missed behavior.

### 1.4 Accelerate simulation without changing the benchmark

Use HSPICE as the benchmark reference. Compare FineSim full SPICE on the same designs, conditions and analyses. Keep unverified results and faster screening modes separate. See [simulator options and sources](simulation-sources.md).

- Check the [RC sweep](../circuits/smoke/rc_sweep.sp) against independent runs. Use `.PARAM` and `.DATA` for compatible HSPICE rows. Verify each engine's sweep and measurement syntax.
- Compare single, batched and shuffled runs on working, failing and borderline cases. Require consistent labels, valid measurements and agreement within predefined metric tolerances. Use independent starts for state-sensitive circuits.
- Match outputs by run, batch and row ID. Preserve logs and partial results. Retry unresolved rows in smaller batches or individually. Audit qualified accelerated runs against HSPICE.
- Tune batch size and concurrency under CPU, memory and license limits. Compare validated design–PVT pairs per hour, including confirmed functional failures. Report unknown rates, metric coverage and retry costs alongside throughput.

### 1.5 Determine functionality and collect metrics

Define stimuli, loads, observation windows and decision thresholds before sampling. Run essential tests at every selected PVT point. The metrics below are starting priorities.

| Class | Functional check | Example metrics |
|---|---|---|
| OTA | Differential input changes output current in the expected direction | Transconductance, output resistance, gain, bandwidth, noise |
| Voltage-output op-amp | Closed-loop output tracks a small signal without railing | Gain, unity-gain frequency, phase margin, slew rate, settling time |
| Bandgap reference | Starts and settles to a stable reference | Reference voltage, temperature drift, line sensitivity, startup time |
| Low-dropout regulator (LDO) | Starts and regulates under the specified load | Dropout, quiescent current, regulation, transient recovery |
| Synchronous buck converter | Starts under load and sustains regulated output over complete switching cycles | Efficiency, output ripple, startup time, load-step recovery |

Keep three independent labels. **Simulation status** describes execution. **Functionality** records whether the circuit works at that condition. **Specification compliance** records which limits it meets. A timeout leaves functionality unknown unless other measurements establish it. Retain valid measurements from nonfunctional designs.

Aim for roughly equal numbers of functional and nonfunctional training designs at nominal conditions within each class and process family. Keep evaluation distributions fixed. Sample expensive optional analyses across outcomes, mark omissions as `not_run` and retain every point needed for aggregate metrics.

### 1.6 Separate the four data domains and align variable-length inputs

#### 1.6.1 Keep four independently verifiable datasets

**The actual PVT combination belongs to item 4, circuit performance.** Its condition catalog records the process corner, applied supply voltage and temperature. These are known model inputs. The measured circuit metrics are the targets.

| Domain under `data/` | What it owns | How to verify it |
|---|---|---|
| 1. Circuit topology · `topology/` | `topology_id`, source netlist, cluster, instances, nets and terminal roles | Compare connectivity and device counts with the circuit under test. |
| 2. Design parameters · `design/` | `design_id`, topology, PDK revision, device bindings, sampled and derived values, units and seed | Expand shared parameters and compare with the instantiated deck. |
| 3. PDK characteristics · `pdk/` | Model catalog, supported PVT ranges, model revisions and independent device lookup tables (LUTs) | Reproduce device curves and check legal bounds. |
| 4. Circuit performance · `performance/` | Condition catalog, **actual PVT**, testbench revision, stimulus, load, analysis attempts, labels and measured values | Trace each value to its condition and raw output. Check units and replay selected cases. |

The [candidate grid](../configs/pilot.json) has 75 possible points across SS, FF, TT, SF and FS corners, 90%, 100% and 110% of nominal VDD, and −40, 0, 25, 75 and 125 °C. Select three supported points per design where possible, including nominal.

```text
performance.observation (design_id, condition_id)
  design_id    → topology_id, pdk_rev, sizing
  condition_id → corner, vdd_v, temperature_c, testbench_rev, stimulus, load
```

For example, a design tested at TT, 1.80 V, 25 °C and again at TT, 1.62 V, 25 °C keeps one `design_id` and gets two `condition_id` values. Changing the load also creates a new condition, even at the same PVT.

Keep every attempt and accept at most one per design, condition and analysis in a release. Record simulator build, options, extraction version and artifact path. Follow the [row map](../README.md#trace-a-result) to replay a measurement. Pin all four table versions, checksums and splits in the release manifest.

#### 1.6.2 Align by meaning and identity

Join each instance to its model and parameter owners by key. Retain shared sizing relationships, pin roles, physical units and device-specific fields. Only instantiated devices contribute tokens. Flag missing required bindings as unsupported. Keep unavailable features masked. Check that joins preserve the number of designs and conditions.

#### 1.6.3 Pad within a batch and mask by purpose

Keep variable-length graphs and sequences. Use `[EOS]` to end serialized parameter and metric sequences, then right-pad with `[PAD]` within a batch. Separate attention, feature, regression and classification masks. Preserve measured zeros and omit undefined targets from loss. Verify that row order, padding and unused PDK models leave predictions unchanged.

### 1.7 Pilot size and criteria for scaling up

These planning estimates assume all six PDKs qualify and each design has three PVT points. Compute actual totals from supported combinations.

| Stage | Topologies | Designs per topology × PDK | Distinct designs | Design–PVT pairs |
|---|---:|---:|---:|---:|
| Five-class pilot | 5 | 256 | 7,680 | 23,040 |
| Possible expansion | 20 | 2,500 | 300,000 | 900,000 |

The expansion estimate includes the pilot topologies. Additional analyses, loads and retries affect cost without creating new designs. Before expanding, review traceability, duplicate rates, functional balance, metric coverage, failure reasons and cost by class and process.

Keep each design, its near duplicates and all their PVT observations in one split. Fit preprocessing on training data only. For joint transfer, independently exclude the target topology cluster and target process family from pretraining. Evaluate on their intersection. Keep support and query designs disjoint.

## Part III. Phases 2–5 — Modeling, transfer, and validation

### Phase 2. Establish comparable baselines

Compare [TabPFN](https://github.com/PriorLabs/TabPFN), Gaussian processes and tree models on fixed topologies. Use graph baselines across topologies. Match support designs, queries and simulation budgets. Test how much independent device characterization improves transfer.

### Phase 3. Joint pretraining

#### In-context regression

Sample tasks defined by topology, PDK revision and testbench. Provide the simulated support designs, their valid measurements and a new query design. Vary the number of examples, including zero. Train on the query's valid targets. At evaluation, freeze the weights and verify that hidden query outcomes cannot affect predictions.

#### Shared predictor

Start with a small graph neural network (GNN) for topology, one decoder-only Transformer and one shared linear readout. The predictor performs numerical regression. Functionality classification is auxiliary.

```mermaid
flowchart TD
    G["Device-net graph"] --> E["Topology GNN"]
    E --> J["One token per device"]
    X["Sizing and device LUTs"] --> J
    J --> D["Shared Transformer"]
    C["PVT and testbench"] --> D
    S["Simulated examples"] --> D
    Q["Metric queries"] --> D
    D --> R["Shared linear readout"]
    R --> Y["One value per metric"]
```

Bind sizing and independent LUT features to each device after graph encoding. Include global parameters and test conditions. Predict all requested metrics in one pass and report them in physical units. Keep the query design's measured operating points and simulation statuses out of the inputs.

#### Scaling experiment

Keep the GNN small while varying Transformer size and the number of distinct training designs. Compare validation error at matched compute and support budgets. Test whether a scaling law fits the measured curves before extrapolating. Let the results guide investment in additional simulations or model capacity.

### Phase 4. Few-shot adaptation and evaluation

Compare frozen-weight predictions at 0, 5, 10, 20, 50 and 100 support designs on fixed queries. Evaluate fine-tuning and training from scratch separately. Report per-metric errors, worst-corner error and auxiliary functionality F1. Account for device characterization, simulations, inference and adaptation when comparing cost at a target error.

### Phase 5. Build complex analog and mixed-signal design collections

Explore precision sensor interfaces, fully differential signal chains, baseband filters, ADCs and DACs, and power converters beyond the pilot buck. Start with testable blocks and preserve hierarchy when combining them. Keep RF outside the current scope. Validate selected designs in HSPICE and explore licensed commercial processes where available.

## Part IV. Immediate priorities

1. Select a reproducible netlist and testbench for each class. Define essential tests and the metric dictionary.
2. Check the six PDKs, run the RC comparison and benchmark representative short and long simulations.
3. Freeze evaluation candidates, run the supported pilot and trace one measurement back to its deck. Use the evidence to choose the next sampling and scaling experiments.
