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
from anakim.dataset.performance import ONCE
from anakim.dataset.phases import TRANSFER_HOLDOUTS, transfer_sources
from anakim.dataset.unified import CELL, qualify, split_ids
from anakim.pdk.catalog import digest
from anakim.simulation.qualification import write_json
from unify_dataset import panel_ids
from report_tuning import write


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
    columns = ["design_id", "topology", "pdk", *fields]
    observed = ds.table(category, columns).drop_duplicates().set_index("design_id", verify_integrity=True)
    ports = ds._ports(category, ["design_id"])
    if ports is not None and observed.duplicated(keep=False).loc[ports.design_id.unique()].any():
        raise ValueError(f"port repeats an existing sizing in {category}")
    sizes = pd.DataFrame(picked.sizing.map(json.loads).tolist(), index=picked.design_id, columns=fields)
    if len(sizes):
        pd.testing.assert_frame_equal(observed.loc[sizes.index, fields], sizes, check_dtype=False, check_exact=True)
    per_design = sum(1 if name in ONCE else 3 for name in ds.targets(category))
    summary = dict(category=category, designs=len(designs), candidates=len(picked),
                   partial=int((~designs.complete).sum()), eligible=len(designs) * per_design,
                   missing=int(designs.missing_metrics.sum()),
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
    counts = pd.DataFrame(summaries)
    coverage = pd.read_csv(ds.folder / "coverage.csv").set_index("category")
    tops = ds.topologies.groupby("category")
    expected = pd.DataFrame(dict(designs=counts.set_index("category").designs, topologies=tops.size(),
                                 qualified=tops.qualified.sum(), all_seven=tops.working.apply(lambda s: s.eq(7).sum())))
    kits = ds.cells.groupby(["category", "pdk"]).working.sum().unstack()
    pd.testing.assert_frame_equal(coverage, expected.join(kits).sort_index())
    return counts


def changes(ds, previous):
    """Compare selections, including full passes earned by completing the same design."""
    prior = pd.read_csv(previous / "cells.csv.gz")
    before = qualify(prior, ds.load("models")).set_index("topology")
    after = ds.topologies.set_index("topology")
    if not before.index.equals(after.index) or (before.qualified & ~after.qualified).any():
        raise ValueError("changed topology roster or lost a qualification")
    fields = ["candidate_id", "status", "designs"]
    old = prior.set_index(CELL, verify_integrity=True)
    new = ds.cells.set_index(CELL, verify_integrity=True)
    pd.testing.assert_index_equal(old.index, new.index)
    if (old[list(MINIMUM)] & ~new[list(MINIMUM)]).any().any() or (old.designs > new.designs).any():
        raise ValueError("lost an operating candidate, pass or design")
    selected = new.working & (old.candidate_id.ne(new.candidate_id) | old.status.ne(new.status))
    result = old.loc[selected, fields].add_prefix("previous_").join(new.loc[selected, fields + ["source"]])
    result = result.reset_index()
    result["previously_qualified"] = result.topology.map(before.qualified)
    result["qualified"] = result.topology.map(after.qualified)
    return result


def followup(ds, evidence, attempts):
    """Reconcile the exact sizing and partial-measurement populations independently of qualification."""
    search = pd.read_csv(evidence / "search.csv.gz").set_index(CELL, verify_integrity=True)
    trials = pd.read_csv(evidence / "search/trials.csv.gz")
    pd.testing.assert_series_equal(trials.groupby(CELL).size(), search["count"].sort_index(), check_names=False)
    cells = ds.cells.set_index(CELL)
    gaps = search[search.goal.eq("working")]
    if len(cells[~cells.working].index.difference(gaps.index)):
        raise ValueError("lost a previously confirmed cell")
    recovered = cells.loc[gaps.index].working.sum()
    improved = pd.read_csv(evidence / "changes.csv.gz").set_index(CELL, verify_integrity=True)
    observed = ["candidate_id", "status", "designs", "source"]
    pd.testing.assert_frame_equal(improved[observed], cells.loc[improved.index, observed])
    if (improved.previous_candidate_id.isna().sum() != recovered
            or improved.designs.sub(improved.previous_designs).sum() != ds.designs - 2337388):
        raise ValueError("incomplete candidate changes")
    promoted = improved[~improved.previously_qualified & improved.qualified]
    repeats = {}
    for name in ("near", "disputed", "pairs"):
        roster = pd.read_csv(evidence / (name + ".csv.gz")).set_index(CELL, verify_integrity=True)
        repeated = pd.read_csv(evidence / name / "trials.csv.gz")
        pd.testing.assert_series_equal(repeated.groupby(CELL).size(), roster["count"].sort_index(), check_names=False)
        repeats[name] = dict(cells=len(roster), settings=len(repeated), completed=int(repeated.checked.eq(3).sum()))
    rosters = [pd.read_csv(p) for p in sorted(evidence.glob("*/designs.csv"))]
    roster = pd.concat(rosters, ignore_index=True).set_index("design_id", verify_integrity=True)
    source = pd.concat([pd.read_csv(ds.folder.parent / part / "design_checks.csv") for part in MANIFESTS])
    outcomes = pd.concat([pd.read_csv(ds.folder.parent / part / "outcomes.csv") for part in MANIFESTS])
    cases = pd.read_csv(evidence / "source/cases.csv.gz")
    coverage = pd.read_csv(evidence / "source/coverage.csv.gz").set_index("category")
    expected = (source.designs - source.complete).groupby(source.category).sum()
    pd.testing.assert_series_equal(coverage.designs.sort_index(), expected[expected.gt(0)], check_names=False)
    initial = cases[~cases.batch.str.contains("-retry")]
    verified = cases[cases.excluded.isna()]
    unresolved = cases[cases.batch.str.contains("-single") & cases.excluded.notna()]
    if (initial.missing.sum() != outcomes.missing.sum() or not unresolved.rows.eq(1).all()
            or verified.missing.sum() + unresolved.missing.sum() != initial.missing.sum()
            or verified.rows.sum() + len(unresolved) != initial.rows.sum()
            or coverage.checked_values.sum() != verified.missing.sum() or (coverage.checked_all > coverage.checked).any()
            or (verified.finite_on_repeat > verified.missing).any()):
        raise ValueError("source observations differ from the original masks")
    parts = []
    for category in ds.categories:
        extra = ds._ports(category, ["design_id", "temperature_c", *ds.targets(category)])
        if extra is None:
            continue
        missing = extra[list(ds.targets(category))].isna()
        for field in set(ONCE).intersection(missing):
            missing[field] &= extra.temperature_c.eq(25)
        parts.append(missing.sum(axis=1).groupby(extra.design_id).sum())
    after = pd.concat(parts, verify_integrity=True)
    if (len(after[after.gt(0)].index.difference(roster.index)) or len(roster.index.difference(after.index))
            or (after.loc[roster.index] > roster.missing).any()):
        raise ValueError("unaccounted partial port design")
    current = {"search", *repeats, "source", *(p.parent.name for p in evidence.glob("*/designs.csv"))}
    costs = {name: dict(attempts=len(logs), seconds=round(logs.seconds.sum(), 3))
             for name, logs in attempts.groupby("campaign") if name in current}
    return dict(search_cells=len(gaps), recovered=int(recovered), settings=len(trials),
                newly_qualified=int(promoted.index.get_level_values("topology").nunique()),
                completed=int(trials.checked.eq(3).sum()), repeats=repeats,
                upgrades=int((improved.previous_candidate_id.notna() & improved.status.eq("full")).sum()),
                partial_ports=len(roster), port_blanks=int(roster.missing.sum()),
                filled=int(roster.missing.sum() - after.sum()), completed_ports=int(after.loc[roster.index].eq(0).sum()),
                partial_source=int((source.designs - source.complete).sum()), source_points=int(initial.rows.sum()),
                source_blanks=int(initial.missing.sum()), source_checked=int(verified.missing.sum()),
                source_designs_checked=int(coverage.checked.sum()), source_designs_all=int(coverage.checked_all.sum()),
                unverified=unresolved.groupby("excluded").missing.sum().to_dict(),
                finite_on_repeat=int(verified.finite_on_repeat.sum()), costs=costs)


def report(ds, evidence, counts):
    logs = [*evidence.glob("*/attempts.csv.gz"), *evidence.glob("*/fine-attempts.csv.gz"),
            *evidence.glob("*/ac-*-runs.csv.gz")]
    attempts = pd.concat([pd.read_csv(p).assign(campaign=p.parent.name) for p in sorted(logs)])
    record = dict(sources=MANIFESTS, catalog=digest(ds.folder / "manifest.json"),
                  limits=ds.manifest["limits"], queries=digest(REPO / "docs/performance/challenge/queries.json"),
                  original_screen=digest(evidence / "audit.json"),
                  attempts=len(attempts), simulator_seconds=round(attempts.seconds.sum(), 3),
                  all_seven=int(ds.topologies.working.eq(7).sum()), qualified=int(ds.topologies.qualified.sum()),
                  populations=counts.to_dict("records"),
                  sha256={str(p.relative_to(evidence)): digest(p) for p in sorted(evidence.glob("*/*.csv.gz"))})
    for roster in ("unresolved.csv", "fine.csv", "search.csv.gz", "near.csv.gz", "disputed.csv.gz", "pairs.csv.gz"):
        record["sha256"][roster] = digest(evidence / roster)
    record["sha256"]["changes.csv.gz"] = digest(evidence / "changes.csv.gz")
    for path in sorted(evidence.glob("*/designs.csv")):
        record["sha256"][str(path.relative_to(evidence))] = digest(path)
    record["round"] = followup(ds, evidence, attempts)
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
    parser.add_argument("--previous", type=Path, help="compare with the previous unified catalog")
    parser.add_argument("--write", action="store_true", help="save the checked populations and hashes")
    args = parser.parse_args()
    ds = Dataset(root=REPO / "data/releases")
    folder = REPO / "docs/dataset/ports"
    if args.previous:
        updated = changes(ds, args.previous)
        if args.write:
            write(folder, "changes", updated)
        else:
            pd.testing.assert_frame_equal(updated, pd.read_csv(folder / "changes.csv.gz"))
    record = report(ds, folder, audit(ds, args.jobs))
    if args.write:
        write_json(folder / "tuning.json", record)
    elif record != read(folder / "tuning.json"):
        raise ValueError("unified audit changed")
