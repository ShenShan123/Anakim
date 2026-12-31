"""Paired tests of SKY130 wiring diversity, with separate category exclusions."""

import argparse
from dataclasses import asdict
from hashlib import sha256
from pathlib import Path
import sys

import numpy as np
import pandas as pd
import torch

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.focus import INDEPENDENT, critical_rows, critical_tasks, focused_transfer, inventory
from anakim.dataset.operation import require_quality, study_counts
from anakim.dataset.transfer import BUDGETS
from anakim.design.scale import transistor_count
from anakim.evaluation.focus import require_panel
from anakim.evaluation.paired import evaluate
from anakim.evaluation.support import herd
from anakim.pdk.catalog import digest
from anakim.simulation.qualification import write_json
from anakim.training.metric import MetricNormalization
from anakim.training.paired import episodes, source_ids, train, training_cells, training_grids
from report_focus import export
from transfer_axes import ROOT, RUNS, SEED, initialize, study_job, verify_tasks

FAMILIES = ("biasref", "gainstage", "passbank", "samplebank")
EXCLUSIONS = {"omit_all": FAMILIES, **{"omit_" + k: (k,) for k in FAMILIES}}
ARMS = ("full", "thin_all", *FAMILIES, *EXCLUSIONS)
RECIPE = "matched_both"
SCHEDULE = (*BUDGETS, 100, 100)


def reduced_quality(datasets, omitted):
    """Every omitted cell is a SKY130-only source in both studies. Leave the release intact."""
    # The historical one-per-size replay uses a parent release without these thresholds.
    from anakim.dataset.operation import MINIMUM

    fields = ["designs", *MINIMUM, "unknown_points"]
    checks = pd.concat([pd.read_csv(ds.folder / "design_checks.csv") for ds in datasets])
    absent = checks[checks.topology.isin(omitted) & checks.split.eq("train")]
    if (set(absent.topology) != omitted or len(absent) != len(omitted)
            or not (absent.pdk.eq("sky130") & absent.category.isin(FAMILIES) & absent.designs.eq(8)).all()):
        raise ValueError("unexpected ablation roster")
    totals = study_counts(datasets)[0][["axis", "category", *fields]].copy()
    removed = absent.groupby("category")[fields].sum()
    for field in fields:
        totals[field] -= totals.category.map(removed[field]).fillna(0).astype(int).where(totals.axis.ne("release"), 0)
    require_quality(totals)
    return totals


def representatives(cells, roster, graphs, seed, *, proportional=False):
    """Hash within category and transistor count, preserving the one-per-size replay by default."""
    small = roster[(roster.pdk == "sky130") & roster.category.isin(FAMILIES)
                   & ~roster.topology.duplicated(keep=False)
                   & (roster.train == 8) & (roster.validation == 2) & (roster.test == 2)]
    names = set(small.topology)
    groups = {}
    for i, cell in enumerate(cells):
        if cell.topology in names:
            if cell.pdk != "sky130" or len(cell.ids) != 8 or not (cell.splits == "train").all():
                raise ValueError("unexpected short source")
            size = transistor_count(graphs[cell.topology])
            groups.setdefault((cell.kind, size), []).append(i)
    if sum(map(len, groups.values())) != len(names):
        raise ValueError("incomplete SKY130 population")
    result = {}
    for indices in groups.values():
        ordered = sorted(indices, key=lambda i: sha256(f"{seed}/{cells[i].topology}".encode()).digest())
        keep = (len(indices) + 19) // 20 if proportional else 1
        result.update({i: ordered[j % keep] for j, i in enumerate(ordered)})
    return result


def treatment(cells, arm, matches):
    """A thinning contrast changes only the cell index of the affected eight-design tasks."""
    if arm not in ARMS:
        raise ValueError("unknown variant comparison")
    if arm in EXCLUSIONS:
        return [i for i, c in enumerate(cells) if c.kind not in EXCLUSIONS[arm]]
    return [matches.get(i, i) if arm == "thin_all" or c.kind == arm else i for i, c in enumerate(cells)]


def run(axis, device, out, seeds, arms, *, proportional=False):
    root = ROOT / "data/releases"
    datasets, graphs, _, _, _ = inventory(root, axis=axis)
    require_quality(study_counts(datasets)[0])
    roster = pd.concat([pd.read_csv(ds.folder / "cells.csv") for ds in datasets])
    sources, panel, schema = focused_transfer(root, "graph", axis=axis)
    tasks = list(herd(critical_tasks(panel), max(BUDGETS)))
    verify_tasks(tasks, schema)
    cells = training_cells(sources, 0, axis=axis)
    del sources
    if proportional:
        # Use the same source identities for every initialization and both studies.
        matches = representatives(cells, roster, graphs, SEED, proportional=True)
        omitted = {cells[i].topology for i, j in matches.items() if i != j}
        reduced_quality(datasets, omitted)
        arms = ("full", "proportional")
    grids = training_grids(cells, device)
    refs = list(source_ids(cells).items())
    for seed in seeds:
        if not proportional:
            matches = representatives(cells, roster, graphs, seed)
        job = study_job(axis, RECIPE, seed)
        for arm in arms:
            indices = treatment(cells, "thin_all" if arm == "proportional" else arm, matches)
            # The category exclusion redraws the usual schedule on the smaller roster.
            base = cells if arm not in EXCLUSIONS else [cells[i] for i in indices]
            plan, counts = episodes(base, job, cover_short=True, category_weight=RUNS[RECIPE][1], budgets=SCHEDULE)
            if counts["sampled_pvts"] != 3 * sum(len(c.ids) for c in base):
                raise ValueError("incomplete episode coverage")
            ids = plan[:, :, 0].numpy()
            remapped = np.asarray(indices, dtype=np.int32)[ids]
            replaced = int(np.sum(remapped != ids)) if arm not in EXCLUSIONS else None
            ids[:] = remapped
            active = sorted(set(indices))
            if set(np.unique(ids)) != set(active):
                raise ValueError("episode exposure does not match treatment")
            designs = sum(len(cells[i].ids) for i in active)
            identity = dict(refs[i] for i in active)
            contract = dict(arm=arm, axis=axis, job=asdict(job), recipe=RECIPE, sources=identity,
                            manifests=schema["manifests"], episodes=sha256(plan.numpy()).hexdigest(),
                            schedule=SCHEDULE, parent=None, initialization="scratch")
            folder = out / axis / str(seed) / arm
            folder.mkdir(exist_ok=True, parents=True)
            path = folder / "resume.pt"
            model, _ = initialize(job, axis, schema, device, identity, None)
            norm = MetricNormalization(job.mode, {}, device, job.metrics)
            torch.manual_seed(seed + 2)
            print(axis, seed, arm, designs, replaced, flush=True)
            info = train(model, grids[0], norm, plan, job, path, contract, short_grid=grids[1],
                         interval=2400, budgets=SCHEDULE)
            frame, checks = evaluate(model, norm, tasks, BUDGETS, [None], device)
            scores = critical_rows(frame).assign(axis=axis, seed=seed, method=arm, draw="herding")
            require_panel(scores)
            if checks["checks"] != len(tasks) * len(BUDGETS):
                raise ValueError("missing hidden-query checks")
            export(scores, folder / "metrics.csv.gz")
            write_json(folder / "result.json", dict(axis=axis, seed=seed, method=arm, designs=designs,
                       cells=len(active), tasks_replaced=replaced, episodes=contract["episodes"],
                       checkpoint=digest(path), metrics=digest(folder / "metrics.csv.gz"),
                       manifests=schema["manifests"], seconds=info["train_seconds"], **checks))
            del model, plan, ids, remapped


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--axis", choices=INDEPENDENT, required=True)
    parser.add_argument("--device", required=True)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--seeds", type=int, nargs="+", default=[SEED, SEED+1, SEED+2])
    parser.add_argument("--arms", choices=ARMS, nargs="+", default=ARMS)
    parser.add_argument("--proportional", action="store_true",
                        help="Compare full training to a fixed 5%% sample per SKY130 size stratum")
    args = parser.parse_args()
    if args.proportional and args.arms != ARMS:
        parser.error("--proportional defines both arms")
    if args.device.startswith("cuda"):
        torch.cuda.set_device(args.device)
    run(args.axis, args.device, args.out, args.seeds, args.arms, proportional=args.proportional)
