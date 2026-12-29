"""Publish additional transient performance and verified weak OTA current nulls."""

from concurrent.futures import ProcessPoolExecutor
import shutil

import numpy as np
import pandas as pd

from anakim.dataset.files import original_models
from anakim.dataset.performance import NEW_TARGETS, TARGETS
from anakim.dataset.phases import Dataset, PHASES
from anakim.dataset.release import read
from anakim.dataset.updates import derive, finish, rounded, write_table
from anakim.design.retune import retune
from anakim.pdk.catalog import digest, verify_simulation_pins
from anakim.simulation.offsets import CURRENTS, FIELDS, TEMPLATE, population, resolve, run, select
from anakim.simulation.range_check import KEYS


def offset_values(folder, manifest, rows, audit):
    """Reconstruct the source-only population and every sweep mapping before accepting a null."""
    review = manifest["offset_review"]
    verify_simulation_pins(review["models"], original_models(manifest, read(folder / "models.json")))
    checks = pd.read_csv(folder / "offset_checks.csv").set_index("batch_id", verify_integrity=True)
    hashes = ["deck_sha256", "rows_sha256", "raw_sha256", "listing_sha256"]
    if (not checks.run_id.eq(review["run"]).all() or not checks.engine.eq("hspice").all()
            or checks.version.nunique() != 1 or checks.version.isna().any()
            or not all(checks[c].str.fullmatch("[0-9a-f]{64}", na=False).all() for c in hashes)):
        raise ValueError("invalid offset review checks")
    samples = pd.read_csv(folder / "offset_samples.csv.gz", float_precision="round_trip")
    if (samples.duplicated(["batch_id", "row_id"]).any() or not np.isfinite(samples[list(CURRENTS)]).all().all()
            or np.isinf(samples[list(FIELDS)]).any().any() or set(samples.batch_id) != set(checks.index)):
        raise ValueError("missing, duplicate or invalid offset samples")
    wanted = population(rows, audit, read(folder / "graphs.json"), manifest["test_pdks"])
    values = pd.Series(np.nan, index=rows.index[wanted], dtype=float)
    groups = samples.groupby("batch_id")
    expected = set()
    for key, cell in rows.groupby(["topology", "pdk", "corner", "temperature_c"]):
        selected = select(cell.sort_values("design_id"), wanted)
        if selected.empty:
            continue
        mapping = selected[KEYS].assign(row_id=range(1, len(selected) + 1))
        readings = {i: [] for i in selected.index}
        for level in ("fine", "base"):
            for order, part in (("batch", mapping), ("reverse", mapping.iloc[::-1]), ("single", mapping.iloc[:1])):
                name = "-".join(map(str, [*key, level, order]))
                expected.add(name)
                if name not in checks.index or checks.at[name, "rows"] != len(part):
                    raise ValueError(f"incomplete offset check {name}")
                block = groups.get_group(name)
                if not block[part.columns].reset_index(drop=True).equals(part.reset_index(drop=True)):
                    raise ValueError(f"misaligned offset sweep {name}")
                for i, sample in zip(part.index, block[list(FIELDS)].to_dict("records"), strict=True):
                    readings[i].append(sample)
        for i, probes in readings.items():
            if wanted.at[i]:
                values.at[i] = resolve(probes, rows.at[i, "vdd_v"])
    if expected != set(checks.index) or not len(values):
        raise ValueError("unexpected reviewed population")
    return rounded(values)


def verify_offsets(folder, manifest, rows, audit):
    """Check the refreshed masks, then reconstruct inputs to the older range and sizing audits."""
    values = offset_values(folder, manifest, rows, audit)
    if (not values.equals(rows.loc[values.index, "offset_v"])
            or not values.isna().equals(audit.loc[values.index, "offset_v_reason"].eq("below_dc_resolution"))):
        raise ValueError("published offsets disagree with the paired HSPICE review")
    original, prior = rows.copy(), audit.copy()
    original.loc[values.index, "offset_v"] = np.nan
    prior.loc[values.index, "offset_v_reason"] = "below_dc_resolution"
    links = retune("ota", original, manifest["variables"]["ota"])
    prior[links.columns] = links
    return original, prior


def append_metrics(ds, folder, kind):
    """Only add final metrics from the row-aligned HSPICE voltage windows."""
    rows = ds.table(kind)
    audit = pd.read_csv(ds.file(kind, audit=True), float_precision="round_trip", low_memory=False)
    if not rows[KEYS].equals(audit[KEYS]) or not audit.status.eq("completed").all():
        raise ValueError(f"missing or unaligned observations for {kind}")
    combined = derive(kind, rows.join(audit.drop(columns=KEYS)))
    if not rows.equals(combined[rows.columns]):
        raise ValueError(f"changed measurement or functionality in {kind}")
    for name in NEW_TARGETS[kind]:
        if not np.isfinite(combined[name]).all():
            raise ValueError(f"missing {kind} probes for {name}")
        rows[name] = combined[name]
    if tuple(m for m in rows if m in TARGETS[kind]) != TARGETS[kind]:
        raise ValueError(f"unexpected target order for {kind}")
    rows = rows[[*(m for m in rows if m != "functionality"), "functionality"]]
    write_table(rows, folder / ds.file(kind).name)


def apply_offsets(repo, folder, ds, run_id, results):
    checks, records, pins = results
    pd.DataFrame(checks).to_csv(folder / "offset_checks.csv", index=False)
    write_table(pd.DataFrame(records, columns=[*KEYS, "batch_id", "row_id", *FIELDS]), folder / "offset_samples.csv.gz")
    ds.manifest["offset_review"] = dict(run=run_id, models=pins)
    ds.manifest["benches"][TEMPLATE] = digest(repo / TEMPLATE)
    rows = ds.table("ota")
    audit = pd.read_csv(ds.file("ota", audit=True), float_precision="round_trip", low_memory=False)
    if not rows[KEYS].equals(audit[KEYS]):
        raise ValueError("misaligned OTA audit")
    values = offset_values(folder, ds.manifest, rows, audit)
    if (rows.loc[values.index, "offset_v"].notna().any()
            or not audit.loc[values.index, "offset_v_reason"].eq("below_dc_resolution").all()):
        raise ValueError("refusing to overwrite an existing offset")
    accepted = values.dropna()
    rows.loc[accepted.index, "offset_v"] = accepted
    audit.loc[accepted.index, "offset_v_reason"] = np.nan
    links = retune("ota", rows, ds.variables("ota"))
    audit[links.columns] = links
    write_table(rows, folder / ds.file("ota").name)
    write_table(audit, folder / ds.file("ota", audit=True).name)
    print(f"{len(accepted)} of {len(values)} weak OTA offsets confirmed", flush=True)


def publish(repo, work, run_id, staged, jobs):
    """Replay the checked DC run, add three derived targets and repin the two releases together."""
    results = run(repo, work, run_id, jobs, verify=True)
    datasets = [Dataset(phase, work / "data/releases") for phase in PHASES]
    with ProcessPoolExecutor(jobs) as pool:
        additions = []
        for ds in datasets:
            folder = staged / ds.phase
            shutil.copytree(ds.folder, folder)
            for kind in ds.categories:
                if kind in NEW_TARGETS:
                    additions.append(pool.submit(append_metrics, ds, folder, kind))
        apply_offsets(repo, staged / "phase1", datasets[0], run_id, results)
        for task in additions:
            task.result()
    for ds in datasets:
        finish(staged / ds.phase, ds.manifest, jobs)
