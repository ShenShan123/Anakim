"""Select a frozen transfer recipe and compare pooled adaptation on the original eight cells."""

import argparse
from dataclasses import asdict
from pathlib import Path

import numpy as np
import pandas as pd
import torch

from refine_performance import REFERENCE, SEED, selection_stats, tasks_and_schema
from report_axes import restore
from report_critical import final_curves
from report_focus import export
from report_precision import same_population
from transfer_axes import REPO, ROOT, SENSITIVITY, verify_tasks
from anakim.dataset.files import read
from anakim.dataset.focus import inventory
from anakim.dataset.joint import MANIFESTS
from anakim.dataset.transfer import BUDGETS
from anakim.evaluation.axes import Inference, load_frozen, rank_recipes, score
from anakim.evaluation.calibration import train_calibrator
from anakim.evaluation.joint import subset
from anakim.pdk.catalog import digest
from anakim.simulation.qualification import write_json
from anakim.training.paired import save_checkpoint

AXES = ("technology", "topology")
CANDIDATES = ("focused", "rebalance", "short", "matched", "causal", "drive",
              "matched_outputs", "matched_drive", "matched_both", "matched_pmos")
STEPS = (32, 128, 512)
PREVIOUS = REPO / "docs/performance/axes"


def fit_path(args, run):
    return args.control if run == "focused" else args.fits


def study_fits(args, rosters, seed, runs):
    """Check the training contract, full source coverage and matched schedule controls."""
    records, frames = [], []
    for axis, roster in rosters.items():
        for run in runs:
            path = fit_path(args, run)
            _, info = restore(path, axis, seed, run, roster, "cpu")
            data = pd.read_csv(path / axis / str(seed) / run / "validation.csv", float_precision="round_trip")
            stats = selection_stats(data)
            if (info["sampled_pvts"] != 3 * roster.train.sum() or info["sampled_designs"] != roster.train.sum()
                    or any(not np.isclose(info[k], v) for k, v in stats.items())):
                raise ValueError(f"partial coverage or changed validation for {axis}/{seed}/{run}")
            keys = ("sampled_designs", "sampled_pvts", "parameters", "train_seconds", "evaluation_seconds",
                    "checks", "empty_tasks", "episodes", "parent", "checkpoint", "scores", "short_updates",
                    "downweighted", "weight", "mask")
            records.append(dict(axis=axis, seed=seed, run=run, **asdict(Inference()), **stats,
                                **{k: info.get(k) for k in keys}, **info["tasks"]))
            frames.append(data.assign(method=f"{axis}-{run}-{seed}", axis=axis, seed=seed, run=run))
    fits = pd.DataFrame(records)
    metrics = pd.concat(frames, ignore_index=True)
    same_population(metrics, "method")
    for axis, part in fits.groupby("axis"):
        if axis in AXES and part.parent.notna().any():
            raise ValueError("single-axis comparisons require independent pretraining")
        for block in (("focused", "drive", "causal", *SENSITIVITY),
                      ("matched", "matched_drive", "matched_outputs", "matched_both")):
            if part[part.run.isin(block)].episodes.nunique() > 1:
                raise ValueError("episode mismatch in a controlled comparison")
    return fits, metrics


def stack(model, norm, tasks, k, device, checkpoints, *, validation_only):
    cells = [subset(t.cell, t.cell.indices("train")[:k]) for t in tasks]
    for calibrated, details in train_calibrator(model, norm, cells, device, checkpoints):
        rows, checks = next(score(calibrated, norm, tasks, k, device, validation_only=validation_only))
        yield rows.assign(updates=details["updates"]), {**checks, **details}


def select(args, rosters, tasks, device):
    fits, metrics = study_fits(args, rosters, SEED, (*CANDIDATES, *SENSITIVITY))
    export(fits, args.out / "fits.csv")
    export(metrics, args.out / "validation.csv.gz")
    run = rank_recipes(fits[fits.run.isin(CANDIDATES)], AXES).iloc[0].run
    print("Selected on frozen validation", run, flush=True)
    # Calibration is always a separate support-trained comparison. It cannot select the main fit.
    records = []
    for axis, roster in rosters.items():
        for name in dict.fromkeys(("focused", run)):
            model, _ = restore(fit_path(args, name), axis, SEED, name, roster, device)
            norm = Inference().configure(model, device)
            for frame, checks in stack(model, norm, tasks, 100, device, STEPS, validation_only=True):
                records.append(dict(axis=axis, seed=SEED, run=name, **asdict(Inference()),
                                    **selection_stats(frame), **checks, lr=.002, mixed=False))
    table = pd.DataFrame(records)
    export(table, args.out / "calibration.csv")
    steps = int(rank_recipes(table[table.run.eq(run)], AXES, adaptation=True).iloc[0].updates)
    decision = dict(run=run, inference=asdict(Inference()), calibration_steps=steps,
                    manifests=MANIFESTS, queries=digest(REFERENCE),
                    fits=digest(args.out / "fits.csv"), calibration=digest(args.out / "calibration.csv"))
    write_json(args.out / "selection.json", decision)
    print("Locked validation choice", decision, flush=True)
    return decision


def evaluate_axis(args, axis, roster, tasks, choice, device):
    if device.startswith("cuda"):
        torch.cuda.set_device(device)
    frames, costs, hashes = [], [], {}
    run = choice["run"]
    for seed in (SEED, SEED + 1):
        model, info = restore(fit_path(args, run), axis, seed, run, roster, device)
        path = args.out / f"{axis}-{seed}.pt"
        save_checkpoint(path, dict(model=model.cpu().state_dict(), job=info["job"], axis=axis,
                                   inference=choice["inference"], manifests=MANIFESTS,
                                   checkpoint=info["checkpoint"]))
        hashes[path.name] = digest(path)
        model, norm = load_frozen(path, device, axis=axis)
        for recipe in ("frozen", "stack", "pooled"):
            method = f"{axis}-{recipe}-{seed}"
            for k in BUDGETS:
                if recipe == "stack" and k:
                    steps = max(1, round(choice["calibration_steps"] * (k / 100) ** 1.5))
                    rows, checks = next(stack(model, norm, tasks, k, device, (steps,), validation_only=False))
                else:
                    steps = round(1024 * (k / 100) ** 1.5) if recipe == "pooled" else 0
                    rows, checks = next(score(model, norm, tasks, k, device, validation_only=False,
                                              checkpoints=(steps,) if steps else (), lr=.00005))
                frames.append(rows.assign(method=method, axis=axis, seed=seed, recipe=recipe))
                costs.append(dict(method=method, support=k, **{**checks, "updates": steps}))
            print("Evaluated", method, flush=True)
    return frames, costs, hashes


def evaluate(args, rosters, tasks, choice):
    repeat, metrics = study_fits(args, rosters, SEED + 1, tuple(dict.fromkeys(("focused", choice["run"]))))
    export(repeat, args.out / "repeat.csv")
    export(metrics, args.out / "repeat-validation.csv.gz")
    devices = args.device.split(",")
    jobs = [(args, axis, roster, tasks, choice, devices[i % len(devices)])
            for i, (axis, roster) in enumerate(rosters.items())]
    if len(devices) == 1:
        panels = [evaluate_axis(*job) for job in jobs]
    else:
        from multiprocessing import get_context
        with get_context("spawn").Pool(len(jobs)) as pool:
            panels = pool.starmap(evaluate_axis, jobs)
    frames, costs, hashes = [], [], {}
    for scores, timings, weights in panels:
        frames.extend(scores)
        costs.extend(timings)
        hashes.update(weights)
    data = pd.concat(frames, ignore_index=True)
    prior = read(PREVIOUS / "evaluation.json")
    old = PREVIOUS / "metrics.csv.gz"
    if (prior["manifests"] != MANIFESTS or prior["queries"] != digest(REFERENCE) or prior["metrics"] != digest(old)
            or len(data) != 12 * 2 * 40 * len(BUDGETS) or any(r["checks"] != 8 for r in costs)):
        raise ValueError("incomplete comparison or changed reference")
    history = pd.read_csv(old)
    same_population(pd.concat([data, history], ignore_index=True), "method")
    export(data, args.out / "metrics.csv.gz")
    export(final_curves(data), args.out / "curves.csv")
    export(pd.DataFrame(costs), args.out / "cost.csv")
    write_json(args.out / "evaluation.json", dict(selection=digest(args.out / "selection.json"),
               weights=hashes, prior=digest(old), metrics=digest(args.out / "metrics.csv.gz"),
               device=args.device, torch=str(torch.__version__), checks=sum(r["checks"] for r in costs)))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--fits", type=Path, required=True)
    parser.add_argument("--control", type=Path, required=True, help="previous transfer_axes.py fits")
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--device", default="cpu", help="one device or a comma-separated pair for evaluation")
    parser.add_argument("--test", action="store_true", help="require the repeat and score the locked choice")
    args = parser.parse_args()
    device = args.device.split(",")[0]
    if device.startswith("cuda"):
        torch.cuda.set_device(device)
    args.out.mkdir(parents=True, exist_ok=True)
    tasks, schema, _ = tasks_and_schema(ROOT / "data/releases")
    verify_tasks(tasks, schema)
    rosters = {axis: inventory(ROOT / "data/releases", axis=axis)[3] for axis in AXES}
    choice = select(args, rosters, tasks, device)
    if args.test:
        evaluate(args, rosters, tasks, choice)


if __name__ == "__main__":
    main()
