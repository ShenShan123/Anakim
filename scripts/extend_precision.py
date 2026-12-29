"""Check training duration and two-seed averaging on the full five-output panel."""

import argparse
from dataclasses import replace
import os
from pathlib import Path
import sys
from time import monotonic

import pandas as pd
import torch

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from refine_performance import CONTROL, METRIC, SEED, load_fit, selection_stats, tasks_and_schema
from report_focus import export
from report_precision import same_population
from anakim.dataset.files import read
from anakim.dataset.joint import MANIFESTS
from anakim.evaluation.critical import ContextGrid, Strategy
from anakim.evaluation.joint import checked
from anakim.evaluation.refinement import Recipe, evaluate_recipe, partition, physical_scores, refine
from anakim.simulation.qualification import write_json
from anakim.training.normalization import Normalization


def better(candidate, control):
    """A strict validation improvement on pass count with no losses on the aggregate checks."""
    return (candidate["passed"] > control["passed"] and candidate["pairs"] >= control["pairs"]
            and candidate["relative_mae"] <= control["relative_mae"]
            and candidate["median_mape"] <= control["median_mape"]
            and candidate["median_r2"] >= control["median_r2"])


def pair(models, tasks, recipe, device, validation_only):
    """Average two independent source seeds in the same transformed space after support-only fitting."""
    if len(models) != 2 or not recipe.updates or recipe.view != "direct":
        raise ValueError("expected two independent fits with the same adaptation recipe")
    rows = []
    for task in tasks:
        cell, splits = partition(task, validation_only)
        grid = ContextGrid(cell, device, Normalization(recipe.mode, {}, device), Strategy())
        active = [next(refine(model, recipe, grid, 100, (recipe.updates,)))[1] for model in models]

        def joint(*args):
            return .5 * (active[0](*args) + active[1](*args))

        estimate = checked(grid, joint, 100, 100)[0]
        rows.append(physical_scores(cell, estimate * cell.unit, 100, splits))
    return pd.concat(rows, ignore_index=True)


def evaluate(models, tasks, recipe, device, validation_only):
    if len(models) == 2:
        return pair(models, tasks, recipe, device, validation_only)
    return evaluate_recipe(models[0], tasks, device, recipe, validation_only=validation_only, budgets=(100,))[0]


def study(group, root, schema, tasks, device, out, test):
    base = REPO / "docs/performance/precision"
    selected = read(base / "selection.json")["neural"]
    previous = pd.read_csv(base / "metrics.csv.gz")
    previous = previous[(previous.split == "validation") & (previous.support == 100)]
    proposals = []
    if group == "ensemble":
        method = "adapted"
        jobs = [replace(CONTROL, steps=38400, seed=s) for s in (SEED, SEED+1)]
        proposals.append((method, "ensemble", "precision-duration", jobs))
    else:
        method = "frozen"
        for s, label in [(SEED, method), (SEED+1, method + "_repeat")]:
            proposals.append((label, "double_" + label, "precision-length", [replace(METRIC, steps=76800, seed=s)]))
        proposals.append((method, "homogeneous", "precision-length",
                          [replace(METRIC, steps=38400, backbone="homogeneous")]))
    recipe = Recipe(**selected[method]["recipe"])
    metadata, validation = {}, []

    def load(folder, jobs):
        models, checkpoints = [], []
        for job in jobs:
            model, actual, settings, info = load_fit(root / folder / job.name, schema, device)
            if actual != job:
                raise ValueError("unexpected comparison checkpoint")
            if group == "ensemble" and selected[method + ("_repeat" if job.seed != SEED else "")]["fit"] != job.name:
                raise ValueError("unexpected ensemble component")
            checkpoints.append(dict(fit=job.name, episodes=settings["episodes"],
                                    **{k: info[k] for k in ("parameters", "train_seconds", "checks", "empty_tasks",
                                                            "contract", "checkpoint", "scores")}))
            models.append(model)
        return models, checkpoints

    for reference, name, folder, jobs in proposals:
        models, checkpoints = load(folder, jobs)
        start = monotonic()
        scores = evaluate(models, tasks, recipe, device, True)
        stats = selection_stats(scores)
        control = selection_stats(previous[previous.method.eq(reference)])
        metadata[name] = dict(reference=reference, sources=checkpoints, validation=stats,
                              seconds=monotonic()-start, checks=8, improved=bool(better(stats, control)))
        validation.append(scores.assign(method=name))
        print(name, stats, flush=True)
    panel = pd.concat(validation, ignore_index=True)
    same_population(panel, "method")
    export(panel, out / f"{group}-validation.csv.gz")
    # One seed for the homogeneity check, so it stays on validation.
    eligible = [p for p in proposals if p[1] != "homogeneous"]
    passed = all(metadata[p[1]]["improved"] for p in eligible)
    write_json(out / f"{group}.json", dict(manifests=MANIFESTS, trials=metadata, passed=passed))
    if test and passed:
        rows = []
        for _, name, folder, jobs in eligible:
            models, _ = load(folder, jobs)
            scores = evaluate(models, tasks, recipe, device, False)
            rows.append(scores[scores.split.eq("test")].assign(method=name))
        frame = pd.concat(rows, ignore_index=True)
        same_population(frame, "method")
        export(frame, out / f"{group}-test.csv.gz")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--device", default="cpu")
    parser.add_argument("--group", choices=("ensemble", "length"), required=True)
    parser.add_argument("--test", action="store_true", help="score qualifying follow-ups on the familiar test panel")
    args = parser.parse_args()
    if args.device.startswith("cuda"):
        torch.cuda.set_device(args.device)
    root = Path(os.getenv("ANAKIM_WORKDIR") or REPO)
    args.out.mkdir(parents=True, exist_ok=True)
    tasks, schema, _ = tasks_and_schema(root / "data/releases")
    study(args.group, root / "runs/experiments", schema, tasks, args.device, args.out, args.test)


if __name__ == "__main__":
    main()
