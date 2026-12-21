# Dataset guide

## Read the complete collections

Phase 1 uses five compressed class tables per release. Append matching tables in v2, v3 and v4. Phase 5 v4 includes all earlier system measurements. Read its ten compressed category CSVs once, without appending v1, v2 or v3. Each observation joins by `design_id` and `condition_id`. Look up `run_id` and `batch_id` together in that release’s `attempts.csv` before using `row_id`. The same batch name can occur in different runs. Keep conditions and graph catalogs keyed by ID to avoid doubling rows shared across releases.

This example checks one Phase 1 class and one Phase 5 category from the repository root.

```python
from collections import Counter
import csv
import gzip
import json
from pathlib import Path

releases = Path("data/releases")
ota: Counter[str] = Counter()
for version in ("phase1-v2", "phase1-v3", "phase1-v4"):
    with gzip.open(releases / version / "ota.csv.gz", "rt", newline="") as stream:
        ota.update(row["design_id"] for row in csv.DictReader(stream))
assert len(ota) == 6 * 6 * 4096 and set(ota.values()) == {3}

systems = releases / "phase5-v4"
with gzip.open(systems / "sampler.csv.gz", "rt", newline="") as stream:
    held = Counter(r["design_id"] for r in csv.DictReader(stream) if r["topology"] == "tg_hold")
assert len(held) == 6 * 4096 and set(held.values()) == {3}

with gzip.open(systems / "sampler_designs.jsonl.gz", "rt") as stream:
    records = (json.loads(line) for line in stream)
    test = [d for d in records if d["design_id"] in held and d["split"] == "test"]
assert len(test) == 6 * 512
```

For Phase 1, each `splits.csv.gz` covers only that release's measurements. The [v3 candidate files](../data/releases/phase1-v3/) record the earlier selection decision. Rows with `selected=1` have results in v3 and those with `selected=0` have results in [v4](../data/releases/phase1-v4/). New OTA widths are per device. Apply the row multiplicities when grouping by effective size. Keep all rows from a design in its frozen partition.

For Phase 5, each `<category>_designs.jsonl.gz` contains one JSON object per design, including the split, parameters, units, seed and hierarchical instance bindings. Join to `<category>.csv.gz` by `design_id`. Look up the blocks and expanded nets in [graphs.json](../data/releases/phase5-v4/graphs.json). Join observations to [conditions.json](../data/releases/phase5-v4/conditions.json) by `condition_id` and use `device_condition_id` to select a device curve. The [system guide](collections.md#phase-5-interface-circuits) explains the probes and idealizations.

Four training observations have [corrected measurements](../data/releases/phase5-v4/corrections.csv). Use the released values in their category tables. The correction register links each original row to the comparison and accepted bench revisions. They share the same physical PVT and device characterization. There are 540 original condition IDs, four diagnostic IDs and four replacement IDs. Only 544 appear in the category tables. Group by design and device condition when counting PVT coverage. Each design has three observations.

The [v3 candidate tables](../data/releases/phase5-v3/) preserve the selection history. `selected=1` identifies v3 designs and `selected=0` identifies the 714,240 measured for v4. The [grid configuration](../configs/spaces/phase5-v3.json) and [original units](../configs/spaces/phase5.json) define the passive and gain columns. Read the width unit and fixed length from [models.json](../data/releases/phase5-v4/models.json) by `pdk`. Each MOS in a graph shares that design's `width` before applying the instance multiplicity. Exclude IDs, selection flags, sampling fields, splits and execution metadata from predictor features.

## Phase 1 schematic pilot

The [phase1-v1 release](../data/releases/phase1-v1/) contains HSPICE measurements for five circuits on six MOS process families. Each class table has 1,536 designs and 4,608 observations. There are three observations per design. Characterization points, repeated sweeps and independent checks are counted separately. The data describe schematic simulations with ideal elements and specified loads. They do not establish manufactured performance.

See the [per-process audit](phase1-v1-audit.csv) and [numerical sensitivity checks](expansion.md#sensitivity-to-solver-settings). The expanded dataset retains these rows and split assignments. In the original buck graph the clamp control lists omit the second argument to `v(sw,vss)` and `v(sw,vdd)`. The definitions and terminals retain the connections. The expanded graph lists both sensed nets.

## Read a row

Each observation is keyed by `design_id` and `condition_id`. For example, this code selects nominal OTA training rows using the standard library from the repository root.

```python
import csv
from pathlib import Path

release = Path("data/releases/phase1-v1")
with (release / "ota.csv").open(newline="") as stream:
    nominal = [
        row for row in csv.DictReader(stream)
        if row["split"] == "train"
        and row["corner"] == "TT"
        and float(row["temperature_c"]) == 25
    ]
assert len(nominal) == 1248
```

Use the [split assignments](../data/releases/phase1-v1/splits.csv) for within-topology regression. A design and all its conditions have one assignment. Each topology–process cell has 208 training, 16 validation and 32 test designs. For joint transfer, additionally remove the target process family and the target topology cluster independently from pretraining. Select disjoint support and query designs. Keep query measurements, labels, sampling stages, identifiers and execution metadata out of predictor features.

| File | Join and interpretation |
|---|---|
| [graphs.json](../data/releases/phase1-v1/graphs.json) | Select the circuit class. MOS terminals use drain, gate, source and body. Each instance names its sizing column and model polarity. Other devices retain the original definitions. |
| [models.json](../data/releases/phase1-v1/models.json) | Select `pdk`. Map the polarity to the process model name. Use its prefix and the graph's instance number to identify the transistor in the DUT. |
| [conditions.json](../data/releases/phase1-v1/conditions.json) | Select `condition_id` for the actual PVT, bench revision and settings. `device_condition_id` identifies the corresponding independent characterization. |
| [device_curves.csv](../data/releases/phase1-v1/device_curves.csv) | Join `device_condition_id` to `condition_id`, then select the model and size. Each curve has five gate biases at half-supply drain bias, zero body bias and the stated gate length. `id_a` is oriented for positive on-current on both polarities. |
| [attempts.csv](../data/releases/phase1-v1/attempts.csv) | Match `run_id` and `batch_id`. The row number in the class table is local to that batch. Attempts include the server build, elapsed seconds, warning count and hashes of the deck, row map and output. |
| [manifest.json](../data/releases/phase1-v1/manifest.json) | Counts, sampling inputs, source hashes and release checksums. Use the [verification command](../README.md#use-the-dataset) after checkout. |

Widths use nm for planar MOS and integer fin counts for ASAP7 and FreePDK3. A multiplier in a graph repeats a device of that size. The lookup curve is for one device. The `core` pool contains real technologies and `expansion` contains predictive technologies. All supplies are nominal. SKY130, GF180MCU, IHP SG13G2, FreePDK45 and ASAP7 use TT/25 °C, SS/125 °C and FF/−40 °C. FreePDK3 provides only typical models, so its three temperatures all use TT. Except for FreePDK3, the corner and temperature effects are confounded.

## Bench definitions

The common `idd_a` column measures current drawn from the main supply. `supply_power_w` is that current times the applied VDD. Ideal stimuli, bias sources and behavioral blocks are excluded. Voltage columns ending in `_v` are in volts. The following functional checks are provisional. `status` concerns execution, `functionality` concerns the operating point and `specification` remains `not_run`. Retain valid metrics for nonfunctional observations. An empty derived field means undefined. Zero is a measured value.

| Table | Inputs and measurements | Functional check |
|---|---|---|
| [ota.csv](../data/releases/phase1-v1/ota.csv) | Five-transistor OTA. `inp`, `mir` and `tail` select the input, mirror and tail sizes. `vb` is the bias fraction of VDD. `gm_s` is a centered difference across ±1 mV at a half-supply output clamp, in siemens. | Signed transconductance ≥1 µS. |
| [opamp.csv](../data/releases/phase1-v1/opamp.csv) | Miller voltage follower with a 0.5 pF load. `drive` and `sink` size stage two. `ccpf` is compensation in pF. Step 0.60 to 0.70 VDD at 100 ns. `step_gain` uses mean outputs over 50–95 ns and 500–600 ns. | Both tracking errors ≤0.05 VDD, gain 0.7–1.3 and late peak-to-peak span ≤0.02 VDD. |
| [bandgap.csv](../data/releases/phase1-v1/bandgap.csv) | Hybrid reference. `biasw` and `branch` size a MOS current mirror. `rbk` is bias resistance in kΩ. A common **generic external** 1:8 PNP pair feeds an ideal supply-limited summer with output 0.40 × (VBE₁ + `kptat` × ΔVBE). Measure the reference at 0.8–1 µs. | Mean above 0.1 V and below 0.95 VDD, ΔVBE >10 mV and late span ≤1 mV. This tests startup and settling only. |
| [ldo.csv](../data/releases/phase1-v1/ldo.csv) | PMOS pass device with differential feedback and ideal reference. `drive` sizes the pass device and `ccpf` is the gate capacitor in pF. Add 100 kΩ in parallel with 200 kΩ and 5 pF at 1 µs. `load_regulation_v` is before minus after. `droop_v` is before minus the minimum during 1–1.8 µs. | Both mean outputs within 0.05 VDD of 0.70 VDD, with span ≤0.03 VDD in the final 200 ns. |
| [buck.csv](../data/releases/phase1-v1/buck.csv) | Closed-loop 10 MHz synchronous buck. `highw` and `loww` size the power pair. `luh`, `cpf` and `gainfb` set inductance in µH, capacitance in pF and feedback gain. PWM, gate drivers and rail clamps are behavioral. `cy1_v` through `cy5_v` are consecutive cycle means over 2–2.5 µs. | Each mean within 0.075 VDD of 0.50 VDD, ripple ≤0.20 VDD, switch span ≥0.60 VDD and positive input power. |

Buck `load_power_w` is RMS output voltage squared divided by 2 kΩ. `power_ratio` divides it by mean supply power when positive. Use `power_ratio_valid` to mask undefined values. Stored energy and ideal gate drivers affect this finite-window ratio. It is unsuitable as a standalone converter efficiency specification. The supply clamps limit switching excursions but provide no reliability qualification.

## Reproduction and limits

The [repository instructions](../README.md#reproduce-the-five-class-pilot) reproduce the measurements from pinned inputs. The Git release omits installed model libraries, generated model adaptations, executable caches, license logs and host-specific simulator output. Use the [simulator notes](simulation-sources.md) when comparing a different build. The nominal FineSim comparison covers the earlier four-process OTA qualification only. All published labels use HSPICE.
