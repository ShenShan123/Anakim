"""Reconstruct optimized training settings independently of the original design labels."""

from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
import shutil

import numpy as np
import pandas as pd

from anakim.dataset.ota import key as design_key
from anakim.dataset.performance import ONCE, sizing_targets
from anakim.dataset.release import read
from anakim.dataset.updates import derive, physical, write_table
from anakim.dataset.phases import Dataset, PHASES
from anakim.dataset.dc_range import evidence as dc_record
from anakim.design.optimization import EXTRA, PHASE, extend, propose, select
from anakim.pdk.catalog import digest, inventory
from anakim.performance import interfaces, transient
from anakim.simulation.optimization import cases, check_widths, follow_up
from anakim.simulation.performance import collect
from anakim.simulation.qualification import write_json
from anakim.simulation.windows import observe, targets


def require_passes(kind, rows):
    """Check each finalized setting, including those unused after distance tie-breaking."""
    if (not len(rows) or not rows.split.eq("train").all() or not rows.functionality.eq("functional").all()
            or rows.duplicated(["design_id", "temperature_c"]).any()
            or not rows.groupby("design_id").temperature_c.apply(lambda t: set(t) == {-40, 25, 125}).all()):
        raise ValueError(f"incomplete or nonfunctional {kind} follow-up")
    for metric in sizing_targets(kind):
        expected = rows.temperature_c.eq(25) if metric in ONCE else pd.Series(True, index=rows.index)
        if not rows[metric].notna().equals(expected) or np.isinf(rows[metric]).any():
            raise ValueError(f"invalid {kind} follow-up measurement for {metric}")


def measure(repo, work, run_id, ds, kind):
    folder = work / "runs/hspice" / run_id
    models, roots = inventory(repo, read(repo / "configs/pilot.json"), spice_only=True)
    evidence, corrections = [], []
    fields = ["topology", "pdk", "corner", "temperature_c", "vdd_v", "design_id", "condition_id",
              "split", *ds.variables(kind), *EXTRA[kind]]
    benches = {}
    extra = []
    for case in cases(repo, work, run_id, ds, kind, models, roots, True):
        test, key, params, batch, deck, start = case
        raw = collect(folder, test, key, params, batch, deck, start, False, [run_id],
                      evidence=evidence, corrections=corrections)
        if test.endswith("_functional"):
            check = interfaces if kind == "comparator" else transient
            if raw.isna().any().any():
                raise ValueError(f"unresolved functionality in {key}")
            results = pd.DataFrame([check.metrics(kind, r, key[-1]) for r in raw.to_dict("records")], index=raw.index)
        else:
            results = physical(test, raw, key[-1], batch)
        if test in ("ldo_load", "ota_static"):
            proof = follow_up(repo, folder, case, raw, results, True)
            extra.extend(dict(item, bench=test + "_recheck") for item in proof)
        benches.setdefault(test, []).append(batch[fields].join(results))
    parts = [pd.concat(frames).set_index(fields, verify_integrity=True) for frames in benches.values()]
    if not all(part.index.equals(parts[0].index) for part in parts):
        raise ValueError("misaligned candidate sweeps")
    merged = pd.concat(parts, axis=1, verify_integrity=True).reset_index()
    table = derive(kind, merged)[fields + list(sizing_targets(kind)) + ["functionality"]]
    if np.isinf(table[list(sizing_targets(kind))]).any().any():
        raise ValueError("nonfinite optimized measurements")
    if corrections:
        raise ValueError(f"inspect disputed optimization sweeps in {kind}")
    settings = read(repo / "configs/spaces/finalists.json")[kind]
    ids = {design_key([top, kit, p]) for top, kits in settings.items() for kit, params in kits.items() for p in params}
    selected = table[table.design_id.isin(ids)]
    if set(selected.design_id) != ids:
        raise ValueError("missing finalist simulation")
    require_passes(kind, selected)
    for record in evidence:
        record["rows_sha256"] = record.pop("mapping_sha256")
        record["bench"] = record.pop("kind")
        record["listing_sha256"] = digest(folder / record["batch_id"] / "result.lis")
    return table, evidence + extra


def optimize(ds, kind, trials):
    rows = ds.table(kind)
    audit = pd.read_csv(ds.file(kind, audit=True), float_precision="round_trip", low_memory=False)
    keys = ["design_id", "condition_id"]
    if not rows[keys].equals(audit[keys]):
        raise ValueError(f"misaligned audit for {kind}")
    source = rows.join(audit[[c for c in audit if c.startswith("retune_") or c.endswith("_reason")]])
    groups = source.groupby(["topology", "pdk"])
    parts = []
    for cell, candidates in trials.groupby(["topology", "pdk"]):
        part = select(kind, groups.get_group(cell), candidates, ds.variables(kind))
        print(kind, cell, part.optimization_outcome.iloc[::3].value_counts().to_dict(),
              "unique", part.optimized_design_id.nunique(), flush=True)
        parts.append(part)
    results = pd.concat(parts, verify_integrity=True)
    if set(results.index) != set(source.index[source.retune_outcome.isin(["partial", "no_improvement"])]):
        raise ValueError("incomplete optimization coverage")
    slots = trials.groupby(["topology", "pdk", "temperature_c"]).cumcount()
    trial_numbers = slots.groupby(trials.design_id)
    if trial_numbers.nunique().gt(1).any():
        raise ValueError("inconsistent trial order across PVTs")
    results["optimized_trial"] = results.optimized_design_id.map(trial_numbers.first())
    audit[results.columns] = results
    return audit


def process(repo, work, run_id, ds, kind, output, jobs):
    trials, evidence = measure(repo, work, run_id, ds, kind)
    write_table(trials, work / "runs/hspice" / run_id / f"{kind}_trials.csv.gz")
    audit = optimize(ds, kind, trials)
    write_table(audit, output / ds.file(kind, audit=True).name)
    windows = pd.DataFrame()
    if kind != "ota":
        windows, proof = observe(repo, work, run_id, ds, kind, jobs, verify=True)
        windows["category"] = kind
        evidence.extend(proof.assign(bench="extended").to_dict("records"))
    return windows, evidence, len(trials) // 3


def publish(repo, work, releases, run_id, output, jobs):
    """Install audit columns and provenance only. Preserve every original performance table byte for byte."""
    datasets = [Dataset(phase, releases) for phase in PHASES]
    folder = work / "runs/hspice" / run_id
    sizes = [dict(dc_record(folder, name), bench="device") for name in check_widths(repo, work, run_id, True)]
    fixtures = {"ldo": "pmos_feedback", "opamp": "miller_2stage", "comparator": "p_latch"}
    with ProcessPoolExecutor(min(jobs, len(PHASE))) as pool:
        tasks = {}
        for ds in datasets:
            stage = output / ds.phase
            shutil.copytree(ds.folder, stage)
            tasks[ds.phase] = {
                k: pool.submit(process, repo, work, run_id, ds, k, stage, max(1, jobs // 4))
                for k in ds.categories if k in PHASE}
        for ds in datasets:
            stage = output / ds.phase
            parts = {k: task.result() for k, task in tasks[ds.phase].items()}
            windows = pd.concat([w for w, _, _ in parts.values() if not w.empty], ignore_index=True)
            windows.to_csv(stage / "timing_checks.csv", index=False)
            checks = [e for _, records, _ in parts.values() for e in records]
            checks.extend(s for s in sizes if ds.phase == "phase1" or
                          s["batch_id"].startswith(("width-sky130-", "sizing-sky130-")))
            register = pd.DataFrame(checks).assign(engine="hspice")
            register.to_csv(stage / "optimization_checks.csv", index=False)
            manifest = ds.manifest.copy()
            inputs = ["configs/spaces/optimization.json", "configs/spaces/finalists.json", "circuits/smoke/mos_dc.sp"]
            inputs.extend(f"circuits/{k}/{fixtures[k]}/tb_tran.sp" for k in parts if k in fixtures)
            manifest["benches"].update({p: digest(repo / p) for p in inputs})
            manifest["optimization_run"] = run_id
            manifest["optimization_designs"] = {k: n for k, (_, _, n) in parts.items()}
            manifest["optimization_variables"] = {
                k: {v: "count" if v == "mdrive" else "nm" for v in EXTRA[k]} for k in parts}
            manifest["sha256"] = {p.name: digest(p) for p in sorted(stage.iterdir()) if p.name != "manifest.json"}
            write_json(stage / "manifest.json", manifest)


def check_optimization(folder, manifest, kind, rows, audit):
    """Verify training-only assignments, common PVT coverage and the longer-hold evidence offline."""
    if kind not in manifest.get("optimization_designs", {}):
        return
    repo = Path(__file__).resolve().parents[3]
    proof = pd.read_csv(folder / "optimization_checks.csv")
    hashes = ["deck_sha256", "rows_sha256", "raw_sha256", "listing_sha256"]
    if (proof.batch_id.duplicated().any() or not proof.run_id.eq(manifest["optimization_run"]).all()
            or not proof.engine.eq("hspice").all() or proof.version.nunique() != 1
            or not proof.rows.gt(0).all() or proof.version.isna().any()
            or not all(proof[c].str.fullmatch("[0-9a-f]{64}", na=False).all() for c in hashes)):
        raise ValueError("invalid optimization evidence")
    counts = proof.set_index("batch_id").rows
    pairs = counts[counts.index.str.endswith("-batch")]
    if any(counts.get(tag[:-6] + "-reverse") != n for tag, n in pairs.items()):
        raise ValueError("incomplete optimization sweeps")
    pending = audit.retune_outcome.isin(["partial", "no_improvement"])
    linked = audit.optimized_design_id.notna()
    cols = [k for k in audit if k.startswith("optimized_")]
    if (not pending.equals(audit.optimization_outcome.notna()) or not rows.split[pending].eq("train").all()
            or not linked.equals(audit.optimization_outcome.isin(["partial", "complete"]))
            or not audit.optimization_outcome[pending & ~linked].eq("unchanged").all()
            or audit.loc[~linked, cols].notna().any().any()):
        raise ValueError("unexpected optimization assignments")
    if "optimization_variables" in manifest and not pending.equals(audit.optimization_outcome.eq("complete")):
        raise ValueError(f"unresolved training follow-up in {kind}")
    variables = list(manifest["variables"][kind])
    keys = ["topology", "pdk", "corner", "temperature_c", "vdd_v", "split"]
    data = rows.join(audit[[c for c in audit if c.startswith("retune_") or c.endswith("_reason")]])
    total = 0
    for (top, kit), cell in data.groupby(["topology", "pdk"]):
        ix = cell.index[pending.loc[cell.index]]
        if not len(ix):
            continue
        proposals = propose(repo, kind, top, kit, cell, variables)
        if "optimization_variables" in manifest:
            if tuple(manifest["optimization_variables"][kind]) != EXTRA[kind]:
                raise ValueError("incorrect follow-up variables")
            proposals = extend(repo, kind, top, kit, cell, variables, proposals)
        total += len(proposals) // 3
        slots = proposals.groupby("temperature_c").cumcount()
        proposals["trial"] = slots
        use = ix[linked.loc[ix]]
        if not len(use):
            continue
        selected = audit.loc[use, cols].rename(columns=lambda c: c.removeprefix("optimized_"))
        trials = selected.join(rows.loc[use, keys]).drop_duplicates()
        if "optimization_variables" in manifest:
            require_passes(kind, trials)
        if trials.duplicated(["design_id", "temperature_c"]).any():
            raise ValueError("conflicting measurements for a shared setting")
        joined = trials.merge(proposals, on=list(proposals), how="left", indicator=True, validate="one_to_one")
        if not joined._merge.eq("both").all() or np.isinf(trials[list(sizing_targets(kind))]).any().any():
            raise ValueError("unverified optimized vector or PVT")
        expected = select(kind, cell, trials, variables)
        pd.testing.assert_frame_equal(audit.loc[expected.index, expected.columns], expected, check_dtype=False,
                                      check_exact=True)
    if total != manifest["optimization_designs"][kind]:
        raise ValueError("wrong optimization population")
    checks = pd.read_csv(folder / "timing_checks.csv")
    checks = checks[checks.category.eq(kind)]
    if kind == "ota":
        if len(checks):
            raise ValueError("unexpected OTA timing record")
        return
    index = ["design_id", "condition_id"]
    expected = []
    for key, metric, batch, n, offset in targets(None, kind, repo, data):
        tag = "-".join(map(str, [*key[:4], metric, offset]))
        expected.append(batch.iloc[:n][index].assign(metric=metric, batch=tag, row_id=range(1, n+1)))
        for level in ("base", "fine"):
            if counts.get(f"{tag}-{level}-batch") != len(batch) or (
                    offset == 0 and counts.get(f"{tag}-{level}-single") != 1):
                raise ValueError("unverified diagnostic row")
    identity = [*index, "metric", "batch", "row_id"]
    pd.testing.assert_frame_equal(checks[identity].reset_index(drop=True), pd.concat(expected, ignore_index=True))
    actual = checks.merge(rows, on=index, validate="many_to_one", how="left")
    if (not actual.split.eq("train").all() or checks.duplicated(index + ["metric"]).any()
            or checks.duplicated(["batch", "row_id"]).any()
            or not checks.duration_s.notna().equals(checks.outcome.isin(["late", "within_cutoff"]))):
        raise ValueError("misaligned extended timing evidence")
    states = {"late", "within_cutoff", "unstable", "unsettled", "early", "invalid_pair", "absent", "step_too_small"}
    if not checks.outcome.isin(states).all() or np.isinf(checks.duration_s).any():
        raise ValueError("invalid timing outcome")
