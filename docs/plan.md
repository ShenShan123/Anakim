# Anakim project plan v0.9

**A large pretrained foundation model for analog circuit performance regression**

Anakim will pretrain one multi-output regressor across circuit topologies, fabrication processes and operating conditions. The goal is to predict continuous performance metrics for new designs using a small set of simulated examples and a fixed set of pretrained weights.

The current milestone is a reproducible, high-quality dataset for evaluation across fabrication processes. First, validate multiple open process design kits (PDKs) using the same benchmark circuits. Then allocate simulation resources to the combinations that pass validation.

This plan combines the [original discussion on analog circuit pretraining](https://chatgpt.com/share/6b25f0fe-2534-83ea-a845-ec5ec1a6ec3d) with subsequent dataset requirements. All sample counts, sampling ratios, and acceptance thresholds are proposals. No experimental results are available yet.

See the [repository layout](../README.md#repository-layout) for the working directories and the [archived research notes](original_plan.md) for the earlier proposal. The [pilot configuration](../configs/pilot.json) records the initial candidate pools, sampling budget, and PVT grid.

## Part I. Research objective and roadmap

**How many simulated examples does a pretrained regressor need to reach a target error when both the circuit topology and the process are new?** The working target is 10–100 distinct designs. Count every additional process corner, supply voltage and temperature (PVT) observation in the simulation cost.

The model takes its cue from [TabPFN](https://pmc.ncbi.nlm.nih.gov/articles/PMC11711098/), which uses labeled examples as context for predictions on new rows. For Anakim, each example describes a circuit design and its test conditions. A graph neural network (GNN) captures circuit connectivity. A shared Transformer uses the examples to estimate the requested physical quantities for a new design. This is **in-context regression**. The predictor operates on structured numerical features and graphs. Language modeling and text generation are outside its scope.

| Phase | Work | Deliverables and decisions |
|---|---|---|
| 1. Dataset construction | Validate PDKs, curate topologies, prune design spaces with an LLM agent, benchmark HSPICE and FineSim, and standardize labels | A versioned dataset, reproducible netlists, a quality report, and fixed evaluation splits. Part II details this phase. |
| 2. Baselines and representations | Compare tabular and graph models and build device characterization lookup tables (LUTs) | Select topology and process representations and establish baseline errors for each metric. |
| 3. Joint pretraining | Sample regression tasks across topologies and processes. Train the GNN and shared Transformer to predict held-out designs from simulated examples. | Measure how regression error changes with model size, pretraining data and context size. |
| 4. Few-shot transfer | Evaluate in-context learning (ICL) with fixed weights. Compare with zero-shot prediction, tabular baselines, fine-tuning and training from scratch. | Plot per-metric error against target simulation cost across topologies, processes and PVT conditions. |
| 5. Extended validation | Build complex analog and mixed-signal collections for sensing, filtering, power conversion, and data conversion. Validate on licensed commercial processes where available. | Assess generalization across circuit classes and the value of the model for design optimization. |

### Proposed schedule

The original estimate assumes a team of three to five people.

| Period | Milestone |
|---|---|
| Weeks 1–2 | Define the data specification, select benchmark circuits, and validate processes. |
| Weeks 3–5 | Complete the pilot and the first data quality review. |
| Weeks 6–8 | Establish baselines on the validated subset while expanding the dataset. |
| Weeks 9–16 | Complete joint pretraining and process representation experiments. |
| Weeks 17–24 | Run few-shot evaluations, ablations, and experiments for the first paper. |
| Months 7–12 | Expand from individual blocks to complex analog and mixed-signal systems. |

Revise the schedule after the pilot. The main uncertainties are the effort required to adapt PDKs and the measured simulation throughput.

## Part II. Phase 1 — Dataset construction

### 1.1 Validate processes before allocating the simulation budget

Check HSPICE compatibility for **six PDKs** in parallel. The core pool covers three real fabrication processes. The expansion pool contains three predictive PDKs. Apply the same validation procedure to both pools and report coverage, sample counts, and transfer performance separately.

Use the repository's [PDK directory](../pdks/README.md) for local model libraries. Resolve each revision from `pdks/<pdk_id>/<revision>/`, keep portable device mappings in `configs/pdks/`, and write generated characterization tables to the workspace under `data/pdk/`.

| Pool | PDK | Process node | Initial validation |
|---|---|---|---|
| Core | [SKY130](https://github.com/google/skywater-pdk-libs-sky130_fd_pr/blob/main/models/sky130.lib.spice) | 130 nm | Check model references, device subcircuits, and geometry units. Reproduce reference results from existing amplifier netlists. |
| Core | [GF180MCU](https://github.com/google/globalfoundries-pdk-libs-gf180mcu_fd_pr/blob/main/models/ngspice/sm141064.ngspice) | 180 nm | Check ngspice model syntax, design parameter files, and device voltage ratings. |
| Core | [IHP SG13G2](https://github.com/IHP-GmbH/IHP-Open-PDK) | 130 nm SiGe BiCMOS | Validate MOS, HBT, and passive models separately. Compare with SKY130 to study transfer between platforms at the same nominal node. |
| Expansion | [FreePDK45](https://eda.ncsu.edu/freepdk/freepdk45/) | 45 nm | Compare single runs and HSPICE sweeps at nominal, fast, and slow corners. |
| Expansion | [ASAP7](https://asap.asu.edu/) | 7 nm FinFET | Check the BSIM-CMG version, allowed integer fin counts, and parallel device multiplicities. Verify the device mapping. |
| Expansion | [FreePDK3](https://github.com/ncsu-eda/FreePDK3) | 3 nm | Inspect `hspice/models` for available devices, geometry parameters, and bias ranges. Start with the common OTA benchmark. |

To assess cross-node transfer, train once on the core pool alone and once with the expansion pool added. Evaluate both models on the same held-out real processes. Report how predictive PDKs affect generalization to real processes.

#### Validation procedure for each PDK

1. Pin the source, version, and model file checksums. Record the license, redistribution terms, device mappings, pin order, geometry units, rated voltages, temperature range, available corners, and simulator version.
2. Sweep NMOS and PMOS current–voltage curves. Test resistors, capacitors, and any required bipolar devices. Then simulate a common differential pair or five-transistor operational transconductance amplifier (OTA). Check current magnitude and polarity, transconductance, gain, and temperature trends against reference simulations or device curves from the source. Save device sweeps for later LUTs, including gm/Id.
3. Validate the testbench and sweep consistency for each of the four circuit classes. Record status, supported conditions, and blockers for every PDK × topology × analysis combination. If a PDK lacks a required BJT, skip the bandgap circuits that depend on it and retain validated MOS circuits.
4. Keep HSPICE as the reference for the main benchmark. Qualify FineSim separately for each PDK revision, device set, topology, testbench, analysis and supported PVT range using Section 1.4. Document model syntax changes and repeat the device checks. Where HSPICE is unavailable, start with independent FineSim SPICE runs and publish coverage separately pending comparison. Keep ngspice-only and Xyce-only combinations in separate reference datasets.

### 1.2 Curate topologies and balance the dataset

Keep the circuit under test and its testbenches in [one topology directory](../README.md#where-a-new-circuit-goes). Parse `dut.sp` for topology deduplication. Record the revision of each `tb_<analysis>.sp` separately so changes to stimulus or load preserve the circuit identity.

**Sources and classification.** Extract op-amp topologies, sizing constraints, and annotations from [LOADBench](https://zenodo.org/records/21759759). Select amplifier, voltage reference, and low-dropout regulator (LDO) netlists and testbenches from [AnalogGym](https://github.com/CODA-Team/AnalogGym). Keep circuits without a reproducible testbench in the structural library for now. Distinguish OTAs from voltage-output op-amps by output type and test configuration. Map aliases from different sources to one primary class.

**Exact duplicates.** Separate the circuit under test from its testbench. Build a bipartite graph of devices and nets. Preserve device types, terminal roles, external port roles, and supply connections. Ignore names, ordering, and continuous sizing values. Use graph hashes to find candidates and labeled graph isomorphism to confirm duplicates. Merge identical templates while retaining distinct parameter sets, provenance, and device mappings for each PDK.

**Near duplicates.** Cluster circuits by input stage, load, gain stages, and compensation network. Limit the number of topologies per cluster and favor structural diversity. After simulation, downsample dense groups only when both parameters and performance are similar and the topology, process, test conditions, and functional status match. Preserve extremes, rare failure modes, and samples on both sides of the functional boundary.

**Budget.** Initially allocate about 25% of distinct designs to each class — OTAs, voltage-output op-amps, bandgap references, and LDOs. Within each class, divide the budget among process families and topology clusters. Use shared topologies for fair comparisons across processes and retain process-specific circuits for broader coverage. Document gaps and address them by adding topologies or sampling new designs. Avoid duplicating scarce examples.

### 1.3 Prune the design space with an LLM agent and sample adaptively

The LLM agent assists with dataset preparation. Its proposed ranges guide sampling. The circuit regressor learns from the resulting designs and verified simulation measurements.

Create a reviewable parameter configuration for each topology × PDK pair. Record independent variables, derived relationships, units, bounds, steps, sampling scales, and the rationale for each choice. The agent identifies differential pairs, current mirrors, bias networks, and compensation networks, then proposes shared variables and ratios. Scripts enforce the PDK's geometry rules, device types, integer multiplicities, and voltage limits. Treat approximate matching and preferred operating regions as soft constraints.

Start with a small global sample across the legal range. Refine bounds using operating points, failure modes, and parameter sensitivity. Version the bounds and measure coverage before and after pruning. If exploration repeatedly uncovers new operating regions, performance extremes, or rare failures in excluded regions, restore or widen the relevant ranges.

| Sampling method | Initial budget | Selection rule |
|---|---:|---|
| Scrambled Sobol | 50% | Cover the pruned space. Sample positive parameters spanning wide ranges on a logarithmic scale. |
| Adaptive sampling | 25% | Prioritize sparse regions, high prediction disagreement, and underrepresented functional outcomes. |
| Boundary sampling | 15% | Interpolate and perturb nearby designs with opposite functional outcomes. Retain samples on both sides. |
| Full-range exploration | 10% | Sample the original legal range to detect gaps introduced by pruning. |

Start with Sobol sampling and full-range exploration while feedback is unavailable. Use the results to select subsequent batches. Snap sampled values to legal increments, recompute derived parameters, recheck constraints, and remove duplicates. Save each batch's random seed, sampling method, and bounds version. Freeze an independent test candidate pool before adaptive sampling and exclude it from tuning.

### 1.4 Accelerate simulation without changing the benchmark

Optimize **validated design–PVT records per wall-clock hour**. Count a pair once when its required tests are complete and functionality is known, including confirmed failures. Report the unknown rate and valid coverage of each requested metric alongside throughput. Compare the same candidates and measurement requirements. Report savings from requesting fewer optional measurements separately.

#### 1.4.1 Choose a simulator for each workload

FineSim is installed on the server. First record the installed builds, available modes, license costs per job and thread count, CPU and memory allocation, and local scratch space. Verify model support, sweep syntax, measurement output and initialization on that installation. The [simulator references](simulation-sources.md) describe available techniques. They do not establish which features are licensed or how fast Anakim will run.

| Workload | First experiment | Use of results |
|---|---|---|
| Small OTA and op-amp DC/AC sweeps | Start with independent single-threaded batches. Compare HSPICE and FineSim **full SPICE** on identical rows. | Choose a qualified configuration per analysis for training. Keep a fixed HSPICE reference evaluation set. |
| Bandgap and LDO startup, settling and load steps | Compare full SPICE engines with identical ramps, initial states, loads and observation windows. Test more threads if solving dominates. | Require agreement on startup, stability and threshold crossings. Retain independent cold starts where the preceding row affects the outcome. |
| Optional screening | If available, compare FineSim **FastSPICE** and a native [ngspice control loop](https://ngspice.sourceforge.io/ngspice-control-language-tutorial.html) on compatible models. Check loop results against fresh processes. | Rank training proposals or debug testbenches. Keep screening values separate. Confirm selected designs with the qualified full SPICE flow. |
| Large extracted or hierarchical circuits in Phase 5 | If licenses and hardware permit, benchmark [PrimeSim SPICE GPU acceleration](https://www.synopsys.com/content/dam/synopsys/implementation%26signoff/datasheets/primesim-spice-ds.pdf) on a representative large netlist. | Treat this as a separate experiment. The FineSim installation alone establishes no GPU capability. |

#### 1.4.2 Batch compatible rows and verify their identity

**Run multiple parameter sets with one netlist.** Within each batch, keep the topology, model version, process corner, VDD, temperature, load, stimulus, and analysis settings fixed. Define defaults and derived relationships with `.PARAM`. Each row of the `.DATA … .ENDDATA` block supplies one complete candidate to the analysis command. This preserves the intended combinations and avoids a Cartesian product of the columns.

Use the [PDK-independent RC netlist](../circuits/smoke/rc_sweep.sp) to verify parameter substitution, row ID reporting, and measurement parsing. For HSPICE syntax, see the [Synopsys quick reference](https://www.synopsys.com/content/dam/synopsys/verification/hspice-quickrefcard-M-2017-03.pdf) and the [.DATA examples in the command reference](https://cseweb.ucsd.edu/classes/wi10/cse241a/assign/hspice_cmdref.pdf#page=82).

At 100 MHz, `|H| = 1 / sqrt(1 + (2πfRC)²)` gives theoretical magnitudes of **0.846733, 0.622677, and 0.369698** in row order. Compare the sweep results with these values and with three independent single-point netlists.

In HSPICE, replace the example parameter columns with independent variables such as width, length, finger count, multiplicity, bias current, resistance and capacitance. Share variables within matched groups. Use `.DC DATA=candidates`, `.AC … SWEEP DATA=candidates`, or `.TRAN … SWEEP DATA=candidates` as appropriate. Specify a separate sweep variable for an inner input sweep. Validate noise separately. Render the same manifest using each engine's verified syntax. Fall back to independent decks when a sweep cannot reliably echo row IDs.

Match `run_id + batch_id + row_id` to `design_id + condition_id + analysis_id` through the manifest. Check row counts, uniqueness, echoed parameters and measurement status. Never infer identity from output order. Preserve partial results and logs. Split batches with unresolved rows, retry only those rows, then isolate persistent failures in single runs with a bounded retry count. Record queue and license failures separately from numerical failures.

#### 1.4.3 Benchmark the server before scaling

1. **Freeze the workload.** Start with one validated OTA and then one startup-sensitive circuit, each with 256 fixed calibration designs. Include working, failing and boundary cases. Use nominal and two supported stress conditions. Keep calibration outside evaluation. Charge these runs to the validation budget and reuse exact matches in training only where the split permits.
2. **Isolate batching.** On one worker and one thread per engine, compare single runs with 16, 64 and 256 rows per deck. Keep numerical settings fixed within each engine. Repeat with shuffled row order and check against independent runs. Disable result reuse during timing.
3. **Test concurrency.** For the best two passing batch sizes, increase concurrent workers from 1 to 2, 4 and 8 while resources permit. One circuit at three PVT points offers only three jobs per analysis at 256 rows per deck, versus twelve at 64. Queue enough independent groups to compare 8 workers × 1 thread, 4 × 2 and 2 × 4 under equal CPU and license limits. Count native simulator threads and processes against the same allocation.
4. **Measure end to end.** Repeat finalists three times in alternating order. Measure elapsed time from submission through verified storage. Track queue and license waits, startup and model load, solve, extraction, bytes written, peak memory, CPU-hours, license-hours by feature, retries and p95 batch duration. Report median throughput and range. Also test a mixed queue of qualified HSPICE and FineSim jobs if both can run concurrently.
5. **Choose by evidence.** Keep the fastest passing configuration for each workload at the available resource budget. Divide the desired number of validated records by the measured aggregate rate for the same workload mix, including audit and retry time. Report distinct designs completed across all requested PVT points separately.

**Acceptance.** Compare singles, ordered sweeps and shuffled sweeps within each engine first, then compare matched full SPICE results against HSPICE. Require unambiguous rows, matching measurement validity and identical functional and specification decisions on the qualification set. Investigate every unknown transition. Apply `|value − reference| ≤ atol + rtol × |reference|` to valid values using tolerances fixed per metric before timing. Use absolute differences for dB and wrapped phase differences for angles. Compare startup crossings and waveform shape on selected traces. Reject configurations that lose coverage or depend on row order.

**Production audit.** Pin one engine and mode per qualified workload. For a proposed 5% random sample of accelerated training rows, stratified by class, PDK and outcome, replay in HSPICE. Also replay threshold-adjacent cases and anomalies. On discrepancies, quarantine the affected group, diagnose the cause and repeat qualification or revert to HSPICE. Track paired residuals by process to detect simulator bias. Requalify after changes to the simulator, numerical options, model files, deck or extraction code.

#### 1.4.4 Keep workers busy and avoid repeated work

- Dispatch short DC/AC and long transient jobs to separate queues. Start with a bounded local process pool. On a Slurm cluster, use [throttled job arrays](https://slurm.schedmd.com/job_array.html) and [scheduler-managed licenses](https://slurm.schedmd.com/licenses.html) where configured. Bound each pool by available cores divided by threads per job, memory divided by measured peak usage with headroom, and available licenses. Account for shared limits across pools.
- Use a private scratch directory per batch. Save scalar measurements and requested operating points by default, plus waveforms for a fixed audit sample, boundaries and anomalies. Parse locally, validate, then publish checksummed files and a completion manifest atomically. Keep logs and row maps. Resume from verified completions after interruption.
- Deduplicate exact inputs after legal rounding. Key reusable results by resolved circuit and parameter values, all model and include checksums, testbench, PVT, stimuli, analysis, initialization, random seed, simulator build, mode and settings. Reuse only complete, qualified results. Re-extract from sufficient raw evidence when a metric definition changes. Retain the source attempt and charge no new solve for a cache hit.

### 1.5 Determine functionality and collect metrics

Before sampling, fix the stimuli, loads, observation windows, functional thresholds, required metrics and specification version for each circuit class. Validate them using known working designs and controlled failures.

| Circuit class | Example functional criterion | Priority metrics |
|---|---|---|
| OTA | At the specified common-mode voltage and load, a differential input changes the output current in the expected direction. | Transconductance, output resistance, gain, bandwidth, noise, input common-mode range |
| Voltage-output op-amp | In the specified closed-loop configuration, the output tracks a small signal without staying at a supply rail. | DC gain, unity-gain frequency, phase margin, CMRR, PSRR, slew rate, settling time, output swing |
| Bandgap reference | After power-up, the circuit leaves the zero-current state and establishes a stable reference within the observation window. | Reference voltage, temperature drift, line regulation, startup time, PSRR, noise |
| LDO | The regulator starts and reaches regulation at the specified input voltage and load. | Dropout voltage, quiescent current, line and load regulation, overshoot, undershoot, recovery time, stability |

Collect node voltages, branch currents, power consumption, device operating regions, Id, gm, gds, Vth, and Vdsat across classes. Link aggregate metrics such as temperature drift, regulation, and worst-corner performance to the full sweep. Retain the raw points and calculation method.

#### Spend simulation time where it adds measurements

1. **Before dispatch**, reject illegal geometries and exact duplicates. Use device LUTs, previous training results or a cheap surrogate to prioritize new proposals. Preserve full-range exploration and check a random sample of low-ranked proposals with full SPICE. Count missed working designs and rare failures. Compare total cost at equivalent coverage. If every proposal still needs a full solve, skip a separate screening simulation unless it saves time elsewhere.
2. **For every selected design and PVT point**, collect bias and power plus the functional tests above. Check OTA response and closed-loop op-amp tracking under the specified drive. Run the full power-up window for bandgaps and LDOs even when DC looks unpromising. A failed screen alone cannot establish a negative label.
3. **Reuse compatible measurements.** For example, extract gain and bandwidth from one AC response. Measure unity-gain frequency and phase margin together on a valid loop-gain bench. Keep incompatible stimuli or feedback configurations separate. Compare any coarser frequency grid or larger transient time step against a fine reference, including crossings and narrow peaks.
4. **Sample optional tests.** For each costly optional analysis such as integrated noise, detailed load transients or mismatch, first try a seeded 25% sample of eligible training designs stratified by class, PDK and nominal outcome, including unknowns. Add boundary and rare cases explicitly. Run all conditions needed for each selected aggregate. Record selection rule, probability, seed and realized coverage. Mark omissions `not_run` and mask them. Freeze the evaluation measurement schedule independently and run every required evaluation metric.

#### Keep three labels independent

- `sim_status` records success, timeout, nonconvergence, or configuration error for each analysis. When evidence is insufficient, set functionality to `unknown` and exclude the design from positive and negative counts for that condition.
- `functional` records basic functionality under each condition and the reason for any failure. Count distinct training designs at nominal conditions. Initially target a **1:1 ratio of functional to nonfunctional designs** within each circuit class × process family. Sample additional designs first and adjust training weights if needed. Report observed ratios at each PVT condition and failures across conditions.
- `spec_pass` records pass, fail, or indeterminate for each specification and for the full set. An LDO that regulates but exceeds its quiescent current limit functions correctly and fails its specification. Preserve the predefined sampling distribution in the test set.

### 1.6 Separate the four data domains and align variable-length inputs

#### 1.6.1 Keep four independently verifiable datasets

Store each domain as versioned Parquet tables in its own directory. Preserve source values and units alongside any canonical conversions. Keep raw waveforms and logs in separate files referenced by the tables. Generate model tensors from a pinned snapshot of all four domains at training time. The four directories below sit under `data/`. Each version lives in `data/<domain>/<version>/`. The release manifest in `data/releases/<release_id>/manifest.json` pins a compatible set of versions and the split assignments.

| Domain | Record identity and content | Independent verification |
|---|---|---|
| Circuit topology — `topology/` | `topology_id` identifies a versioned template. Within it, `instance_id` and `net_id` identify device and net nodes. Store circuit class, cluster, hierarchy, abstract device requirements, terminal-to-net edges, external port roles, matching groups, and source netlist. | Compare the graph with the source circuit after removing the testbench. Verify device counts, pin roles, connectivity, group membership, and isomorphism under renaming. |
| Design parameters — `design/` | `design_id` identifies one concrete implementation of a `topology_id` on a `pdk_rev`. Bind each instance to a `model_id` and pin map. Store parameter rows keyed by design, owner kind, owner ID, and parameter ID. Owners may be instances, matched groups, or the whole circuit. Keep sampled values, derivations, expanded device values, bounds version, and seed. | Resolve every owner. Recompute derived values, enforce units and discrete steps, expand groups, and compare with each simulator's instantiated netlist and sweep row. |
| PDK characteristics — `pdk/` | `(pdk_rev, model_id)` identifies a model in a pinned PDK release. Store process family, real or predictive origin, device class, variant, terminals, parameter schema, legal ranges, and supported corners. Index device characterization by model, geometry, bias, corner, temperature, and characterization recipe. | Check model checksums, units, legal domains, and LUT coverage. Reproduce selected device curves independently of any target circuit. |
| Circuit performance — `performance/` | `(design_id, condition_id)` identifies a condition record. Store PVT, testbench revision, stimulus, and load in the condition catalog. Keep analysis attempts, the three labels from Section 1.5, failure reasons, and measured values with metric ID, scope, unit, status, extraction version, and raw artifact references. | Re-extract selected measurements from raw evidence. Check units, labels, and measurement windows. For aggregate metrics, replay the full referenced sweep group. |

A design may have many condition records. Keep retries, screening runs and paired solver checks under distinct `attempt_id` values. Record purpose, simulator, build, solver mode, options, seed, manifest checksum, timing and artifact path per attempt. For each design, condition and analysis, select at most one accepted attempt per release. Preserve unresolved failures and valid measurements from partial runs. A retry, another analysis, or a derived metric never creates another design. Define scope, units, measurement method, transformation and comparison tolerances in the metric dictionary.

The proposed joins use scoped keys. A local name such as `M1` can recur across designs.

```text
performance.attempt (design_id, condition_id, analysis_id, attempt_id)
  -> design.header (design_id) -> topology.template (topology_id)
  -> design.binding (design_id, instance_id)
       -> topology.instance (topology_id, instance_id)
       -> pdk.model (pdk_rev, model_id)
```

Resolve `topology_id` and `pdk_rev` from the design header. Get the member instances of a matched group from the topology. Resolve PVT, stimulus, load, and testbench revision from `condition_id` in the performance catalog.

**Trace a suspect result.** Start from the metric and its scope (circuit, node, or instance). Follow the accepted attempt to `runs/<simulator>/<run_id>/<batch_id>/`, for example under `runs/hspice/` or `runs/finesim/`. Look up `row_id` in `rows.csv` to identify the candidate in the generated deck, log, and raw measurement. Use `design_id` to recover the parameter values and join the topology and PDK through the instance bindings. Reproduce the row as a single run at the recorded condition. Compare the deck, raw output, and extracted value in that order to isolate rendering, simulation, and extraction errors.

**Integrity checks.** Pin table versions, checksums, and split assignments in a release manifest. Require unique keys, zero dangling references, and exactly one valid model binding per required instance in each supported design. Joining a multi-point LUT or expanding a matching group must preserve the number of distinct design–condition pairs. Keep missing or ambiguous bindings in the compatibility report until resolved.

#### 1.6.2 Align by meaning and identity

The PDK catalog lists **available models**. The topology lists **instantiated devices**. The design binds each instance to its chosen model and parameters. Many instances can share one model while retaining different dimensions and connections. Use identifiers for joins and debugging. Derive model features from device semantics, topology, and characterization so that a new PDK can be evaluated without learning its local names.

1. **Normalize device descriptions.** Map local names to a shared device class, polarity, device structure, voltage or threshold variant, and terminal roles. Keep the native model name and geometry schema. For example, a planar NMOS and an n-type FinFET can share a polarity feature while retaining distinct width and fin-count fields. Keep finger count, fin count, and parallel multiplicity separate. Require an explicit validated pin map.
2. **Select models per design.** Gather the distinct models used by the circuit. An unused but available model contributes no instance token. If a required model or terminal mapping is unavailable, mark the combination unsupported and retain the source topology. A missing characterization point on a supported device gets a feature mask and reason. Flag out-of-domain LUT queries.
3. **Bind fields to devices.** Store each independent parameter once as `(owner, parameter_id, value, unit, status)`. Map it to every affected instance, including matched groups. Use a versioned feature schema to place each normalized value and validity bit in its own slot. Sample independent device LUTs at a fixed set of physical reference coordinates per device class. Mask unsupported points and retain their coordinates and reasons. Never use the target circuit's measured bias to select a point.
4. **Keep topology independent of sizing.** Batch device–net graphs as a disjoint union with node offsets and a graph index. The GNN reads device classes, net roles and terminal connections. Join each output to its parameter and bound model features by instance key. Retain the mapping for audit and scoped queries.
5. **Build one sequence.** Use a stable template order independent of raw instance names. Project the joined features into one token per device. Put circuit-wide parameters, PVT, load and testbench settings in the context. Choose metric queries from the test specification before inspecting results. Only support designs may include measured values and their validity masks. Exclude the query design's labels, measured operating points, measurement statuses and simulation outcomes from inputs.

#### 1.6.3 Pad within a batch and mask by purpose

Keep source tables and examples variable in length. Bucket designs by token count. For each intermediate dense stream, use `[batch_size, batch_max_length, embedding_width]` and a mask. Terminate serialized parameter and metric sequences with `[EOS]` and pad with `[PAD]` for collation. Both markers control batching. Each device token is a numerical feature vector. Prepend any support examples to the query design and requested metrics, then right-pad once per batch. Record context overflows and evaluate larger circuits separately. Preserve every instance mapping.

| Mask | Meaning | Example |
|---|---|---|
| Attention mask | Which tokens are present, subject to the decoder's causal rule | Preserve `[EOS]` and ignore `[PAD]`. |
| Feature mask | Which device fields or LUT entries have valid values | Fin count is inapplicable to a planar device. Missing LUT data carry a separate reason. |
| Numerical loss mask | Which target values are valid for regression | Include a measured zero. Exclude `undefined`, `not_run`, `not_applicable`, `failed`, end tokens, and padding. |
| Classification mask | Which label decisions have enough evidence | Exclude `unknown` from functional classification. Keep measured metrics for nonfunctional designs. |

Fit numerical transforms on the training split only. Normalize each loss over its valid entries and skip a term when its valid count is zero.

**Worked example.** These illustrative fragments show binding and padding only. A has two matched planar NMOS instances and a resistor. B has two matched n-type FinFETs, one p-type FinFET, a resistor, and a capacitor. In both fragments, `pair` owns the first two transistors' shared geometry. Each parenthesized parameter is one token with its value and unit omitted for readability. The metric targets are synthetic examples for testing masks.

```text
                         A                                      B
Available PDK models     8                                      12
Used models              [n, r]                                 [nfet, pfet, r, c]
Device instances         [M1, M2, R1]                           [M1, M2, M3, R1, C1]
Instance -> model index  [0, 0, 1]                              [0, 0, 1, 2, 3]
Parameter tokens
A  (pair,W) (pair,L) (R1,R)   [EOS]  [PAD]  [PAD]  [PAD]
B  (pair,NFIN) (pair,L) (M3,NFIN) (M3,L) (R1,R) (C1,C) [EOS]
A  parameter mask = [1, 1, 1, 1, 0, 0, 0]
B  parameter mask = [1, 1, 1, 1, 1, 1, 1]

Metric targets in dictionary order, with units supplied by the dictionary
A  (gain,72,ok) (pm,null,undefined) [EOS] [PAD]   regression mask = [1, 0, 0, 0]
B  (gain,65,ok) (pm,58,ok) (offset,0,ok) [EOS]    regression mask = [1, 1, 1, 0]
```

At collation the padded lengths are 4 models, 5 devices, 7 parameter tokens and 4 metric tokens. Model index zero is local to each example. Offset indices when pooling catalogs into one buffer. After binding, A has one context token, three devices and two metric queries. B has one context token, five devices and three queries. The decoder input is `[2, 9, d]` with three padding positions for A. This illustration omits the function query. The measured values above are training targets only.

**Acceptance tests.** Shuffle source rows, rename instances while preserving their mapping, and add an unused PDK model. Verify equivalent graph connectivity, bindings, and values. In evaluation mode, compare valid predictions for each design alone and in a padded mixed batch within numerical tolerance. Check that changing a padded value leaves predictions and loss unchanged. Test an unsupported required device, a missing LUT entry, a failed measurement, and a measured zero separately.

### 1.7 Pilot size and criteria for scaling up

| Step | Design budget | Deliverables |
|---|---|---|
| A. PDK and simulator validation | Check devices and common circuits for every candidate process. Run the throughput experiment in Section 1.4.3 on the first qualified circuits, then verify the chosen settings on each supported workload. | Compatibility matrix, paired errors, failure causes, throughput, and recommended engine, batch size and worker allocation |
| B. Four-class pilot | Select one representative topology per class and sample 256 designs per supported topology × PDK pair. Prioritize nominal conditions and two additional PVT points. | Coverage and balance report, metric dictionary, and a small reproducible dataset |
| C. Dataset expansion | Start with about 20 distinct topologies and budget 2,500 designs per supported pair. Adjust for measured cost and additional coverage. | Frozen dataset, generation configurations, split manifests, and quality report |

Select pilot points from the project PVT grid — SS, FF, TT, SF, and FS corners, nominal VDD and ±10% variations, and −40, 0, 25, 75, and 125 °C. Check each combination against the PDK and device ratings. Log the exact subset used.

The estimates assume that every PDK supports all four pilot topologies and all 20 expansion topologies, with three PVT conditions per design. Compute actual totals by summing validated combinations. Record combinations with missing devices or unsupported analyses separately.

| Pool | B. Distinct designs | B. Condition records | C. Distinct designs | C. Condition records |
|---|---:|---:|---:|---:|
| Core (3 PDKs) | 3,072 | 9,216 | 150,000 | 450,000 |
| Expansion (3 PDKs) | 3,072 | 9,216 | 150,000 | 450,000 |
| **Total** | **6,144** | **18,432** | **300,000** | **900,000** |

When only the typical process corner is available, vary voltage and temperature within their allowed ranges and record the actual conditions. Derived metrics, retries, and repeated analyses leave the distinct design count unchanged.

#### Estimate job count before estimating runtime

For one analysis and one bench per topology, sum `ceil(rows in group / batch size)` across compatible groups. Step B has at most 4 × 6 × 3 = 72 groups of 256 rows under the assumptions above. Step C has 20 × 6 × 3 = 360 groups of 2,500 rows. These estimates assume one simulator invocation per deck, full eligibility and no audits or retries.

| Rows per deck | B. Simulator invocations | C. Simulator invocations |
|---:|---:|---:|
| 1 | 18,432 | 900,000 |
| 16 | 1,152 | 56,520 |
| 64 | 288 | 14,400 |
| 256 | 72 | 3,600 |

At 64 rows per deck, Step B still solves 18,432 cases. The savings come from fewer launches and repeated setup operations. Estimate each additional bench from its own eligible groups. Budget device characterization, calibration, paired audits and recovery separately.

#### Checks before scaling up

- **Traceability.** Trace each record to its netlist, candidate parameters, and test conditions. Resolve mismatched rows and account for every missing row. Verify agreement with single runs and document the causes of failures and missing metrics.
- **Coverage.** For each group, report distinct topology and design counts, near-duplicate rate, functional class balance, unknown rate, valid measurement rate, and simulation cost. If a group lacks positive or negative examples, check its testbench and parameter ranges before sampling more designs or documenting a coverage gap.
- **Split integrity.** Keep all PVT observations for a design and its near duplicates in a single split. Build separate tests for unseen PVT conditions, topology clusters, process families, and jointly unseen topologies and processes. For the joint holdout, exclude every design in the target topology cluster or the target process family from pretraining. Test on their intersection. Keep target test results out of sampling decisions, normalization, and threshold selection.

## Part III. Phases 2–5 — Modeling, transfer, and validation

### Phase 2. Establish comparable baselines

Use identical designs, splits and simulation budgets. Build model inputs from the four versioned datasets and instance mappings in Section 1.6. For a fixed topology, give [TabPFN](https://github.com/PriorLabs/TabPFN), Gaussian processes, tree-based models and multilayer perceptrons the same parameter and condition columns. Compare each metric on the same cases and report how many support designs have a valid value for it. For cross-topology tasks, compare GCNs, GATs and heterogeneous GNNs. Compare three representations — process ID alone, device LUTs, and topology combined with LUTs. Account separately for target process characterization.

### Phase 3. Joint pretraining

#### In-context regression

Define a task by topology, PDK revision and testbench. Each design input $x$ contains its graph, parameters, independently characterized process features and test conditions. The vector $y$ contains simulated metrics and $m$ marks which measurements are valid. For a query design, request a set of metrics $Q$ and predict their values in one forward pass.

```math
\hat{\mathbf{y}}_{*,Q}
= f_\theta\!\left(\{(x_i,\mathbf{y}_i,m_i)\}_{i=1}^{K},\ x_*,\ Q\right)
```

1. **Pretrain across tasks.** Draw a task from the training split. Select $K$ support designs and a disjoint query design, keeping near duplicates together. Vary the support size, including zero. Shuffle support order and include each observation's PVT settings. Keep all observations of the query design outside the support set.
2. **Learn from the query error.** Provide the support inputs, available measurements and masks. Provide only the query inputs and requested metric identities. Compute loss on valid query targets and update the shared weights during pretraining. Test for leakage by changing hidden query values and masks and checking that predictions stay fixed.
3. **Transfer with fixed weights.** At evaluation, supply examples from the new task and reuse the same pretrained checkpoint. With ten simulated OTA designs as context, predict gain, bandwidth and power for an eleventh design. Only then reveal its reference measurements for scoring.

#### Shared predictor

Use **one topology GNN, one decoder-only Transformer and one shared linear readout** across circuit classes, processes and metrics. Keep the GNN small while scaling Transformer depth and width. The Transformer processes numerical vectors. Its training objective is regression on circuit measurements.

```mermaid
flowchart TD
    G["Device-net graph"] --> E["Topology GNN"]
    E --> J["One token per device"]
    X["Sizing and device LUTs"] --> J
    J --> D["Shared decoder-only Transformer"]
    C["PVT and testbench"] --> D
    S["Simulated support designs"] --> D
    Q["Metric queries"] --> D
    D --> R["Shared linear readout"]
    R --> Y["One scalar per query"]
```

1. **Encode the topology.** Begin with two device → net → device rounds at width 128. Use a shared message function with learned terminal-role embeddings, sum aggregation and residual updates. Preserve distinct gate, drain, source and bulk edges. Return a vector per device. With fixed weights in evaluation mode, cache these vectors by graph revision, feature schema and checkpoint for reuse across sizing and PVT sweeps. During training, reuse the graph structure and recompute learned states after updates.
2. **Bind sizing and process features.** Concatenate each device vector with its masked sizing and LUT fields and apply one shared linear projection. A matched pair has two topology vectors and shares the same sizing fields. Use one projected token for global parameters, PVT and testbench settings.
3. **Encode the examples.** Use the same device and condition projections for every design. For each support design, append the metric embeddings with their normalized measurements and validity bits. Place the query design last, with its measurement values and validity bits withheld.
4. **Predict in one pass.** Append one learned vector per requested metric. Give all queries the same position index after the last device. Each query attends to the inputs and itself, with attention to other queries masked. Apply the same linear map to each query state and invert the metric transform to recover the value in physical units. Changing the order or subset of queries must preserve common outputs.

For a five-transistor OTA, the query design below uses ten tokens after any support examples. Three request continuous values and the fourth requests the auxiliary functionality decision.

```text
[context] [M1] [M2] [M3] [M4] [M5] [gain?] [UGF?] [PM?] [functional?]
```

**Primary objective.** Minimize masked regression error on normalized metrics. Average over valid values for each metric and retain valid measurements from nonfunctional designs. A new metric needs a definition, units, transform, mask and query embedding. A new PDK needs model bindings and independent characterization.

**Auxiliary objective.** Interpret the shared readout for a functionality query as a binary logit. Compute binary cross-entropy only for known labels. Report this loss separately and compare regression accuracy with and without the auxiliary task.

**Controlled extensions.** Compare against a GNN with a pooled readout. Ablate graph messages and LUT inputs separately. Test auxiliary DC targets, unlabeled graph pretraining and Kirchhoff constraints separately. For a device-level DC target, bind its query to that device's representation. Charge measured DC inputs to a separate assisted-prediction budget. Apply the strict joint holdout to every pretraining stage.

#### Scaling experiment

Start with the smallest model. Hold the topology GNN, feature schema, attention head width (64), feed-forward expansion (4×), objective and evaluation sets fixed. These estimates cover only attention and feed-forward weights, approximately `12 × layers × width²`. Record the actual total trainable parameter count for each run.

| Model | Layers | Width | Heads | Estimated Transformer block weights |
|---|---:|---:|---:|---:|
| S | 6 | 256 | 4 | 4.72 M |
| M | 8 | 384 | 6 | 14.16 M |
| L | 12 | 512 | 8 | 37.75 M |

Use nested 25%, 50% and 100% subsets of **distinct training designs**. Keep duplicate groups and PVT records together. Match class, process and outcome proportions as closely as possible. Track unique designs, non-padding tokens processed, training FLOPs and elapsed time separately. Compare learning curves at equal compute and repeat with multiple seeds. Hold out validation topology clusters and process families independently. Select models on their intersection and reserve a separate joint test for reporting.

At a fixed support budget, test whether validation regression loss follows a power law in total parameters $N$ and distinct training designs $D$. This adapts the fitting approach of [Hoffmann et al., Section 3.3](https://arxiv.org/pdf/2203.15556#page=6) to circuits. Estimate the coefficients from Anakim runs.

```math
L(N,D) = L_\infty + A N^{-\alpha} + B D^{-\beta}
```

Treat the first grid as exploratory. Check predictions on withheld runs and report seed variation, per-metric errors and functional F1. If the fit is unstable, report the measured curves only. If larger models plateau while more diverse designs improve transfer, prioritize simulation coverage. Increase model size when the improvement persists at comparable compute.

Relevant task and architecture references include [GNN pretraining for few-shot analog circuit modeling](https://arxiv.org/abs/2203.15913), [INSIGHT](https://arxiv.org/abs/2407.07346), and [ACCFormer](https://www.ijcai.org/proceedings/2026/720).

### Phase 4. Few-shot adaptation and evaluation

The primary experiment evaluates the same frozen checkpoint with 0, 5, 10, 20, 50 and 100 simulated target designs in context. Keep the query set fixed and resample support designs across trials. Use nested support sets within each trial. Compare with TabPFN where a fixed feature table applies. At each positive budget, evaluate linear probing, LoRA, full fine-tuning and training from scratch separately on the same support designs. See [Exploiting Function-Family Structure in Analog Circuit Optimization](https://arxiv.org/abs/2512.00712).

For each circuit class and process family, report mean absolute error (MAE) in the original units or relative error for each metric, rank correlation and worst-case error across PVT conditions. Report functionality F1 and specification pass/fail accuracy separately. Include both equally weighted group averages and sample-weighted averages.

The primary outcomes are the number of target simulations and wall time required to reach the same regression error. Itemize the costs of target process characterization, pilot sampling, inference and any weight updates.

The original discussion proposed initial targets for applicable circuits — gain MAE below 2 dB, phase margin MAE below 5°, median relative error in unity-gain frequency below 10%, and functional classification F1 above 0.95. Report seen and unseen processes separately so that aggregate scores reveal how performance changes under transfer.

### Phase 5. Build complex analog and mixed-signal design collections

Focus on precision analog, baseband signal processing, power management, and data conversion. RF topologies are outside the current scope. Keep the four Phase 1 classes and their pilot budgets unchanged. Start each collection with independently testable blocks, then add complete circuits with explicit interfaces, loads, and operating modes.

| Design collection | Candidate topologies | Functional check | Priority measurements |
|---|---|---|---|
| Precision sensor interfaces | Instrumentation amplifiers, chopper-stabilized amplifiers, auto-zero amplifiers, bridge sensor readouts | Recover a known differential input across the specified common-mode range | Input-referred offset and noise, drift, CMRR, residual ripple, settling time |
| Fully differential signal chains | Gain-boosted amplifiers with common-mode feedback, programmable-gain stages, differential ADC drivers | Settle both the differential output and output common mode at each gain setting | Gain error, common-mode error, loop margins, distortion, settling time |
| Baseband filters and sampled analog blocks | Active-RC and gm-C biquads, switched-capacitor integrators and filter cascades | Verify the intended response or charge transfer under the specified clock phases | Cutoff frequency, Q, passband ripple, stopband rejection, integrated noise, linearity |
| Data converters | SAR, pipeline, and delta-sigma ADCs, resistor-string, capacitive, and current-steering DACs | Verify conversion completion and input-to-code or code-to-output behavior with known stimuli | INL, DNL, missing codes, SNDR, ENOB, DAC settling and glitch energy as applicable |
| Power conversion and regulation | Switched-capacitor DC–DC converters, synchronous buck and boost converters, multi-loop regulators | Start under load, regulate, and recover after line and load steps | Efficiency versus load, ripple, line and load regulation, transient excursions, recovery time |
| Integrated sensor and acquisition systems | Sensor front end → programmable gain → filter → ADC, with reference and bias distribution | Recover a known sensor input at the digital output across operating modes | End-to-end gain and offset, dynamic range, latency, energy per conversion, error by block |

**Candidate sources.** Screen [AnalogGym](https://github.com/CODA-Team/AnalogGym) for sensor interfaces, [AMS-SizingBench](https://github.com/yuxi120407/AutoSizer) for advanced amplifiers, filters, and switched-capacitor blocks, and [sky130_cw_ip](https://github.com/efabless/sky130_cw_ip) for a SAR ADC and its component testbenches. Use [SGAnalog](https://github.com/Li-Yueting/SGAnalog) to identify additional designs with traceable source revisions. These are leads for curation. Check circuit scope, licensing, hierarchy, testbench availability, and HSPICE reproducibility for each design before inclusion. Record coverage gaps and build missing testbenches where feasible.

**Evaluation.** Store a hierarchy path for each instance and link block and system measurements to their respective scopes. Record clock phases, sample windows, digital control settings, and any behavioral replacements. Compare transistor-level and mixed-fidelity results separately. Group related block and system variants when defining strict holdouts to prevent leakage through reused subcircuits.

Verify model-selected candidates in HSPICE and compare specification pass rates under equal simulation budgets. Validate independently on authorized commercial processes where available. Prepare the eligible data, benchmarks, reproduction scripts, and results for publication.

## Part IV. Immediate priorities

1. Finalize representative netlists for the four circuit classes, functional criteria, and the metric dictionary. Define the keys, units, and checks for the four datasets in Section 1.6. Prepare a checklist covering all six PDKs in the core and expansion pools.
2. Inventory server resources and run the RC check in each available engine. Start with a SKY130 OTA and a bandgap or LDO startup bench. Check FreePDK45 sweeps and the other four PDKs in parallel.
3. Freeze evaluation candidates and measurement schedules before tuning. Use separate calibration designs to benchmark batches, workers and threads. Record a qualified simulator configuration and fallback for each workload. Complete the first round of agent-assisted pruning and sampling, then run the four-class pilot.
4. Trace an accepted metric and its paired audit back to their decks and replay them. Test the variable-length example and its masks. Review coverage, solver agreement, throughput, license cost and split leakage. Use measured rates to budget expansion and model training.
