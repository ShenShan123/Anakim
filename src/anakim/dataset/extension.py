"""Replay and publish both process and topology additions as one dataset update."""

from collections import defaultdict
import csv
from hashlib import sha256
import json
import shutil

import numpy as np
import pandas as pd

from anakim.dataset.array_ports import readings_hash
from anakim.dataset.benchmarks import COLUMNS, append_rows, replay_run
from anakim.dataset.files import check_files, read
from anakim.dataset.operation import MINIMUM
from anakim.dataset.ota import condition, key
from anakim.dataset.outcomes import annotate
from anakim.dataset.performance import TARGETS
from anakim.dataset.phases import Dataset, IDENTITY, PHASES
from anakim.dataset.scale import append
from anakim.dataset.specifications import LIMITS
from anakim.dataset.trainability import check_curves, check_domains, check_probes
from anakim.dataset.updates import derive, finish, order_hash, physical, write_table
from anakim.design.git_circuits import graph_for_git
from anakim.pdk.catalog import digest, verify_simulation_pins
from anakim.performance import radio
from anakim.performance.arrays import SPAN, transfer
from anakim.performance.benchmarks import METRICS, response
from anakim.performance.interfaces import metrics
from anakim.simulation import analog_extension, balance55, functional, icsprout55, quality, references, reliability
from anakim.simulation.benchmarks import STRICT_SWITCHES, inputs, tests
from anakim.simulation.git_circuits import primary
from anakim.simulation.performance import NOMINAL, analysis_for, disputed, floor, windowed_slew
from anakim.simulation.qualification import write_json

KIT = icsprout55.KIT
PARENTS = {
    "phase1": "1e65082802597ce0b23414973c883a8ea59a62c33f160de8e55bfa26158ce350",
    "phase5": "caf7e6c110b3af6d07ed5427cb7937b424769c41a9019359f6289cb05df9e91e",
}
FUNCTIONAL_PARENTS = {
    "phase1": "e1396ecec6a3035ee3abcc4713d98471be8e0a3f50319b011609c92311546bbd",
    "phase5": "98b6efc085462b32c7d27a5543830aa7840f4c393614a957f6f203b994a9077f",
}
RELIABILITY_PARENTS = {
    "phase1": "10c74607af6c6810904e6f716d98f247ef5cc529c856950a3c44e3e6e07f9c11",
    "phase5": "6cdb6220fc53821736561bf88dbe78c9a800c656fff0560ffed32a076556cb4c",
}
SWITCH_PARENTS = {
    "phase1": "72519199da4e86ff97346c2e86ff41d7b5929e3fcc4d5336551d026ffbc02bf8",
    "phase5": "2a9b4f71ce858f934694489a358aa7fa0743172ef3f71b065a2be12176c2f66b",
}
BALANCE_PARENTS = {
    "phase1": "3e3dbd336c9b8f371fcd8c7d4c012baf470a5aba2df7abfc08f0de9799b88a19",
    "phase5": "06938c45fa38f58a9a9196e2113fa140b6435e91e2f4f593dd560f43d6396b5a",
}
QUALITY_PARENTS = {
    "phase1": "6f5870226ca0d02211e57d32b88d1970ad3ef3df365375feccb276772c1df815",
    "phase5": "1394ae40ce16e76a0be99fb5ca11393aef1b06c232266683b7859c6002622eb1",
}
CAMPAIGNS = {m.SPACE: m for m in (icsprout55, analog_extension)}
SPLITS = ("train", "validation", "test")
HASHES = ("deck_sha256", "rows_sha256", "listing_sha256", "raw_sha256")
DC_STATS = ["ref_min", "ref_max", "ref_mean"]
DC_LINKS = ["dc_run_id", "dc_batch_id", "dc_row_id"]
TEMPERATURE_CHECKS = "temperature_checks.csv"


def compare_singles(folder, trials):
    """Match every nominal pilot singleton to the reconciled production reading."""
    reference = {}
    for row in trials[trials.rows.eq(1)].itertuples():
        path = folder / row.run_id / row.batch_id
        with (path / "rows.csv").open() as stream:
            mapping, = csv.DictReader(stream)
        results = {int(k): r for k, r in read(path / "attempt.json")["results"].items()}
        if row.bench == "opamp_step":
            results = windowed_slew(path, results)
        identity = row.condition_id, mapping["design_id"], row.bench
        if identity in reference or row.condition_id != mapping["condition_id"]:
            raise ValueError(f"duplicate or inconsistent standalone measurement {path}")
        reference[identity] = results[int(mapping["row_id"])]

    def compare(rows, measurements):
        for i, row in rows[rows.split.eq("train")].head(3).iterrows():
            by_test = {}
            for test, raw in measurements.items():
                identity = row.condition_id, row.design_id, test
                single = by_test[test] = reference.pop(identity)
                grid = raw.loc[i].dropna().to_dict()
                bad = disputed(single, grid, {field: floor(field, test) for field in single.keys() | grid.keys()})
                if bad:
                    raise ValueError(f"pilot/grid mismatch {row.topology}/{row.pdk} {identity}: {sorted(bad)}")
            # Even agreement within the numerical tolerances must preserve the functional label.
            kind = next(iter(measurements)).split("_")[0]
            base = primary(kind)
            pair = pd.DataFrame([by_test[base], measurements[base].loc[i].to_dict()])
            if kind in radio.METRICS:
                labels = radio.functioning(kind, pair, row.vdd_v)
            elif kind in METRICS:
                labels = response(kind, pair, row.vdd_v).functionality
            elif kind in SPAN:
                labels = transfer(kind, pair, row.vdd_v).functionality
            elif kind == "ota":
                labels = (pair.i_hi - pair.i_lo) / .002 >= 1e-6
            else:
                labels = [metrics(kind, r, row.vdd_v)["functionality"] for r in pair.to_dict("records")]
            if len(set(labels)) != 1:
                raise ValueError(f"changed pilot functionality for {row.design_id}")

    return reference, compare


def replay_campaign(repo, work, space, grid, pilot, *, jobs=1):
    _, _, trials, _, _, checked = replay_run(repo, work, pilot, True, space, jobs=jobs)
    remaining, compare = compare_singles(work / "runs/hspice", trials)
    parts, points, attempts, fixes, graphs, record = replay_run(
        repo, work, grid, False, space, check_nominal=compare, jobs=jobs)
    if remaining or any(record[k] != checked[k] for k in ("inputs", "models", "candidates")):
        raise ValueError(f"pilot and grid disagree in {space}")
    versions = set(attempts.version) | set(trials.version)
    if versions != {"W-2024.09-SP1 linux64"}:
        raise ValueError(f"unexpected HSPICE build for {space}: {versions}")
    campaign = dict(run=grid, pilot=pilot, reuse=record["reuse"], pilot_reuse=checked["reuse"],
                    models=record["models"], candidates=key(record["candidates"]), version=versions.pop(),
                    settings=record.get("settings", {}))
    return campaign, record["inputs"], graphs, points, parts, attempts, trials, fixes


def temperature_checks(rows, table, *, published, topologies=("current_sum",)):
    """Recompute the temperature coefficient and isolate only contradictory nominal measurements."""
    nominal = rows[rows.topology.isin(topologies) & rows.temperature_c.eq(25)]
    batches = nominal.topology.reset_index(drop=True) + "-" + table.pdk + "-TT-ramps-batch"
    ids = [*COLUMNS, "pdk"]
    if (nominal.empty or nominal.duplicated(COLUMNS).any() or not table[ids].equals(nominal[ids].reset_index(drop=True))
            or not table.ramp_batch.eq(batches).all()
            or not table.row_id.eq(table.groupby(["ramp_run", "ramp_batch"]).cumcount() + 1).all()
            or table.ramp_run.isna().any() or table.duplicated(["ramp_run", "ramp_batch", "row_id"]).any()
            or not table.version.eq("W-2024.09-SP1 linux64").all()
            or any(not table[h].str.fullmatch("[0-9a-f]{64}", na=False).all() for h in (*HASHES, "all_orders_sha256"))):
        raise ValueError("incomplete or misaligned temperature review")
    disputed = analog_extension.disputed_temperature(table)
    if not np.array_equal(disputed, table.disputed):
        raise ValueError("temperature dispute flags disagree with the voltage samples")
    # Rebuild the original result from DC, never substitute the ramp response for a label.
    dc = physical("bandgap_temp", table, nominal.vdd_v.reset_index(drop=True), table).tempco_ppm_c
    expected = dc.mask(disputed) if published else dc
    if not np.array_equal(expected, nominal.tempco_ppm_c, equal_nan=True):
        raise ValueError("temperature coefficient disagrees with the reviewed DC measurements")
    if not published:
        if any(not np.array_equal(table[c], nominal[c]) for c in DC_STATS + DC_LINKS):
            raise ValueError("changed original temperature probes or run identifiers")
        mask = nominal.index[disputed]
        rows.loc[mask, "tempco_ppm_c"] = np.nan
        rows.loc[mask, "tempco_ppm_c_reason"] = "solver_disagreement"
    reason = rows.tempco_ppm_c_reason.eq("solver_disagreement")
    if not np.array_equal(rows.index[reason], nominal.index[disputed]):
        raise ValueError("temperature masks require direct solver disagreement")
    runs = table.ramp_run.unique().tolist()
    return dict(run=runs[0] if len(runs) == 1 else runs, temperatures=list(analog_extension.TEMPERATURES), designs=len(table),
                disputed=int(disputed.sum()), masked=int((disputed & dc.notna()).sum()),
                by_pdk=table.groupby("pdk").disputed.sum().astype(int).to_dict())


def append_category(ds, folder, kind, parts, review=None):
    """Append gzip members, preserving all prior row values, links and order."""
    rows = derive(kind, pd.concat(parts, ignore_index=True))
    rows = rows.assign(status="completed", specification="not_run", stage="extension")
    if kind == "bandgap" and review is not None:
        reviewed = rows.loc[rows.dc_run_id.notna(), "topology"].unique()
        summary = temperature_checks(rows, review, published=False, topologies=reviewed)
        path = folder / TEMPERATURE_CHECKS
        if path.exists():
            previous = ds.manifest["extension"]["temperature_review"]
            runs = previous["run"] if isinstance(previous["run"], list) else [previous["run"]]
            if previous["sha256"] != digest(path) or summary["run"] in runs:
                raise ValueError("changed or repeated startup review")
            append(path, review)
            summary["run"] = [*runs, summary["run"]]
            for field in ("designs", "disputed", "masked"):
                summary[field] += previous[field]
            for kit, count in previous["by_pdk"].items():
                summary["by_pdk"][kit] += count
        else:
            review.to_csv(path, index=False)
        ds.manifest["extension"]["temperature_review"] = dict(summary, sha256=digest(path))
        rows = rows.drop(columns=DC_STATS + DC_LINKS)
    if kind in METRICS:
        rows = rows.join(response(kind, rows, rows.vdd_v))
        if kind in radio.MASKS:
            audit = pd.DataFrame(index=rows.index)
            annotate(kind, rows, audit, {})
            rows = rows.join(audit)
    check_domains(kind, rows)
    check_probes(kind, rows)
    variables = ds.variables(kind)
    targets = rows[[*IDENTITY, *variables, *TARGETS[kind], "functionality"]]
    audit = rows.drop(columns=[c for c in targets if c not in COLUMNS])
    if kind in SPAN:
        audit = audit.rename(columns={"batch_id": "batch"}).drop(columns="batch_warning_count")
    columns = pd.read_csv(ds.file(kind, audit=True), nrows=0).columns
    if "family_group_id" not in columns:
        # Single-topology families use the unique group ID directly.
        audit = audit.drop(columns="family_group_id")
    if set(audit) - set(columns):
        raise ValueError(f"unregistered {kind} audit fields: {sorted(set(audit) - set(columns))}")
    append_rows(audit.reindex(columns=columns), folder / ds.file(kind, audit=True).name)
    prior = ds.table(kind, [*COLUMNS, *variables])
    if "quality_parent" in ds.manifest["extension"] and kind in ("ota", "opamp", "ldo"):
        # Preserve the prior bytes and keep each compressed file below the repository limit.
        part = folder / f"{kind}_part2.csv.gz"
        write_table(targets, part)
        ds.manifest.setdefault("table_parts", {})[kind] = [part.name]
        ds.manifest["sha256"][part.name] = digest(part)
    else:
        append_rows(targets, folder / ds.file(kind).name)
    ds.manifest["rows_sha256"][kind] = order_hash(pd.concat([prior, targets[prior.columns]]), variables)
    return targets


def update_cells(cells, kind, rows, history, fixes, models, added, *, train_only=False):
    """Include the new training geometries and account for each attempted sweep once."""
    recovered = set(fixes.design_id)
    for (top, pdk), part in rows.groupby(["topology", "pdk"]):
        pair = top, pdk
        split = part.drop_duplicates("design_id").split.value_counts()
        counts = {s: int(split.get(s, 0)) for s in SPLITS}
        if train_only and (counts["validation"] or counts["test"] or counts["train"] * 3 != len(part)):
            raise ValueError("training additions cannot change an evaluation partition")
        if pair in cells.index:
            if counts["validation"] or counts["test"] or (not train_only and (
                    pdk == KIT or cells.at[pair, "train"] + counts["train"] != 132)):
                raise ValueError(f"changed existing holdout or training budget at {pair}")
        else:
            cells.loc[pair, ["category", "pool"]] = [kind, models[pdk]["pool"]]
        totals = added.setdefault(f"{top}/{pdk}", dict.fromkeys(SPLITS, 0))
        for name in SPLITS:
            totals[name] += counts[name]
        attempts = history[history.condition_id.isin(part.condition_id)]
        ok = part.functionality.eq("functional")
        counts.update(functional=ok.sum(), nonfunctional=(~ok).sum(),
                      nominal_train_functional=(ok & part.split.eq("train") & part.temperature_c.eq(25)).sum(),
                      failed_attempts=attempts.status.ne("completed").sum(),
                      warning_attempts=attempts.warnings.gt(0).sum(), warnings=attempts.warnings.sum(),
                      recovered_rows=part.design_id.isin(recovered).sum(),
                      job_seconds=round(attempts.elapsed_s.sum(), 3))
        if kind == "ota":
            counts["negative_gm"] = part.gm_s.lt(0).sum()
        for name in counts.keys() & set(cells):
            old = cells.at[pair, name]
            cells.at[pair, name] = (0 if pd.isna(old) else old) + counts[name]
        if "failures" in cells:
            failures = int(cells.at[pair, "nonfunctional"])
            cells.at[pair, "failures"] = f"response={failures}" if failures else ""


def publish(repo, work, process, analog, staged, jobs):
    """Verify both runs before staging. scripts/datasets.py owns the atomic install."""
    releases = work / "data/releases"
    if {p: digest(releases / p / "manifest.json") for p in PHASES} != PARENTS:
        raise ValueError("expected the pinned pre-extension releases")
    campaigns, sources, graphs, points, parts = {}, {}, {}, {}, defaultdict(list)
    attempts, pilots, corrections = [], [], []
    for module, ids in ((icsprout55, process), (analog_extension, analog)):
        info, inputs_, topologies, conditions, rows, events, trials, fixes = replay_campaign(
            repo, work, module.SPACE, *ids)
        campaigns[module.SPACE] = info
        for destination, updates in ((sources, inputs_), (graphs, topologies), (points, conditions)):
            if any(destination.get(k, v) != v for k, v in updates.items()):
                raise ValueError("inconsistent circuit sources between extension campaigns")
            destination.update(updates)
        for kind, blocks in rows.items():
            parts[kind].extend(blocks)
        attempts.append(events)
        pilots.append(trials)
        corrections.append(fixes)
    history, trials, fixes = [pd.concat(group, ignore_index=True) for group in (attempts, pilots, corrections)]
    nominal = pd.concat([r for r in parts["bandgap"] if "dc_row_id" in r], ignore_index=True)
    review, pins = analog_extension.temperature_review(repo, work, nominal)
    review = review.join(nominal[DC_LINKS])
    for path, pin in pins.items():
        if sources.setdefault(path, pin) != pin:
            raise ValueError(f"conflicting temperature review source: {path}")
    device = work / "data/pdk/ics55-qualification"
    proof = work / "runs/experiments/ics55-qualification/manifest.json"
    check_files(work, read(proof))
    catalog = read(device / "models.json")
    curves = pd.read_csv(device / "device_curves.csv", float_precision="round_trip")
    check_curves(curves, catalog, read(device / "conditions.json"))
    if set(catalog) != {KIT} or len(curves) != 240 or set(parts) != TARGETS.keys():
        raise ValueError("incomplete new device or category coverage")
    for phase in PHASES:
        ds, folder = Dataset(phase, releases), staged / phase
        shutil.copytree(ds.folder, folder)
        manifest = ds.manifest
        old = {f.name: [f.stat().st_size, manifest["sha256"][f.name]] for kind in ds.categories
               for f in (ds.file(kind), ds.file(kind, audit=True))}
        info = manifest["extension"] = dict(parent=PARENTS[phase], campaigns=campaigns, prior_tables=old,
                                            characterization=digest(proof), new_topologies=[], added={}, ports={})
        models = {**ds.load("models"), **catalog}
        write_json(folder / "models.json", models)
        append(folder / "device_curves.csv", curves)
        stage_rows(ds, folder, jobs, sources, graphs, points, parts, history, trials, fixes, models, review)


def register_addition(ds, parts, space, campaign, parent_key, parents):
    """Pin the previous compressed bytes for every affected table, including its audit probes."""
    info = ds.manifest["extension"]
    old = {f.name: [f.stat().st_size, ds.manifest["sha256"][f.name]]
           for kind in parts if kind in ds.categories for f in (ds.file(kind), ds.file(kind, audit=True))}
    info[parent_key] = dict(manifest=parents[ds.phase], tables=old)
    info["campaigns"][space] = campaign


def publish_functional(repo, work, grid, pilot, startup, staged, jobs):
    """Append only fully replayed training designs. Keep all old target and probe bytes."""
    from anakim.simulation.startup import ramps

    releases = work / "data/releases"
    if {p: digest(releases / p / "manifest.json") for p in PHASES} != FUNCTIONAL_PARENTS:
        raise ValueError("expected the pinned seven-process releases")
    campaign, sources, graphs, points, parts, history, trials, fixes = replay_campaign(
        repo, work, functional.SPACE, grid, pilot)
    nominal = pd.concat([r for r in parts["bandgap"] if "dc_row_id" in r], ignore_index=True)
    levels = ramps(repo, work, startup, jobs, True)
    keys = [*COLUMNS, "pdk"]
    review = nominal[[*keys, *DC_STATS, *DC_LINKS]].merge(levels, on=keys, validate="one_to_one")
    if len(review) != len(nominal) or len(review) != len(levels):
        raise ValueError("incomplete bandgap startup evidence")
    review["disputed"] = analog_extension.disputed_temperature(review)
    for phase in PHASES:
        ds, folder = Dataset(phase, releases), staged / phase
        shutil.copytree(ds.folder, folder)
        register_addition(ds, parts, functional.SPACE, dict(campaign, startup=startup),
                          "functional_parent", FUNCTIONAL_PARENTS)
        stage_rows(ds, folder, jobs, sources, graphs, points, parts, history, trials, fixes,
                   ds.load("models"), review, train_only=True)


def publish_reliability(repo, work, grid, pilot, widths, parallel, staged, jobs):
    """Replay the additional source-only designs and their independent transistor curves."""
    releases = work / "data/releases"
    if {p: digest(releases / p / "manifest.json") for p in PHASES} != RELIABILITY_PARENTS:
        raise ValueError("expected the audited seven-process circuit repairs")
    campaign, sources, graphs, points, parts, history, trials, fixes = replay_campaign(
        repo, work, reliability.SPACE, grid, pilot)
    proofs = {}
    for run, count in ((widths, 2190), (parallel, 4380)):
        path = work / "runs/experiments" / run / "manifest.json"
        record = read(path)
        check_files(work, record)
        if (record["run_id"] != run or record["samples"] != count
                or not proofs.items() <= record["sha256"].items()):
            raise ValueError("incomplete device characterization")
        proofs[str(path.relative_to(work))] = digest(path)
    device = work / "data/pdk" / widths
    curves = pd.read_csv(device / "device_curves.csv", float_precision="round_trip")
    if len(curves) != 2190 or not curves.pdk.eq(KIT).all():
        raise ValueError("unmatched gate sweeps and parallel checks")
    for phase in PHASES:
        ds, folder = Dataset(phase, releases), staged / phase
        models = ds.load("models")
        if read(device / "models.json") != {KIT: models[KIT]}:
            raise ValueError("different device revision")
        shutil.copytree(ds.folder, folder)
        register_addition(ds, parts, reliability.SPACE, dict(campaign, characterization=proofs),
                          "reliability_parent", RELIABILITY_PARENTS)
        ds.manifest["design_checks"] = dict(runs=[grid, *campaign["reuse"]], temperatures_c=[-40, 25, 125],
                                            rule="all three operating points", minimum_fraction=.5)
        append(folder / "device_curves.csv", curves)
        path = "src/anakim/dataset/operation.py"
        sources[path] = digest(repo / path)
        stage_rows(ds, folder, jobs, sources, graphs, points, parts, history, trials, fixes,
                   models, None, train_only=True)


def interrupted_sweeps(work, campaign, history):
    """Keep the identity of interrupted launches. Only complete, separately replayed retries count."""
    results = []
    folder = work / "runs/hspice"
    for run in campaign["reuse"]:
        for deck in sorted((folder / run).glob("*/deck.sp")):
            path = deck.parent
            details = {}
            if (path / "attempt.json").exists():
                # A license timeout produces a listing and a failed attempt, but no measurement.
                listing = path / "result.lis"
                if (any((path / f"result.{suffix}").exists() for suffix in ("mt0", "ms0", "ma0"))
                        or not listing.exists() or b"Unable to checkout (hspice)" not in listing.read_bytes()):
                    continue
                attempt = read(path / "attempt.json")
                if attempt["status"] != "failed" or attempt["deck_sha256"] != digest(deck):
                    raise ValueError(f"invalid checkout failure in {path.name}")
                details = dict(reason="license_checkout", listing_sha256=digest(listing),
                               elapsed_s=attempt["elapsed_s"])
            retry = history[history.batch_id.eq(path.name) & history.status.eq("completed")]
            if len(retry) != 1 or retry.deck_sha256.item() != digest(deck) or retry.run_id.item() == run:
                raise ValueError(f"no exact replacement for interrupted {run}/{path.name}")
            replacement = folder / retry.run_id.item() / path.name / "rows.csv"
            mapping = path / "rows.csv"
            with mapping.open() as first, replacement.open() as second:
                for old, new in zip(csv.DictReader(first), csv.DictReader(second), strict=True):
                    if old["run_id"] != run or dict(old, run_id=retry.run_id.item()) != new:
                        raise ValueError(f"changed row mapping after interruption in {path.name}")
            results.append(dict(run=run, batch=path.name, rows_sha256=digest(mapping),
                                replacement=retry.run_id.item(), deck_sha256=digest(deck), **details))
    return results


def publish_55_training(repo, work, grid, pilot, staged, jobs, *, space):
    """Replay a frozen training draw on characterized ICsprout55 widths."""
    releases = work / "data/releases"
    parents, label = {STRICT_SWITCHES: (SWITCH_PARENTS, "switch_parent"),
                      balance55.SPACE: (BALANCE_PARENTS, "balance_parent")}[space]
    if {p: digest(releases / p / "manifest.json") for p in PHASES} != parents:
        raise ValueError("expected the audited parent releases")
    campaign, sources, graphs, points, parts, history, trials, fixes = replay_campaign(
        repo, work, space, grid, pilot)
    config = read(repo / space)
    if (set(parts) != {s["category"] for s in config["circuits"].values()}
            or set(campaign["models"]) != {KIT} or set(graphs) != config["circuits"].keys()):
        raise ValueError("unexpected training categories or process")
    if space == balance55.SPACE:
        campaign["interrupted"] = interrupted_sweeps(work, campaign, history)
    for phase in PHASES:
        ds, folder = Dataset(phase, releases), staged / phase
        existing = ds.load("graphs")
        for top, graph in graphs.items():
            if graph["class"] not in ds.categories:
                continue
            if config["circuits"][top].get("new"):
                if top in existing or space != balance55.SPACE:
                    raise ValueError("unexpected new training topology")
            elif existing.get(top) != graph:
                raise ValueError("changed training topology")
        if space == STRICT_SWITCHES and phase == "phase5":
            cells = pd.read_csv(ds.folder / "cells.csv")
            if cells.loc[cells.pdk.eq(KIT), "topology"].isin(graphs).any():
                raise ValueError("expected existing topologies in new ICsprout55 cells")
        shutil.copytree(ds.folder, folder)
        register_addition(ds, parts, space, campaign, label, parents)
        checks = ds.manifest["design_checks"]
        checks["runs"].extend([grid, *campaign["reuse"]])
        checks["minimum_original_fraction"] = .25
        if space == balance55.SPACE:
            checks.update(minimum_full_fraction=.1, constraints=LIMITS)
            for name in (LIMITS, "src/anakim/dataset/specifications.py", "configs/spaces/balance55_batches.json"):
                sources[name] = digest(repo / name)
        path = "src/anakim/dataset/operation.py"
        ds.manifest["benches"][path] = digest(repo / path)
        stage_rows(ds, folder, jobs, sources, graphs, points, parts, history, trials, fixes,
                   ds.load("models"), None, train_only=True)


def update_quality_checks(checks, campaigns):
    """Bind the category gates to both training additions, leaving the observation rules unchanged."""
    for space in (quality.SPACE, references.SPACE):
        batch = campaigns[space]
        checks["runs"].extend([batch["run"], *batch["reuse"]])
    checks.update(minimum_fraction=MINIMUM["working"] / 100,
                  minimum_original_fraction=MINIMUM["original_working"] / 100,
                  minimum_full_fraction=MINIMUM["full_pass"] / 100)


def check_waveforms(work, run, pilot, parts):
    """Require the trace of the first nominal geometry from every source cell."""
    path = work / "runs/hspice" / run / "waveforms.csv"
    traces = pd.read_csv(path, float_precision="round_trip")
    keys = ["topology", "pdk", *COLUMNS]
    expected = {tuple(block.iloc[0][keys]) for blocks in parts.values() for block in blocks
                if block.temperature_c.iloc[0] == 25}
    if (set(traces[keys].itertuples(index=False, name=None)) != expected
            or traces.duplicated([*keys, "metric"]).any() or traces.samples.le(0).any()
            or not traces.pilot_run.isin([pilot["pilot"], *pilot["pilot_reuse"]]).all()
            or not np.isclose(traces.measured, traces.reconstructed, rtol=1e-3, atol=1e-6).all()):
        raise ValueError("incomplete or inconsistent primary waveforms")
    for row in traces.drop_duplicates(keys).itertuples():
        folder = path.parent / f"{row.topology}-{row.pdk}"
        raw = "result.ms0" if row.category == "ota" else "result.mt0"
        if row.listing_sha256 != digest(folder / "result.lis") or row.raw_sha256 != digest(folder / raw):
            raise ValueError("waveform evidence has changed")
    return dict(run=run, cells=len(expected), readings=len(traces), sha256=digest(path))


def publish_quality(repo, work, measured, variants, staged, jobs):
    """Stage the denser source grid and the new seven-process references together."""
    releases = work / "data/releases"
    if {p: digest(releases / p / "manifest.json") for p in PHASES} != QUALITY_PARENTS:
        raise ValueError("expected the pinned post-balance releases")
    from anakim.simulation.startup import ramps

    grid, pilot, waves, widths, parallel = measured
    ref_grid, ref_pilot, ref_waves, startup = variants
    proofs = {}
    for run, factor in ((widths, 30), (parallel, 60)):
        path = work / "runs/experiments" / run / "manifest.json"
        proof = read(path)
        check_files(work, proof)
        if (proof["run_id"] != run or proof["samples"] != factor * len(quality.NEW_WIDTHS)
                or not proofs.items() <= proof["sha256"].items()):
            raise ValueError("missing width or multiplicity checks")
        proofs[str(path.relative_to(work))] = digest(path)
    device = work / "data/pdk" / widths
    curves = pd.read_csv(device / "device_curves.csv", float_precision="round_trip")
    if not curves.pdk.eq(KIT).all() or set(curves["size"]) != set(quality.NEW_WIDTHS):
        raise ValueError("unexpected intermediate device grid")

    campaigns, sources, graphs, points, parts = {}, {}, {}, {}, defaultdict(list)
    events, trials, fixes = [], [], []
    for space, collection, qualification, wave in ((quality.SPACE, grid, pilot, waves),
                                                    (references.SPACE, ref_grid, ref_pilot, ref_waves)):
        info, inputs_, circuits, pvts, blocks, history, checks, corrections = replay_campaign(
            repo, work, space, collection, qualification, jobs=jobs)
        config = read(repo / space)
        if (set(circuits) != config["circuits"].keys() or graphs.keys() & circuits.keys()
                or set(info["models"]) != set(config["pdks"])):
            raise ValueError("unexpected source coverage")
        info["waveforms"] = check_waveforms(work, wave, info, blocks)
        info["interrupted"] = interrupted_sweeps(work, info, history)
        campaigns[space] = info
        for name, pin in inputs_.items():
            if sources.setdefault(name, pin) != pin:
                raise ValueError(f"conflicting source for {name}")
        graphs.update(circuits)
        points.update(pvts)
        for kind, rows in blocks.items():
            parts[kind].extend(rows)
        events.append(history)
        trials.append(checks)
        fixes.append(corrections)
    campaigns[quality.SPACE]["characterization"] = proofs
    campaigns[references.SPACE]["startup"] = startup
    new_refs = read(repo / references.SPACE)["circuits"]
    levels = ramps(repo, work, startup, jobs, True, space=references.SPACE)
    nominal = pd.concat([r for r in parts["bandgap"] if "dc_row_id" in r], ignore_index=True)
    keys = [*COLUMNS, "pdk"]
    review = nominal[[*keys, *DC_STATS, *DC_LINKS]].merge(levels, on=keys, validate="one_to_one")
    if len(review) != len(nominal) or len(levels) != len(review) or set(nominal.topology) != set(new_refs):
        raise ValueError("incomplete reference startup review")
    review["disputed"] = analog_extension.disputed_temperature(review)
    history, pilots, corrections = [pd.concat(group, ignore_index=True) for group in (events, trials, fixes)]
    for phase in PHASES:
        ds, folder = Dataset(phase, releases), staged / phase
        existing, models = ds.load("graphs"), ds.load("models")
        if read(device / "models.json") != {KIT: models[KIT]} or ds.manifest["benches"][LIMITS] != digest(repo / LIMITS):
            raise ValueError("process revision or numerical constraints changed")
        for top, graph in graphs.items():
            if graph["class"] not in ds.categories:
                continue
            if top in new_refs:
                if top in existing or graph["class"] != "bandgap":
                    raise ValueError("bandgap variant must be new")
            elif existing.get(top) != graph:
                raise ValueError("changed source schematic")
        shutil.copytree(ds.folder, folder)
        register_addition(ds, parts, quality.SPACE, campaigns[quality.SPACE], "quality_parent", QUALITY_PARENTS)
        ds.manifest["extension"]["campaigns"][references.SPACE] = campaigns[references.SPACE]
        update_quality_checks(ds.manifest["design_checks"], campaigns)
        path = "src/anakim/dataset/operation.py"
        ds.manifest["benches"][path] = digest(repo / path)
        append(folder / "device_curves.csv", curves)
        stage_rows(ds, folder, jobs, sources, graphs, points, parts, history, pilots, corrections,
                   models, review, train_only=True)


def stage_rows(ds, folder, jobs, sources, graphs, points, parts, history, trials, fixes, models, review,
               *, train_only=False):
    """Merge one campaign into the same category files, cell counts and run registers."""
    manifest = ds.manifest
    info = manifest["extension"]
    for path, pin in sources.items():
        if manifest["benches"].setdefault(path, pin) != pin:
            raise ValueError(f"conflicting circuit source: {path}")
    existing = ds.load("graphs")
    for name, graph in graphs.items():
        kind = graph["class"]
        if kind not in ds.categories:
            continue
        if name not in existing:
            if not train_only and name != "current_sum":
                raise ValueError(f"unexpected new topology {name}")
            info["new_topologies"].append(name)
            manifest["topologies"][kind].append(name)
        if existing.setdefault(name, graph) != graph:
            raise ValueError(f"changed graph bindings {name}")
    write_json(folder / "graphs.json", existing)
    conditions = ds.load("conditions")
    for cid, point in points.items():
        if point["topology"] in existing and conditions.setdefault(cid, point) != point:
            raise ValueError(f"changed condition {cid}")
    (folder / "conditions.json").write_text(json.dumps(conditions, indent=1) + "\n")
    pilot = trials[trials.topology.isin(existing)]
    if train_only:
        append(folder / "extension_pilot.csv", pilot)
    else:
        pilot.to_csv(folder / "extension_pilot.csv", index=False)
    append(folder / "attempts.csv", history[history.topology.isin(existing)])
    append(folder / "corrections.csv", fixes[fixes.topology.isin(existing)])
    cells = pd.read_csv(ds.folder / "cells.csv", float_precision="round_trip")
    indexed = cells.set_index(["topology", "pdk"], verify_integrity=True)
    for kind in ds.categories:
        if kind not in parts:
            continue
        targets = append_category(ds, folder, kind, parts[kind], review)
        update_cells(indexed, kind, targets, history, fixes, models, info["added"], train_only=train_only)
        if kind in SPAN:
            info["ports"].update({cid: readings_hash(part) for cid, part in targets.groupby("condition_id")})
    indexed.reset_index()[cells.columns].astype(cells.dtypes).to_csv(folder / "cells.csv", index=False)
    finish(folder, manifest, jobs)


def campaign_tables(manifest, label):
    """Bound each table by the next campaign that actually appended to that category."""
    info = manifest["extension"]
    order = ["functional_parent", "reliability_parent", "switch_parent", "balance_parent", "quality_parent"]
    stop = {}
    for later in order[order.index(label) + 1:]:
        for name, pin in info.get(later, {}).get("tables", {}).items():
            stop.setdefault(name, pin)
    return info[label]["tables"], stop


def appended_rows(path, prior, *, until=None, extra=()):
    """Check the original compressed bytes and read only the appended gzip member."""
    size, expected = prior[path.name]
    columns = pd.read_csv(path, nrows=0).columns
    with path.open("rb") as stream:
        if sha256(stream.read(size)).hexdigest() != expected:
            raise ValueError(f"original rows changed in {path.name}")
        if until and path.name in until:
            from io import BytesIO
            stream = BytesIO(stream.read(until[path.name][0] - size))
        part = pd.read_csv(stream, compression="gzip", names=columns, float_precision="round_trip", low_memory=False)
    if not extra or until and path.name in until:
        return part
    frames = [pd.read_csv(p, float_precision="round_trip", low_memory=False) for p in extra]
    if any(not f.columns.equals(columns) for f in frames):
        raise ValueError(f"changed appended columns for {path}")
    return pd.concat(([part] if len(part) else []) + frames, ignore_index=True)


def verify_sweeps(events, expected, *, pilot):
    """Require one complete set of contiguous forward and reverse batches per bench and PVT."""
    if (events[["condition_id", "run_id", "batch_id", "bench"]].isna().any().any()
            or events.duplicated(["run_id", "batch_id"]).any() or not events.engine.eq("hspice").all()
            or not events.analysis.eq(events.bench.map(analysis_for)).all()
            or not events["class"].eq(events.bench.str.split("_").str[0]).all()
            or not events.status.isin(["completed"] if pilot else ["completed", "rejected"]).all()
            or any(not events[h].str.fullmatch("[0-9a-f]{64}", na=False).all() for h in HASHES)):
        raise ValueError("invalid extension simulation evidence")
    groups = events.groupby(["condition_id", "bench"])
    if set(groups.groups) != set(expected):
        raise ValueError("incomplete or unexpected extension bench coverage")
    for identity, group in groups:
        point, count, campaign = expected[identity]
        runs = [campaign["pilot"], *campaign["pilot_reuse"]] if pilot else [campaign["run"], *campaign["reuse"]]
        prefix = "-".join(str(point[k]) for k in ("topology", "pdk", "corner", "temperature_c")) + "-"
        if (not group.run_id.isin(runs).all() or not group.version.eq(campaign["version"]).all()
                or not group.topology.eq(point["topology"]).all() or not group.batch_id.str.startswith(prefix).all()):
            raise ValueError(f"unmatched extension run, version or batch for {identity}")
        if pilot:
            tags = {"single-1": 1, "single-2": 1, "single-3": 1, "batch": 3, "reverse": 3}
            if len(group) != 5 or any(len(group[group.batch_id.str.endswith("-" + tag) & group.rows.eq(n)]) != 1
                                      for tag, n in tags.items()):
                raise ValueError(f"incomplete extension pilot for {identity}")
            continue
        good = group[group.status.eq("completed") & ~group.batch_id.str.contains("-(?:finer|isolated)-")]
        batches = good.set_index("batch_id", verify_integrity=True).rows.to_dict()
        forward = {tag.removesuffix("-batch"): n for tag, n in batches.items() if tag.endswith("-batch")}
        if (len(batches) != 2 * len(forward) or sum(forward.values()) != count
                or any(n < 1 or batches.get(tag + "-reverse") != n for tag, n in forward.items())):
            raise ValueError(f"missing reverse or incomplete coverage for {identity}")
        offset = 0
        for start, n in sorted((int(tag[len(prefix):].split("-")[0]), n) for tag, n in forward.items()):
            if start != offset:
                raise ValueError(f"gap or duplicate extension batch in {identity}")
            offset += n


def verify_links(part, jobs, name, prefix=""):
    """Match the stored measurement to the exact design position in its sweep."""
    batch = "port_batch" if prefix == "port_" else "batch" if name.split("_")[0] in SPAN else prefix + "batch_id"
    rows = part.reset_index(drop=True)
    for pair, group in rows.groupby([prefix + "run_id", batch], dropna=False):
        if pair not in jobs.index:
            raise ValueError(f"missing {name} sweep for {pair}")
        job = jobs.loc[pair]
        tag = f"{job.topology}-{part.pdk.iloc[0]}-{part.corner.iloc[0]}-{part.temperature_c.iloc[0]}-"
        start = int(job.batch_id.removeprefix(tag).split("-")[0])
        if (job.status != "completed" or job.bench != name or job.condition_id != part.condition_id.iloc[0]
                or job.rows != len(group) or not job.batch_id.endswith("-batch")
                or not np.array_equal(group[prefix + "row_id"], group.index - start + 1)):
            raise ValueError(f"unverified {name} measurement link at {pair}")


def verify_extension(repo, datasets):
    """Regenerate draws offline and verify their physical units, PVTs and HSPICE provenance."""
    if any("extension" not in ds.manifest for ds in datasets):
        raise ValueError("both releases must include the extension")
    configs = {space: read(repo / space) for space in CAMPAIGNS}
    models = datasets[0].load("models")
    campaigns = datasets[0].manifest["extension"]["campaigns"]
    for space in (functional.SPACE, reliability.SPACE, STRICT_SWITCHES, balance55.SPACE, quality.SPACE, references.SPACE):
        if space in campaigns:
            configs[space] = read(repo / space)
    if (quality.SPACE in campaigns) != (references.SPACE in campaigns):
        raise ValueError("missing quality or bandgap campaign")
    if set(campaigns) != set(configs) or len(models) != 7:
        raise ValueError("missing extension campaign or process")
    draws = defaultdict(dict)
    for space, info in campaigns.items():
        if info["version"] != "W-2024.09-SP1 linux64":
            raise ValueError("unexpected HSPICE version")
        verify_simulation_pins(info["models"], {k: models[k] for k in configs[space]["pdks"]})
    owners = {run: space for space, info in campaigns.items() for run in (info["run"], *info["reuse"])}
    if len(owners) != sum(1 + len(info["reuse"]) for info in campaigns.values()):
        raise ValueError("ambiguous extension run")
    interrupted = {}
    events = [(space, e) for space, info in campaigns.items() for e in info.get("interrupted", [])]
    for space, event in events:
        pair = event["replacement"], event["batch"]
        if (pair in interrupted or event["run"] == pair[0]
                or any(owners.get(run) != space for run in (event["run"], pair[0]))
                or len(event["rows_sha256"]) != 64):
            raise ValueError("invalid interrupted batch record")
        interrupted[pair] = event["deck_sha256"]
    for ds in datasets:
        info = ds.manifest["extension"]
        expected_new = ["current_sum"] if ds.phase == "phase1" else []
        for space, label, pins in ((functional.SPACE, "functional_parent", FUNCTIONAL_PARENTS),
                                   (reliability.SPACE, "reliability_parent", RELIABILITY_PARENTS),
                                   (STRICT_SWITCHES, "switch_parent", SWITCH_PARENTS),
                                   (balance55.SPACE, "balance_parent", BALANCE_PARENTS),
                                   (quality.SPACE, "quality_parent", QUALITY_PARENTS)):
            if space not in campaigns:
                continue
            specs = configs[space]["circuits"]
            if space == quality.SPACE:
                specs = specs | configs[references.SPACE]["circuits"]
            expected_new.extend(t for t, spec in specs.items() if spec["category"] in ds.categories
                                and (spec.get("new") or spec.get("source", t) != t))
            parent = info[label]
            files = {ds.file(k, audit=b) for k in {s["category"] for s in specs.values()} & set(ds.categories)
                     for b in (False, True)}
            if parent["manifest"] != pins[ds.phase] or set(parent["tables"]) != {p.name for p in files}:
                raise ValueError(f"wrong parent for {space}")
            for path in files:
                size, pin = parent["tables"][path.name]
                with path.open("rb") as stream:
                    if sha256(stream.read(size)).hexdigest() != pin:
                        raise ValueError(f"changed {space} parent bytes in {path.name}")
        if (info["parent"] != PARENTS[ds.phase] or info["campaigns"] != campaigns
                or info["new_topologies"] != expected_new):
            raise ValueError("inconsistent extension campaign registration")
        points, graphs = ds.load("conditions"), ds.load("graphs")
        curves = pd.read_csv(ds.folder / "device_curves.csv", float_precision="round_trip")
        check_curves(curves, models, points)
        if reliability.SPACE in campaigns:
            run = campaigns[reliability.SPACE]
            checks = dict(runs=[run["run"], *run["reuse"]], temperatures_c=[-40, 25, 125],
                          rule="all three operating points", minimum_fraction=.5)
            if STRICT_SWITCHES in campaigns:
                switches = campaigns[STRICT_SWITCHES]
                checks["runs"].extend([switches["run"], *switches["reuse"]])
                checks["minimum_original_fraction"] = .25
            if balance55.SPACE in campaigns:
                batch = campaigns[balance55.SPACE]
                checks["runs"].extend([batch["run"], *batch["reuse"]])
                checks.update(minimum_full_fraction=.1, constraints=LIMITS)
                if ds.manifest["benches"].get(LIMITS) != digest(repo / LIMITS):
                    raise ValueError("unrecognized performance limits")
            widths = reliability.WIDTHS
            if quality.SPACE in campaigns:
                update_quality_checks(checks, campaigns)
                widths = quality.WIDTHS
            if (ds.manifest.get("design_checks") != checks
                    or set(curves.loc[curves.pdk.eq(KIT), "size"]) != set(widths)):
                raise ValueError("unexpected operating checks or width grid")
        events = pd.read_csv(ds.folder / "attempts.csv", low_memory=False, dtype=dict.fromkeys(HASHES, str))
        events = events[events.run_id.isin(owners)]
        jobs = events.set_index(["run_id", "batch_id"], drop=False, verify_integrity=True)
        for pair in interrupted.keys() & set(jobs.index):
            if jobs.at[pair, "status"] != "completed" or jobs.at[pair, "deck_sha256"] != interrupted.pop(pair):
                raise ValueError("interrupted batch lacks a matching completed sweep")
        pilot = pd.read_csv(ds.folder / "extension_pilot.csv", dtype=dict.fromkeys(HASHES, str))
        expected, ports, counts = defaultdict(dict), {}, {}
        for kind in ds.categories:
            table = appended_rows(ds.file(kind), info["prior_tables"], extra=ds.files(kind)[1:])
            audit = appended_rows(ds.file(kind, audit=True), info["prior_tables"])
            if (not table[COLUMNS].equals(audit[COLUMNS]) or not audit.stage.eq("extension").all()
                    or not audit.status.eq("completed").all() or not audit.specification.eq("not_run").all()):
                raise ValueError(f"changed extension audit rows for {kind}")
            rows = table.join(audit.drop(columns=COLUMNS))
            check_domains(kind, rows)
            check_probes(kind, rows)
            if kind == "bandgap":
                path = ds.folder / TEMPERATURE_CHECKS
                review = pd.read_csv(path, float_precision="round_trip")
                reviewed = {"current_sum"}
                if references.SPACE in campaigns:
                    reviewed.update(configs[references.SPACE]["circuits"])
                summary = temperature_checks(rows, review, published=True, topologies=reviewed)
                if info["temperature_review"] != dict(summary, sha256=digest(path)):
                    raise ValueError("changed temperature review or dispute counts")
                source = rows[rows.topology.isin(reviewed) & rows.temperature_c.eq(25)].reset_index(drop=True)
                registered = source.run_id.map(owners)
                if not registered.equals(review.dc_run_id.map(owners)):
                    raise ValueError("temperature sweep belongs to another campaign")
                for space in (functional.SPACE, references.SPACE):
                    if space in campaigns and not registered.eq(space).equals(review.ramp_run.eq(campaigns[space]["startup"])):
                        raise ValueError(f"unmatched startup run in {space}")
                for _, block in source.join(review[DC_LINKS]).groupby([registered, "condition_id"]):
                    verify_links(block, jobs, "bandgap_temp", "dc_")
            base = primary(kind)
            bench = inputs(repo, kind)[base]
            params = bench.read_text().split(".DATA candidates rid ")[1].splitlines()[0].split()
            if not rows.run_id.isin(owners).all():
                raise ValueError(f"unknown run in {kind}")
            for (space, top, kit), cell in rows.groupby([rows.run_id.map(owners), "topology", "pdk"]):
                config = configs[space]
                graph = graphs[top]
                dut = (repo / "circuits" / kind / top / "dut.sp").read_text()
                if (config["circuits"][top]["category"] != kind or graph["class"] != kind or kit not in config["pdks"]
                        or graph["topology_id"] != key(dut)
                        or top == "current_sum" and graph != graph_for_git(kind, top, dut, top)):
                    raise ValueError(f"changed source graph for {top}")
                if space in (quality.SPACE, references.SPACE):
                    if not cell.split.eq("train").all():
                        raise ValueError(f"quality draw changed evaluation rows for {top}")
                    if space == references.SPACE and graph != references.reference_graph(repo, top, dut):
                        raise ValueError(f"changed bandgap wiring for {top}")
                    sampler = references if space == references.SPACE else quality
                    frozen = sampler.draw(repo, config, top, graph, kit, models[kit], params)
                elif space == balance55.SPACE:
                    spec = config["circuits"][top]
                    if (not cell.split.eq("train").all() or spec.get("new")
                            and graph != balance55.regulator(top, spec, dut, graphs[spec["parent"]])):
                        raise ValueError(f"unexpected ICsprout55 evaluation design for {top}")
                    frozen = balance55.draw(repo, config, top, graph, kit, models[kit], params)
                elif space in (reliability.SPACE, STRICT_SWITCHES):
                    if (reliability.graph_for(kind, top, dut, graph["cluster"]) != graph
                            or not cell.split.eq("train").all()):
                        raise ValueError(f"changed training graph or split for {top}")
                    frozen = reliability.draw(repo, config, top, graph, kit, models[kit], params)
                elif space == functional.SPACE:
                    spec = config["circuits"][top]
                    if (functional.graph_for(kind, top, dut, spec["cluster"]) != graph
                            or graphs[spec["source"]]["cluster"] != graph["cluster"] or not cell.split.eq("train").all()):
                        raise ValueError(f"changed functional source, graph or split for {top}")
                    frozen = functional.draw(repo, config, top, graph, kit, models[kit], params)
                else:
                    frozen = CAMPAIGNS[space].additional_draw(repo, config, graph, kit, models[kit], params)
                identity = top + "/" + kit
                draws[space][identity] = key(frozen.to_dict("records"))
                totals = counts.setdefault(identity, dict.fromkeys(SPLITS, 0))
                for split in SPLITS:
                    totals[split] += int(frozen.split.eq(split).sum())
                if "family_group_id" not in rows:
                    frozen = frozen.drop(columns="family_group_id")
                if cell.condition_id.nunique() != 3 or set(cell.temperature_c) != {-40, 25, 125}:
                    raise ValueError(f"incomplete extension operating conditions for {identity}")
                for cid, part in cell.groupby("condition_id"):
                    if any(not np.array_equal(part[c], frozen[c]) for c in frozen):
                        raise ValueError(f"changed sizing, identities or splits for {identity}")
                    point = points[cid]
                    if (point["topology"] != top or point["pdk"] != kit or point["circuit_class"] != kind
                            or point["revision"] != models[kit]["revision"] or point["testbench_rev"] != digest(bench)
                            or point["analysis"] != analysis_for(base) or point["condition_id"] != cid
                            or key({k: v for k, v in point.items() if k != "condition_id"}) != cid):
                        raise ValueError(f"changed fixture or operating point for {cid}")
                    if kit == KIT:
                        fixture = (repo / "circuits/ota/ota_5t/tb_dc.sp").read_text()
                        device = condition(kit, models[kit], fixture, point["corner"], point["temperature_c"])
                        if point["device_condition_id"] != device["condition_id"]:
                            raise ValueError("wrong ICsprout55 characterization")
                    names = tests(kind)
                    if kind in SPAN:
                        names.append(kind + "_port")
                        ports[cid] = readings_hash(part)
                        verify_links(part, jobs, kind + "_port", "port_")
                    verify_links(part, jobs, base)
                    for test in names:
                        if test not in NOMINAL or point["temperature_c"] == 25:
                            expected[space][cid, test] = point, len(frozen), campaigns[space]
        if info["added"] != counts or info["ports"] != ports:
            raise ValueError("changed extension counts or port readings")
        if not pilot.run_id.isin([r for c in campaigns.values() for r in [c["pilot"], *c["pilot_reuse"]]]).all():
            raise ValueError("unregistered extension pilot")
        for space, campaign in campaigns.items():
            required = expected[space]
            trials = pilot[pilot.run_id.isin([campaign["pilot"], *campaign["pilot_reuse"]])]
            verify_sweeps(events[events.run_id.map(owners).eq(space)], required, pilot=False)
            verify_sweeps(trials, {k: v for k, v in required.items() if v[0]["temperature_c"] == 25}, pilot=True)
    if interrupted:
        raise ValueError("missing replacement sweep for an interrupted batch")
    for space, config in configs.items():
        wanted = {f"{t}/{p}" for t, spec in config["circuits"].items() for p in config["pdks"]
                  if not spec.get("kit_only") or p == KIT}
        if set(draws[space]) != wanted or key(draws[space]) != campaigns[space]["candidates"]:
            raise ValueError(f"missing or changed design draw in {space}")
