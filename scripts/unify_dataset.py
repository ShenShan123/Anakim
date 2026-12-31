"""Publish a single category catalog, independent transfer IDs and seven-kit candidate sets."""

import argparse
import gzip
import json
from pathlib import Path

import numpy as np
import pandas as pd

from tune_ports import AUDIT
from report_tuning import CELL, FLAGS, POINT, REPO, TEMPS, checks, score, write
from report_candidates import confirmed
from check_port_ac import matched_ac
from report_companions import KEY, recover
from anakim.dataset.specifications import performance_status
from anakim.dataset.endpoints import TEST_PDKS
from anakim.dataset.joint import MANIFESTS
from anakim.dataset.operation import PROBES
from anakim.dataset.ota import key
from anakim.dataset.performance import FINAL_TARGETS
from anakim.dataset.phases import CONTEXT, PHASES, TRANSFER_HOLDOUTS, Dataset
from anakim.dataset.unified import IDS, dimensions, geometry_defaults, port_status, qualify, with_defaults
from anakim.dataset.updates import derive
from anakim.pdk.catalog import digest
from anakim.performance import arrays, radio
from anakim.simulation.benchmarks import inputs
from anakim.simulation.git_circuits import primary
from anakim.simulation.qualification import write_json
from anakim.simulation.screen import check_sizes, evaluate
from anakim.simulation.sweep import measurements


def check_bindings(folder, trials, waves):
    """Require a unique completed circuit in the log and raw tables for each accepted PVT and order."""
    logs = pd.read_csv(folder / "attempts.csv.gz")
    cases = pd.read_csv(folder / "cases.csv.gz")
    if (logs.batch.duplicated().any() or cases.duplicated(["batch", "circuit"]).any()
            or set(logs.batch) != set(cases.batch) or not logs.temperature_c.isin(TEMPS).all()
            or not logs["mode"].isin(["forward", "reverse", "single"]).all()):
        raise ValueError("invalid simulation inventory")
    usable = cases[cases.excluded.isna()].merge(logs, on="batch", validate="many_to_one")
    index = [*CELL, "temperature_c"]
    if (usable.duplicated([*index, "mode"]).any() or any(
            not usable[k].str.fullmatch("[0-9a-f]{64}", na=False).all() for k in ("deck", "log", "raw_sha256"))):
        raise ValueError("ambiguous simulation evidence")
    for mode in ("forward", "reverse", "single"):
        linked = usable[usable["mode"].eq(mode)].set_index(index)
        if len(waves.set_index(index).index.difference(linked.index)):
            raise ValueError(f"missing {mode} evidence for a standalone reading")
        if mode == "forward":
            counts = linked.groupby(level=CELL).size()
            sizes = trials.groupby(CELL).checked.agg(["min", "max"])
            observed = counts.reindex(sizes.index, fill_value=0)
            if not sizes["min"].eq(observed).all() or not sizes["max"].eq(observed).all():
                raise ValueError("incomplete forward accounting")


def verified(folder):
    """Replay the three measurements per operating point without needing proprietary model cards."""
    trials = pd.read_csv(folder / "trials.csv.gz")
    if (not trials.checked.between(0, len(TEMPS)).all() or (trials.working > trials.checked).any()
            or (trials.full_pass > trials.original_working).any() or (trials.paired_working > trials.working).any()
            or (trials.paired_full_pass > trials.full_pass).any()):
        raise ValueError("invalid sizing evidence")
    waves = pd.read_csv(folder / "waves.csv.gz", float_precision="round_trip")
    if (waves.duplicated([*CELL, "temperature_c"]).any() or not waves.temperature_c.isin(TEMPS).all()
            or not waves.samples.ge(2).all() or trials.duplicated([*CELL, "sizing"]).any()):
        raise ValueError("inconsistent trial or single-run evidence")
    check_bindings(folder, trials, waves)
    if waves.empty:
        if trials.paired_working.eq(3).any():
            raise ValueError("missing independent measurements")
        return pd.DataFrame(), trials
    records = []
    for name in ("forward", "reverse", "single"):
        raw = waves[name].map(json.loads)
        if name == "single":
            if not all(row[k] == m for row, k, m in zip(raw, waves.metric, waves.measured)):
                raise ValueError("wrong printed measurement")
        records.append(score([(*args, r) for args, r in zip(
            waves[[*POINT, "vdd_v"]].itertuples(index=False, name=None), raw)]))
    expected = checks(waves.iloc[:, :waves.columns.get_loc("samples") + 1], *records)
    pd.testing.assert_frame_equal(waves, expected, check_exact=True)
    outcomes = waves.groupby(POINT[:-1])[FLAGS].sum().eq(3)
    accepted = outcomes[outcomes.working].join(
        trials.set_index(POINT[:-1], verify_integrity=True)[["sizing", "paired_working", "paired_full_pass"]])
    if not accepted.paired_working.eq(3).all() or (accepted.full_pass & accepted.paired_full_pass.ne(3)).any():
        raise ValueError("missing paired confirmation")
    sizes = accepted.reset_index()[[*POINT[:-1], "sizing", "original_working", "full_pass"]]
    raw = waves[[*POINT, "single", "vdd_v"]].rename(columns={"single": "measurements"})
    selected = sizes.merge(raw, on=POINT[:-1], validate="one_to_many").assign(source=folder.name)
    # A later companion measurement can complete a primary bench, but cannot erase a limit miss.
    outside = pd.concat([r.outside for r in records], axis=1).max(axis=1)
    selected["primary_ok"] = outside.reindex(pd.MultiIndex.from_frame(selected[POINT])).eq(0).to_numpy()
    if (folder / "ac.csv.gz").exists():
        ac = matched_ac(pd.read_csv(folder / "ac.csv.gz", float_precision="round_trip"))
        selected = selected.merge(ac, on=[*POINT, "sizing", "vdd_v"], how="left", validate="one_to_one")
        # A companion bench must also agree with both primary sweeps at every condition.
        tagged = selected.merge(waves[[*POINT, "forward", "reverse"]], on=POINT, validate="one_to_one")
        for (kind, vd), part in tagged[tagged.ac.notna()].groupby(["category", "vdd_v"]):
            ok = np.ones(len(part), dtype=bool)
            for field, aux in (("measurements", "ac"), ("forward", "ac"), ("reverse", "ac_reverse")):
                values = complete(kind, part, vd, field, aux)
                missing, outside = performance_status(kind, values)
                ok &= (missing == 0) & (outside == 0)
            selected.loc[part.index, "full_pass"] = ok
        selected["full_pass"] = selected.groupby(CELL).full_pass.transform("all") & selected.original_working
    return selected, trials


def complete(kind, part, vd, signal, auxiliary):
    raw = pd.DataFrame(part[signal].map(json.loads).tolist(), index=part.index)
    ac = pd.DataFrame(part[auxiliary].tolist(), index=part.index)
    if kind in arrays.SPAN:
        values = arrays.transfer(kind, raw, vd).join(arrays.dc_points(kind, raw, vd))
        values = values.join(ac[list(arrays.PORT)].where(ac.gt(0)).rename(columns=arrays.PORT))
    else:
        if kind == "voltageamp":
            raw["rk"] = part.sizing.map(lambda s: json.loads(s)["rk"])
            if "half_power" not in ac:
                ac["half_power"] = np.nan
        values = radio.response(kind, raw.join(ac), vd)
    return values.assign(temperature_c=part.temperature_c, vdd_v=vd)


def old_ports(prior):
    parts = []
    for mode, part in prior[prior.design_id.fillna("").eq("")].groupby("source"):
        waves = pd.read_csv(AUDIT / f"{mode}-waves.csv.gz", float_precision="round_trip")
        rows = part.merge(waves, on=CELL + ["sizing"], validate="one_to_many")
        if not rows.working.all() or not rows.agrees.all() or len(rows) != len(part) * 3:
            raise ValueError(f"unverified prior selection {mode}")
        parts.append(rows[[*CELL, "sizing", "source", "temperature_c", "vdd_v", "measurements", "strict", "original"]])
    return pd.concat(parts).rename(columns={"strict": "full_pass", "original": "original_working"})


def targets(kind, part, vd):
    """Only expose measured targets. Preserve gaps where another testbench would be needed."""
    raw = pd.DataFrame(part.measurements.map(json.loads).tolist(), index=part.index)
    result = evaluate(kind, raw, vd)
    if kind in arrays.SPAN:
        result = result.join(arrays.dc_points(kind, raw, vd))
    if kind in radio.AMPLIFIERS:
        if kind == "voltageamp":
            raw["rk"] = part.rk
        result = result.join(radio.driven(kind, raw, vd))
    measured = part[part.ac.notna()]
    if not measured.empty:
        combined = complete(kind, measured, vd, "measurements", "ac")
        result.loc[measured.index, list(FINAL_TARGETS[kind])] = combined[list(FINAL_TARGETS[kind])]
    if kind in ("ota", "opamp", "differential"):
        result["gain_db"] = result["bw_hz"] = np.nan
    result = result.drop(columns="vdd_v").join(part[[*IDS, *CONTEXT]])
    result = derive(kind, result)
    return result.assign(status="completed")


def fill_measurements(kind, rows, readings, roster, fields):
    """Join by exact geometry and operating point. Never overwrite an existing target."""
    if roster.empty:
        return
    designs = rows[["design_id", "topology", "pdk", *fields]].drop_duplicates().set_index("design_id", verify_integrity=True)
    for item in roster.itertuples():
        expected = dict(topology=item.topology, pdk=item.pdk, **json.loads(item.sizing))
        if expected != designs.loc[item.design_id].to_dict():
            raise ValueError(f"wrong companion sizing for {item.topology}")
    values = readings[readings.index.get_level_values("design_id").isin(roster.design_id)]
    index = pd.MultiIndex.from_frame(rows[KEY])
    if not index.is_unique or len(values.index.difference(index)):
        raise ValueError("unexpected companion point")
    names = [n for n in FINAL_TARGETS[kind] if n in values]
    extra = values[names].reindex(index).set_axis(rows.index)
    # A repeated AC sweep may supply missing bandwidth only if the common probes still agree.
    overlap = rows[names].notna() & extra.notna()
    conflicts = overlap & ~np.isclose(rows[names], extra, rtol=1e-3, atol=1e-12)
    rows[names] = rows[names].fillna(extra.loc[~conflicts.any(axis=1)])


def port_rows(ds, kind, choices, graphs, devices, models, conditions, readings, roster):
    fields = list(ds.variables(kind))
    extra = dimensions(kind, ds)
    entries = []
    fixture = digest(inputs(REPO, kind)[primary(kind)])
    if (choices.duplicated(["topology", "pdk", "source", "temperature_c"]).any()
            or not choices.temperature_c.isin(TEMPS).all()
            or not choices.groupby(["topology", "pdk", "sizing", "source"]).size().eq(3).all()):
        raise ValueError(f"missing or inconsistent PVT siblings in {kind}")
    overrides = json.loads((REPO / "configs/spaces/finalists.json").read_text())
    registry = {}
    for r in choices.itertuples():
        top, kit = r.topology, r.pdk
        if (top, kit, r.source) not in registry:
            sizing = json.loads(r.sizing)
            if r.source == "finalists":
                if sizing not in overrides[kind][top][kit] or set(sizing) != set(fields) | set(extra):
                    raise ValueError(f"unregistered sizing for {top}/{kit}")
            else:
                check_sizes(REPO, kind, kit, fields, [sizing])
            design = key([graphs[top]["topology_id"], kit, models[kit]["revision"], sizing])
            registry[top, kit, r.source] = design, sizing
        design, sizing = registry[top, kit, r.source]
        point = dict(devices[kit, r.temperature_c], topology=top, circuit_class=kind,
                     testbench_rev=fixture, campaign=r.source)
        if point["vdd_v"] != r.vdd_v:
            raise ValueError("mismatched rail")
        cid = key(point)
        conditions[cid] = dict(point, condition_id=cid)
        entries.append(dict(design_id=design, condition_id=cid, topology=top, pdk=kit, corner=point["corner"],
                            temperature_c=r.temperature_c, vdd_v=r.vdd_v, measurements=r.measurements,
                            sizing=r.sizing, ac=getattr(r, "ac", None), **sizing))
    data = with_defaults(pd.DataFrame(entries), extra, geometry_defaults(graphs, models))
    fields.extend(extra)
    values = pd.concat([targets(kind, part, vd) for vd, part in data.groupby("vdd_v")]).sort_index()
    cols = list(dict.fromkeys([*IDS, *CONTEXT, *fields, *FINAL_TARGETS[kind],
                               *PROBES.get(kind, "").split(), "status", "functionality"]))
    rows = values.join(data[fields]).reindex(columns=cols)
    fill_measurements(kind, rows, readings, roster, fields)
    state = port_status(kind, rows)
    if not state.working.all() or len(state) * 3 != len(rows):
        raise ValueError(f"nonworking candidate in {kind}")
    ids = choices[["topology", "pdk", "source"]].drop_duplicates().copy()
    ids["design_id"] = [registry[t, k, s][0] for t, k, s in ids.itertuples(index=False, name=None)]
    return rows, state.merge(ids, validate="one_to_one")


def panel_ids():
    rows = pd.read_csv(REPO / "docs/performance/pretraining/holdouts.csv.gz", dtype={"support_rank": "Int64"})
    panel = rows.loc[rows.support_rank.notna() | rows.split.eq("test")].copy()
    panel["role"] = np.where(panel.support_rank.notna(), "support", "query")
    if (panel.design_id.duplicated().any() or not panel.category.map(TRANSFER_HOLDOUTS).eq(panel.topology).all()
            or set(zip(panel.topology, panel.pdk)) != {(t, k) for t in TRANSFER_HOLDOUTS.values() for k in TEST_PDKS}
            or not panel.support_rank.notna().eq(panel.split.eq("train")).all()):
        raise ValueError("inconsistent evaluation panel")
    return panel[[*CELL, "design_id", "role", "support_rank"]]


def alternate_devices(ds, devices):
    """Export the previously qualified SKY130 width, length and multiplicity measurements."""
    pins = pd.read_csv(ds.folder / "optimization_checks.csv").set_index("batch_id")
    fields = [p + str(i) for p in "np" for i in range(5)]
    rows = []
    models = ds.load("models")["sky130"]["models"]
    for temp in TEMPS:
        point = devices["sky130", temp]
        tag = f"sizing-sky130-{point['corner']}-{temp}"
        previous = {}
        for order in ("batch", "reverse", "single"):
            batch = f"{tag}-{order}"
            info = pins.loc[batch]
            path = REPO / "runs/hspice" / info.run_id / batch
            for name, pin in (("result.ms0", info.raw_sha256), ("deck.sp", info.deck_sha256),
                              ("rows.csv", info.rows_sha256), ("result.lis", info.listing_sha256)):
                if digest(path / name) != pin:
                    raise ValueError(f"changed device measurement at {batch}")
            sizes = pd.read_csv(path / "rows.csv").set_index("row_id")[["width", "glen", "copies"]].to_dict("index")
            raw = measurements((path / "result.ms0").read_text(), sizes, fields, temp)
            if list(raw) != list(sizes) or len(raw) != info.rows:
                raise ValueError(f"wrong device sweep {batch}")
            for rid, probes in raw.items():
                params = sizes[rid]
                if order != "batch":
                    if (params != previous[rid][0] or any(not np.isclose(v, previous[rid][1][k], rtol=.001, atol=1e-11)
                                                          for k, v in probes.items())):
                        raise ValueError(f"unstable device reading at {batch}")
                    continue
                previous[rid] = params, probes
                for pol, model in models.items():
                    values = [probes[pol[0] + str(i)] for i in range(5)]
                    if values[0] <= 0 or not all(np.diff(values) > 0):
                        raise ValueError("invalid device current")
                    for k, current in enumerate(values):
                        rows.append(dict(pdk="sky130", condition_id=point["device_condition_id"], model=model,
                                         size=params["width"], size_unit="nm", length_nm=params["glen"],
                                         abs_vgs_v=point["vdd_v"] * k / 4, abs_vds_v=point["vdd_v"] / 2, vbs_v=0,
                                         id_a=current, copies=params["copies"]))
    return pd.DataFrame(rows)


def publish(root, out, evidence, followup=(), companions=()):
    sources = {p: digest(root / p / "manifest.json") for p in PHASES}
    if sources != MANIFESTS:
        raise ValueError("unverified source release")
    parts = [Dataset(p, root) for p in PHASES]
    first, second = parts
    if any(first.manifest["sha256"][f] != second.manifest["sha256"][f] for f in ("models.json", "device_curves.csv")):
        raise ValueError("inconsistent process libraries")
    models = first.load("models")
    graphs = {t: g for ds in parts for t, g in ds.load("graphs").items()}
    devices = {}
    for ds in parts:
        for point in ds.load("conditions").values():
            values = {k: point[k] for k in ("device_condition_id", "pdk", "revision", "temperature_c", "corner", "vdd_v")}
            if devices.setdefault((point["pdk"], point["temperature_c"]), values) != values:
                raise ValueError("inconsistent PVT")
    coverage = pd.read_csv(AUDIT / "coverage.csv.gz")
    if set(graphs) != set(coverage.topology) or not coverage.rendered.all():
        raise ValueError("incomplete topology inventory")
    prior, _ = confirmed(AUDIT)
    points = [old_ports(prior)]
    trials = []
    campaigns = [*evidence, *followup]
    if len({p.name for p in campaigns}) != len(campaigns):
        raise ValueError("duplicate campaign name")
    additions = []
    for folder in campaigns:
        waveforms, draws = verified(folder)
        if folder in followup:
            additions.append(waveforms)
        else:
            points.append(waveforms)
        trials.append(draws)
    all_trials = pd.concat(trials, ignore_index=True)
    attempts = all_trials.assign(complete=all_trials.checked.eq(3)).groupby(CELL).agg(
        tried=("row", "size"), completed=("complete", "sum"), best_points=("working", "max"))
    missing = coverage.loc[~coverage.measured, CELL].set_index(CELL)
    if len(missing.index.difference(attempts.index)):
        raise ValueError("untried original gap")
    data = pd.concat(points, ignore_index=True)
    if data.duplicated([*CELL, "source", "temperature_c"]).any():
        raise ValueError("ambiguous evidence source")
    # Keep the most strongly verified setting when two campaigns cover the same pair.
    winners = data.sort_values(["full_pass", "original_working", "source"],
                               ascending=[False, False, True]).drop_duplicates(CELL)
    data = data.merge(winners[[*CELL, "source", "sizing"]], validate="many_to_one")
    accepted = prior[prior.design_id.fillna("").ne("")].rename(columns={"strict": "full_pass", "original": "original_working"})
    columns = [*CELL, "design_id", "sizing", "source", "original_working", "full_pass"]
    choices = [accepted[columns]]
    # Preserve every earlier port and add a separate design for an improved candidate.
    prior_full = pd.concat([accepted, winners]).set_index(CELL, verify_integrity=True).full_pass
    for extra in additions:
        if extra.empty:
            continue
        eligible = extra.join(prior_full.rename("prior_full"), on=CELL)
        upgrades = eligible.prior_full.isna() | (eligible.full_pass & eligible.prior_full.eq(False))
        new = extra[upgrades]
        data = pd.concat([data, new], ignore_index=True)
        prior_full = pd.concat([prior_full, new.set_index(CELL).full_pass]).groupby(level=CELL).max()
    roster = pd.DataFrame(columns=["category", "design_id"])
    readings = pd.DataFrame()
    if companions:
        roster = pd.concat([pd.read_csv(folder / "designs.csv") for folder in companions], ignore_index=True)
        readings = pd.concat([recover(folder) for folder in companions], verify_integrity=True)
        if roster.design_id.duplicated().any() or not roster.category.isin(data.category).all():
            raise ValueError("unknown or duplicated companion roster")
    conditions = {}
    for kind, group in data.groupby("category"):
        ds, = [d for d in parts if kind in d.categories]
        subset = roster[roster.category.eq(kind)]
        rows, state = port_rows(ds, kind, group.sort_values([*CELL, "source", "temperature_c"]),
                                graphs, devices, models, conditions, readings, subset)
        best = group.drop_duplicates([*CELL, "source"]).copy()
        best["primary_ok"] = group.primary_ok.eq(True).groupby([group[k] for k in [*CELL, "source"]]).transform("all")
        chosen = best.merge(state, on=["topology", "pdk", "source"], validate="one_to_one", suffixes=("", "_measured"))
        chosen["full_pass"] |= (chosen.design_id.isin(subset.design_id) & chosen.original_working
                                & chosen.primary_ok & chosen.full_pass_measured)
        for name in ("original_working", "full_pass"):
            if (chosen[name] & ~chosen[name + "_measured"]).any():
                raise ValueError(f"unreproduced {kind} {name}")
        choices.append(chosen[columns])
        write(out / "ports", kind, rows)
    with gzip.GzipFile(out / "conditions.json.gz", mode="wb", mtime=0) as stream:
        stream.write(json.dumps(conditions, sort_keys=True, separators=(",", ":")).encode())
    added = pd.concat(choices[1:], ignore_index=True)
    selected = pd.concat(choices, ignore_index=True).rename(columns={"design_id": "candidate_id"})
    if selected.candidate_id.duplicated().any():
        raise ValueError("repeated port design")
    selected = selected.sort_values(["full_pass", "original_working"], ascending=False).drop_duplicates(CELL)
    defaults = geometry_defaults(graphs, models)
    variables = {kind: ds.manifest["variables"][kind] | dimensions(kind, ds)
                 for ds in parts for kind in ds.categories}
    for ds in parts:
        for kind in ds.categories:
            extra = dimensions(kind, ds)
            if not extra:
                continue
            for i, c in selected[selected.category.eq(kind)].iterrows():
                sizing = json.loads(c.sizing)
                for field in extra:
                    value = (defaults["mdrive"][c.topology] if field == "mdrive"
                             else defaults["length_nm"][c.pdk])
                    sizing.setdefault(field, value)
                selected.at[i, "sizing"] = json.dumps(sizing, sort_keys=True)
    cells = coverage[[*CELL, "cluster", "transistors", "designs"]].join(attempts, on=CELL)
    cells = cells.merge(selected, how="left", on=CELL, validate="one_to_one")
    counts = added.groupby(CELL).size().reindex(pd.MultiIndex.from_frame(cells[CELL]), fill_value=0)
    cells["designs"] = cells.designs.fillna(0).astype(int) + counts.to_numpy()
    cells["working"] = cells.candidate_id.notna()
    for k in ("original_working", "full_pass"):
        cells[k] = cells[k].eq(True)
    for k in ("tried", "completed", "best_points"):
        cells[k] = cells[k].astype("Int64")
    original = pd.read_csv(AUDIT / "status.csv.gz").set_index(CELL).status
    previous = original.reindex(pd.MultiIndex.from_frame(cells[CELL])).reset_index(drop=True)
    possible = cells.best_points.eq(3).fillna(False) | previous.eq("screen_only")
    incomplete = cells.completed.lt(cells.tried).fillna(False) | (
        cells.tried.isna() & previous.isin(["incomplete", "recheck_failed"]))
    cells["status"] = np.select([cells.full_pass, cells.original_working, cells.working, possible, incomplete],
                                ["full", "original", "basic", "unconfirmed", "incomplete"], "no_pass")
    totals = qualify(cells, models)
    counts = cells.groupby("category").designs.sum().to_dict()
    n = sum(counts.values())
    if n != sum(ds.designs for ds in parts) + len(conditions) // 3:
        raise ValueError("design count disagrees with observations")
    write(out, "test_ids", panel_ids())
    device_file = AUDIT / "finalists/devices.csv.gz"
    device_rows = pd.read_csv(device_file, float_precision="round_trip")
    if (REPO / "runs/hspice" / first.manifest["optimization_run"]).is_dir():
        pd.testing.assert_frame_equal(device_rows, alternate_devices(first, devices), check_exact=True)
    pilot = json.loads((REPO / "configs/spaces/ota_5t/sky130.json").read_text())
    standard = (device_rows.copies.eq(1) & device_rows.length_nm.eq(models["sky130"]["length_nm"])
                & device_rows["size"].isin(pilot["pilot_sizes"]))
    write(out, "sky130_devices", device_rows[~standard])
    write(out, "cells", cells.sort_values(CELL))
    write(out, "topologies", totals)
    coverage = cells.pivot_table(values="working", index="category", columns="pdk", aggfunc="sum")
    summary = totals.groupby("category").agg(designs=("designs", "sum"), topologies=("topology", "size"),
                                             qualified=("qualified", "sum"))
    summary["all_seven"] = totals.working.eq(7).groupby(totals.category).sum()
    summary.join(coverage).to_csv(out / "coverage.csv")
    write_json(out / "manifest.json", dict(dataset="unified", sources=sources, designs=n, observations=3 * n,
               categories=counts, variables=variables, test_pdks=list(TEST_PDKS), limits=digest(REPO / "configs/performance_limits.csv"),
               sha256={str(p.relative_to(out)): digest(p) for p in sorted(out.rglob("*"))
                       if p.is_file() and p.suffix in {".csv", ".gz"}}))
    print(n, "designs", len(conditions), "port observations")
    print(cells.groupby("pdk")[FLAGS].sum())
    print("all seven", totals.working.eq(7).sum(), "qualified", totals.qualified.sum())


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--evidence", nargs="+", type=Path, required=True)
    parser.add_argument("--followup", nargs="+", type=Path, default=[])
    parser.add_argument("--companions", nargs="+", type=Path, default=[])
    args = parser.parse_args()
    publish(REPO / "data/releases", args.out, args.evidence, args.followup, args.companions)
