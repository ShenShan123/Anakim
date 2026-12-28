"""Compare frozen ICL, full-model adaptation and separate circuit-specific estimates."""

import argparse
from dataclasses import asdict, replace
import os
from pathlib import Path
import sys

import numpy as np
import pandas as pd
import torch

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from refine_performance import CHECKPOINTS, GROUPS, SEED, load_fit, selection_stats, tasks_and_schema, trials
from report_critical import export_selected, final_curves
from report_focus import export
from anakim.dataset.files import read
from anakim.dataset.focus import CRITICAL
from anakim.dataset.joint import MANIFESTS
from anakim.dataset.transfer import BUDGETS
from anakim.evaluation.critical import budget_table
from anakim.evaluation.focus import local_comparison, summary
from anakim.evaluation.paired_report import QUERY
from anakim.evaluation.physical import kernel_predict, physical_predict
from anakim.evaluation.refinement import Recipe, evaluate_recipe, local_scores, scorecard
from anakim.evaluation.transfer import TABPFN_SHA256
from anakim.pdk.catalog import digest
from anakim.simulation.qualification import write_json
from anakim.training.paired import episodes, source_ids, training_cells


def same_population(frame, key):
    groups = [*QUERY, "support"]
    by = frame.groupby(groups)
    if (frame.duplicated([key, *groups]).any() or by.size().ne(frame[key].nunique()).any()
            or by[["unit", "queries", "scored", "missing", "mape_n"]].nunique().ne(1).any().any()):
        raise ValueError("methods must score identical measurements and denominator counts")


def load_screens(directory, paths, jobs):
    """Reconstruct the prespecified validation grid, rejecting stale scores or settings."""
    all_rows, records, runs = [], [], {}
    for group in GROUPS:
        manifest = read(directory / f"{group}.json")
        path = directory / f"{group}.csv.gz"
        if manifest["manifests"] != MANIFESTS or digest(path) != manifest["scores"]:
            raise ValueError(f"unmatched {group} results")
        data = pd.read_csv(path, float_precision="round_trip")
        for i, ((job, recipe), item) in enumerate(zip(trials(group), manifest["trials"], strict=True), 1):
            trial = f"{group}-{i}"
            fit = read(paths[job.name] / "result.json")
            expected = dict(trial=trial, fit=job.name, checkpoint=fit["checkpoint"], **asdict(recipe))
            if any(item[field] != value for field, value in expected.items()) or jobs[job.name] != job:
                raise ValueError("changed screening recipe or model")
            levels = {s for s in CHECKPOINTS if s <= recipe.updates} or {0}
            sample = data[data.trial.eq(trial)]
            if set(sample.updates) != levels or item["checks"] != 8 * len(levels):
                raise ValueError("missing checks or update counts")
            for step, table in sample.groupby("updates"):
                name = f"{trial}-{step}"
                runs[name] = job, replace(recipe, updates=int(step))
                records.append(dict(candidate=name, **{**expected, "updates": step}, **selection_stats(table)))
                all_rows.append(table.assign(candidate=name))
        if set(data.trial) != {item["trial"] for item in manifest["trials"]}:
            raise ValueError("unmatched validation trial")
    metrics = pd.concat(all_rows, ignore_index=True)
    same_population(metrics, "candidate")
    return pd.DataFrame(records), metrics, runs


def choose(ranking, runs, jobs, previous):
    """Rank full 40-comparison validation panels. Never choose a separate kit or metric checkpoint."""
    order = ranking.sort_values(["passed", "pairs", "violation", "relative_mae", "candidate"],
                                ascending=[False, False, True, True, True])
    winners = {}
    for name, tuned in (("frozen", False), ("adapted", True)):
        baseline = previous[(previous.method == name) & previous.split.eq("validation")
                            & previous.pdk.eq("both") & previous.support.eq(100)].iloc[0]
        for label in order.loc[order.updates.gt(0).eq(tuned), "candidate"]:
            job, recipe = runs[label]
            row = order[order.candidate.eq(label)].iloc[0]
            repeat = replace(job, seed=SEED+1)
            if (repeat.name not in jobs or job.seed != SEED or row.passed < baseline.passed
                    or row.median_mape > baseline.median_mape or row.median_r2 < baseline.median_r2
                    or row.relative_mae > baseline.relative_mae):
                continue
            winners[name] = dict(candidate=label, fit=job.name, recipe=asdict(recipe))
            winners[name + "_repeat"] = dict(candidate=label, fit=repeat.name, recipe=asdict(recipe))
            break
        if name not in winners:
            raise ValueError(f"no replicated {name} recipe clears the validation control")
    return winners


def stack(neural, local, name):
    """Route entire topology/budget groups using fixed rules shared by both kits."""
    def use_specialist(d):
        return (d.category.eq("bandgap") & d.support.gt(0)) | (d.category.eq("ota") & d.support.ge(20))

    routed = pd.concat([neural[~use_specialist(neural)], local[use_specialist(local)]], ignore_index=True)
    return routed.assign(method=name)


def census(sources, paths, schema, final):
    records, jobs, hashes, validation = [], {}, {}, []
    if final:
        cells = training_cells(sources, 0)
        identity = source_ids(cells)
    for name, path in sorted(paths.items()):
        model, job, settings, info = load_fit(path, schema, "cpu")
        key = job.seed, job.steps
        if (final and settings["sources"] != identity) or job.seed not in (SEED, SEED + 1):
            raise ValueError("changed training set or seed")
        if final and key not in hashes:
            hashes[key] = episodes(cells, job, cover_short=True)[1]["episodes"]
        if hashes.setdefault(key, settings["episodes"]) != settings["episodes"]:
            raise ValueError("different source decks")
        data = pd.read_csv(path / "scores.csv.gz", float_precision="round_trip")
        if len(data) != 240 or set(data.support) != set(BUDGETS):
            raise ValueError("incomplete source validation")
        validation.append(data.assign(fit=name))
        jobs[name] = job
        records.append(dict(fit=name, **asdict(job), **{k: settings[k] for k in
                            ("episodes", "sampled_designs", "sampled_pvts", "short_updates")},
                            **{k: info[k] for k in ("parameters", "train_seconds", "evaluation_seconds", "checks",
                                                    "empty_tasks", "contract", "checkpoint", "scores")},
                            **selection_stats(data[data.support.eq(100)])))
        del model
    scores = pd.concat(validation, ignore_index=True)
    same_population(scores, "fit")
    return pd.DataFrame(records), scores, jobs


def evaluate_final(winners, paths, schema, tasks, device, local, out):
    """All selection and declarations above this point use validation scores only."""
    old = REPO / "docs/performance/critical"
    controls = read(old / "evaluation.json")
    if controls["manifests"] != MANIFESTS or controls["controls"]["tabpfn"] != TABPFN_SHA256:
        raise ValueError("unmatched historical baselines")
    timings, panels = {}, []
    for name, spec in winners.items():
        model, job, _, info = load_fit(paths[spec["fit"]], schema, device)
        scores, stats = evaluate_recipe(model, tasks, device, Recipe(**spec["recipe"]), validation_only=False)
        timings[name] = dict(checkpoint=info["checkpoint"], **stats)
        panels.append(scores.assign(method=name))
        del model
        print(name, stats, flush=True)
    for name, fn in (("ard", kernel_predict), ("physical", physical_predict)):
        result, stats = local_scores(tasks, fn, validation_only=False)
        timings[name] = stats
        panels.append(result.assign(method=name))
        print(name, stats, flush=True)
    current = pd.concat(panels, ignore_index=True)
    specialist = current[current.method.eq("physical")]
    for name in ("adapted", "adapted_repeat"):
        panels.append(stack(current[current.method.eq(name)], specialist, name.replace("adapted", "hybrid")))
    prior = pd.read_csv(old / "metrics.csv.gz")
    panels.append(prior[prior.method.isin(["frozen", "adapted"])].assign(
        method=lambda d: "previous_" + d.method))
    metrics = pd.concat(panels, ignore_index=True)
    full = metrics[~metrics.method.isin(["ard", "physical"])]
    same_population(full, "method")
    same_population(metrics[metrics.support.gt(0)], "method")
    if (len(full) != full.method.nunique()*480 or len(metrics) != len(full)+800
            or not metrics.draw.eq("herding").all()):
        raise ValueError("incomplete panels")
    comparison = local_comparison(pd.read_csv(old / "local-metrics.csv.gz"), metrics, schema["partitions"],
                                  controls["support"])
    export(metrics, out / "metrics.csv.gz")
    export(final_curves(metrics), out / "curves.csv")
    export(summary(metrics, ["method", "split", "category", "support"]), out / "categories.csv")
    export(comparison, out / "controls.csv")
    export(budget_table(full), out / "budgets.csv")
    write_json(out / "evaluation.json", dict(manifests=MANIFESTS, support=controls["support"], critical=CRITICAL,
               device=device, torch=str(torch.__version__), checks=timings,
               controls=controls["controls"]["scores"], local_validation=local))
    chart = out / "scorecard.svg"
    scorecard(metrics).savefig(chart, metadata={"Date": None})
    chart.write_text("\n".join(line.rstrip() for line in chart.read_text().splitlines()) + "\n")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--fits", nargs="+", type=Path, required=True)
    parser.add_argument("--sweep", type=Path, required=True)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--device", default="cpu")
    parser.add_argument("--test", action="store_true", help="score the validation-selected fits on test")
    args = parser.parse_args()
    if args.device.startswith("cuda"):
        torch.cuda.set_device(args.device)
    root = Path(os.getenv("ANAKIM_WORKDIR") or REPO)
    out = args.out
    out.mkdir(parents=True, exist_ok=True)
    tasks, schema, sources = tasks_and_schema(root / "data/releases", final=args.test)
    paths = {f.parent.name: f.parent for d in args.fits for f in d.glob("*/result.json")}
    wanted = {job.name for group in GROUPS for job, _ in trials(group)}
    wanted.update(replace(job, seed=SEED+1).name for group in GROUPS for job, _ in trials(group))
    paths = {name: p for name, p in paths.items() if name in wanted}
    fits, pretrain, jobs = census(sources, paths, schema, args.test)
    del sources
    ranking, validation, runs = load_screens(args.sweep, paths, jobs)
    export(fits, out / "fits.csv")
    export(pretrain, out / "pretraining.csv.gz")
    export(ranking, out / "ranking.csv")
    export(validation, out / "validation.csv.gz")
    previous = pd.read_csv(REPO / "docs/performance/critical/curves.csv")
    winners = choose(ranking, runs, jobs, previous)
    local, costs = local_scores(tasks, physical_predict)
    export(local, out / "local-validation.csv.gz")
    print(winners, flush=True)
    write_json(out / "selection.json", dict(neural=winners, routing=dict(ota=20, bandgap=5)))
    if args.test:
        spec = winners["frozen"]
        export_selected(paths, {"frozen": [spec["fit"], spec["recipe"]["view"]]}, out,
                        job_type=type(jobs[spec["fit"]]))
        evaluate_final(winners, paths, schema, tasks, args.device, costs, out)


if __name__ == "__main__":
    main()
