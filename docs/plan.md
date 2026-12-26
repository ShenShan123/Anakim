# Anakim project plan v0.27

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

**Current checkpoint.** The [Phase 1 dataset](measurements.md#phase-1-schematics) spans 2,064 topologies on up to six processes. All 781,020 designs have HSPICE measurements at three conditions each. The [Phase 5 systems](#phase-5-build-complex-analog-and-mixed-signal-design-collections) have a separate release. The [dataset guide](dataset.md) defines measurements and release joins for both phases. The [sensitivity audit](measurements.md#numerical-checks) found substantial timestep dependence in transient simulations. Qualification fixtures, device checks, replays and diagnostics are outside the design counts.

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

The original 60 schematics all have fewer than 20 transistors. Add [eight array architectures](scale-sources.csv) at three sizes each. Use the [balanced population](dataset.md#balanced-circuit-scales) for multi-metric training. Each phase supplies four simple, four medium, four large and four very large topologies. Count individual MOS and bipolar instances in the flattened DUT. Keep sizes of an architecture in the same topology cluster. The original observations and query sets stay in the two existing datasets.

The [initial benchmark import](benchmarks.md) contributes 1,530 further topologies across the two phases. Keep complete circuits with at least 20 transistors after flattening. Separate reused connectivity, unresolved interfaces and evaluation-only references before measurement. The new collections sample 32 designs per process for ported circuits and 12 per SKY130-only circuit to prioritize breadth. They do not change the frozen benchmark. Track the cluster shared by related designs when constructing future transfer experiments.

The [Git adaptations](git-circuits.md) cover the preceding 29 categories with 31 medium and three large circuits. Require at least 21 transistors and a distinct connectivity signature for this expansion. Test 25 topologies on six processes and nine on SKY130. Freeze eight training, two validation and two test designs per cell. Pin both the upstream file and the adapted fixture. Reuse the earlier family split when adding a close variant. Keep these small samples outside the balanced benchmark.

The [hierarchical expansion](modules.md) adds 12 architectures in eight categories. Require two large sizes (101–499 transistors), one very large size (500–999) and one extra-large size per architecture. Extra-large designs combine at least 1,000 transistors with distinct functional modules and nested subcircuit calls. Preserve block definitions, pin bindings, control nets and instance paths. Group the sizes and related styles of each category in one cluster. Draw eight training, two validation and two test settings per cluster and process. Retain the original benchmark assignments. For the [four-size candidate population](dataset.md#four-size-design-candidates), add a large and an extra-large implementation of each of four architectures. Double the number of measured settings for those eight variants to 24 per PDK. Match the resulting extra-large distribution in the other three size bands within each phase, process and split. Select by geometry, cluster and design ID before consulting outcomes.

The [building blocks](blocks.md) add 1,540 small cores and 589 medium variants on SKY130. Amplifier stages, bias networks and samplers recur inside larger systems. Cover their circuit diversity before increasing the number of sizes per schematic. Count core and driver transistors together and keep original and driven forms in the same cluster. Reuse the 8/2/2 split and width draws of each response family. Exclude these single-process additions from both frozen six-process selections.

The pilot has one original schematic per [circuit class](#15-determine-functionality-and-collect-metrics), with 20% of distinct designs per class. It tests breadth across processes. The complete grid also supports a [within-class topology diagnostic](transfer.md#results).

Use [LOADBench](https://zenodo.org/records/21759759) and [AnalogGym](https://github.com/CODA-Team/AnalogGym) as sources of candidate netlists, constraints and testbenches. Keep each circuit [with its testbenches](../README.md#where-a-new-circuit-goes). Check provenance, reuse rights and measurement definitions.

The [synchronous buck converter](../circuits/buck/synchronous_pwm/dut.sp) uses a closed feedback loop, behavioral voltage-mode PWM and nonoverlap drivers, a process-specific switching pair, external rail clamps and an LC output filter. The [hybrid bandgap](../circuits/bandgap/dual_pnp/dut.sp) uses process-specific PMOS devices with a shared external generic PNP pair and an ideal weighted summer. Its results describe that hybrid circuit only.

Deduplicate device–net graphs using device types, terminal roles and external connections. Keep distinct sizings and source mappings. Group near duplicates before splitting. Limit dense clusters while preserving extremes, rare failures and both sides of the functional boundary.

The [expansion schematics](../configs/spaces/expansion.json) add three in-repository variants per class. They retain the pilot's nominal voltages, three process conditions and measurement windows. Their connectivity differs, but they share substantial circuit structure. Hold out the corresponding family of related schematics together for conservative transfer comparisons.

The [source register](circuit-sources.csv) pins the upstream examples for the next two variants per class. The [new circuits](measurements.md#phase-1-schematics) explore telescopic and folded OTAs, nested and complementary-output amplifiers, reference bias networks, regulator polarity and buck power stages. All ten use the original class stimuli and metric definitions. Keep related schematics together for transfer. No upstream performance labels enter the release.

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

The [expanded grid](../configs/spaces/expansion.json) preserves the original candidates. Only new topology–process cells receive new holdouts. The OTA adds integer multiplicities at the largest characterized size to reach enough distinct effective geometries. The new reference variants explore higher ideal PTAT weights because every original nominal training reference passed. See the [design variables](dataset.md#design-variables) and [split counts](dataset.md#read-the-complete-collections).

The [4,096-candidate grid](../configs/spaces/collection.json) retains every earlier assignment and excludes its geometry from new draws. New OTA multiplicities of 10, 12 and 14 raise the effective grid to 4,913 triples before exclusions. All added bandgap candidates draw from the wider PTAT range. The first HSPICE run used 128 additions per cell selected by design hash within split. In the candidate files, `selected=1` marks the initial sample. The remaining candidates were measured with unchanged parameters, splits, models and benches. Both sets belong to Phase 1.

### 1.4 Accelerate simulation without changing the benchmark

Use HSPICE as the benchmark reference. Compare FineSim full SPICE on the same designs, conditions and analyses. Keep unverified results and faster screening modes separate. See the [execution records](measurements.md#execution-and-provenance).

- Check the [RC sweep](../circuits/smoke/rc_sweep.sp) against independent runs. Use `.PARAM` and `.DATA` for compatible HSPICE rows. Verify each engine's sweep and measurement syntax.
- Compare single, batched and shuffled runs on working, failing and borderline cases. Require consistent labels, valid measurements and agreement within predefined metric tolerances. Use independent starts for state-sensitive circuits.
- Match outputs by run, batch and row ID. Preserve logs and partial results. Retry unresolved rows in smaller batches or individually. Audit qualified accelerated runs against HSPICE.
- Tune batch size and concurrency under CPU, memory and license limits. Compare validated design–PVT pairs per hour, including confirmed functional failures. Report unknown rates, metric coverage and retry costs alongside throughput.

The first check uses independent jobs, a three-row batch and its reversal. Require RC magnitude within 10⁻⁶ of the analytic value at 100 MHz. Compare each OTA current and transconductance against the independent HSPICE row. Allow the larger of 0.1% relative error and an absolute tolerance of 10 pA or 1 nS, respectively. Require identical functionality. A missing, duplicate, misidentified or nonfinite row fails the check. Keep partial evidence for diagnosis.

HSPICE and FineSim SPICE V-2023.12-SP1 passed the RC check. HSPICE reproduced all 36 OTA observations across row orders. FineSim matched all 12 nominal observations with a maximum absolute transconductance difference of 2.6 × 10⁻¹¹ S. Review [model warnings](measurements.md#numerical-checks) and extend the comparison before accepting accelerated labels. No throughput gain has been established.

The five-class pilot uses HSPICE alone with `ICSWEEP=0` for independent starts. The default setting produced 125 out-of-tolerance FreePDK3 rows in a 154-row OTA sweep. Discard that run. Replay every accepted batch in reverse. Independently replay the OTA training row closest to 1 µS in each batch and the first training row in each transient batch. For transient signals require unchanged functionality and agreement within the larger of 0.1% relative error and 1 µV or 10 pA absolute error, as appropriate. Bisect failed batches with bounded retries. Stop on unresolved rows or disagreement. The release audit checks raw measurements, deck hashes, row mappings, sampled designs, split integrity and device curves. Keep the [FreePDK45 warning](measurements.md#numerical-checks) with the DC labels.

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

The [Miller op-amp](../circuits/opamp/miller_2stage/tb_tran.sp) measures follower tracking and late settling. The [PMOS LDO](../circuits/ldo/pmos_feedback/tb_tran.sp) starts into a load and sees a conductance step. The [bandgap](../circuits/bandgap/dual_pnp/tb_tran.sp) measures startup and the settled reference. The [buck](../circuits/buck/synchronous_pwm/tb_tran.sp) checks five complete cycles at 10 MHz. Its windowed power ratio can exceed one and is undefined for nonpositive input power. See the [bench definitions and units](measurements.md#bench-definitions). These original benches do not cover loop stability, noise or steady-state efficiency. The [complete metric set](#151-complete-the-final-performance-metrics) adds them.

Aim for roughly equal numbers of functional and nonfunctional training designs at nominal conditions within each class and process family. Keep evaluation distributions fixed. Sample expensive optional analyses across outcomes, mark omissions as `not_run` and retain every point needed for aggregate metrics.

#### 1.5.1 Complete the final performance metrics

A production model needs the metrics that a designer of each circuit class would ask for. The audit compared the first 86 targets with those metrics and placed every gap in one of four groups.

| Group | Decision | Examples |
|---|---|---|
| Derivable from stored measurements | Compute without new simulations | DAC INL, offset and gain error, sampler pedestal, differential GBW |
| Needs a new bench on the existing designs | Simulate every design at its three recorded conditions | Phase margin, slew rate, noise, dropout, efficiency, SNDR, SFDR |
| Undefined for the circuit as built | Leave out and state why | ADC sampling rate, buck loop margin, filter noise |
| Needs new conditions or variables | Defer to a new design campaign | Supply and load sweeps, mismatch, channel length |

The two datasets cover 445 category–metric pairs. The eight array and system classes add 65 [DC operating-point, impedance and noise targets](modules.md#dc-operating-points-output-impedance-and-noise) to the previous 380. The four [new system categories](modules.md#dc-targets) add 54 DC targets, including loaded response and class-specific measurements. The [imported categories](benchmarks.md#simulation-scope) add 111 targets to the 215 below. The four [array classes](dataset.md#balanced-circuit-scales) add 28 DC targets to the previous 187. The original benchmark used 86. Consolidating the tables added differential GBW and sampler pedestal from stored measurements. The 34 additional benches and a second conversion of the static DAC levels supply the remaining 99. Keep every design, split and operating condition fixed. Recompute the affected targets, PVT spans and OTA functionality after correcting an operating point. Keep the original source exports available for audit. The [dataset guide](measurements.md#stability-noise-linearity-and-large-signal-targets) defines each stimulus, window and mask.

**Observation audit.** Check [every design and PVT](measurements.md#observation-audit-and-corrections) for valid inputs and at least one usable regression target before applying the joint holdout. Interpolate supply thresholds on signed voltage. For LDO dropout, use the 2% decrease only. Confirm discrepant operating points at unchanged parameters and PVT in isolated, forward and reverse HSPICE runs. Keep original readings in the audit and propagate corrections to dependent targets and functionality.

**Measurement recovery.** Record an [outcome](measurements.md#measurement-outcomes) for each eligible blank. Retain valid values on nonfunctional designs. Recheck disputes in both sweep orders at two solver settings. Accept zero recovery only when the regulator stays in band throughout the post-trigger interval. Confirmation restored 31,800 values and [wider DC sweeps](measurements.md#extending-the-dc-sweeps) restored 101,061. A further review of 263 disputed timings confirmed 246 regulator recovery times and three follower slew rates. Four values lacked a qualifying crossing and ten remained solver-dependent. Keep original timing deadlines and record [late responses](measurements.md#longer-transient-checks) separately.

**Sizing changes.** Within each training topology and process, [choose one setting](measurements.md#retuning-designs) across all three PVTs. Maximize coverage while retaining every measured target and functional condition. The [follow-up search](measurements.md#targeted-parameter-optimization) linked all 224,677 remaining physical gaps to 35 shared settings. Keep these measurements with their actual parameters in the audit. Exclude evaluation designs from the search and audit fields from predictor inputs.

**There are two datasets, Phase 1 and Phase 5.** Each category is one table with its design variables and all of its metrics. Loaders and training code never choose between versions. Add future metrics as columns and keep `rows_sha256` fixed. Git records the history.

| Category | Added targets |
|---|---|
| OTA | Phase and gain margin in unity feedback, CMRR, input-referred noise at 1 kHz and 1 MHz, offset, 1 dB compression, rising and falling slew rate, output resistance, output swing |
| Op-amp | Phase and gain margin, CMRR, noise at 1 kHz and 1 MHz, input range, output swing, settling time, overshoot, rising and falling slew rate |
| Bandgap | Temperature coefficient, minimum supply, noise at 1 kHz, integrated noise, startup time |
| LDO | Loop gain, phase and gain margin, loop unity frequency, noise at 1 kHz, integrated noise, output error, ground current, dropout, startup time, load recovery time, overshoot |
| Buck | Efficiency, startup time, load-step undershoot, load-step regulation, settled output and ripple |
| Sensor | Bandwidth, strain noise at 1 kHz and 1 MHz, nonlinearity, settling time |
| Differential | GBW, input-referred noise at 1 kHz and 1 MHz, 1 dB compression, output swing, THD, settling time |
| Filter | Passband peaking, 40 dB stop frequency, group delay, settling time, overshoot |
| ADC | DNL, INL, offset, gain error, SNDR, SFDR, maximum conversion rate |
| DAC | INL, offset, gain error, SNDR, SFDR, settling time, glitch amplitude |
| Converter | Efficiency, startup time, output resistance |
| Sampler | Bandwidth, hold isolation at 1 and 100 MHz, integrated noise, SNDR, SFDR, acquisition time, hold pedestal |
| Mux | Bandwidth, off isolation at 1 and 100 MHz, on-resistance, THD, switching time |
| Comparator | Decision delay for large and small inputs, reset time, kickback |
| Delay | Rise time, fall time, supply sensitivity, static power |
| Linearizer, shunt, flash, resistor-string DAC | Signed gain, outputs at three DC inputs, midpoint error, midpoint and peak supply power |

Leave the following metrics undefined because the present circuits cannot produce a meaningful value.

- **ADC sampling rate.** The three ADCs have no clock. Report the reciprocal of the slowest full-scale code transition as the maximum conversion rate. ENOB = (SNDR − 1.76) / 6.02 carries no independent information.
- **Mismatch and transient noise.** Matched devices give the symmetric differential chain no finite CMRR or PSRR and the comparator no random offset or noise. DNL and INL are systematic errors only. SNDR of the cleaner ADCs is limited by three-bit quantization.
- **Ideal blocks.** The filter uses noiseless linear transconductors without supply current, so noise, THD and power have no physical source. The buck modulator is behavioral and its averaged loop margin needs a switching-aware analysis.

Repeat each batch in reverse and check row identity, masks and [numerical tolerances](measurements.md#add-or-reproduce-metrics). Reject both sweeps if HSPICE raises GMINDC and repeat with tighter operating-point controls. For AC and transient sweeps, discard readings affected by matrix rebuilds and isolate any row with no clean reading. Repeat disagreements with neighbouring rows at finer settings where available. Mask any reading that remains order-dependent and record the affected signals in `corrections.csv`. Check the [analytic fixtures](../scripts/check_measures.py) for loop margin, noise and settling. Compare transient benches with a finer solver setting before the full run.

#### 1.5.2 Missing design variables

Keep the 1,474,560 original designs fixed. The [sizing audit](measurements.md#targeted-parameter-optimization) varies OTA group lengths, comparator channel length and LDO pass length and multiplicity on separate designs. Other variables below remain future work.

| Scope | Fixed in original designs | Proposed variable |
|---|---|---|
| All categories | One channel length per PDK | Length per matched group, at least for mirrors and input pairs |
| Original Phase 5 systems | One `width` for every transistor | Separate widths for input pair, tail, load and switches. Separate PMOS and NMOS widths in inverters |
| All categories | Load, supply and paired corner/temperature | Load resistance and capacitance, 90–110% VDD, temperature independent of corner |
| OTA and op-amp | Cascode bias at 0.30, 0.64 or 0.78 VDD, source resistors of 5 kΩ or 2 kΩ, nulling resistor of 10 kΩ, inner Miller ratio of 0.3 | Cascode bias fraction, degeneration, nulling resistance, inner capacitor |
| Bandgap | Emitter ratio 1:8, output filter 10 kΩ and 2 pF, ballast 20 kΩ, trim 500 kΩ, summer gain 0.40 | Emitter ratio, filter, ballast, trim and gain |
| LDO | Pass multiplier 8, divider 100 kΩ and 400 kΩ, lead capacitor 1 pF, buffer 2 kΩ | Pass multiplier, divider current, lead capacitor, buffer resistance |
| Buck | Switching at 10 MHz, dead time of 0.02 periods per edge, series resistance 10 Ω, snubber 100 Ω and 4 pF, second filter 5 µH and 100 pF, sense gain 40 | Switching frequency, dead time, snubber, second filter, sense gain |
| Sensor and differential | Bridge 10 kΩ, load capacitors 100 fF, cascode bias 0.88 VDD, output common mode reference 0.7 VDD | Bridge resistance, load capacitance, cascode bias |
| Filter | Output pass-gate multiplier 8, equal section capacitors | Capacitor ratios and bias of transistor-level transconductors |
| ADC and DAC | Behavioral comparator, bit capacitor 100 fF, driver multiplier 2 | Transistor comparator sizes, sampling clock, driver size |
| Converter, sampler, mux | Switch multipliers of 2, 4 or 8, clock at 20 MHz, middle capacitor 20 fF, buffer 200 Ω | Switch multiplier and clock frequency |
| Comparator and delay | Latch multipliers of 2 and 4, inverter ratio 2 | Pair, latch and reset sizes, PMOS to NMOS ratio |

The model sees passive components only through their type and connectivity because device inputs cover MOS devices alone. Fixed values above therefore reach it only through the topology. Add a value feature for resistors, capacitors, inductors and controlled sources before varying them.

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

Use [`load_samples(category)`](dataset.md#load-a-dataset-in-python) for a common interface across both releases. Keep design and condition IDs and split assignments separate from the predictor inputs. Verify sizing units across categories, regenerate the pre-simulation draw and check effective widths, shared geometry groups and PVT siblings across both datasets. Use `joint_source=True` to exclude both held-out processes and held-out clusters from training on the full tables.

Keep every attempt and accept at most one per design, condition and analysis in a dataset. Record simulator build, options, extraction version and artifact path. Follow the [row map](../README.md#trace-a-result) to replay a measurement. Pin all four table versions, checksums and splits in the release manifest.

#### 1.6.2 Align by meaning and identity

Join each instance to its model and parameter owners by key. Retain shared sizing relationships, pin roles, physical units and device-specific fields. Only instantiated devices contribute tokens. Flag missing required bindings as unsupported. Keep unavailable features masked. Check that joins preserve the number of designs and conditions.

#### 1.6.3 Pad within a batch and mask by purpose

Keep variable-length graphs and sequences. Use `[EOS]` to end serialized parameter and metric sequences, then right-pad with `[PAD]` within a batch. Separate attention, feature, regression and classification masks. Preserve measured zeros and omit undefined targets from loss. Verify that row order, padding and unused PDK models leave predictions unchanged.

### 1.7 Pilot size and criteria for scaling up

Phase 1 contains 117 topologies on all six processes and 826 SKY130-only topologies. The [dataset guide](dataset.md#read-the-complete-collections) records the joins and split totals. Check the [coverage tables](measurements.md#execution-and-provenance) for class balance and unresolved observations.

| Stage | Topologies | Designs per topology × PDK | Distinct designs | Design–PVT pairs |
|---|---:|---:|---:|---:|
| Five-class pilot | 5 | 256 | 7,680 | 23,040 |
| Expanded set | 20 | 2,500 | 300,000 | 900,000 |
| Original grid | 30 | 4,096 | 737,280 | 2,211,840 |
| Array addition | 12 | 144 | 10,368 | 31,104 |
| Imported across six processes | 36 | 32 | 6,912 | 20,736 |
| Imported on SKY130 | 823 | 12 | 9,876 | 29,628 |
| Git adaptations across six processes | 11 | 12 | 792 | 2,376 |
| Git adaptations on SKY130 | 3 | 12 | 36 | 108 |
| Hierarchical designs across six processes | 24 | 12 | 1,728 | 5,184 |
| Additional large and extra-large variants | 4 | 24 | 576 | 1,728 |
| Small and medium blocks on SKY130 | 1,121 | 12 | 13,452 | 40,356 |
| Complete Phase 1 | 2,064 | Mixed | 781,020 | 2,343,060 |
| Four-size candidate subset of Phase 1 | 32 | 12 or 24 | 2,880 | 8,640 |
| Balanced Phase 1 subset | 16 | 144 | 13,824 | 41,472 |

Phase 5 has 771,360 designs and 2,314,080 observations. Its balanced subset has the same counts as the Phase 1 subset. The [array draw](../configs/spaces/scale.json) fixes 132 train, four validation and eight test designs for every topology–process combination. This supports 100 context examples and 32 training queries without replacement. Freeze the draw across sizes of a family. Check single-design HSPICE results against both sweep orders at nominal temperature before the full forward and reverse collection.

Together the two releases have 3,833 topologies and [59,914,769 measured values](dataset.md#measured-coverage). The [initial imports](benchmarks.md) supplied 988,995 values across 75,060 observations after confirming 123 input ranges. Of those observations, 17,799 passed functionality checks. The [Git adaptations](git-circuits.md) supplied another 60,941 values across 5,724 observations, with 3,145 functional responses. The [hierarchical designs](modules.md#measured-results) supplied all 117,504 eligible DC values across 10,368 observations, with 9,945 functional responses. The [block campaign](blocks.md) added 879,372 measured values across 76,644 observations. Of these, 22,836 met the response checks. Before increasing the number of designs per imported topology, check the bias and load ranges on training designs and qualify longer windows for switching and oscillation. Keep the current measurements and the frozen test splits.

Before expanding again, verify source hashes, device bindings, physical units, split integrity, coverage and replay agreement. Keep the 14 undefined buck power ratios masked. The [solver checks](measurements.md#numerical-checks) show that fixed-setting replay alone cannot establish numerical convergence. Qualify switching and settling measurements before making physical accuracy claims.

Keep each design, its near duplicates and all their PVT observations in one split. Fit preprocessing on training data only. For joint transfer, independently exclude the target topology cluster and target process family from pretraining. Evaluate on their intersection. Keep support and query designs disjoint.

## Part III. Phases 2–5 — Modeling, transfer, and validation

**Multi-metric experiment.** Predict seven to 21 final performance metrics jointly for the 19 frozen benchmark categories in [Phase 1 and Phase 5](dataset.md#read-the-complete-collections). Report mean absolute error (MAE) for every metric in its physical unit. Include measured supply power where modeled. Exclude intermediate probes, supply current, simulation status, functionality and training loss from the accuracy comparison. Retain valid measurements from nonfunctional designs.

**Implementation status.** The [measured benchmark](endpoint-scaling.md) predicts one scalar per category. The [multi-metric runner](../scripts/benchmark_performance.py) fits on the balanced selection and evaluates two query sets. The historical scores do not establish multi-output accuracy. Keep the [first transfer study](transfer.md), [pretraining changes](pretraining.md), [parallel-load experiment](shunt.md) and [earlier scaling study](scaling.md) as historical baselines.

The following six-step smoke test checks data loading, coverage and masking. It changes hidden query outcomes at zero and ten support designs in the 16 balanced and 30 original joint holdouts and checks that predictions stay identical. Use a longer training run for accuracy comparisons.

```sh
python3 scripts/benchmark_performance.py --run-id verify-performance --device cuda \
  --width 16 --steps 6 --batch 4 --budgets 0 10 --local gp trees tabpfn \
  --tabpfn-checkpoint "$HOME/.cache/tabpfn/tabpfn-v2-regressor.ckpt"
```

All 60 hidden-label checks passed on the initial 187-target release, before the measurement recovery described in [the audit](measurements.md#measurement-outcomes). At both support budgets the shared model scored all 357,333 measured test values. With ten support designs, the Gaussian process, trees and TabPFN also scored all 357,333. TabPFN emitted two overflow warnings while preprocessing and returned finite scores. The per-condition support mean scored 357,225 because four metric and PVT combinations lacked a measured support value.

The scale-balanced CPU smoke test used six steps, width 16, batch size two and support counts of zero and ten. On the expanded targets all 92 hidden-label checks passed. The regressor scored all 4,882 measured values on the 128-design scale test and all 358,131 original test values at each budget. The ten-design mean baseline scored 4,880 and 358,023. On the earlier schema the Gaussian process and trees covered all 3,154 measured scale-test values and all 358,131 original test values at ten support designs. The smoke tests check coverage and masking. Accuracy comparisons require longer training.

The [training and TabPFN dependencies](../pyproject.toml) and a [checksum-matched checkpoint](../src/anakim/evaluation/transfer.py) are required for this comparison. The runner writes a manifest, model and per-metric `scores.csv` and `scale_scores.csv` under `runs/experiments/<run-id>/`.

### Joint holdout

Reserve ASAP7 and FreePDK3 across all topologies. Exclude every target topology and its cluster on all processes. Keep each design and its three PVT observations together. Only frozen train designs in a target cell may supply examples at inference.

- **Balanced benchmark.** Use 24 source schematics on four processes, with 12,672 train designs and 38,016 observations. Each tier contributes six source schematics and two held-out schematics. Hold out `nmos_pass`, `equalized_latch` and all three sizes of both the degenerated linearizer and the two-stage flash bank. The 16 intersections have 64 validation and 128 test designs. Report the [roster](scale-topologies.csv) and per-scale scores.
- **Original test distribution.** Also score the same model on the 30 original intersections with 4,704 validation and 9,408 test designs. These use the largest frozen test split in each original category, breaking ties alphabetically. The reports overlap on 32 simple test designs. Keep them separate.
- **Historical single-output comparison.** The original topology holdout used 667,584 training designs from 45 schematics. Its stricter [family holdout](endpoint-scaling.md) trained three independent models with whole groups of related categories withheld. Reproduce these experiments with the single-output loader.

### Phase 2. Establish comparable baselines

Compare [TabPFN](https://github.com/PriorLabs/TabPFN), Gaussian processes and tree models on fixed topologies. Fit single-output baselines separately for each valid metric using the same support designs, queries and simulation budget. Compare joint training against the existing scalar model on the first metric and against independent scalar fits on the additional metrics. Record total fitting cost separately from the number of simulated designs.

### Phase 3. Joint pretraining

#### In-context regression

Sample tasks defined by topology, PDK revision and testbench. Provide the simulated support designs, their valid measurements and a new query design. Vary the number of examples, including zero. Train on the query's valid targets. At evaluation, freeze the weights and verify that hidden query outcomes cannot affect predictions.

#### Shared predictor

Keep the [regressor’s](../src/anakim/models/circuit.py) small device–net GNN and one shared decoder-only Transformer. Use one shared linear readout with 24 regression slots per query. The category selects the [ordered metrics](#output-labels). Mask unassigned slots and measurements without a defined crossing. Keep the classifier outside this benchmark.

```mermaid
flowchart TD
    G["Device types, terminals, nets and ports"] --> E["Topology GNN"]
    E --> J["Bind devices and pool · 32"]
    X["Sizing and independent LUT · 8 per device"] --> J
    J --> D["Design projection · 118 → W"]
    C["Design, process, PVT and bench · 86"] --> D
    S["Visible examples · 73 → W"] --> T["Shared Transformer · 4 layers"]
    D --> T
    T --> R["Shared linear readout · W → 24"]
    R --> Y["Seven to 24 named metrics in physical units"]
```

#### Model inputs and dimensions

Retain the [joint loader’s](../src/anakim/dataset/endpoints.py) graph and design inputs. Let B be the number of tasks, K the support count, Q the query count and T = K + Q. Use B = 96, Q = 32 and K cycling through 0, 5, 10, 20, 50 and 100. Each task has one topology, one process and one PVT. D and N denote device and net counts. The source grid pads to D = 860 and N = 518. The combined target grid reaches D = 1,012 and N = 637. Zero device types mask padding before pooling.

| Tensor | Shape | Contents in order |
|---|---|---|
| Device types | B × D × 9 | One-hot NMOS, PMOS, R, C, L, Q, V, E, G. Hierarchical instances use the leaf type. |
| Incidence | B × D × 10 × N | Net connections by drain, gate, source, body, +, −, collector, base, emitter and control. |
| External ports | B × N × 19 | Flags for `vdd vss out ip im bias vref strain op om vin a b b0 b1 b2 track sel rst`. |
| Device inputs | B × T × D × 8 | Per MOS, log(width / width unit)/3, log(multiplicity)/3, MOS flag and five independent gate-sweep samples as asinh(ID / 1 pA)/20. Width unit is 100 nm or one fin. Match the single-device curve by PVT, model and drawn width. Other devices have eight zeros. |
| Global features | B × T × 86 | 30 design coordinates, 30 presence flags, seven process/PVT values and a 19-way one-hot bench in the table order below. |
| Support context | B × K × 73 | 24 scaled values, 24 standardized values, 24 measurement-valid flags and one support flag. Append 73 zeros per query before projection. |
| Applicable metrics | B × 24 | Known from the category, slot order and requested PVT. Design spans apply only in the nominal task. |
| Output | B × Q × 24 | Scaled residuals from one linear layer. Decode only applicable metrics into named, physical values. |
| Query validity | B × Q × 24 | Valid measured targets for loss and scoring only. Never pass this mask to the predictor. |

The first 20 coordinates use the dataset units. For `vb`, use 6 × (bias fraction − 0.32). For the next 19, take the natural log of the value divided by its fixed reference, in this order.

| Coordinates | Reference values in the same order |
|---|---|
| `ccpf rbk kptat luh cpf gainfb` | 1 pF, 500 kΩ, 20, 100 µH, 400 pF, 1 |
| `rtk rlk av gmu damp rk slope` | 10 kΩ, 20 kΩ, 10 V/V, 30 µS, 1, 5 kΩ, 4 |
| `flypf outpf rsk leakmeg cff outff` | 10 pF, 40 pF, 1 kΩ, 2 MΩ, 32 fF, 32 fF |

The last ten coordinates are `inp mir tail drive sink biasw branch highw loww width`. Use log(effective size / length) − 1.3 with length in nm. Include the OTA row multiplicities. Multiply fin counts by 15 for this numerical feature only. Absent coordinates and their flags are zero. The seven process/PVT values are VDD in V divided by 2, temperature in °C divided by 100, length in nm divided by 500, a fin flag and TT, SS, FF indicators. Identifiers, solver metadata and circuit measurements are excluded from these 86 features.

The 8,544-parameter GNN maps 109 net inputs (10 × 9 + 19) to 16 features and 169 device inputs (10 × 16 + 9) to 32. Add the eight-feature device projection, apply the shared device network, sum over valid devices and divide by √D using the unpadded count. Concatenate the resulting 32 values with the 86 global inputs. With support, subtract 0.75 times the support mean from the 30 coordinates. Training also perturbs coordinates and masks context by task. Evaluation uses deterministic inputs.

Project the 118 values to width W and add the projected support context. The four decoder layers use four attention heads and a 3W hidden feed-forward layer. A T × T mask allows each token to attend to the support prefix and itself. Hide all metrics for every query and all its PVT siblings together. Never use one measured query metric to predict another.

#### Output labels

The frozen benchmark retains its 19 categories and 86 input features. The full collection uses a 33-way category indicator and 100 features. Batches that include diodes have a tenth device type. The [target registry](../src/anakim/dataset/performance.py) defines the additional slots. All 33 categories fit in the 24-output readout.

The table below records the original slot order. The eight array and system categories now include the additional DC operating points and the two-frequency impedance and noise measurements defined in the [registry](../src/anakim/performance/arrays.py). The [dataset guide](dataset.md#multi-metric-performance-targets) specifies stimuli and units for 215 category–metric pairs. The two PVT spans and the bandgap temperature coefficient count only at nominal conditions. Before masks, there are 59,270,400 possible targets, including 188,928 validation and 377,856 test values at the 30 original intersections. The historical coverage audit found 57,340,236 usable values, including 178,988 validation and 358,131 test values at those intersections. Preserve the original [single-output results](endpoint-scaling.md) separately. The delay task now measures propagation time.

| Category | Held-out topology | Final labels in slot order |
|---|---|---|
| ota | `folded_cascode` | `gm_s`, `gm_span_s`, `pulse_swing_v`, `gain_db`, `bw_hz`, `gbw_hz`, `unity_hz`, `psrr_1khz_db`, `supply_power_w`, `phase_margin_deg`, `gain_margin_db`, `cmrr_1khz_db`, `noise_1khz_vrthz`, `noise_1mhz_vrthz`, `offset_v`, `p1db_v`, `slew_rise_vps`, `slew_fall_vps`, `rout_ohm`, `output_swing_v` |
| opamp | `nested_miller` | `step_gain`, `tracking_error_v`, `late_span_v`, `dc_error_v`, `gain_db`, `bw_hz`, `gbw_hz`, `unity_hz`, `psrr_1khz_db`, `supply_power_w`, `phase_margin_deg`, `gain_margin_db`, `cmrr_1khz_db`, `noise_1khz_vrthz`, `noise_1mhz_vrthz`, `input_range_v`, `output_swing_v`, `settling_time_s`, `overshoot_pct`, `slew_rise_vps`, `slew_fall_vps` |
| bandgap | `cascode_reference` | `ref_v`, `ref_span_v`, `late_span_v`, `line_regulation`, `psrr_1khz_db`, `psrr_1mhz_db`, `supply_power_w`, `tempco_ppm_c`, `min_supply_v`, `noise_1khz_vrthz`, `noise_vrms`, `startup_time_s` |
| ldo | `nmos_pass` | `load_regulation_v`, `droop_v`, `late_span_v`, `line_regulation`, `psrr_1khz_db`, `psrr_1mhz_db`, `supply_power_w`, `loop_gain_db`, `phase_margin_deg`, `gain_margin_db`, `loop_unity_hz`, `noise_1khz_vrthz`, `noise_vrms`, `output_error_v`, `ground_current_a`, `dropout_v`, `startup_time_s`, `recovery_time_s`, `overshoot_v` |
| buck | `cmos_driver` | `ripple_v`, `avg_v`, `cycle_span_v`, `load_power_w`, `supply_power_w`, `efficiency`, `startup_time_s`, `undershoot_v`, `load_step_v`, `steady_v`, `steady_ripple_v` |
| sensor | `half_bridge` | `step_gain`, `offset_v`, `dc_sensitivity_v`, `gain_1mhz`, `gain_100mhz`, `supply_power_w`, `bw_hz`, `strain_noise_1khz`, `strain_noise_1mhz`, `nonlinearity_pct`, `settling_time_s` |
| differential | `cascode_chain` | `step_gain`, `common_mode_v`, `dc_gain`, `gain_db`, `bw_hz`, `supply_power_w`, `gbw_hz`, `noise_1khz_vrthz`, `noise_1mhz_vrthz`, `p1db_v`, `output_swing_v`, `thd_db`, `settling_time_s` |
| filter | `gm_c_third_order` | `pass_gain`, `stop_gain`, `dc_gain`, `gain_db`, `bw_hz`, `peaking_db`, `stop_hz`, `group_delay_s`, `settling_time_s`, `overshoot_pct` |
| adc | `interpolating_flash` | `max_error_lsb`, `min_step_lsb`, `dc_max_error_lsb`, `supply_power_w`, `dnl_lsb`, `inl_lsb`, `offset_lsb`, `gain_error_lsb`, `sndr_db`, `sfdr_db`, `max_rate_hz` |
| dac | `segmented_3b` | `max_error_lsb`, `min_step_lsb`, `dc_max_error_lsb`, `dc_max_dnl_lsb`, `supply_power_w`, `inl_lsb`, `offset_lsb`, `gain_error_lsb`, `sndr_db`, `sfdr_db`, `settling_time_s`, `glitch_v` |
| converter | `interleaved_2to1` | `ratio`, `ripple_v`, `settling_shift_v`, `supply_power_w`, `efficiency`, `startup_time_s`, `rout_ohm` |
| sampler | `dummy_hold` | `hold_error_v`, `droop_v`, `track_error_v`, `gain_1mhz`, `gain_100mhz`, `supply_power_w`, `bw_hz`, `isolation_1mhz_db`, `isolation_100mhz_db`, `noise_vrms`, `sndr_db`, `sfdr_db`, `acquisition_time_s`, `pedestal_v` |
| mux | `nmos_mux` | `max_error_v`, `step_gain`, `track_error_v`, `gain_1mhz`, `gain_100mhz`, `supply_power_w`, `bw_hz`, `isolation_1mhz_db`, `isolation_100mhz_db`, `on_resistance_ohm`, `thd_db`, `switch_time_s` |
| comparator | `equalized_latch` | `decision_margin_v`, `reset_error_v`, `supply_power_w`, `delay_s`, `delay_small_s`, `reset_time_s`, `kickback_v` |
| delay | `delay_four` | `tplh_s`, `tphl_s`, `supply_power_w`, `rise_time_s`, `fall_time_s`, `supply_sensitivity_spv`, `static_power_w` |
| linearizer | All `linear_deg_*` | `dc_gain`, `output_low_input_v`, `output_mid_input_v`, `output_high_input_v`, `midpoint_error_v`, `supply_power_w`, `peak_power_w` |
| shunt | Source only | `dc_gain`, `output_low_input_v`, `output_mid_input_v`, `output_high_input_v`, `midpoint_error_v`, `supply_power_w`, `peak_power_w` |
| flash | All `flash_preamp_*` | `dc_gain`, `output_low_input_v`, `output_mid_input_v`, `output_high_input_v`, `midpoint_error_v`, `supply_power_w`, `peak_power_w` |
| rdac | Source only | `dc_gain`, `output_low_input_v`, `output_mid_input_v`, `output_high_input_v`, `midpoint_error_v`, `supply_power_w`, `peak_power_w` |

**Scaling and decoding.** Divide each target by a fixed reference. Voltages use the applied VDD and dimensionless ratios use 1.

| Quantity | Reference | Quantity | Reference |
|---|---:|---|---:|
| Transconductance and its span | 10⁻⁴ S | Slew rate | 10⁷ V/s |
| Logarithmic gains, margins, rejection and distortion | 40 dB | Resistance | 10⁴ Ω |
| Phase margin | 90° | Ground current | 10⁻⁵ A |
| Frequencies and conversion rate | 100 MHz | Spot noise, strain noise | 10⁻⁶ V/√Hz, 10⁻⁶ /√Hz |
| Power | 10⁻⁴ W | Integrated noise | 10⁻⁴ V |
| Times for op-amp, bandgap, LDO, buck, converter and filter | 1 µs | Nonlinearity and overshoot | 10% |
| Other times | 1 ns | Temperature coefficient | 10³ ppm/°C |
| Code metrics | 4 LSB | Supply sensitivity of delay | 1 ns/V |

Noise, slew rate, output resistance and several times span many decades. Compare a signed logarithmic transform against these linear units before the next scaling run.

Compute the mean and population variance of each scaled metric separately over its valid support entries. The standardized value is the deviation from that mean divided by √(variance + 0.001²). With no valid support for a metric, use mean zero and scale one. Fill invalid support values and standardized values with zero and clear their validity flags. Decode each predicted residual with its own scale, mean and physical reference. Preserve signed outputs and measured zeros.

**Training and validation.** Use masked smooth L1 loss on standardized errors. Average over valid queries for each metric, then over applicable metrics with observations in the task, then over tasks. Skip and count tasks with no usable targets. The loss and the score must be invariant to changes in padding. For design-level spreads, use only the nominal task for the direct prediction and loss. Supply spreads only for support designs with three measured conditions. Count each spread once per design. A query needs no simulated values at any condition.

Before training, pin the ordered schema, units, derivations and masks with the dataset manifests and split. Require a matching schema when loading a checkpoint. On a fixture with nonzero errors, verify that each valid output receives gradients and each masked target contributes zero. Replace all hidden labels and validity masks independently and require identical predictions. Check examples with partially missing support, a valid zero, zero support and nonfunctional designs. Test that the same design cannot appear in both support and query at different PVTs.

#### Scaling experiment

Keep the GNN small while varying Transformer size and the number of distinct training designs. Compare validation error at matched compute and support budgets. Test whether a scaling law fits the measured curves before extrapolating. Let the results guide investment in additional simulations or model capacity.

Repeat the [endpoint scaling protocol](endpoint-scaling.md) with the new targets. Recompute parameter counts and matched-compute budgets for the 73-input support projection and 24-output readout. Sweep nested design counts at W = 192 and widths 96, 128, 192, 256, 384 and 512 at the largest data budget. Compare both 4,800 updates and matched estimated arithmetic. Fit a power law to the smaller validation scales and forecast the largest. Report each test curve without using test outcomes for tuning.

**Historical single-output result.** Across 120 fits, all 57,600 hidden-label checks passed. At ten support designs and 4,800 updates the 1.55M model scored 0.209 times the ten-example support-mean MAE on the topology holdout and 1.018 times on the family holdout, using a geometric mean across cells. At 10.84M parameters the scores rose to 0.231 and 1.089. The [validation forecasts](endpoint-scaling.md#does-a-power-law-predict-the-next-scale) give little support for extrapolating a decreasing power law. Prioritize more independent schematics and larger test partitions.

### Phase 4. Few-shot adaptation and evaluation

Compare frozen-weight predictions at 0, 5, 10, 20, 50 and 100 support designs on fixed queries. Evaluate fine-tuning and training from scratch separately. Report MAE, valid counts and missing counts by category, PDK and named metric. For per-condition metrics include worst-PVT MAE. Keep the first-slot comparison separate to detect regressions on prior tasks.

For a summary curve, divide each metric’s MAE by its own ten-support mean-predictor MAE on the same split. Average log ratios within each category–PDK cell, then across cells, and exponentiate. This gives equal weight to categories with different metric counts. Report any zero or undefined reference error separately in physical units and disclose the resulting coverage. Keep the comparison set fixed across scales. Account for device characterization, simulations, inference and adaptation when comparing cost at a target error.

### Phase 5. Build complex analog and mixed-signal design collections

The [Phase 5 dataset](measurements.md#phase-5-systems) covers 21 categories, 1,769 topologies, 771,360 designs and 2,314,080 observations. The SKY130 block campaign added 1,008 Phase 5 schematics, including 950 sampling circuits. The original array expansion added six flash banks and six resistor-string DACs with three-point DC tests. The Git circuits add two flash banks and one six-bit R-2R DAC to those two categories. The [hierarchical systems](modules.md) add four edge-encoded flash circuits, four matrix resistor DACs, eight current DACs and eight sensor hubs in Phase 5. Preserve the four [corrected training observations](measurements.md#execution-and-provenance) and their accepted condition IDs.

Hold out [shared block families](dataset.md#splits-and-holdouts) and target processes independently. Review [timestep sensitivity](measurements.md#numerical-checks) before extending the benchmark. Device mismatch and clocked converters remain open. Keep RF outside scope and restrict commercial-process experiments to authorized environments.

## Part IV. Immediate priorities

1. Resolve timestep sensitivity in switching, regulation and settling measurements. Review model warnings and switching energy windows. Add independent supply and temperature variation before drawing broader process conclusions. Sample the [missing design variables](#152-missing-design-variables) in the next design campaign.
2. Improve coverage of bandgap failures and validate native bipolar devices where available. Keep the existing holdouts fixed. Check numerical sensitivity to startup, transient timestep and integration method.
3. Qualify settling, switching energy and full-code response for the hierarchical systems. Check the behavioral comparators, reference buffers and sensor amplifiers against transistor-level alternatives before drawing power or speed conclusions. Validate the [multi-output protocol](#output-labels) before repeating [endpoint scaling](endpoint-scaling.md) with more independent schematics, test designs and compute budgets. Preserve independent schematic and process exclusions. Compare fine-tuning and target-only neural training separately.
