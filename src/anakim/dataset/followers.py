"""Recover a range only when every original follower sample has two clean independent solves."""

import numpy as np
import pandas as pd

from anakim.dataset.updates import write_table
from anakim.design.retune import retune
from anakim.performance.metrics import longest_run
from anakim.simulation.followers import LIMITS, confirmed, points

KEYS = ["design_id", "condition_id"]
REGISTER = "follower_points.csv.gz"


def ranges(evidence, rows, run):
    keys = KEYS + ["sample"]
    complete = evidence.status.eq("completed")
    hashes = ["deck_sha256", "rows_sha256", "listing_sha256", "raw_sha256"]
    if (
        evidence.empty
        or evidence.batch_id.duplicated().any()
        or not evidence.run_id.eq(run).all()
        or not evidence.row_id.eq(1).all()
        or evidence.version.nunique() != 1
        or evidence.version.isna().any()
        or not evidence.status.isin(["completed", "rejected"]).all()
        or not evidence.reason.fillna("").eq("").equals(complete)
        or not evidence.value_v.notna().equals(complete)
        or not np.isfinite(evidence.value_v[complete]).all()
        or evidence[keys].isna().any().any()
        or any(not evidence[c].str.fullmatch("[0-9a-f]{64}", na=False).all() for c in hashes)
    ):
        raise ValueError("invalid follower evidence")
    info = rows.set_index(KEYS, verify_integrity=True)
    samples = {}
    for (design, cid, index), group in evidence.groupby(keys, sort=False):
        row = info.loc[(design, cid)]
        prefix = f"{row.topology}-{row.pdk}-{row.corner}-{row.temperature_c}-{row.offset}-range-s{index}-"
        values = group.value_v.dropna().tolist()
        if (
            list(group.batch_id) != [prefix + str(i) for i in range(len(group))]
            or list(group.limit.astype(float)) != list(map(float, LIMITS[: len(group)]))
            or len(values) != 2
            or not confirmed(values)
            or group.status.iloc[-1] != "completed"
        ):
            raise ValueError(f"unconfirmed follower point {prefix}")
        samples.setdefault((design, cid), {})[index] = values[0]
    if set(samples) != set(info.index) or any(set(v) != set(range(21)) for v in samples.values()):
        raise ValueError("missing or unexpected follower sample")
    result = []
    for pair, vd in info.vdd_v.items():
        output = np.array([[samples[pair][i] for i in range(21)]])
        error = np.abs(output - np.linspace(0, vd, 21)) - 0.02 * vd
        result.append(longest_run(error, vd / 20)[0])
    return np.array(result)


def restore(repo, work, run, folder, manifest, jobs):
    evidence = points(repo, work, run, jobs, replay_only=True)
    targets, audit = [
        pd.read_csv(folder / f"opamp{suffix}.csv.gz", low_memory=False, float_precision="round_trip")
        for suffix in ("", "_audit")
    ]
    if not targets[KEYS].equals(audit[KEYS]) or "follower_run" in manifest:
        raise ValueError("unexpected follower source tables")
    mask = audit.input_range_v_reason.eq("unconfirmed_operating_point")
    if not mask.equals(targets.input_range_v.isna()) or targets.output_swing_v[mask].isna().any():
        raise ValueError("unexpected range mask or missing output swing")
    rows = targets.assign(offset=targets.groupby("condition_id").cumcount()).loc[mask]
    targets.loc[mask, "input_range_v"] = ranges(evidence, rows, run)
    audit.drop(columns="input_range_v_reason", inplace=True)
    write_table(targets, folder / "opamp.csv.gz")
    # Only these two categories from the initial imports had physical measurement gaps.
    # Preserve every original label. Link to independently measured training designs in the same cell.
    for kind in ("opamp", "ldo"):
        if kind == "ldo":
            targets, audit = [
                pd.read_csv(folder / f"ldo{suffix}.csv.gz", low_memory=False, float_precision="round_trip")
                for suffix in ("", "_audit")
            ]
        if not targets[KEYS].equals(audit[KEYS]):
            raise ValueError(f"misaligned {kind} retuning inputs")
        mask = targets.topology.isin(manifest["benchmarks"]["topologies"])
        links = retune(kind, targets.loc[mask], manifest["variables"][kind])
        audit.loc[mask, links.columns] = links
        write_table(audit, folder / f"{kind}_audit.csv.gz")
    write_table(evidence, folder / REGISTER)
    manifest["follower_run"] = run


def verify(ds, expected):
    evidence = pd.read_csv(ds.folder / REGISTER, float_precision="round_trip")
    rows = ds.table(
        "opamp", [*KEYS, "topology", "pdk", "corner", "temperature_c", "vdd_v", "input_range_v", "output_swing_v"]
    )
    rows["offset"] = rows.groupby("condition_id").cumcount()
    selected = rows[pd.MultiIndex.from_frame(rows[["condition_id", "offset"]]).isin(expected)]
    if len(selected) != len(expected) or selected.output_swing_v.isna().any():
        raise ValueError("missing independent swing evidence")
    recomputed = ranges(evidence, selected, ds.manifest["follower_run"])
    if not np.array_equal(selected.input_range_v, recomputed):
        raise ValueError("recovered input range disagrees with HSPICE samples")
    return set()
