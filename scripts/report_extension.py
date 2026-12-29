"""Summarize the appended HSPICE rows and verify the unchanged eight transfer tasks."""

import argparse
from dataclasses import replace
import os
from pathlib import Path
import sys
from types import SimpleNamespace

import pandas as pd

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.endpoints import COORDINATES, coordinates
from anakim.dataset.extension import appended_rows
from anakim.dataset.files import read
from anakim.dataset.focus import AXES, inventory, split_roster
from anakim.dataset.joint import MANIFESTS, fingerprint
from anakim.dataset.performance import FINAL_TARGETS, ONCE
from anakim.dataset.transfer import BUDGETS
from anakim.evaluation.support import select
from anakim.pdk.catalog import digest
from anakim.simulation.icsprout55 import KIT
from anakim.simulation.qualification import write_json
from anakim.training.paired import FULL_LENGTH, episodes
from transfer_axes import LONG, RUNS, SEED


def count_cells(ds):
    prior = ds.manifest["extension"]["prior_tables"]
    for kind in ds.categories:
        table = appended_rows(ds.file(kind), prior)
        fields = list(FINAL_TARGETS[kind])
        for (top, pdk, split), group in table.groupby(["topology", "pdk", "split"]):
            measured = group[fields].notna()
            eligible = measured.size - sum(f in ONCE for f in fields) * group.temperature_c.ne(25).sum()
            failed = group.functionality.eq("nonfunctional")
            counts = int(measured.sum().sum())
            yield dict(phase=ds.phase, category=kind, topology=top, pdk=pdk, split=split,
                       designs=group.design_id.nunique(), observations=len(group),
                       nonfunctional=failed.sum(), measured=counts, missing=eligible-counts,
                       from_nonfunctional=measured.loc[failed].sum().sum())


def verify_targets(ds, targets):
    """Rebuild kernel-herding prefixes from sizing alone and hash all split IDs."""
    pins = read(REPO / "docs/performance/challenge/queries.json")
    models = ds.load("models")
    for kind, group in targets.groupby("category"):
        fields = ["design_id", "split", "topology", "pdk", "temperature_c", "vdd_v", "corner", *ds.variables(kind)]
        rows = ds.table(kind, fields)
        nominal = rows[rows.temperature_c.eq(25)].sort_values("design_id")
        for row in group.itertuples():
            data = nominal[nominal.topology.eq(row.topology) & nominal.pdk.eq(row.pdk)]
            parts = {s: fingerprint(frame.design_id) for s, frame in data.groupby("split")}
            train = data[data.split.eq("train")]
            x = coordinates(train, models[row.pdk], train.iloc[0], kind, multi=True)
            order = select(x[:, :COORDINATES], max(BUDGETS), "herding")
            ids = train.design_id.to_numpy()[order]
            actual = dict(partitions=parts, support={str(k): fingerprint(ids[:k]) for k in BUDGETS})
            if pins.pop(f"{row.topology}/{row.pdk}") != actual:
                raise ValueError(f"changed {kind} transfer panel on {row.pdk}")
    if pins:
        raise ValueError("missing original transfer tasks")


def check_schedule(axis, active, datasets):
    """Replay task indices from the actual cell order and train counts, without fitting a model."""
    recipe = {"joint": "uniform", "deployment": "focused"}.get(axis, "matched_drive")
    job, weights = RUNS[recipe]
    budgets = (*BUDGETS, 100, 100) if recipe in LONG else BUDGETS
    groups = {k: frame.sort_values(["topology", "pdk"]) for k, frame in active.groupby("category")}
    cells = [SimpleNamespace(kind=k, topology=c.topology, pdk=c.pdk, ids=range(c.train))
             for ds in datasets for k in ds.categories for c in groups[k].itertuples()]
    cells.sort(key=lambda c: len(c.ids) < FULL_LENGTH)
    for seed in (SEED, SEED + 1):
        plan, counts = episodes(cells, replace(job, seed=seed), cover_short=True,
                                category_weight=weights, budgets=budgets)
        if (counts["sampled_designs"] != active.train.sum() or counts["sampled_pvts"] != 3 * active.train.sum()
                or plan.size(0) != job.steps):
            raise ValueError(f"incomplete training coverage for {axis}/{seed}")
        yield dict(axis=axis, seed=seed, recipe=recipe, steps=job.steps, **counts)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, required=True)
    args = parser.parse_args()
    root = Path(os.getenv("ANAKIM_WORKDIR") or REPO) / "data/releases"
    datasets, graphs, held, sources, targets = inventory(root, axis="deployment")
    verify_targets(datasets[0], targets)
    roster = pd.concat([sources, targets], ignore_index=True)
    args.out.mkdir(exist_ok=True, parents=True)
    added = pd.DataFrame(r for ds in datasets for r in count_cells(ds))
    if set(added[added.pdk.eq(KIT)].category) != FINAL_TARGETS.keys():
        raise ValueError("new process is missing a category")
    records, operating, schedules = [], [], []
    for ds in datasets:
        runs = {r for c in ds.manifest["extension"]["campaigns"].values() for r in (c["run"], *c["reuse"])}
        points = ds.load("conditions")
        for step, filename in (("pilot", "extension_pilot.csv"), ("grid", "attempts.csv")):
            attempts = pd.read_csv(ds.folder / filename, low_memory=False)
            if step == "grid":
                attempts = attempts[attempts.run_id.isin(runs)]
            attempts["pdk"] = attempts.condition_id.map(lambda cid: points[cid]["pdk"])
            for (pdk, status), rows in attempts.groupby(["pdk", "status"]):
                records.append(dict(phase=ds.phase, stage=step, pdk=pdk, status=status, attempts=len(rows),
                                    seconds=round(rows.elapsed_s.sum(), 3), warnings=rows.warnings.sum()))
    for axis in AXES:
        active, query = split_roster(roster, graphs, held, axis=axis)
        if axis == "joint":
            fields = ["phase", "category", "topology", "pdk", "train"]
            active[fields].assign(cluster=active.topology.map(lambda t: graphs[t]["cluster"])).to_csv(
                args.out / "sources.csv.gz", index=False, compression={"method": "gzip", "mtime": 0})
        if set(zip(query.topology, query.pdk)) != set(zip(targets.topology, targets.pdk)):
            raise ValueError("target roster changed")
        train = added[added.split.eq("train")].merge(active[["topology", "pdk"]], validate="many_to_one")
        schedules.extend(check_schedule(axis, active, datasets))
        operating.append(dict(axis=axis, categories=active.category.nunique(), topologies=active.topology.nunique(),
                              cells=len(active), train=int(active.train.sum()), observations=int(3*active.train.sum()),
                              added_train=int(train.designs.sum()), added_values=int(train.measured.sum())))
    added.to_csv(args.out / "additions.csv", index=False)
    pd.DataFrame(records).to_csv(args.out / "cost.csv", index=False)
    pd.DataFrame(schedules).to_csv(args.out / "sampling.csv", index=False)
    write_json(args.out / "audit.json", dict(manifests=MANIFESTS, studies=operating,
               queries=digest(REPO / "docs/performance/challenge/queries.json"),
               cells=digest(args.out / "additions.csv"), cost=digest(args.out / "cost.csv"),
               sampling=digest(args.out / "sampling.csv"), sources=digest(args.out / "sources.csv.gz")))
    print(added.groupby("pdk").sum(numeric_only=True).to_string())
    print(pd.DataFrame(operating).to_string(index=False))


if __name__ == "__main__":
    main()
