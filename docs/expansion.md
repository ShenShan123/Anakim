# Phase 1 expansion

The [phase1-v2 release](../data/releases/phase1-v2/manifest.json) contains 300,000 designs and 900,000 measurements across 20 schematics and six processes. The [section 1.7](plan.md#17-pilot-size-and-criteria-for-scaling-up) total includes the [pilot](dataset.md) once. All measurements use HSPICE, the six pilot model revisions, nominal supply and the same three supported corner–temperature combinations per process.

**Numerical accuracy is provisional.** The rows reproduce at the specified solver settings. Smaller internal time steps changed 132 of 576 sampled buck labels and 56 of 1,728 other transient labels. Use the [sensitivity results](#sensitivity-to-solver-settings) when interpreting predictions.

Download the [OTA](../data/releases/phase1-v2/ota.csv.gz), [op-amp](../data/releases/phase1-v2/opamp.csv.gz), [bandgap](../data/releases/phase1-v2/bandgap.csv.gz), [LDO](../data/releases/phase1-v2/ldo.csv.gz) or [buck](../data/releases/phase1-v2/buck.csv.gz) table. See the [coverage and failure counts](../data/releases/phase1-v2/coverage.csv), [splits](../data/releases/phase1-v2/splits.csv.gz), [attempts](../data/releases/phase1-v2/attempts.csv) and [sampling configuration](../configs/spaces/expansion.json).

The [completed 30-topology grid](collections.md#phase-1-candidates) adds two disjoint supplements. Keep these v2 rows once and combine them with the v3 and v4 measurement tables. The [data guide](dataset.md#read-the-complete-collections) shows how to load them.

## Audit before scaling

The [pilot audit](phase1-v1-audit.csv) gives results for every class and process. Each row counts designs by split, all three observations per design by functionality, nominal training balance, failed and warning-bearing attempts, simulator job seconds and individual failed tests. One observation can fail several tests. Job seconds include reversals, independent checks and license waits. They exclude device characterization and RC checks.

The raw audit rebuilt the six-process OTA export and the five-class release from the recorded inputs. It reproduced all 23,040 observations, 1,440 device points, 96 independent circuit checks, 7,680 split assignments and all release file checksums. It verified row identities, model bindings, units, measurement windows in the rendered benches, reversed row order, raw values, derived targets and functionality. It found no duplicate geometry groups, missing observations, split overlap or incorrect masks.

The older four-process OTA export also reproduced its 3,072 observations and stays outside the counts. Matching those keys against the six-process release gave identical splits and labels. At recorded precision 1,694 transconductances and 1,100 supply currents differed between runs, all within the DC tolerances. The 90 separate OTA qualification observations across four local runs also matched their raw reference and replay files. These include repeated fixtures.

All 8,973 nonfunctional pilot rows retain their measurements. They include 440 negative signed OTA transconductances and 48 op-amp outputs that went beyond a rail by more than 1% of VDD in the final measurement window. The report flags such excursions separately from the functional tests. The one failed bandgap observation was above the upper reference limit at ASAP7 SS/125 °C. One buck input power was nonpositive and its ratio is masked. Of the defined ratios, 413 exceeded one, including 220 on functional rows. The [windowed power and solver limitations](simulation-sources.md#six-process-hspice-collection) apply throughout.

### Sensitivity to solver settings

All 19 [targeted pilot cases](phase1-v1-sensitivity.csv) matched when simulated independently at the original settings. The diagnostic runs changed only solver options. The most negative OTA case in each affected process matched at `RELTOL=1e-5`, `ABSTOL=1e-13` and `VNTOL=1e-7`. For transients, the maximum internal time step was limited to 0.2 ns for the op-amp, 0.5 ns for the bandgap, 1 ns for the LDO and 0.1 ns for the buck. A second run used those limits with Gear integration.

Both variations kept the failed bandgap result within tolerance. At least one signal exceeded the replay tolerance in each of the six largest op-amp rail excursions by process, six largest normalized LDO spans by process and three selected buck cases. Both smaller-step runs changed two buck labels. FreePDK45 FF/−40 °C row 178 changed from functional to nonfunctional. ASAP7 TT/25 °C row 212 changed in the opposite direction. ASAP7 row 118 stayed nonfunctional but input power became positive. These deliberately selected extremes cannot estimate the frequency of changes. Treat the transient labels as dependent on the recorded solver settings. The comparison files are diagnostic only.

A separate [training sample](phase1-v2-sensitivity.csv) selected the eight lowest hashed design IDs among the additions in each topology–process cell, without reading outcomes. Each design used all three conditions. The comparison applied the tighter DC tolerances or smaller maximum timestep above in eight-row sweeps. Batch composition also changed. A row is outside tolerance if any raw signal exceeds the [replay limits](plan.md#14-accelerate-simulation-without-changing-the-benchmark) or the label changes.

| Class | Compared | Outside tolerance | Changed functionality |
|---|---:|---:|---:|
| OTA | 576 | 0 | 0 |
| Op-amp | 576 | 266 | 15 |
| Hybrid bandgap | 576 | 50 | 2 |
| LDO | 576 | 494 | 39 |
| Buck | 576 | 576 | 132 |
| Total | 2,880 | 1,386 | 188 |

These are sample counts. They do not establish an error rate for the full dataset or convergence at the smaller timestep. Before using the transient tables for physical accuracy claims, qualify a timestep by comparing successively smaller steps, then collect a separately versioned set of labels.

## Topology and sizing choices

The expansion uses three original variants per class. Each uses the pilot class bench with the corresponding subcircuit name. The OTA bench also passes three multiplicities. The audit compares per-net terminal roles, external connections, controlled-source inputs and device types while ignoring internal names. The 20 graphs have distinct signatures. These are closely related schematic variants within each class. For a conservative joint-transfer test, hold out the entire related class and independently exclude the target process family.

| Class and pilot | Added circuits | What changes |
|---|---|---|
| OTA · `ota_5t` | [Source degeneration](../circuits/ota/source_degenerated/dut.sp), [diode loads](../circuits/ota/diode_load/dut.sp), [symmetric mirror](../circuits/ota/symmetric_mirror/dut.sp) | Matched source resistors, independently loaded branches, or two PMOS mirrors and an NMOS output mirror. |
| Op-amp · `miller_2stage` | [Nulling resistor](../circuits/opamp/nulling_resistor/dut.sp), [shunt compensation](../circuits/opamp/shunt_compensated/dut.sp), [split sources](../circuits/opamp/split_source/dut.sp) | Series RC compensation, first-stage shunt capacitance, or local input-pair degeneration. |
| Hybrid bandgap · `dual_pnp` | [Emitter ballast](../circuits/bandgap/emitter_ballast/dut.sp), [shunt trim](../circuits/bandgap/shunt_trim/dut.sp), [output low-pass](../circuits/bandgap/lowpass_reference/dut.sp) | Emitter series resistors, a small-emitter current shunt, or two output poles. All use the same external PNP model and ideal summer. |
| LDO · `pmos_feedback` | [Miller pass](../circuits/ldo/miller_pass/dut.sp), [lead feedback](../circuits/ldo/lead_feedback/dut.sp), [buffered pass](../circuits/ldo/buffered_pass/dut.sp) | Gate-to-output compensation, a feedback bypass capacitor, or a gate buffer with ideal gain and finite output resistance. |
| Buck · `synchronous_pwm` | [Current feedback](../circuits/buck/current_feedback/dut.sp), [two-section filter](../circuits/buck/two_section/dut.sp), [snubber](../circuits/buck/snubber_pwm/dut.sp) | Inductor-current feedback via the series sense resistor, a damped LC post-filter, or an RC branch on the switch node. |

**OTA.** Eight sizes give only 512 triples before excluding fixtures. Each of the three sizing groups now also accepts 2, 3, 4, 5, 6 or 8 parallel copies of its largest characterized device. This supplies 14 effective sizes and 2,744 possible triples with at least 10% separation between adjacent effective sizes. No new single-device widths, fin counts or lengths are required. At each of the 18 process conditions, independent sweeps checked both polarities at all seven multiplicities including unity and five gate biases. All 1,260 currents matched the scaled single-device curves within the DC current tolerance. This checks schematic multiplication only.

The `inp`, `mir` and `tail` columns give the size of one device for lookup. Multiply by `minp`, `mmir` and `mtail`, respectively, for grouping. Original rows have unity multipliers. The expansion excludes the qualification geometries and all previously used triples within each topology and process. It draws scrambled Sobol points with approximately 50% broad bias, 10% full range, 25% on either side of the pilot threshold and 15% within ±0.03 VDD of that threshold. The thresholds come from the original 106 nominal training labels per process. Applying them to related OTAs is a sampling heuristic.

**Transient classes.** The original four topologies continue their exact Sobol sequences. Each new topology uses its own deterministic seed. The new bandgap variants keep the original gain settings and add 24, 32, 44, 60, 82, 110, 150 and 200 for the ideal PTAT weight. This deliberately probes saturation after the pilot yielded 1,248 functional nominal training rows out of 1,248. It does not establish a practical gain range for a physical summer. Other transient bounds and all functionality thresholds are unchanged.

## Splits and files

All pilot designs, assignments and measurements stay fixed. Each original topology–process cell adds 2,244 training designs. Each new cell freezes 312 test and 156 validation designs before 2,032 training designs. The combined budget is 256,440 training, 14,520 validation and 29,040 test designs. This preserves the original holdouts, so aggregate evaluation weights the new circuits more heavily. Report per-cell performance and distinguish the expanded evaluation set from the original pilot benchmark.

The class tables and splits use gzip-compressed CSV. Open them with `gzip.open(path, "rt", newline="")`. Use `topology` to select the graph in `graphs.json`. For an OTA, resolve the graph's multiplicity field against the row. For other classes it is a fixed integer. The [pilot data guide](dataset.md#bench-definitions) describes the other columns, targets and validity masks. Use `device_condition_id` to join curves. Original OTA rows and new OTA rows share physical conditions but have different testbench revisions. Match execution evidence by run, batch and row. The attempts table distinguishes circuit simulations, RC checks, device curves and multiplicity checks.

### Order-dependent measurements

Five FreePDK45 op-amp batches had disagreements on reversal. The 60 affected observations comprised 50 Miller, one nulling-resistor and nine shunt-compensated results. They retained the same functionality, but one or more raw signals exceeded tolerance. The logs show HSPICE rebuilding its matrix with pivoting at different positions in the forward and reversed sweeps. This is a possible source of differences on oscillating waveforms. The cause remains unconfirmed.

The recovery procedure keeps the original control design, isolates the disputed rows with that control and repeats the smaller sweep in both directions. Every disputed row also receives an independent run. Acceptance requires agreement across all three new results and with at least one original measurement. The attempt field `superseded_row_ids` marks excluded rows on both original attempts. Count each recovered observation once via the class table. All other original, agreeing observations stay in place. Simulation status records whether the engine completed, even if the measurement failed the replay check.

## Reproduction

The recorded collection used `expand-01` with up to 44 concurrent single-thread jobs. The diagnostic runs were `expansion-sensitivity-01` for the pilot and `expand-01-check` for the expansion. Start with the [pilot workspace](../README.md#reproduce-the-five-class-pilot) and the named source runs in its manifest. The portable audit needs only Python. Raw audits also require the original workspace and the pinned Python dependencies. New simulations require all six pinned models and the local HSPICE license environment.

```sh
python3 scripts/audit_phase1.py --release phase1-v1 --portable
python3 scripts/audit_phase1.py --release phase1-v1
python3 scripts/expand_phase1.py --run-id expansion-replay --jobs 4
python3 scripts/release_expansion.py --run-id expansion-replay --release expanded-replay
python3 scripts/audit_phase1.py --release expanded-replay --portable
python3 scripts/check_sensitivity.py --run-id pilot-sensitivity --jobs 4
python3 scripts/check_sensitivity.py --run-id expansion-sensitivity --expansion expansion-replay --jobs 4
```

Use a fresh run ID. If the collector reports an order disagreement, inspect the indicated raw rows and logs. For the transient discrepancies above, rerun the collection command with `--resume` to isolate the disputed rows. It checks the frozen files and reuses completed batch files. The exporter verifies the original pilot and the additions before publishing a complete directory. Run the audit command without `--portable` to rebuild the release from raw evidence and compare it to the export.
