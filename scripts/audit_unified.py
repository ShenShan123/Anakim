"""Recount the merged category tables, candidate quality and ID assignments for both transfer tests."""

import argparse
import json
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
import sys

import pandas as pd

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset import Dataset
from anakim.dataset.endpoints import TEST_PDKS
from anakim.dataset.files import read
from anakim.dataset.joint import MANIFESTS, fingerprint
from anakim.dataset.operation import MINIMUM
from anakim.dataset.phases import TRANSFER_HOLDOUTS, transfer_sources
from anakim.dataset.unified import CELL, qualify, split_ids
from anakim.pdk.catalog import digest
from anakim.simulation.qualification import write_json
from unify_dataset import panel_ids


def category_check(ds, category, panel, graphs):
    designs = ds.design_status(category)
    if (not designs.design_id.is_unique or len(designs) != ds.manifest["categories"][category]
            or designs.unknown_points.ne(0).any()):
        raise ValueError(f"incomplete or duplicated designs in {category}")
    cells = ds.cells[ds.cells.category.eq(category)]
    counts = designs.groupby(CELL[1:]).size()
    actual = cells.loc[cells.designs.gt(0)].set_index(CELL[1:]).designs
    pd.testing.assert_series_equal(counts.sort_index(), actual.sort_index(), check_names=False)
    picked = cells[cells.working].rename(columns={"candidate_id": "design_id"})
    checked = picked.merge(designs, on=["design_id", "topology", "pdk"], validate="one_to_one",
                           suffixes=("", "_observed"))
    if len(checked) != len(picked) or any((checked[k] & ~checked[k + "_observed"]).any() for k in MINIMUM):
        raise ValueError(f"uncorroborated candidate in {category}")
    fields = list(ds.variables(category))
    observed = ds.table(category, ["design_id", *fields]).drop_duplicates().set_index("design_id", verify_integrity=True)
    sizes = pd.DataFrame(picked.sizing.map(json.loads).tolist(), index=picked.design_id, columns=fields)
    if len(sizes):
        pd.testing.assert_frame_equal(observed.loc[sizes.index], sizes, check_dtype=False, check_exact=True)
    summary = dict(category=category, designs=len(designs), candidates=len(picked),
                   **{name: int(designs[name].sum()) for name in MINIMUM})
    held = panel[panel.category.eq(category)].drop(columns="category")
    for axis in ("technology", "topology"):
        roles = split_ids(designs, axis, held, graphs, TEST_PDKS)
        eligible = (~roles.pdk.isin(TEST_PDKS) if axis == "technology" else
                    roles.topology.isin(transfer_sources(graphs, TRANSFER_HOLDOUTS)))
        if not eligible.equals(roles.split_id.eq("source")):
            raise ValueError("source exclusion mismatch")
        summary[axis] = int(eligible.sum())
        summary[axis + "_ids"] = fingerprint(roles.loc[eligible, "design_id"].sort_values())
    return summary, designs.design_id.to_list()


def audit(ds, workers):
    if (ds.manifest["sources"] != MANIFESTS or set(ds.manifest["test_pdks"]) != set(TEST_PDKS)
            or ds.manifest["limits"] != digest(REPO / "configs/performance_limits.csv")):
        raise ValueError("changed inputs or holdouts")
    panel = pd.read_csv(ds.folder / "test_ids.csv.gz", dtype={"support_rank": "Int64"})
    pd.testing.assert_frame_equal(panel, panel_ids().reset_index(drop=True))
    graphs = ds.load("graphs")
    if (set(graphs) != set(ds.topologies.topology) or ds.cells.candidate_id.dropna().duplicated().any()
            or not ds.cells.topology.map({k: g["class"] for k, g in graphs.items()}).eq(ds.cells.category).all()):
        raise ValueError("invalid cell catalog")
    pd.testing.assert_frame_equal(qualify(ds.cells, ds.load("models")), ds.topologies)
    conditions = ds.load("conditions")
    for kind in ds.categories:
        if tuple(ds.manifest["variables"][kind]) != ds.variables(kind):
            raise ValueError(f"wrong sizing schema in {kind}")
        extra = ds._ports(kind, ["condition_id", "topology", "pdk", "corner", "temperature_c", "vdd_v"])
        if extra is not None:
            for row in extra.itertuples(index=False):
                point = conditions[row.condition_id]
                if any(point[k] != getattr(row, k) for k in extra):
                    raise ValueError(f"unmatched condition for {row.topology}")
    graphs = {t: {"cluster": g["cluster"]} for t, g in graphs.items()}
    summaries, seen = [], set()
    with ProcessPoolExecutor(workers) as pool:
        jobs = [pool.submit(category_check, ds, kind, panel, graphs) for kind in ds.categories]
        for future in jobs:
            summary, ids = future.result()
            if seen.intersection(ids):
                raise ValueError("duplicate design across categories")
            seen.update(ids)
            summaries.append(summary)
    if len(seen) != ds.designs:
        raise ValueError("wrong unified design count")
    return pd.DataFrame(summaries)


def report(ds, evidence, counts):
    logs = [pd.read_csv(path) for path in sorted(evidence.glob("*/attempts.csv.gz"))]
    logs.extend(pd.read_csv(path) for path in sorted(evidence.glob("*/ac-*-runs.csv.gz")))
    attempts = pd.concat(logs)
    record = dict(sources=MANIFESTS, catalog=digest(ds.folder / "manifest.json"),
                  limits=ds.manifest["limits"], queries=digest(REPO / "docs/performance/challenge/queries.json"),
                  original_screen=digest(evidence / "audit.json"),
                  attempts=len(attempts), simulator_seconds=round(attempts.seconds.sum(), 3),
                  all_seven=int(ds.topologies.working.eq(7).sum()), qualified=int(ds.topologies.qualified.sum()),
                  populations=counts.to_dict("records"),
                  sha256={str(p.relative_to(evidence)): digest(p) for p in sorted(evidence.glob("*/*.csv.gz"))})
    for roster in ("unresolved.csv", "fine.csv"):
        record["sha256"][roster] = digest(evidence / roster)
    disputed = pd.read_csv(evidence / "missing/waves.csv.gz", usecols=[*CELL, "trace_agrees"])
    repeated = pd.read_csv(evidence / "fine.csv").set_index(CELL)
    if len(repeated.index.difference(disputed[~disputed.trace_agrees].set_index(CELL).index)):
        raise ValueError("finer replay lacks a disputed trace")
    initial = pd.read_csv(evidence / "missing/trials.csv.gz")
    incomplete = initial[initial.checked.lt(3)][CELL].drop_duplicates().sort_values(CELL)
    pd.testing.assert_frame_equal(incomplete.reset_index(drop=True), pd.read_csv(evidence / "unresolved.csv"))
    again = pd.read_csv(evidence / "isolation/trials.csv.gz")[CELL].drop_duplicates().sort_values(CELL)
    pd.testing.assert_frame_equal(again.reset_index(drop=True), incomplete.reset_index(drop=True))
    print(counts[["designs", "candidates", "technology", "topology"]].sum())
    print("all seven", record["all_seven"], "qualified", record["qualified"])
    return record


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--jobs", type=int, default=4)
    parser.add_argument("--write", action="store_true", help="save the checked populations and hashes")
    args = parser.parse_args()
    ds = Dataset(root=REPO / "data/releases")
    folder = REPO / "docs/dataset/ports"
    record = report(ds, folder, audit(ds, args.jobs))
    if args.write:
        write_json(folder / "tuning.json", record)
    elif record != read(folder / "tuning.json"):
        raise ValueError("unified audit changed")
