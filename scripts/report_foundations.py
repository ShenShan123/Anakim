"""Score the two independently trained frozen regressors on the same eight cells."""

import argparse
from dataclasses import asdict
from pathlib import Path
import sys

import pandas as pd
import torch

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from refine_performance import REFERENCE, SEED, selection_stats, tasks_and_schema
from report_axes import restore
from report_critical import final_curves
from report_focus import export
from report_precision import same_population
from transfer_axes import INDEPENDENT, ROOT, verify_tasks
from anakim.dataset.files import read
from anakim.dataset.focus import CRITICAL, critical_rows, inventory
from anakim.dataset.joint import MANIFESTS
from anakim.dataset.operation import require_quality, study_counts
from anakim.dataset.transfer import BUDGETS
from anakim.evaluation.axes import Inference, load_frozen
from anakim.evaluation.focus import local_comparison, require_panel, summary
from anakim.evaluation.paired import evaluate
from anakim.evaluation.transfer import TABPFN_SHA256
from anakim.pdk.catalog import digest
from anakim.simulation.qualification import write_json
from anakim.training.paired import save_checkpoint

RECIPE = "matched_both"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--fits", type=Path, required=True)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--device", default="cpu")
    args = parser.parse_args()
    if args.device.startswith("cuda"):
        torch.cuda.set_device(args.device)
    args.out.mkdir(parents=True, exist_ok=True)
    root = ROOT / "data/releases"
    tasks, schema, _ = tasks_and_schema(root)
    verify_tasks(tasks, schema)
    require_quality(study_counts(inventory(root)[0])[0])
    # Verify and export both validation-selected weights before computing any test score.
    fits, weights = [], {}
    schedule = pd.read_csv(REPO / "docs/performance/pretraining/sampling.csv").set_index(["axis", "seed"])
    for axis in INDEPENDENT:
        roster = inventory(root, axis=axis)[3]
        model, info = restore(args.fits, axis, SEED, RECIPE, roster, "cpu")
        if (info["sampled_designs"] != roster.train.sum() or info["sampled_pvts"] != 3 * roster.train.sum()
                or info["parent"] is not None or info["axis"] != axis
                or info["episodes"] != schedule.at[(axis, SEED), "episodes"]):
            raise ValueError("partial coverage or invalid initialization")
        path = args.out / f"{axis}-{SEED}.pt"
        save_checkpoint(path, dict(model=model.state_dict(), job=info["job"], axis=axis,
                                   inference=asdict(Inference()), manifests=MANIFESTS,
                                   checkpoint=info["checkpoint"]))
        weights[path.name] = digest(path)
        fits.append({k: info[k] for k in ("axis", "seed", "run", "sampled_designs", "sampled_pvts",
                     "episodes", "parameters", "train_seconds", "empty_tasks", "checkpoint", "scores",
                     "passed", "median_mape", "median_r2", "torch", "device")})
    if len({r["checkpoint"] for r in fits}) != len(INDEPENDENT):
        raise ValueError("expected two distinct checkpoints")
    frames = []
    for record in fits:
        axis = record["axis"]
        model, norm = load_frozen(args.out / f"{axis}-{SEED}.pt", args.device, axis=axis)
        data, checks = evaluate(model, norm, tasks, BUDGETS, [None], args.device)
        rows = critical_rows(data).assign(method=axis, draw="herding")
        require_panel(rows)
        val = rows[rows.split.eq("validation") & rows.support.eq(max(BUDGETS))]
        if (checks["checks"] != len(tasks) * len(BUDGETS)
                or selection_stats(val)["passed"] != record["passed"]):
            raise ValueError("incomplete panel or validation disagreement")
        record.update(checks)
        frames.append(rows)
    metrics = pd.concat(frames, ignore_index=True)
    same_population(metrics, "method")
    # The original baseline scores can be reused only with the same support and query IDs.
    prior = REPO / "docs/performance/critical"
    controls = read(prior / "evaluation.json")
    validated = read(REPO / "docs/performance/axes/evaluation.json")
    local = prior / "local-metrics.csv.gz"
    if (controls["controls"]["tabpfn"] != TABPFN_SHA256 or digest(local) != validated["controls"]
            or digest(REFERENCE) != validated["queries"]):
        raise ValueError("unexpected baseline weights, scores or queries")
    comparison = local_comparison(pd.read_csv(local), metrics, schema["partitions"], controls["support"])
    curves = final_curves(metrics)
    export(comparison, args.out / "controls.csv")
    export(pd.DataFrame(fits), args.out / "fits.csv")
    export(metrics, args.out / "metrics.csv.gz")
    export(curves, args.out / "curves.csv")
    export(summary(metrics, ["method", "split", "category", "support"]), args.out / "categories.csv")
    write_json(args.out / "evaluation.json", dict(manifests=MANIFESTS, queries=digest(REFERENCE),
               weights=weights, initialization="scratch", recipe=RECIPE, seed=SEED, metrics=CRITICAL,
               device=args.device, torch=str(torch.__version__), baselines=digest(local),
               scores=digest(args.out / "metrics.csv.gz"), checks=sum(r["checks"] for r in fits)))
    print(curves[curves.pdk.eq("both")].to_string(index=False))


if __name__ == "__main__":
    main()
