# Anakim datasets

**Phase 1 and Phase 5 contain 2,310,184 designs across 7,109 topologies and seven processes.** Each design has three HSPICE observations. All 42 categories meet the [three quality thresholds](#design-quality). Check [source restrictions](#rights-and-attribution) before use.

[Seven-process screen](#seven-process-screen) · [Processes](#process-technologies) · [Categories and topologies](#circuit-categories-and-topologies) · [Bandgaps](#additional-bandgap-references) · [Variant audit](#why-four-categories-have-so-many-variants) · [Load data](#load-a-dataset-in-python) · [Measurements](#measured-coverage) · [Transfer tests](#cross-technology-and-cross-topology-tests) · [Netlist references](#netlist-references) · [Verification](#verification) · [Model](architecture.md)

## Audited releases

| Release | Categories | Topologies | Designs | Observations | Stored category–metric pairs |
|---|---:|---:|---:|---:|---:|
| [Phase 1 · schematics](../data/releases/phase1/) | 17 | 5,276 | 1,229,306 | 3,687,918 | 284 |
| [Phase 5 · systems](../data/releases/phase5/) | 25 | 1,833 | 1,080,878 | 3,242,634 | 314 |
| **Total** | **42** | **7,109** | **2,310,184** | **6,930,552** | **598** |

A **category** groups circuits by function. A **topology** identifies a schematic, and a **cell** pairs that topology with a process design kit (PDK). A **design** is one sizing in one cell. The counts below include all frozen partitions and count each design once across its three operating points.

## Process technologies

The releases cover **8,319 measured cells**. Of the 7,109 topologies, 6,876 appear on one process and 82 appear on all seven. A topology can appear in several rows of this table. Each design belongs to one row.

| Process | `pdk` | Kit | Node | Nominal VDD | Drawn L | Categories | Topologies | Designs |
|---|---|---|---:|---:|---:|---:|---:|---:|
| [GF180MCU](https://gf180mcu-pdk.readthedocs.io/en/latest/) | `gf180mcu` | Physical | 180 nm | 3.3 V | 500 nm | 24 | 213 | 256,260 |
| [SKY130](https://skywater-pdk.readthedocs.io/en/main/) | `sky130` | Physical | 130 nm | 1.8 V | 500 nm | 42 | 7,088 | 338,940 |
| [IHP SG13G2](https://github.com/IHP-GmbH/IHP-Open-PDK) | `ihp_sg13g2` | Physical | 130 nm | 1.2 V | 500 nm | 24 | 213 | 256,260 |
| [ICsprout55](https://github.com/openecos-projects/icsprout55-pdk) | `icsprout55` | Physical | 55 nm | 1.2 V | 100 nm | 42 | 121 | 688,944 |
| [FreePDK45](https://eda.ncsu.edu/freepdk/freepdk45/) | `freepdk45` | Predictive | 45 nm | 1.0 V | 100 nm | 31 | 222 | 256,548 |
| [ASAP7](https://asap.asu.edu/) | `asap7` | Predictive | 7 nm | 0.7 V | 20 nm | 42 | 231 | 256,616 |
| [FreePDK3](https://github.com/ncsu-eda/FreePDK3/releases) | `freepdk3` | Predictive | 3 nm | 0.8 V | 15 nm | 42 | 231 | 256,616 |

The node identifies the process generation. Drawn L is the MOS channel length specified in the [Phase 1](../data/releases/phase1/models.json) and [Phase 5](../data/releases/phase5/models.json) model mappings. Both releases use nominal VDD at FF/−40 °C, TT/25 °C and SS/125 °C. FreePDK3 uses TT at all three temperatures. See the [PDK revisions](../pdks/README.md) and [design counts by process and split](performance/pretraining/technologies.csv).

## Seven-process screen

**[92 topologies have confirmed operating candidates on all seven kits](#results-for-every-pairing).** The original releases leave 41,444 topology–process pairs unmeasured. The [pair audit](dataset/ports/coverage.csv.gz) covers all 7,109 × 7 combinations. It verifies the source netlist against its graph, binds each process's device models and sizes, and recomputes the released checks at the design level. An empty count means unmeasured. A measured zero means no design passed that check. The engineering results below are separate from the two releases, all transfer fits and the 100-support evaluation.

| Process | Released cells | Cells missing | At least one basic pass | At least one strict pass | Designs with a strict pass |
|---|---:|---:|---:|---:|---:|
| GF180MCU | 213 | 6,896 | 197 | 144 | 90,839 |
| SKY130 | 7,088 | 21 | 4,348 | 3,808 | 112,745 |
| IHP SG13G2 | 213 | 6,896 | 194 | 154 | 96,633 |
| ICsprout55 | 121 | 6,988 | 110 | 96 | 599,618 |
| FreePDK45 | 222 | 6,887 | 197 | 159 | 85,168 |
| ASAP7 | 231 | 6,878 | 204 | 133 | 72,100 |
| FreePDK3 | 231 | 6,878 | 199 | 134 | 46,823 |

The table includes every released split. Only training rows were eligible for engineering selection. For the eight reserved cells, selection used only the original first 100 ranked support IDs per cell. The [choices](dataset/ports/choices.csv.gz) include the best attempt even if it failed. Selection prioritizes basic operation at every point, full performance, original functionality and fewer missing or out-of-range readings. The procedure can use the diagnostic probes for circuit review. It never feeds those probes or the new simulations to the predictor.

### Why SKY130 dominates

Exactly **6,855 schematics in 15 categories have only 12 SKY130 designs each**. The [benchmark collector](../src/anakim/simulation/benchmarks.py) restricted the early imports to SKY130, including 2,974 response imports, 2,124 blocks, 1,493 circuit adaptations, 160 interfaces, 87 small amplifiers, nine Git circuits and eight AMPICBench adaptations. The [paired campaign](../configs/spaces/paired_targets.json) subsequently filled missing categories on the two predictive kits with selected representatives. This history explains the imbalance. The source templates can bind other devices, but substitutions change threshold, gain, drive, available headroom and timing.

**88 of 90 pilot ports passed basic operation after rechecks.** We took one SKY130-only example per category, ranked by basic and then strict passes among the eight training designs, with name breaking ties. We drew six settings per RF cell and twelve elsewhere on each destination kit. The [972 trials](dataset/ports/ports.csv.gz) used the target voltage, channel length and legal width or fin count. The same sizing had to pass all three points in both sweep orders and standalone checks with [waveforms](dataset/ports/ports-waves.csv.gz). The selected examples favor strong SKY130 designs, so 88/90 cannot estimate the pass rate of other imports.

The initial sweeps confirmed 85 ports. A fixed matrix order recovered `lb_symmetricala24` on ASAP7 and ICsprout55 and `sky_at_2189` on FreePDK3. Only [`sky_at_1458`](../circuits/lcstage/sky_at_1458/dut.sp) missed both target kits. Even the largest nominal late voltages in the 12 forward trials were below 0.001 VDD on each kit, versus a required response above 0.01 VDD. The [logs and raw table hashes](dataset/ports/ports-runs.csv) identify the runs. One representative from each of `biasref`, `gainstage`, `passbank` and `samplebank` worked on all six destination kits. The [source restrictions](#rights-and-attribution) follow every port, including `ampic_bias_gen`.

### ASAP7 and FreePDK3 tuning

**All eight test cells have a verified operating candidate. Across all 462 previously measured cells on the two kits, 417 have one.** Only the two `folded_cascode` choices have a full numerical pass. Seven choices passed the original functionality checks again. FreePDK3 `pmos_input` passed basic regulation and missed original functionality at 25 °C. These are selected operating examples. The original test failures and scores remain in place.

| Original measured cells | Eligible baseline with a basic pass | Confirmed after tuning | Original function confirmed | Released strict pass among confirmed | Still without confirmation |
|---|---:|---:|---:|---:|---:|
| ASAP7 | 203/231 | 210/231 | 200 | 133 | 21 |
| FreePDK3 | 198/231 | 207/231 | 202 | 133 | 24 |

The [baseline](dataset/ports/baseline.csv) supplied 401 candidates. Independent [single runs](dataset/ports/baseline-waves.csv.gz) reproduced basic operation for 399. With a 0.5 ns maximum step and run level 6, the 25 °C late swing was 82.29 mV for ASAP7 `lb_twostagea_a71_5` and 204.79 mV for FreePDK3 `nested_miller`. Both exceeded 7.5% of their rails. Four ASAP7 resistor DACs needed the [limited Newton step](../src/anakim/simulation/benchmarks.py) at −40 °C after the first DC solve failed.

- The [first search](dataset/ports/gaps.csv.gz) tried 7,864 settings on 61 cells without a passing training example. Eight cells gained a [confirmed candidate](dataset/ports/gaps-waves.csv.gz).
- The [second search](dataset/ports/refine.csv.gz) tried 828 neighboring settings in eleven cells that had passed two points. It recovered [two FreePDK3 followers](dataset/ports/refine-waves.csv.gz). In `nested_miller`, keeping the fin counts fixed, changing compensation from 1 to 0.1 pF and bias from 0.39897 to 0.366153 VDD restored original function across the three points.
- The [stability check](dataset/ports/stability.csv.gz) tried another 176 settings. The original 1 ns printed traces missed oscillator peaks. A 20 ps step and run level 6 confirmed [`blk_at_1148` on both kits](dataset/ports/stability-waves.csv.gz). The follower sweeps still showed changes in matrix ordering.
- The [order check](dataset/ports/order.csv.gz) used disputed measurements only to propose a new draw. With `nopiv`, eight circuits had passing forward and reverse sweeps and [independent checks](dataset/ports/order-waves.csv.gz). These included three SKY130 ports and five measured cells, among them an alternative for ASAP7 `lb_twostagea_a71_5`.

- The broad screen found a promising [filter](../circuits/filter/git_hd_filter/dut.sp) at 12 fins, 50 µS, 4 pF and damping 0.79. We tested [12 neighboring settings per kit](dataset/ports/filter.csv.gz) at the largest registered pilot size. Only ASAP7 had an all-point pass. Its [independent check](dataset/ports/filter-waves.csv.gz) confirmed 12 fins, 40 µS, 4 pF and damping 0.7.

The [remaining 45 cells](dataset/ports/unconfirmed.csv) include 23 op-amps and six regulators. Initially 22 of the 46 had no three-point run with stable ordering. Repeating twelve settings per cell plus twelve on the FreePDK3 LC pilot gave [276 stable trials](dataset/ports/isolate.csv.gz). None passed all three operating points. The [negative checks](dataset/ports/isolate-waves.csv.gz) distinguish failed operation from unresolved solver changes. A bounded search cannot prove that every allowed sizing fails.

The [confirmed list](dataset/ports/candidates.csv.gz) contains 5,441 operating choices, one per cell. **92 topologies have a confirmed sizing on every kit, including 42 with full performance on all seven.** See [each independent check](dataset/ports/checks.csv). The counts above exclude ports of previously unmeasured cells. Each new candidate requires a basic pass in both sweep orders, agreement of the raw readings within the existing replay tolerances and a passing standalone run at each PVT. Each standalone run includes an independently reconstructed printed reading. The 1,812 standalone readings all agreed with their printed traces. The paired and standalone runs, including the cold grid, took 12.08 summed simulator hours with license checkout. The strict designation comes only from the complete released metric set. A functional replay alone cannot confer it.

### Cold bandgap headroom

**None of 19,584 settings met the original minimum-supply limit at −40 °C.** This covers every combination in the eight [additional references](#additional-bandgap-references) on each target kit, 1,224 settings per cell, including previously measured sizes. We kept the registered branch ratios, resistor and PTAT levels. The nearest result was 0.931545 VDD on ASAP7 and 0.829241 VDD on FreePDK3, against a maximum of 0.822 VDD. This single necessary constraint rules out a strict pass on that grid even though all 8,192 released examples passed functionality.

The [supply audit](dataset/ports/cold.csv) compares both orders of a 21-point DC sweep and checks each cell's best setting against an independent single sweep and all printed voltage samples. See [attempt hashes](dataset/ports/cold-runs.csv). The [supply measurement](../src/anakim/performance/metrics.py) follows VDD downward to the first exit from a ±5% reference band. These fractional references lose regulation at the cold point before the required supply reduction. The result is specific to the registered grids and models.

### Results for every pairing

**3,718 of 7,109 topologies had at least one operating sizing per process in the combined screen. Only 92 have confirmed candidates on all seven.** Each process can use a different sizing. Among the 6,855 SKY130-only imports, 3,592 showed basic operation on all six other kits. Including their SKY130 checks leaves 3,546 with evidence on all seven. These counts include preliminary trials.

Of the 41,444 previously unmeasured pairs, 25,980 showed basic operation, including 88 confirmed ports. The same criterion across all seven processes was met by 3,313 of 4,100 gain stages, 124 of 452 pass banks, 39 of 378 bias references and two of 1,343 sample banks. The last group rarely held both required voltages even on [SKY130](#why-four-categories-have-so-many-variants). More sampling alone cannot address a missing driver or a circuit that implements a different function from its bench.

The [pair-by-pair results](dataset/ports/status.csv.gz) and [process totals](dataset/ports/summary.csv) distinguish five outcomes. Use the [confirmed candidate table](dataset/ports/candidates.csv.gz) for operating examples. Each sizing is a JSON object in the units of its category and kit.

| Status | Pairs | Evidence |
|---|---:|---|
| `strict` | 4,508 | Confirmed basic operation and a released design with all required numerical and original functional checks passing |
| `basic` | 933 | Confirmed basic operation without a full released pass for that setting |
| `screen_only` | 26,025 | A sizing worked at all three points in the preliminary screen. Independent confirmation is outstanding |
| `no_pass` | 17,136 | Every setting in the broad draw was assessed and none worked at all three points |
| `incomplete` | 1,161 | No passing setting was established and one or more trials lack reliable measurements |

[Coverage by category and kit](dataset/ports/operation.svg) · [Category counts](dataset/ports/categories.csv) · [Evidence hashes](dataset/ports/audit.json)

The [broad search](dataset/ports/trials.csv.gz) covered all missing pairs and another 2,982 measured cells without a basic pass on training rows. It tried **270,308 settings in 44,426 cells**, using only registered grids and bias intervals. The same sizing had to pass at −40, 25 and 125 °C on that kit. Of those settings, 263,367 had three usable points. A point flag of −1 means unavailable, 0 means failed and 1 means passed. The screening column `screen_limits` reports the numerical test only when the primary bench supplied the entire required metric set. Of the 26,025 preliminary choices, 19,876 passed that test, 5,379 missed it and 770 required other benches.

We grouped up to 96 electrically isolated circuits with identical sweep controls. Each [batch](dataset/ports/runs.csv.gz) has a [binding table](dataset/ports/bindings.csv.gz) and [printed traces](dataset/ports/traces.csv.gz) for the first circuit. Of 20,236 trace comparisons, 72 disagreed and the corresponding points were excluded. These checks do not independently verify every circuit in the batch. We discarded early grouped RF runs with incorrectly scoped tone references and repeated them with the original common references. We split difficult solves after conductance increases, matrix rebuilds and restarted transients. The [exclusion log](dataset/ports/rejected.csv) also includes interrupted and superseded attempts. The 3,092 retained batches used 54.03 summed simulator hours. Excluded attempts with recorded durations used 67.74 hours. These times include license checkout and overlap across workers.

### Reproduce the engineering checks

Run from the repository root with the pinned local kits, HSPICE, and the [Python dependencies](../pyproject.toml). Use a clean workspace for a new collection. Keep the run IDs below together, since the order check reads the earlier sweeps. [The inventory](../scripts/audit_processes.py) rechecks all design counts and freezes the eligible baselines. The [screens](../scripts/screen_processes.py) and [independent traces](../scripts/verify_candidates.py) write only to the evidence directory and local run folders.

```sh
out=runs/ports/report
python3 scripts/audit_processes.py --out "$out"
python3 scripts/verify_candidates.py --mode baseline --run-id baseline_waves --audit "$out" --out "$out"
for mode in ports gaps refine stability order isolate filter; do
    python3 scripts/screen_processes.py --mode "$mode" --run-id "devices_$mode" --audit "$out" --out "$out"
    python3 scripts/verify_candidates.py --mode "$mode" --run-id "${mode}_waves" --audit "$out" --out "$out"
done
python3 scripts/check_reference_supply.py --run-id cold_grid --out "$out"
python3 scripts/port_topologies.py --run-id allkits --audit "$out"
python3 scripts/report_ports.py --run-id allkits --audit "$out" --out "$out"
python3 scripts/report_candidates.py --out "$out"
```

The [broad screen](../scripts/port_topologies.py) records the entire draw first. If some solves fail, inspect their logs and run the [replay and isolation step](../scripts/report_ports.py) after all attempts finish. It retries smaller groups without changing measurements, models or sizes. The collectors and simulator replays accept `--verify` to check existing runs without launching HSPICE. The [decision report](../scripts/report_candidates.py) can rebuild the confirmed list alone with `--confirmed-only`.

### Proposed repairs

Keep original circuits and failed ports identifiable. In [`gap_at_0239`](../circuits/currentstage/gap_at_0239/dut.sp), the NMOS output sinks into the same ground as the 10 kΩ load. No pull-up supplies a sustained positive output. The separate [`gap_pullup`](../circuits/currentstage/gap_pullup/dut.sp) adds one. Similarly, [`port_return`](../circuits/currentport/port_return/dut.sp) adds a missing input return to [`port_at_0238`](../circuits/currentport/port_at_0238/dut.sp). Neither repair earns a pass for its parent. Future low-headroom reference circuits and alternate fixtures require their own identities.

## Circuit categories and topologies

The [complete topology inventory](dataset/scales/topologies.csv) gives one row per schematic with its category, cluster, transistor count, scale and design counts. A cluster groups related topologies for transfer holdouts. The three split columns sum to `designs`. The seven process columns sum to the same total. A zero in a process column means the release has no designs for that pairing.

### Topology scales

The [scale calculation](../src/anakim/design/scale.py) counts MOS and bipolar instances in the flattened circuit. It excludes test fixtures and counts each instance once regardless of multiplicity. Topologies with exactly 20 transistors have a separate label.

| `scale` | Transistors per topology | Topologies | Designs |
|---|---:|---:|---:|
| `small` | 1–19 | 4,868 | 2,243,923 |
| `unassigned_20` | 20 | 151 | 2,352 |
| `medium` | 21–100 | 2,015 | 44,867 |
| `large` | 101–999 | 59 | 17,602 |
| `extra_large` | ≥1,000 | 16 | 1,440 |

The [totals by release](dataset/scales/candidate-scales.csv) cover all designs. The [historical category table](dataset/scales/scale-classes.csv) uses `simple` for 1–19, `large` for 101–499 and `very_large` for 500–999. The `balanced_candidates` subset contains [5,760 designs](dataset/scales/candidate-topologies.csv) and `balanced` contains [27,648](dataset/scales/scale-topologies.csv). These subsets overlap.

In the two tables below, **category** links open the circuit files and **topology counts** link to the corresponding inventory rows. Ranges show the smallest and largest values across topologies in that category.

### Phase 1 schematics

| Category | Circuit | Topologies | Transistors | Designs per topology | Total designs |
|---|---|---:|---:|---:|---:|
| [`ota`](../circuits/ota/) | Operational transconductance amplifier | [8](dataset/scales/topologies.csv?plain=1#L2-L9) | 5–24 | 816–57,072 | 209,255 |
| [`opamp`](../circuits/opamp/) | Operational amplifier | [132](dataset/scales/topologies.csv?plain=1#L10-L141) | 6–37 | 12–61,254 | 265,758 |
| [`bandgap`](../circuits/bandgap/) | Bandgap reference | [16](dataset/scales/topologies.csv?plain=1#L142-L157) | 5–30 | 72–33,176 | 219,797 |
| [`ldo`](../circuits/ldo/) | Low-dropout regulator | [17](dataset/scales/topologies.csv?plain=1#L158-L174) | 6–24 | 12–25,629 | 227,181 |
| [`buck`](../circuits/buck/) | Buck converter | [7](dataset/scales/topologies.csv?plain=1#L175-L181) | 2–26 | 72–54,852 | 212,249 |
| [`linearizer`](../circuits/linearizer/) | Linearizer array | [14](dataset/scales/topologies.csv?plain=1#L182-L195) | 28–1,088 | 72–1,697 | 6,769 |
| [`shunt`](../circuits/shunt/) | Shunt array | [14](dataset/scales/topologies.csv?plain=1#L196-L209) | 28–1,080 | 72–1,697 | 6,769 |
| [`biasref`](../circuits/biasref/) | Bias reference | [378](dataset/scales/topologies.csv?plain=1#L210-L587) | 2–36 | 12–6,576 | 11,156 |
| [`gainstage`](../circuits/gainstage/) | Gain stage | [4,100](dataset/scales/topologies.csv?plain=1#L588-L4687) | 2–45 | 12–68 | 49,256 |
| [`passbank`](../circuits/passbank/) | Pass transistor bank | [452](dataset/scales/topologies.csv?plain=1#L4688-L5139) | 13–43 | 12–9,480 | 14,948 |
| [`gainbank`](../circuits/gainbank/) | Gain stage bank | [8](dataset/scales/topologies.csv?plain=1#L5140-L5147) | 140–1,236 | 72–128 | 664 |
| [`powergate`](../circuits/powergate/) | Power gate | [8](dataset/scales/topologies.csv?plain=1#L5148-L5155) | 128–1,176 | 72–128 | 664 |
| [`currentport`](../circuits/currentport/) | Current port | [29](dataset/scales/topologies.csv?plain=1#L5156-L5184) | 2–11 | 12–456 | 848 |
| [`rfstage`](../circuits/rfstage/) | RF stage | [57](dataset/scales/topologies.csv?plain=1#L5185-L5241) | 2–16 | 12–1,648 | 2,376 |
| [`voltageamp`](../circuits/voltageamp/) | Voltage amplifier | [33](dataset/scales/topologies.csv?plain=1#L5242-L5274) | 1–13 | 12–432 | 920 |
| [`lna`](../circuits/lna/) | Low-noise amplifier | [1](dataset/scales/topologies.csv?plain=1#L5275) | 3 | 160 | 160 |
| [`pa`](../circuits/pa/) | Power amplifier | [2](dataset/scales/topologies.csv?plain=1#L5276-L5277) | 4–8 | 160–376 | 536 |

### Phase 5 systems

| Category | Circuit | Topologies | Transistors | Designs per topology | Total designs |
|---|---|---:|---:|---:|---:|
| [`sensor`](../circuits/sensor/) | Sensor readout | [4](dataset/scales/topologies.csv?plain=1#L5278-L5281) | 2–24 | 72–28,264 | 84,574 |
| [`differential`](../circuits/differential/) | Differential amplifier chain | [4](dataset/scales/topologies.csv?plain=1#L5282-L5285) | 4–24 | 72–37,564 | 112,474 |
| [`filter`](../circuits/filter/) | Analog filter | [4](dataset/scales/topologies.csv?plain=1#L5286-L5289) | 4–24 | 72–28,264 | 84,574 |
| [`adc`](../circuits/adc/) | Analog-to-digital converter | [4](dataset/scales/topologies.csv?plain=1#L5290-L5293) | 8–56 | 72–28,264 | 84,574 |
| [`dac`](../circuits/dac/) | Digital-to-analog converter | [4](dataset/scales/topologies.csv?plain=1#L5294-L5297) | 6–30 | 72–38,863 | 116,374 |
| [`converter`](../circuits/converter/) | Switched-capacitor converter | [4](dataset/scales/topologies.csv?plain=1#L5298-L5301) | 6–28 | 72–30,044 | 89,914 |
| [`sampler`](../circuits/sampler/) | Sample and hold | [4](dataset/scales/topologies.csv?plain=1#L5302-L5305) | 4–22 | 72–39,660 | 118,143 |
| [`mux`](../circuits/mux/) | Analog multiplexer | [4](dataset/scales/topologies.csv?plain=1#L5306-L5309) | 4–28 | 72–43,976 | 112,444 |
| [`comparator`](../circuits/comparator/) | Comparator | [4](dataset/scales/topologies.csv?plain=1#L5310-L5313) | 7–23 | 72–35,664 | 106,774 |
| [`delay`](../circuits/delay/) | Delay chain | [4](dataset/scales/topologies.csv?plain=1#L5314-L5317) | 4–24 | 72–28,264 | 84,574 |
| [`flash`](../circuits/flash/) | Flash ADC array | [12](dataset/scales/topologies.csv?plain=1#L5318-L5329) | 42–1,532 | 72–1,655 | 6,439 |
| [`rdac`](../circuits/rdac/) | Resistive DAC | [13](dataset/scales/topologies.csv?plain=1#L5330-L5342) | 24–1,120 | 72–1,686 | 6,686 |
| [`clockbank`](../circuits/clockbank/) | Clock bank | [32](dataset/scales/topologies.csv?plain=1#L5343-L5374) | 4–43 | 12–948 | 1,376 |
| [`currentstage`](../circuits/currentstage/) | Current stage | [13](dataset/scales/topologies.csv?plain=1#L5375-L5387) | 2–25 | 12–336 | 536 |
| [`lcstage`](../circuits/lcstage/) | LC stage | [272](dataset/scales/topologies.csv?plain=1#L5388-L5659) | 2–39 | 12–7,400 | 10,708 |
| [`samplebank`](../circuits/samplebank/) | Sampling bank | [1,343](dataset/scales/topologies.csv?plain=1#L5660-L7002) | 2–54 | 12–6,336 | 54,116 |
| [`slicer`](../circuits/slicer/) | Signal slicer | [40](dataset/scales/topologies.csv?plain=1#L7003-L7042) | 5–47 | 12–1,112 | 1,636 |
| [`tuning`](../circuits/tuning/) | Tuning circuit | [37](dataset/scales/topologies.csv?plain=1#L7043-L7079) | 2–32 | 12–856 | 1,344 |
| [`chargepump`](../circuits/chargepump/) | Charge pump | [2](dataset/scales/topologies.csv?plain=1#L7080-L7081) | 41–57 | 72–336 | 408 |
| [`currentdac`](../circuits/currentdac/) | Current DAC | [8](dataset/scales/topologies.csv?plain=1#L7082-L7089) | 145–1,233 | 72–128 | 664 |
| [`sensorhub`](../circuits/sensorhub/) | Sensor hub | [10](dataset/scales/topologies.csv?plain=1#L7090-L7099) | 116–1,124 | 72–170 | 994 |
| [`mixer`](../circuits/mixer/) | RF mixer | [6](dataset/scales/topologies.csv?plain=1#L7100-L7105) | 4–10 | 12–160 | 220 |
| [`receiver`](../circuits/receiver/) | RF receiver | [2](dataset/scales/topologies.csv?plain=1#L7106-L7107) | 16 | 160–428 | 588 |
| [`transmitter`](../circuits/transmitter/) | RF transmitter | [2](dataset/scales/topologies.csv?plain=1#L7108-L7109) | 18 | 160–424 | 584 |
| [`vco`](../circuits/vco/) | Voltage-controlled oscillator | [1](dataset/scales/topologies.csv?plain=1#L7110) | 6 | 160 | 160 |

### Additional bandgap references

The [new draw](../configs/spaces/references.json) adds **eight schematics on all seven processes**. Each cell has 512 distinct training geometries, giving 28,672 designs. The [sampler](../src/anakim/simulation/references.py) uses the eight original device sizes for each kit, the existing bias resistor and PTAT weight grids, and branch-to-bias size ratios between 0.5 and 2. The new circuits share the external 1:8 PNP pair, ideal supply-limited summer, output pole and load of [`dual_pnp`](../circuits/bandgap/dual_pnp/dut.sp).

| Schematic | Change in the circuit |
|---|---|
| [`degenerate_mirror`](../circuits/bandgap/degenerate_mirror/dut.sp) | Separate source resistors provide local feedback in all three PMOS branches. |
| [`complementary_bias`](../circuits/bandgap/complementary_bias/dut.sp) | A resistor-fed NMOS mirror sinks the PMOS bias current. |
| [`replica_bias`](../circuits/bandgap/replica_bias/dut.sp) | A third PNP adds an emitter-voltage-dependent bias path. |
| [`tracking_cascode`](../circuits/bandgap/tracking_cascode/dut.sp) | A tap on the programming resistor sets the cascode gate voltages. |
| [`local_supply`](../circuits/bandgap/local_supply/dut.sp) | An RC network isolates the mirror supply while the wells stay on the main rail. |
| [`emitter_bridge`](../circuits/bandgap/emitter_bridge/dut.sp) | A bridge resistor diverts current between the PNP emitters. |
| [`emitter_control`](../circuits/bandgap/emitter_control/dut.sp) | The large emitter controls an NMOS bias sink with source degeneration. |
| [`parallel_feed`](../circuits/bandgap/parallel_feed/dut.sp) | Two matched resistors feed both emitters alongside the mirror. |

Technology transfer adds 20,480 source designs on the five eligible kits. Topology transfer adds all 28,672 and keeps `shunt_trim` excluded everywhere. The test cells and support order stay fixed. These are pre-layout simulations with idealized elements.

**All 28,672 new reference designs passed the functional checks at all three points. Of those, 19,121 (66.69%) passed all twelve numerical limits.** The [per-cell results](performance/pretraining/references.csv) count a design once per metric if any required point misses the limit. They separate missing values from measurements outside the limits.

| Process | New designs | Complete | Full passes |
|---|---:|---:|---:|
| GF180MCU | 4,096 | 4,082 | 3,682 |
| SKY130 | 4,096 | 4,093 | 4,055 |
| IHP SG13G2 | 4,096 | 4,079 | 3,933 |
| ICsprout55 | 4,096 | 4,085 | 3,774 |
| FreePDK45 | 4,096 | 4,070 | 3,677 |
| ASAP7 | 4,096 | 4,091 | 0 |
| FreePDK3 | 4,096 | 4,090 | 0 |

All 8,192 new designs on the two lowest-voltage kits exceeded the maximum allowed `min_supply_v` of 0.822 VDD. On ASAP7 every design also missed the line regulation and both supply rejection limits. The [startup review](#quality-and-reference-checks) masked 79 disputed temperature coefficients. Three GF180MCU designs also lack a defined startup time. These failures remain in the data with their other measurements.

Including the previous circuits and the additional ICsprout55 sizings, the [whole bandgap category](performance/pretraining/processes.csv) has 111,709 full passes in 219,797 designs (50.82%). That includes 0 of 28,852 on ASAP7 and 323 of 28,852 on FreePDK3.

On the expanded data, both [frozen transfer fits](architecture.md#frozen-results) still passed 2 of 10 bandgap comparisons at 100 supports per cell. Only the supply-power prediction passed on each kit. No target-cluster designs entered topology pretraining and neither target process entered technology pretraining.

## Load a dataset in Python

Run from the repository root with pandas and `PYTHONPATH=src`. Omit filters for a whole category. Reuse a `Dataset` to verify a release once.

```python
from anakim.dataset import Dataset

ds = Dataset("phase5")
samples = ds.samples("samplebank", scale="medium", split="train", pdk="sky130")
measured = samples.target_mask["hold_error_v"]
print(samples.inputs.loc[measured].head())
print(samples.targets.loc[measured, "hold_error_v"].head())
print(samples.keys.design_id.nunique(), "designs")
```

### Design variables

- `inputs` combines topology, process, corner, temperature, supply and sizing. See `ds.manifest["variables"][category]` for units. `ds.load("graphs")[topology]` maps nets, devices, subcircuits and sizing fields. `models.json` records process revisions.
- Join `device_condition_id` in `conditions.json` to `condition_id` in `device_curves.csv`, then match model and drawn size. Keep multiplicity separate. The [process mappings](#process-technologies) use integer `NFIN` for ASAP7 and FreePDK3 and widths in nm for the other kits.

## Measured coverage

**93,219,436 of 95,349,234 eligible final values are measured.** The [audit](dataset/training-audit.csv) counts 93,231,700 of 95,361,498 including seven transmitter tank probes. Excluding their 12,264 readings leaves [591 final category–metric pairs](performance/pretraining/outputs.csv). The standalone VCO retains its frequency outputs.

- `targets` uses physical units. `target_mask` keeps measured zeros and valid readings from failed designs. NaN marks ineligible, undefined or disputed values. Count `gm_span_s`, `ref_span_v` and `tempco_ppm_c` once per design at 25 °C.
- Match the [output names](../src/anakim/dataset/performance.py) to the [testbenches](../circuits/) and [measurement code](../src/anakim/performance/). [Hierarchical systems](../src/anakim/design/modules.py) use ideal controls. Supply power excludes external generators. [RF measurements](../src/anakim/performance/radio.py) describe the specified loads and time windows only.

## Splits and holdouts

| Designs | Train | Validation | Test |
|---|---:|---:|---:|
| Phase 1 | 1,115,058 | 42,010 | 72,238 |
| Phase 5 | 1,014,278 | 23,594 | 43,006 |
| **Total** | **2,129,336** | **65,604** | **115,244** |

**Filtering on `split="train"` alone includes reserved supports.** Use [`split_roster`](../src/anakim/dataset/focus.py) with the study's `axis` to select cells, then [`training_cells`](../src/anakim/training/paired.py) to select frozen training rows. The [audit](performance/pretraining/audit.json) pins both manifests. Earlier releases serve only for replay.

| Population | Excluded from pretraining | Source cells | Train designs |
|---|---|---:|---:|
| [Cross-technology](performance/pretraining/technology.csv.gz) | All cells on ASAP7 and FreePDK3 | 7,857 | 1,667,168 |
| [Cross-topology](performance/pretraining/topology.csv.gz) | All four target clusters on every process | 8,291 | 2,047,112 |
| [Joint control](performance/pretraining/sources.csv.gz) | Both target kits and all four clusters | 7,837 | 1,612,168 |
| Deployment | Only the eight target cells | 8,311 | 2,102,112 |

Keep the joint control and deployment separate from the two tests. The loader's `joint_source=True` selects only the joint control.

### Cross-technology and cross-topology tests

**Both studies use the same eight Phase 1 cells.** Four topologies × two processes × five metrics give **40 comparisons per study** at each support budget. All four target topologies are `small` (5–11 transistors). Each study trains the [same model](architecture.md#one-prediction-per-metric) independently from scratch.

- **Cross-technology** (`axis="technology"`) tests a familiar topology on a new process. Each target topology contributes training designs on GF180MCU, SKY130, IHP SG13G2, ICsprout55 and FreePDK45. Neither target kit contributes any training designs.
- **Cross-topology** (`axis="topology"`) tests a new topology on a familiar process. All seven kits contribute training designs from [other topologies](performance/pretraining/variants.csv). The four target cluster IDs match the topology names below. Each contains one topology in these releases.

| Target kit | Category | Target topology | Support pool | Validation | Test |
|---|---|---|---:|---:|---:|
| ASAP7 | ota | `folded_cascode` | 3,328 | 256 | 512 |
| ASAP7 | opamp | `nested_miller` | 3,328 | 256 | 512 |
| ASAP7 | bandgap | `shunt_trim` | 3,628 | 156 | 312 |
| ASAP7 | ldo | `pmos_input` | 3,328 | 256 | 512 |
| FreePDK3 | ota | `folded_cascode` | 3,328 | 256 | 512 |
| FreePDK3 | opamp | `nested_miller` | 3,328 | 256 | 512 |
| FreePDK3 | bandgap | `shunt_trim` | 3,628 | 156 | 312 |
| FreePDK3 | ldo | `pmos_input` | 3,328 | 256 | 512 |
| **Both** | **4 categories** | **4 topologies** | **27,224** | **1,848** | **3,696** |

The [reserved design IDs](performance/pretraining/holdouts.csv.gz) include the support pool, validation and test partitions. Both studies take the first **0, 5, 10, 20, 50 or 100** ranked supports per cell in the [same order](performance/challenge/queries.json). At most 800 designs supply support labels across the eight cells.

The [five metrics per category](../src/anakim/dataset/focus.py) are visible on supports and scored on test designs. For cross-technology, the table counts training designs of the target topology across the five source kits. For cross-topology, it counts training designs of other topologies in that category on **each** target kit.

| Category | Five metrics | Cross-technology designs | Cross-topology designs per kit |
|---|---|---:|---:|
| ota | `gm_s`, `gain_db`, `gbw_hz`, `phase_margin_deg`, `supply_power_w` | 13,444 | 18,524 across 7 topologies |
| opamp | `step_gain`, `gain_db`, `gbw_hz`, `phase_margin_deg`, `supply_power_w` | 13,444 | 19,092 across 41 topologies |
| bandgap | `ref_v`, `tempco_ppm_c`, `line_regulation`, `psrr_1khz_db`, `supply_power_w` | 14,644 | 22,220 across 15 topologies |
| ldo | `load_regulation_v`, `line_regulation`, `dropout_v`, `psrr_1khz_db`, `supply_power_w` | 13,468 | 18,596 across 10 topologies |

## Design quality

**1,103,926 of 2,310,184 designs (47.79%) pass every applicable numerical limit and the original functional checks.** The [lowest category rate](performance/pretraining/full-performance.svg) rose from 13.59% for op-amps to 35.59% for OTAs. The expansion added 461,068 designs, including 426,500 full passes. No original designs were removed.

`ds.design_status(category)` counts a design once across all three points. Every [category](performance/pretraining/categories.csv) clears these minimums across the releases, the combined training partitions and each transfer study. Individual [category–process pairs](performance/pretraining/processes.csv) can fall below them. These checks never filter regression examples.

| Field | Minimum | Pass condition |
|---|---:|---|
| `full_pass` | 30% | Original functionality and all applicable [numerical limits](../configs/performance_limits.csv), with complete measurements |
| `original_working` | 45% | All original functional checks pass |
| `working` | 70% | Basic response under the [operating checks](../src/anakim/dataset/operation.py), relaxed for seven categories |

| Population | Designs | Lowest full pass rate | Lowest original function rate | Lowest basic operation rate |
|---|---:|---:|---:|---:|
| Entire release | 2,310,184 | 35.59% | 46.80% | 70.14% |
| All training partitions | 2,129,336 | 36.83% | 50.64% | 70.32% |
| Technology training | 1,667,168 | 43.76% | 55.31% | 70.13% |
| Topology training | 2,047,112 | 40.31% | 50.64% | 70.32% |

We raised each minimum by 20 percentage points. On the previous release, 25 categories fell short on basic operation, five on original functionality and seven on full performance. If every addition passed, the [minimum number of fresh designs](performance/pretraining/full-performance.csv) would have been 417,920 across the four populations. For a required percentage `p`, adding `x` passes to `n` designs with `s` passes must satisfy `100 × (s + x) ≥ p × (n + x)`. The [gate](../src/anakim/dataset/operation.py) tests integer counts before rounding.

The [new measurements](performance/pretraining/quality.csv) comprise 432,396 training designs in 52 existing ICsprout55 cells and 28,672 designs on the eight [additional bandgaps](#additional-bandgap-references). We chose promising regions from previous source training results, froze the [geometry draw](../configs/spaces/quality.json) before simulation and kept failures. Changing bias alone cannot create a new geometry. The [operation chart](performance/pretraining/operation.svg) shows all three rates before and after the draw. Targeted sampling raised ICsprout55's share of the data to 29.82% and prevents interpreting these rates as yield estimates.

- The original [limits](../scripts/propose_performance_limits.py) use the worst reading for each design, percentile bounds and engineering floors. The fixed reference includes only complete, functional joint training designs from before the ICsprout55 balancing campaign. Later additions never set their own thresholds.
- The [earlier additions](performance/pretraining/additions.csv) included [668 repair designs](performance/pretraining/functional.csv), [39,696 at intermediate widths](performance/pretraining/reliability.csv), [7,011 switch designs](performance/pretraining/switches.csv) and [201,797 across 23 categories](performance/pretraining/balance55.csv). ICsprout55 matched the earlier process median of 252,452 designs at that point.
- ICsprout55 uses the same 200–1,000 nm width bounds and 100 nm length. Its [technology LEF](https://github.com/openecos-projects/icsprout55-pdk/blob/c8af27462417697b366abfd0d438295e0a8517e6/prtech/techLEF/N551P6M.lef#L26-L30) specifies a 1 nm manufacturing grid. The 720 newly characterized widths exclude every previous 10 nm step. The [device audit](dataset/checks/quality-widths.csv) verified 21,600 measured drain currents and 43,200 multiplicity checks. The [sizing audit](performance/pretraining/ranges.csv) checks the [configured bounds](../configs/spaces/) and passive grids.

## Why four categories have so many variants

**The four categories contain 6,273 schematics, but 6,261 have only twelve SKY130 designs each.** Each of those contributes eight training, two validation and two test designs. Four other topologies appear on multiple processes. Eight more are training-only ICsprout55 circuits. These counts are unchanged by the new sampling.

The [importer](../src/anakim/design/benchmarks.py) assigns a category by the circuit's ports and the testbench it can drive. For example, 239 AnalogToBi entries originally labeled as bandgap references were adapted to the [rail-step bench](../circuits/biasref/shared/tb_tran.sp). Their measurements cannot establish bandgap temperature coefficients. The [wiring check](../src/anakim/dataset/quality.py) distinguishes all 6,273 schematics. Related cores can still share a source, a stimulus and a cluster.

| Category | Schematics | Origin of the large count | SKY130-only schematics with 12 designs | Designs in that subset | Basic passes | Full passes |
|---|---:|---|---:|---:|---:|---:|
| `biasref` | 378 | 343 AnalogToBi and 31 AnalogGym adaptations | 376 | 4,512 | 1,258 | 847 |
| `gainstage` | 4,100 | 3,235 OCB and 864 AnalogToBi adaptations, including 129 output-buffer variants | 4,099 | 49,188 | 39,949 | 36,539 |
| `passbank` | 452 | 450 AnalogToBi adaptations, including 394 LDOs measured under a load step | 450 | 5,400 | 1,069 | 502 |
| `samplebank` | 1,343 | 1,336 AnalogToBi adaptations, including 460 variants with clock drivers | 1,336 | 16,032 | 16 | 0 |

The [OCB register](source-responses.csv) groups 60,000 source circuits into 3,235 wiring patterns. Earlier imports covered 504. The [response importer](../src/anakim/design/source_audit.py) added the remaining 2,731. The [block importer](../src/anakim/design/blocks.py) adds drivers around selected cores. See [source counts](dataset/variants/sources.csv), [each schematic](dataset/variants/schematics.csv.gz) and the [operating check failures](dataset/variants/response.csv) on the [pre-expansion release](https://github.com/ShenShan123/Anakim/tree/996aa0ef7bc2a8211034ed4f77f3be4a4b44f407). The last table counts a design once per failed check. Failures can overlap.

Among the 16,032 sparse `samplebank` designs, 12,543 missed the first hold and 15,693 missed the second at one or more operating points. The [bench](../circuits/samplebank/shared/tb_tran.sp) asks the circuit to hold 0.25 and 0.75 VDD to within 0.10 VDD. Only five of these schematics ever passed both holds and the other operating checks at all three points. Six ICsprout55 training circuits supplied 15,209 full passes before the expansion. The measurement masks preserve usable readings even when the design fails.

### Transfer accuracy of the variants

**Keep the four categories and the full training set.** Thinning reduced technology validation passes and tied topology validation. The frozen test results also point in different directions. They do not establish that every extra schematic helps.

| Mean passes out of 40 at 100 supports | Full | Reduced |
|---|---:|---:|
| Technology validation | 14.67 | 13.67 |
| Topology validation | 10.00 | 10.00 |
| Technology test | 13.33 | 13.00 |
| Topology test | 10.33 | 11.00 |

The rule was to reduce only if **both validation means increased**. The [12 current fits](dataset/variants/current/fits.csv) paired the two populations across seeds 20261221, 20261222 and 20261223. The full fits for seed 20261221 reproduced all 960 published validation and test scores. Training took 3,069.7 summed GPU seconds and frozen scoring took 25.9 seconds, excluding input preparation. Each started from scratch with the same shared model and 48,000 updates. The [fixed sample](dataset/variants/current/sample.csv.gz) kept 5% rounded up within each category and transistor count, using the hash order for 20261221 across all fits. It retained 37 sparse bias references, 219 gain stages, 39 pass banks and 83 sampling banks. This removed 5,883 schematics and 47,064 training designs from the comparison arm only. Repeated tasks in the same stratum preserved category exposure, PVT, support and query counts, and order. The [quality checks](dataset/variants/current/quality.csv) passed. The older one-per-count strategy would have left just 84 basic passes out of 280 `gainstage` training designs at that seed.

Mean test median MAPE was 22.09% full versus 23.57% reduced for technology and 29.30% versus 33.62% for topology. [Paired scores](dataset/variants/current/paired.csv), [every comparison](dataset/variants/current/metrics.csv.gz), [all budgets](dataset/variants/current/effects.csv) and the [decision record](dataset/variants/current/audit.json) report frozen models separately. Three seeds and the same reused panel limit the inference. The current comparison tested joint thinning. The category-specific tests below used the previous release.

```sh
for axis in technology topology; do
    python3 scripts/audit_variant_impact.py --axis "$axis" --proportional --device cuda:0 --out runs/ports/fits
done
python3 scripts/report_variant_impact.py --proportional --fits runs/ports/fits --out runs/ports/impact
```

#### Historical category tests

**The previous release also showed mixed effects.** With 100 supports per cell on the previous release, the full set averaged 0.33 more technology passes and 1.00 fewer topology passes than the reduced set. In all 66 fits, only supply power passed for the held-out bandgap on either kit.

The [experiment](../scripts/audit_variant_impact.py) used the pre-expansion data so the new designs could not affect the comparison. None of the four categories appears among the eight evaluation cells. Each fit started from scratch with the same shared predictor, 48,000 updates, the original transfer exclusions and identical support and query IDs. The original seed reproduced [all 960 scores](https://github.com/ShenShan123/Anakim/blob/996aa0ef7bc2a8211034ed4f77f3be4a4b44f407/docs/performance/full_transfer/metrics.csv.gz) across both splits and six budgets.

- **Reduce variants.** We kept one twelve-design SKY130 schematic per category and transistor count. A hash of the seed and name selected the representative independently of performance. Each replacement preserved the process, operating point, five supports and three queries. All other tasks and their order stayed fixed. The combined reduction kept 115 of the 6,261 sparse schematics, removing 49,168 distinct training designs. Only 1.60% of the 1,152,000 tasks changed. Repeating the retained schematics held category exposure fixed. This measures the joint effect of extra wiring and distinct examples.
- **Omit categories.** We removed each entire category individually and all four together, including the larger training cells. Redrawing the usual schedule changed which tasks received the available updates.

The table reports **mean passes out of 40** at 100 supports across seeds 20261221, 20261222 and 20261223. A pass requires both MAPE ≤10% and R² ≥0.9 for a single circuit, process and metric. Each model made its own frozen predictions.

| Change to the full training population | Technology, reduce variants | Topology, reduce variants | Technology, omit category | Topology, omit category |
|---|---:|---:|---:|---:|
| No change | 12.67 | 10.33 | 12.67 | 10.33 |
| `biasref` | 12.67 | 11.00 | 12.67 | 10.00 |
| `gainstage` | 13.00 | 9.67 | 12.33 | 10.67 |
| `passbank` | 13.00 | 10.00 | 13.67 | 10.67 |
| `samplebank` | 13.33 | 10.67 | 12.33 | 10.67 |
| All four | 12.33 | 11.33 | 12.67 | 9.33 |

Omitting all four categories cost one topology pass on average. Technology pass counts stayed identical in each seed. Omitting `passbank` alone gained one technology pass in all three seeds, while mean median MAPE rose from 22.47% to 22.80%. Three seeds and one reused panel give limited evidence for pruning.

[Per-seed scores](dataset/variants/paired.csv) · [All budgets](dataset/variants/effects.csv) · [By target](dataset/variants/target-effects.csv) · [Every comparison](dataset/variants/metrics.csv.gz) · [Fit hashes and costs](dataset/variants/fits.csv) · [Input hashes](dataset/variants/audit.json). Differences in the reports are full minus reduced or omitted. The MAE ratio is the geometric mean of full divided by comparison MAE on pairs with both errors positive.

To reproduce the study, use the parent trainer and its original release checks. The current [reporter](../scripts/report_variant_impact.py) verifies the saved checkpoints, source IDs, and evaluation populations.

```sh
parent=$(mktemp -d)
git archive 996aa0e src scripts configs/performance_limits.csv docs/performance/challenge/queries.json \
    data/releases/phase1 data/releases/phase5 | tar -xf - -C "$parent"
cp scripts/audit_variant_impact.py "$parent/scripts/"
for axis in technology topology; do
    ANAKIM_WORKDIR="$parent" python3 "$parent/scripts/audit_variant_impact.py" --axis "$axis" \
        --device cuda:0 --out runs/variant-study
done
python3 scripts/report_variant_impact.py --parent "$parent/data/releases" \
    --fits runs/variant-study --out runs/variant-report
```

## Rights and attribution

**Eight Phase 1 `ampic_` adaptations require noncommercial use under [CC BY-NC 4.0](licenses/benchmarks/AMPICBench-CC-BY-NC-4.0.txt).** Credit Vishal Saxena, AMPIC Group, [AMPICBench v0.1.0](https://github.com/AMPICLab/AMPICBench/tree/4ba5fc7a9b082df144225672e33d58a8e162af96). We flattened bias networks and changed device models, sizing and stimuli. To exclude them, apply the same mask to inputs, targets, validity and keys in `opamp` and `biasref`.

```python
from anakim.dataset import Dataset

phase1 = Dataset("phase1")
restricted = {t for t, spec in phase1.imported.items() if spec.get("license") == "CC-BY-NC-4.0"}
assert len(restricted) == 8
rows = phase1.samples("opamp", split="train")
keep = ~rows.inputs.topology.isin(restricted)
x, y, mask, keys = (table.loc[keep] for table in (rows.inputs, rows.targets, rows.target_mask, rows.keys))
```

- [LOADBench](https://doi.org/10.5281/zenodo.21759759) by [M. Leibl et al.](https://doi.org/10.1145/3831599.3840321) uses [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). We adapted circuit definitions to local device models, sizing, loads and benches. HSPICE supplied the measurements. Analog Design Bench solutions and reference results stay outside training.
- Retain the [SKY130 notice](licenses/benchmarks/NOTICE), [Apache license](licenses/benchmarks/LICENSE), [component licenses](licenses/benchmarks/LICENSES/) and terms for [AnalogGym](licenses/benchmarks/AnalogGym-BSD-3-Clause.txt), [AnalogToBi](licenses/benchmarks/AnalogToBi-MIT.txt), [AICircuit](licenses/benchmarks/AICircuit-MIT.txt) and [SkyWater](licenses/benchmarks/SkyWater-HD-Apache-2.0.txt). SkyWater cells © 2020 The SkyWater PDK Authors. Ported cells tie wells to the rails and substitute process devices.
- The [ICsprout55 preview](../pdks/README.md#icsprout55-source-process) excludes commercial mass-production tapeouts. Keep process libraries local.

[Source registers](../scripts/audit_sources.py) cover [original circuits](circuit-sources.csv), [arrays](scale-sources.csv), [benchmarks](benchmark-circuits.csv), [SKY130](sky130-circuits.csv), [blocks](block-sources.csv), [responses including OCB](source-responses.csv) and [interfaces](source-interfaces.csv).

### Netlist references

The original netlist comments still cite these former pages. Use the topology ID to find the corresponding source record.

| Former path | Current section and records |
|---|---|
| `docs/benchmarks.md` | [Rights and attribution](#rights-and-attribution), [benchmark adaptations](benchmark-circuits.csv) and [SKY130 circuits](sky130-circuits.csv) |
| `docs/blocks.md` | [Rights and attribution](#rights-and-attribution) and [SKY130 block register](block-sources.csv) |
| `docs/git-circuits.md` | [Rights and attribution](#rights-and-attribution) and [pinned source revisions](../configs/git_sources.json) |
| `docs/modules.md` | [Design variables](#design-variables), [topology scales](#topology-scales) and [source credits](#rights-and-attribution) |
| `docs/source-audit.md` | [Rights and attribution](#rights-and-attribution), [response records](source-responses.csv) and [interface records](source-interfaces.csv) |

## Verification

```sh
python3 scripts/circuit_scale.py --topologies > runs/topologies.csv
cmp docs/dataset/scales/topologies.csv runs/topologies.csv
python3 scripts/datasets.py --jobs 8 --audit-training runs/training-audit.csv
cmp docs/dataset/training-audit.csv runs/training-audit.csv
python3 scripts/audit_design_ranges.py --out runs/design-ranges.csv
cmp docs/performance/pretraining/ranges.csv runs/design-ranges.csv
```

[`circuit_scale.py`](../scripts/circuit_scale.py) joins the released graphs to [Phase 1 cells](../data/releases/phase1/cells.csv) and [Phase 5 cells](../data/releases/phase5/cells.csv) with `--topologies`. It reports categories by default and totals by size with `--populations`. Rebuild the [training audit tables](performance/pretraining/) with [report_extension.py](../scripts/report_extension.py).

Use [`scripts/datasets.py`](../scripts/datasets.py) to add columns to each category. Freeze geometry groups before adaptive sampling and keep all operating points together. [Trace](../README.md#trace-a-result) `<category>_audit.csv.gz` through `attempts.csv` by run, batch, bench and row. `outcomes.csv` explains missing values.

Use the [pilot grid](../configs/pilot.json), [qualification](../scripts/qualify.py) and [analytic checks](../scripts/check_measures.py). Compare single runs and both sweep orders with logs, raw measurements and [independent waveforms](dataset/checks/). Check FineSim against HSPICE before accepting accelerated labels.

[Rechecking 400 support designs](dataset/checks/solver/precision.csv) found timestep sensitivity in op-amp steps and near-zero ASAP7 bandgap references. Keep signed values and leave rechecks outside training. [The 42 previously disputed temperature coefficients](dataset/checks/repair-disputed.csv) remain masked. For buck converters prefer `steady_v` and `steady_ripple_v` over the original timestep-sensitive readings.

### Quality and reference checks

All 18 [analytic fixture checks](../scripts/check_measures.py) passed. Each new cell had a nominal pilot with three standalone runs and both sweep directions on each bench. At all three points the production sweeps ran in both directions. We replayed the raw measurements and logs and independently reconstructed [85 waveform readings in the original 52 cells](dataset/checks/quality-waveforms.csv) and [one per additional bandgap cell](dataset/checks/reference-waveforms.csv).

The [startup check](../scripts/check_startup.py) remeasured all 28,672 new bandgap designs at twelve temperatures from −40 to 125 °C on the nominal process model. It compares minimum, maximum and temperature-averaged voltage with the DC sweep. A discrepancy larger than both 1 µV and 0.1% masks the temperature coefficient alone. The [review table](../data/releases/phase1/temperature_checks.csv) preserves DC values, startup readings, links and dispute flags. The simulations never substitute ramp values for DC labels.

On ASAP7, the `complementary_bias` temperature sweep changed matrix ordering after the fifth design at −40 °C. A second trial with `pivot=1` reported a rebuild before the first row. We repeated that startup check with `nopiv` and verified the single run, forward and reverse sweeps without a rebuild. [All 6,144 voltages matched](dataset/checks/reference-ramp-order.csv) both earlier batches at printed precision. This option affects the independent check alone.

The quality grid required 4,135 pairs of forward and reverse sweeps. Of those, 120 pairs needed a retry after license checkout timed out. The [release manifest](../data/releases/phase1/manifest.json) records the failed launch and its replacement under `extension.campaigns["configs/spaces/quality.json"].interrupted`. The [publisher](../src/anakim/dataset/extension.py) verified identical decks and ordered design IDs. Only completed measurements enter the release. The [bandgap grid](../configs/spaces/references.json) required another 1,064 pairs.

The [Phase 1 attempt log](../data/releases/phase1/attempts.csv) records ten additional checks of `stacked_input` rows 883–885 on ICsprout55 at FF/−40 °C. A matrix rebuild required [isolated reruns](../src/anakim/simulation/performance.py) for AC and noise. These checks add no designs.

The two campaigns used 207.57 summed simulator hours for the 10,408 accepted production runs and 6.84 hours for 2,850 pilot runs. Separate checks took 7.08 hours for device qualification and characterization, 2.11 hours for accepted temperature startups and 0.32 hours for waveforms. Times include license checkout, overlap across workers and exclude rejected trials. The 120 production checkout timeouts consumed another 4.29 hours.

To collect again, start with the [parent release files](https://github.com/ShenShan123/Anakim/tree/996aa0ef7bc2a8211034ed4f77f3be4a4b44f407/data/releases), current code and local PDKs in a separate workspace. The following commands assume fresh run IDs. The collection commands support `--reuse` for prior completed batches. The original quality collection used `--run-id quality30-complete --reuse quality30-grid` after the checkout timeouts.

```sh
python3 scripts/qualify.py --run-id quality30-kit --pdk icsprout55 --corners FF TT SS --spice-only
python3 scripts/characterize_icsprout55.py --fine --qualification quality30-kit --run-id quality30-widths
python3 scripts/characterize_icsprout55.py --fine --qualification quality30-kit --run-id quality30-parallel \
    --parallel quality30-widths --summary runs/quality-widths.csv
for flag in quality references; do
    case "$flag" in
        quality) run=quality30 ;;
        references) run=reference8 ;;
    esac
    python3 scripts/collect_benchmarks.py "--$flag" --run-id "$run-pilot" --pilot
    python3 scripts/check_extension_waves.py "--$flag" --pilot "$run-pilot" --run-id "$run-waves"
    python3 scripts/collect_benchmarks.py "--$flag" --run-id "$run-grid"
done
python3 scripts/check_startup.py --references --run-id reference8-ramps
python3 scripts/datasets.py --jobs 8 --audit-training runs/training-audit.csv \
    --quality quality30-grid quality30-pilot quality30-waves quality30-widths quality30-parallel \
    --references reference8-grid reference8-pilot reference8-waves reference8-ramps
```
