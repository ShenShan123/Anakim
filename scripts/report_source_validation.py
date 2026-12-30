"""Verify the expanded source runs and select one shared recipe on frozen validation."""

import argparse
from dataclasses import asdict, replace
from pathlib import Path

import pandas as pd
import torch

from refine_performance import REFERENCE, SEED, load_fit, selection_stats, tasks_and_schema
from report_axes import restore
from report_focus import export
from report_precision import same_population
from report_transfer_study import AXES, study_fits
from transfer_axes import BASE, REPO, ROOT, RUNS, study_job, verify_tasks
from anakim.dataset.files import read
from anakim.dataset.focus import inventory
from anakim.dataset.joint import MANIFESTS
from anakim.evaluation.axes import Inference, load_frozen, rank_recipes
from anakim.pdk.catalog import digest
from anakim.simulation.qualification import write_json
from anakim.training.paired import save_checkpoint

BASELINE = "matched_drive"
RECIPES = (BASELINE, "matched_both", "matched_drive_15", "matched_both_15")
SEEDS = (SEED, SEED + 1)


def joint(parent_run, schema, roster, seed):
    job = replace(BASE, seed=seed)
    folder = ROOT / "runs/experiments" / parent_run / job.name
    _, actual, settings, info = load_fit(folder, schema, "cpu")
    expected = {f"{r.topology}/{r.pdk}": r.train for r in roster.itertuples()}
    if actual != job or {k: v[0] for k, v in settings["sources"].items()} != expected:
        raise ValueError("unexpected joint sources")
    frame = pd.read_csv(folder / "scores.csv.gz", float_precision="round_trip").query("support == 100")
    record = dict(axis="joint", seed=seed, run="pretrain", steps=job.steps, **asdict(Inference()),
                  **selection_stats(frame))
    for key in ("train_seconds", "evaluation_seconds", "checks", "parameters", "checkpoint", "scores"):
        record[key] = info[key]
    for key in ("episodes", "sampled_designs", "sampled_pvts", "short_updates"):
        record[key] = settings[key]
    return record, frame.assign(axis="joint", seed=seed, method=f"pretrain-{seed}", run="pretrain")


def freeze(args, rosters, selected):
    weights = {}
    for axis, roster in rosters.items():
        for seed in SEEDS:
            model, info = restore(args.fits, axis, seed, selected, roster, "cpu")
            path = args.out / f"{axis}-{seed}.pt"
            save_checkpoint(path, dict(model=model.state_dict(), job=info["job"], axis=axis,
                                       inference=asdict(Inference()), manifests=MANIFESTS,
                                       checkpoint=info["checkpoint"]))
            loaded, _ = load_frozen(path, axis=axis)
            exported = loaded.state_dict()
            if any(not torch.equal(value, exported[key]) for key, value in model.state_dict().items()):
                raise ValueError("checkpoint export changed the model")
            weights[path.name] = digest(path)
    return weights


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--parent-run", required=True)
    parser.add_argument("--fits", type=Path, required=True)
    parser.add_argument("--out", type=Path, required=True)
    args = parser.parse_args()
    if not args.parent_run or Path(args.parent_run).name != args.parent_run or args.parent_run == "..":
        parser.error("expected a plain joint run ID")
    args.out.mkdir(parents=True, exist_ok=True)
    root = ROOT / "data/releases"
    tasks, schema, _ = tasks_and_schema(root)
    verify_tasks(tasks, schema)
    source = inventory(root)[3]
    rosters = {axis: inventory(root, axis=axis)[3] for axis in AXES}
    records, frames = [], []
    for seed in SEEDS:
        parent, initial = joint(args.parent_run, schema, source, seed)
        joint_fits, control = study_fits(args, {"joint": source}, seed, ("uniform",))
        joint_fits["steps"] = RUNS["uniform"][0].steps
        fits, data = study_fits(args, rosters, seed, RECIPES)
        if not joint_fits.parent.eq(parent["checkpoint"]).all() or fits.parent.notna().any():
            raise ValueError("unexpected initialization")
        fits["steps"] = [study_job(r.axis, r.run, seed).steps for r in fits.itertuples()]
        fits["match_weight"] = fits.run.map(lambda r: RUNS[r][1]["matched"])
        if fits.groupby(["axis", "match_weight"]).episodes.nunique().ne(1).any():
            raise ValueError("metric sampling changed the task sequence")
        records.extend([pd.DataFrame([parent]), joint_fits, fits])
        frames.extend([initial, control, data])
    results = pd.concat(records, ignore_index=True).dropna(axis=1, how="all")
    data = pd.concat(frames, ignore_index=True)
    keys = ["axis", "seed", "run"]
    counts = data.assign(error=data.mape * data.mape_n).groupby(keys)[["error", "mape_n"]].sum()
    results = results.join((counts.error / counts.mape_n).rename("pooled_mape"), on=keys, validate="one_to_one")
    prior = REPO / "docs/performance/transfer_study"
    previous = read(prior / "selection.json")
    if previous["queries"] != digest(REFERENCE) or previous["run"] != BASELINE:
        raise ValueError("changed historical reference")
    history = pd.concat([pd.read_csv(prior / name) for name in ("validation.csv.gz", "repeat-validation.csv.gz")])
    baseline = history.loc[history.run.eq(BASELINE)].copy()
    baseline["method"] = "previous-" + baseline.method
    if len(baseline) != 160:
        raise ValueError("missing historical scores")
    same_population(pd.concat([data, baseline], ignore_index=True), "method")
    first = results[results.axis.isin(AXES) & results.seed.eq(SEED)]
    selected = rank_recipes(first, AXES).iloc[0].run
    hashes = freeze(args, rosters, selected)
    export(results, args.out / "fits.csv")
    export(data, args.out / "validation.csv.gz")
    write_json(args.out / "validation.json", dict(manifests=MANIFESTS, queries=digest(REFERENCE),
               run=selected, selection_seed=SEED, weights=hashes, checks=int(results.checks.sum()),
               fits=digest(args.out / "fits.csv"), validation=digest(args.out / "validation.csv.gz")))
    print(results[["axis", "seed", "run", "passed", "pairs", "median_mape", "median_r2"]].to_string(index=False))
    print("Selected on first-seed validation", selected)


if __name__ == "__main__":
    main()
