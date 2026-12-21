# Anakim project plan v0.19

**A large pretrained foundation model for analog circuit performance regression**

Anakim aims to predict continuous quantities such as gain, bandwidth and power from a circuit graph, design parameters, device characteristics and operating conditions. Inspired by [TabPFN](https://pmc.ncbi.nlm.nih.gov/articles/PMC11711098/), the model will use a few simulated examples to predict new designs with its weights fixed.

The first milestone is a reproducible multi-process dataset. The [pilot configuration](../configs/pilot.json) gives starting values. Sampling, simulation and training strategies can change as evidence accumulates. Record what changed, why and how it affected coverage, accuracy or cost. Section 1.7 tracks the measured pilot and the expansion.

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

**Current checkpoint.** The [completed Phase 1 grid](collections.md#phase-1-candidates) spans 30 topologies and six processes. All 737,280 candidates have HSPICE measurements at three conditions each. The [Phase 5 systems](#phase-5-build-complex-analog-and-mixed-signal-design-collections) have a separate release. The [data guide](dataset.md) defines the Phase 1 measurements. The [sensitivity audit](expansion.md#sensitivity-to-solver-settings) found substantial timestep dependence in transient simulations. Qualification fixtures, device checks, replays and diagnostics are outside the design counts.

### 1.1 Validate processes before allocating the simulation budget

| Pool | Candidate process design kits (PDKs) |
|---|---|
| Core · real processes | [SKY130](https://github.com/google/skywater-pdk-libs-sky130_fd_pr/blob/main/models/sky130.lib.spice), [GF180MCU](https://github.com/google/globalfoundries-pdk-libs-gf180mcu_fd_pr/blob/main/models/ngspice/sm141064.ngspice), [IHP SG13G2](https://github.com/IHP-GmbH/IHP-Open-PDK) |
| Expansion · predictive processes | [FreePDK45](https://eda.ncsu.edu/freepdk/freepdk45/), [ASAP7](https://asap.asu.edu/), [FreePDK3](https://github.com/ncsu-eda/FreePDK3) |

Pin [local PDK revisions](../pdks/README.md), model checksums, device mappings and license terms. Check device curves and a common OTA before qualifying each topology, analysis and operating range. Record unsupported combinations and reasons. Report real and predictive processes separately.

**Measured qualification checks, 2026-12-19.** Each process used three fixed designs. The first four kits used TT/25 °C, SS/125 °C and FF/−40 °C at nominal supply. IHP and FreePDK3 used TT/25 °C for the initial check. The full pilot below uses three points per process. The SS and FF combinations change temperature and corner together. They cannot identify separate effects or establish worst-case performance. The counts below apply only to the [clamped OTA test](#15-determine-functionality-and-collect-metrics).

| Pool | Model mapping | VDD | Functional | Nonfunctional | Unknown | Coverage |
|---|---|---:|---:|---:|---:|---|
| Real | [SKY130A](../configs/pdks/sky130.json) 1.8 V | 1.8 V | 4 | 5 | 0 | HSPICE DC |
| Real | [GF180MCU](../configs/pdks/gf180mcu.json) 3.3 V | 3.3 V | 3 | 6 | 0 | HSPICE DC |
| Real | [IHP SG13G2](../configs/pdks/ihp_sg13g2.json) low voltage | 1.2 V | 2 | 1 | 0 | HSPICE PSP103VA, nominal |
| Predictive | [FreePDK45](../configs/pdks/freepdk45.json) VTG | 1.0 V | 6 | 3 | 0 | HSPICE DC, model warnings under review |
| Predictive | [ASAP7](../configs/pdks/asap7.json) RVT | 0.7 V | 4 | 5 | 0 | HSPICE DC |
| Predictive | [FreePDK3](../configs/pdks/freepdk3.json) | 0.8 V | 1 | 2 | 0 | HSPICE typical cards, nominal |

The [independent device check](../circuits/smoke/mos_dc.sp) samples drain current at five equally spaced gate biases from zero to full drive, with |VDS| at half supply and bulk tied to source. Require increasing current for both polarities. SKY130 and GF180MCU matched ngspice at the qualification sizes. The pilot extends these HSPICE checks to eight sizes per polarity and process, yielding 1,440 independent device measurements across the three conditions. More drain voltages and body biases are needed for a general LUT.

### 1.2 Curate topologies and balance the dataset

The pilot has one original schematic per [circuit class](#15-determine-functionality-and-collect-metrics), with 20% of distinct designs per class. It tests breadth across processes. The complete grid also supports a [within-class topology diagnostic](transfer.md#results).

Use [LOADBench](https://zenodo.org/records/21759759) and [AnalogGym](https://github.com/CODA-Team/AnalogGym) as sources of candidate netlists, constraints and testbenches. Keep each circuit [with its testbenches](../README.md#where-a-new-circuit-goes). Check provenance, reuse rights and measurement definitions.

The [synchronous buck converter](../circuits/buck/synchronous_pwm/dut.sp) uses a closed feedback loop, behavioral voltage-mode PWM and nonoverlap drivers, a process-specific switching pair, external rail clamps and an LC output filter. The [hybrid bandgap](../circuits/bandgap/dual_pnp/dut.sp) uses process-specific PMOS devices with a shared external generic PNP pair and an ideal weighted summer. Its results describe that hybrid circuit only.

Deduplicate device–net graphs using device types, terminal roles and external connections. Keep distinct sizings and source mappings. Group near duplicates before splitting. Limit dense clusters while preserving extremes, rare failures and both sides of the functional boundary.

The [expansion schematics](expansion.md#topology-and-sizing-choices) add three in-repository variants per class. They retain the pilot's nominal voltages, three process conditions and measurement windows. Their connectivity differs, but they share substantial circuit structure. Hold out the corresponding family of related schematics together for conservative transfer comparisons.

The [source register](circuit-sources.csv) pins the upstream examples for the next two variants per class. The [new circuits](collections.md#phase-1-candidates) explore telescopic and folded OTAs, nested and complementary-output amplifiers, reference bias networks, regulator polarity and buck power stages. All ten use the original class stimuli and metric definitions. Keep related schematics together for transfer. No upstream performance labels enter the release.

### 1.3 Prune the design space with an LLM agent and sample adaptively

Use an LLM agent during dataset preparation to propose parameter bounds and matching relationships. Validate units, geometry, integer constraints and voltage limits against each PDK. Keep the full legal range, evidence for changes, configuration version and seed.

Freeze evaluation candidates before adaptation. Start with broad coverage, then explore sparse regions and functional boundaries. Use the pilot sampling fractions as a starting point. Recheck constraints and duplicates after rounding. Widen bounds if full-range probes uncover missed behavior.

The [qualification fixtures](../configs/spaces/ota_5t/) deliberately exercise zero, weak and stronger tail bias. The input pair and mirror each share a size. The pilot varies three sizes independently and records the tail gate bias as a fraction of VDD. The following ranges define a discrete schematic experiment. They do not establish layout legality or maximum device ratings.

| Process | Fixed L | Eight sizes spanning | Broad bias / VDD | Evidence for the sizing grid |
|---|---:|---:|---:|---|
| SKY130A | 500 nm | 600–3,000 nm | 0–0.56 | Inside the 1.8 V MOS model bins at this length |
| GF180MCU | 500 nm | 600–3,400 nm | 0–0.36 | Inside the 3.3 V MOS model bins at this length |
| IHP SG13G2 | 500 nm | 600–3,000 nm | 0–0.58 | Inside the stated low-voltage model dimensions, single gate |
| FreePDK45 | 100 nm | 150–800 nm | 0–0.56 | Above the kit's 90 nm active and 50 nm poly minimum widths |
| ASAP7 | 20 nm | 1–12 fins | 0–0.54 | Integer fin counts present in the RVT standard-cell CDL |
| FreePDK3 | 15 nm | 1–12 fins | 0–0.20 | Integer NFIN on the supplied 15 nm model, screened by device sweeps |

For the OTA, use the [configured seed](../configs/pilot.json) plus process index. Draw scrambled Sobol points and round to the allowed sizes. Each process uses a size triple at most once across all splits and excludes every qualification triple, regardless of bias. Adjacent sizes differ by at least 10% of the larger size. The broad bias intervals cover the weak-to-active transition seen in qualification. Keep the 0–1 source range for exploration.

1. Freeze 128 broad designs per process, including 32 test and 16 validation designs. Add 26 full-range training probes. Save this entire first wave and its checksum before simulation.
2. Use only the 106 nominal training labels per process to fit a bias threshold minimizing classification error. Choose 64 additional training designs on either side to compensate for class imbalance. Draw 38 more within ±0.03 VDD of the fitted threshold, half on each side.
3. Retain every design at all three conditions. Supply the split, geometry group and sampling decision for auditing. Never use them as predictor features.

For the [four transient classes](../configs/spaces/transient.json), freeze 256 scrambled Sobol designs per class and process before the first circuit run. Reserve 32 test and 16 validation designs in each cell and use 208 for training. Each group contains the discrete geometry and passive or gain settings within a process and cluster. Varying only the gate bias cannot create a second group. These benches use broad coverage because the OTA’s one-dimensional bias threshold has no established counterpart for settling, regulation or switching. Their observed functional balance is a result of this distribution.

The [expanded grid](../configs/spaces/expansion.json) preserves the original candidates. Only new topology–process cells receive new holdouts. The OTA adds integer multiplicities at the largest characterized size to reach enough distinct effective geometries. The new reference variants explore higher ideal PTAT weights because every original nominal training reference passed. See the [ranges, sampling decisions and split counts](expansion.md#topology-and-sizing-choices).

The [4,096-candidate grid](../configs/spaces/collection.json) retains every earlier assignment and excludes its geometry from new draws. New OTA multiplicities of 10, 12 and 14 raise the effective grid to 4,913 triples before exclusions. All added bandgap candidates draw from the wider PTAT range. The first HSPICE run used 128 additions per cell selected by design hash within split. In the [candidate files](collections.md#phase-1-candidates), `selected=1` identifies those v3 measurements. The v4 follow-up measures exactly the `selected=0` candidates with unchanged parameters, splits, models and benches.

### 1.4 Accelerate simulation without changing the benchmark

Use HSPICE as the benchmark reference. Compare FineSim full SPICE on the same designs, conditions and analyses. Keep unverified results and faster screening modes separate. See [simulator options and sources](simulation-sources.md).

- Check the [RC sweep](../circuits/smoke/rc_sweep.sp) against independent runs. Use `.PARAM` and `.DATA` for compatible HSPICE rows. Verify each engine's sweep and measurement syntax.
- Compare single, batched and shuffled runs on working, failing and borderline cases. Require consistent labels, valid measurements and agreement within predefined metric tolerances. Use independent starts for state-sensitive circuits.
- Match outputs by run, batch and row ID. Preserve logs and partial results. Retry unresolved rows in smaller batches or individually. Audit qualified accelerated runs against HSPICE.
- Tune batch size and concurrency under CPU, memory and license limits. Compare validated design–PVT pairs per hour, including confirmed functional failures. Report unknown rates, metric coverage and retry costs alongside throughput.

The first check uses independent jobs, a three-row batch and its reversal. Require RC magnitude within 10⁻⁶ of the analytic value at 100 MHz. Compare each OTA current and transconductance against the independent HSPICE row. Allow the larger of 0.1% relative error and an absolute tolerance of 10 pA or 1 nS, respectively. Require identical functionality. A missing, duplicate, misidentified or nonfinite row fails the check. Keep partial evidence for diagnosis.

HSPICE and FineSim SPICE V-2023.12-SP1 passed the RC check. HSPICE reproduced all 36 OTA observations across row orders. FineSim matched all 12 nominal observations with a maximum absolute transconductance difference of 2.6 × 10⁻¹¹ S. Review [model warnings](simulation-sources.md#first-dc-comparison) and extend the comparison before accepting accelerated labels. No throughput gain has been established.

The five-class pilot uses HSPICE alone with `ICSWEEP=0` for independent starts. The default setting produced 125 out-of-tolerance FreePDK3 rows in a 154-row OTA sweep. Discard that run. Replay every accepted batch in reverse. Independently replay the OTA training row closest to 1 µS in each batch and the first training row in each transient batch. For transient signals require unchanged functionality and agreement within the larger of 0.1% relative error and 1 µV or 10 pA absolute error, as appropriate. Bisect failed batches with bounded retries. Stop on unresolved rows or disagreement. The release audit checks raw measurements, deck hashes, row mappings, sampled designs, split integrity and device curves. [FreePDK45 sensitivity tests](simulation-sources.md#freepdk45-dc-sensitivity) support retaining the original DC labels with their model warning.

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

The first [OTA](../circuits/ota/ota_5t/dut.sp) uses an NMOS differential pair, PMOS mirror and voltage-biased NMOS tail. The [DC bench](../circuits/ota/ota_5t/tb_dc.sp) drives the inputs symmetrically about 0.65 VDD and clamps the output at 0.5 VDD. Measure current into the clamp at −1 and +1 mV differential input. Divide the signed change by 2 mV to get transconductance in S. Use ≥1 µS as a provisional functionality threshold to reject leakage-only responses. At zero differential input record current drawn from VDD in A and supply power in W, excluding the clamp and ideal bias sources. Specification compliance remains `not_run`.

The [Miller op-amp](../circuits/opamp/miller_2stage/tb_tran.sp) measures follower tracking and late settling. The [PMOS LDO](../circuits/ldo/pmos_feedback/tb_tran.sp) starts into a load and sees a conductance step. The [bandgap](../circuits/bandgap/dual_pnp/tb_tran.sp) measures startup and the settled reference. The [buck](../circuits/buck/synchronous_pwm/tb_tran.sp) checks five complete cycles at 10 MHz. Its windowed power ratio can exceed one and is undefined for nonpositive input power. See the [thresholds and units](dataset.md#bench-definitions). The pilot does not measure open-loop AC, noise or steady-state efficiency.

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

The [candidate grid](../configs/pilot.json) has 75 possible points across SS, FF, TT, SF and FS corners, 90%, 100% and 110% of nominal VDD, and −40, 0, 25, 75 and 125 °C. Select three supported points per design where possible, including nominal. The released pilot uses nominal supply throughout. Five families use TT/25 °C, SS/125 °C and FF/−40 °C. FreePDK3 supplies only typical cards and uses TT at all three temperatures. Do not infer independent temperature slopes from the mixed-corner sweeps.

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

**Measured pilot release `phase1-v1`.** Each class has 1,536 designs and 4,608 observations. The [frozen partitions](../data/releases/phase1-v1/splits.csv) contain 6,240 training, 480 validation and 960 test designs. Each design has all three conditions. The six-process OTA table supersedes the four-process `ota-dc-v1` table and retains the same 3,072 original design–condition keys and functionality labels. Use only the new table when counting designs.

**Measured functionality by class and process.** Each process cell reports the number of functional observations out of 768. The first three columns are real processes and the next three are predictive. The last column sums elapsed HSPICE job seconds, including license waits, reverse sweeps and single checks. Jobs ran concurrently. Device characterization and RC checks are separate.

| Class | SKY130A | GF180MCU | IHP | FreePDK45 | ASAP7 | FreePDK3 | Functional / 4,608 | Job seconds |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| OTA | 365 | 410 | 459 | 463 | 401 | 345 | 2,443 | 413.8 |
| Op-amp | 232 | 222 | 362 | 454 | 451 | 369 | 2,090 | 634.5 |
| Hybrid bandgap | 768 | 768 | 768 | 768 | 767 | 768 | 4,607 | 337.2 |
| LDO | 227 | 346 | 407 | 398 | 432 | 457 | 2,267 | 422.3 |
| Buck | 328 | 500 | 402 | 539 | 408 | 483 | 2,660 | 1,228.5 |

All 23,040 circuit observations completed and matched their reversed replays. The 96 independent circuit checks also passed. Real processes yielded 6,564 functional and 4,956 nonfunctional observations. Predictive processes yielded 7,503 functional and 4,017 nonfunctional observations. There were no unknown outcomes. Retain the 8,973 nonfunctional observations for regression wherever metrics are defined.

Only one hybrid bandgap observation failed the functional check, leaving too little variation to assess failure classification reliably. One buck power ratio is undefined because input power was nonpositive. The validity mask excludes that value. Another 413 ratios exceed one. Do not treat these finite-window ratios as steady-state efficiency. Keep the [model and solver limitations](simulation-sources.md#six-process-hspice-collection) with downstream comparisons.

The [pilot audit by class and process](phase1-v1-audit.csv) reproduces the measurements and records nominal training balance, failure reasons, warnings and cost. All 19 additional single runs at the original settings matched. Smaller internal timesteps changed two of three deliberately selected buck labels. See the [sensitivity audit](expansion.md#sensitivity-to-solver-settings) before interpreting the transient targets.

| Stage | Topologies | Designs per topology × PDK | Distinct designs | Design–PVT pairs |
|---|---:|---:|---:|---:|
| Five-class pilot (measured) | 5 | 256 | 7,680 | 23,040 |
| Expanded release (measured) | 20 | 2,500 | 300,000 | 900,000 |
| Completed grid (v2 + v3 + v4) | 30 | 4,096 | 737,280 | 2,211,840 |

**Measured expansion `phase1-v2`.** The [expanded release](expansion.md) adds 292,320 designs and 876,960 observations. All original rows and holdouts are retained once. The combined split has 256,440 training, 14,520 validation and 29,040 test designs. Below, each process column reports functional observations out of 30,000. The [120-cell report](../data/releases/phase1-v2/coverage.csv) gives failures, metric coverage, nominal training balance, warnings and costs for each topology and process.

| Class | SKY130A | GF180MCU | IHP | FreePDK45 | ASAP7 | FreePDK3 | Functional / 180,000 | Job seconds |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| OTA | 16,542 | 18,159 | 22,624 | 20,907 | 19,025 | 20,903 | 118,160 | 4,446.9 |
| Op-amp | 8,794 | 9,158 | 13,520 | 17,193 | 17,065 | 14,588 | 80,318 | 10,473.3 |
| Hybrid bandgap | 23,721 | 27,160 | 21,504 | 20,387 | 18,128 | 19,004 | 129,904 | 5,238.5 |
| LDO | 14,069 | 18,306 | 20,455 | 20,022 | 20,730 | 20,578 | 114,160 | 9,295.8 |
| Buck | 10,378 | 14,937 | 12,863 | 15,556 | 13,281 | 13,763 | 80,778 | 48,875.4 |

Real processes had 252,190 functional and 197,810 nonfunctional observations. Predictive processes had 271,130 functional and 178,870 nonfunctional observations. All 900,000 rows have resolved execution and functionality labels. Six buck ratios are undefined and masked. Another 9,371 exceed one. The 78,329.9 circuit job seconds include overlapping jobs, 612 standalone checks and [60 recovered FreePDK45 op-amp observations](expansion.md#order-dependent-measurements). Exclude diagnostics and device characterization from circuit counts.

**Numerical qualification remains open.** In a separate [2,880-row training sample](phase1-v2-sensitivity.csv), tighter settings changed 188 labels, including 132 of 576 buck labels. Reproduction at the recorded settings establishes repeatability only. Qualify transient accuracy before relying on these values for physical design decisions.

**Measured supplement `phase1-v3`.** The [manifest](../data/releases/phase1-v3/manifest.json) covers 23,040 additional designs, split into 21,600 training, 480 validation and 960 test designs. Each of the 180 cells contributes 384 observations. The [coverage report](../data/releases/phase1-v3/coverage.csv) records 38,049 functional and 31,071 nonfunctional observations with no unresolved rows. The 540 reversed batches and 540 single checks agreed at the recorded settings. Combined with the parent, this gives 969,120 observations. The [candidate grid and measured subset](collections.md#phase-1-candidates) have different denominators. Tighter settings changed 237 of 4,320 training labels, including 156 of 864 buck checks. See the [numerical checks](collections.md#numerical-checks).

**Completion supplement `phase1-v4`.** The [manifest](../data/releases/phase1-v4/manifest.json) adds 414,240 designs and 1,242,720 observations. Of the new designs, 369,600 are training, 14,880 validation and 29,760 test. The [180-cell report](../data/releases/phase1-v4/coverage.csv) describes this increment only. Combine v2, v3 and v4 once each to obtain 647,640 training, 29,880 validation and 59,760 test designs. Every topology–process cell has 4,096 designs and 12,288 observations. The [combined coverage](collections.md#phase-1-candidates) is 1,234,202 functional and 977,638 nonfunctional observations with no unknown outcomes. Keep the 14 undefined buck power ratios masked. The [data guide](dataset.md#read-the-complete-collections) shows the joins. Tighter settings changed [274 of 4,320 sampled labels](phase1-v4-sensitivity.csv), including 200 buck labels.

Keep each design, its near duplicates and all their PVT observations in one split. Fit preprocessing on training data only. For joint transfer, independently exclude the target topology cluster and target process family from pretraining. Evaluate on their intersection. Keep support and query designs disjoint.

## Part III. Phases 2–5 — Modeling, transfer, and validation

**Current scope.** Keep all five classes in pretraining. Hold out a process, the ten schematics added after v2, or both independently. The [revised pretraining benchmark](pretraining.md) uses support-only normalization, task augmentation and supply-normalized regression. At ten examples on unseen processes, average current error fell from 14.46 to 6.71 µA on real PDKs and from 7.54 to 3.74 µA on predictive PDKs. With both schematic and process unseen, errors fell from 29.05 to 10.20 µA and 12.52 to 7.89 µA respectively. All-source interpolation and whole-class exclusions answer separate questions.

**New output stages.** The [parallel-load comparison](shunt.md) averages two training seeds and three support draws. At ten examples with both schematic and process unseen, adding a synthetic shunt during op-amp pretraining reduced current MAE from 10.49 to 10.07 µA on real PDKs and from 6.53 to 4.95 µA on predictive PDKs. All six push-pull cells improved. Results on the other nine schematics were mixed. Keep this option separate from the previous recipe, especially for zero support or a familiar schematic.

**First measured benchmark, 2026-12-21.** The [Phase 1 transfer report](transfer.md) covers all 59,760 frozen test designs. A 696,996-parameter GNN and Transformer used one training seed, three regression outputs and an auxiliary functionality prediction. Train separate models for each excluded class, process and class–process combination. Use the common supply current as the primary comparison across classes. Report bench-specific metrics separately, since holding out a class also holds out its testbench.

At ten support designs, the new-process current MAE was 14.46 µA on real processes and 7.54 µA on predictive processes. TabPFN v2 scored 15.09 and 9.65 µA. Excluding both the class and process reduced the benefit of pretraining. Joint errors fell from 82.57 and 42.40 µA at zero support to 57.17 and 27.60 µA at ten designs, above the local baselines. Removing device curves helped at ten designs and hurt at zero. [New variants in familiar classes](phase1-transfer-variants.csv) transferred more accurately than entire classes on the same queries. Treat the results as provisional until repeated across seeds and support draws.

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

**Measured within-class study.** The [114 fits](scaling.md) varied training designs from 11,520 to 298,640, parameters from 184,996 to 4,250,276, and source coverage from five to 20 schematics. At ten examples, fixed-update current MAE on new processes followed local parameter exponents of 0.0467 on real and 0.0822 on predictive PDKs. The largest-scale forecast errors were 0.19% and 0.59%. With fixed estimated compute the exponents were negative. Sampling more schematics at the same design count helped new-schematic transfer more than increasing density on the existing set. Do not extrapolate these curves to larger models or new circuit families.

### Phase 4. Few-shot adaptation and evaluation

Compare frozen-weight predictions at 0, 5, 10, 20, 50 and 100 support designs on fixed queries. Evaluate fine-tuning and training from scratch separately. Report per-metric errors, worst-corner error and auxiliary functionality F1. Account for device characterization, simulations, inference and adaptation when comparing cost at a target error.

### Phase 5. Build complex analog and mixed-signal design collections

The [first system release](../data/releases/phase5-v1/manifest.json) covers a bridge sensor readout, a fully differential chain, a baseband biquad, a flash ADC, an R–2R DAC and a flying-capacitor converter. Each has [hierarchical blocks, internal probes and a dedicated transient bench](collections.md#phase-5-systems). The six processes contribute 32 designs per system and three observations per design. The resulting 1,152 designs and 3,456 HSPICE observations remain separate from Phase 1. The [36-cell audit](../data/releases/phase5-v1/coverage.csv) counted 2,577 functional and 879 nonfunctional observations. All 108 batches agreed on reversal and independent replay. Halving the maximum timestep preserved all [864 sampled labels](phase5-v1-sensitivity.csv), but 184 rows had at least one out-of-tolerance measurement.

The [second system release](../data/releases/phase5-v2/manifest.json) expands each category to [three variants](collections.md#phase-5-variants) with 128 designs per variant and process. The 18 graphs and six processes yield 13,824 designs and 41,472 HSPICE observations. This includes the first release once. Each original cell retains its four test and two validation designs. Its 96 additions are training designs. Each new cell freezes 16 test, eight validation and 104 training designs. The overall split is 11,880 training, 648 validation and 1,296 test designs. The [108-cell report](../data/releases/phase5-v2/coverage.csv) records 30,389 functional and 11,083 nonfunctional observations. The [system guide](collections.md#phase-5-variants) documents the recovered DAC row. In the [v2 sensitivity check](phase5-v2-sensitivity.csv), halving the maximum timestep changed no labels but moved 562 of 2,592 sampled rows outside the measurement tolerance.

The [third system release](../data/releases/phase5-v3/manifest.json) adds three [variants](collections.md#phase-5-interface-circuits) each of sample-and-hold circuits, analog multiplexers, clocked comparators and delay buffers. The [sizing grid](../configs/spaces/phase5-v3.json) freezes 4,096 designs per topology and process, matching the Phase 1 population of 737,280. The first 128 measured designs per cell include every earlier measurement once and 9,216 new designs. The [180-cell report](../data/releases/phase5-v3/coverage.csv) covers 23,040 designs and 69,120 HSPICE observations. Only the 72 new cells received new holdouts. [Half-step replays](collections.md#numerical-checks) preserved all 1,728 sampled labels but moved 1,370 observations outside tolerance.

The [fourth system release](../data/releases/phase5-v4/manifest.json) measures the remaining 714,240 designs and includes all prior assignments once. Use its 737,280 designs and 2,211,840 observations across 180 topology–process cells. The [recovery audit](collections.md#phase-5-completion) retained the original stimuli, circuits and thresholds. Four training rows use finer maximum timesteps after replay disagreements. Track their revised condition IDs and preserve the 680,040 training, 19,080 validation and 38,160 test assignments. A [half-step check](collections.md#numerical-checks) moved 1,958 of 4,320 sampled observations outside tolerance and changed one sampler label. Six finer steps reproduced its original label. Review switching-current integration and delay pulse areas before treating the transient targets as numerically converged.

These schematic experiments test system collection and replay. Transfer performance, precision, noise, mismatch and dynamic converter accuracy remain open. Hold out shared block families and processes independently. Keep RF outside scope and restrict commercial-process experiments to authorized environments.

## Part IV. Immediate priorities

1. Resolve timestep sensitivity in switching, regulation and settling measurements. Review model warnings and switching energy windows. Add independent supply and temperature variation and qualify AC and noise benches before drawing broader process conclusions.
2. Improve coverage of bandgap failures and validate native bipolar devices where available. Keep the existing holdouts fixed. Check numerical sensitivity to startup, transient timestep and integration method.
3. Test [parallel-load augmentation](shunt.md) on independently collected push-pull op-amps and check for regressions on other output stages. Expand switching measurements. Repeat the [scaling controls](scaling.md) across more compute budgets and independent schematics. Preserve independent schematic and process exclusions. Compare fine-tuning and target-only neural training separately.
