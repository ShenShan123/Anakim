"""Compare single-pass recipes on validation and evaluate the locked selection."""

import argparse
from dataclasses import asdict
from pathlib import Path
import sys

import numpy as np
import pandas as pd
import torch

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from refine_performance import REFERENCE, SEED, selection_stats, tasks_and_schema
from report_critical import final_curves
from report_precision import same_population
from report_focus import export
from transfer_axes import INDEPENDENT, LONG, ROOT, RUNS, study_job, verify_tasks
from anakim.dataset.files import read
from anakim.dataset.focus import AXES, CRITICAL, inventory
from anakim.dataset.joint import MANIFESTS
from anakim.dataset.transfer import BUDGETS
from anakim.evaluation.axes import Inference, load_frozen, rank_recipes, score
from anakim.evaluation.transfer import TABPFN_SHA256
from anakim.evaluation.focus import local_comparison, summary
from anakim.pdk.catalog import digest
from anakim.simulation.qualification import write_json
from anakim.training.paired import save_checkpoint


def restore(fits, axis, seed, run, roster, device):
    path = fits / axis / str(seed) / run
    info = read(path / "result.json")
    if digest(path / "resume.pt") != info["checkpoint"] or digest(path / "validation.csv") != info["scores"]:
        raise ValueError("changed checkpoint or score file")
    state = torch.load(path / "resume.pt", map_location="cpu", weights_only=True)
    settings, schema = (state["contract"][key] for key in ("settings", "schema"))
    job = study_job(axis, run, seed)
    expected = {f"{r.topology}/{r.pdk}": r.train for r in roster.itertuples()}
    schedule = (*BUDGETS, 100, 100) if run in LONG else BUDGETS
    if (settings["job"] != asdict(job) or info["job"] != settings["job"]
            or state["step"] != job.steps or not settings["validation_only"]
            or settings["axis"] != axis or settings["run"] != run or schema["manifests"] != MANIFESTS
            or schema.get("axis", "joint") != axis or (settings["parent"] is None) != (axis in INDEPENDENT)
            or settings["queries"] != read(REFERENCE) or info["checks"] != 8
            or settings["parent"] != info["parent"] or settings["episodes"] != info["episodes"]
            or tuple(settings.get("budgets", BUDGETS)) != schedule or settings["category_weight"] != RUNS[run][1]
            or {key: n for key, (n, _) in settings["sources"].items()} != expected):
        raise ValueError("invalid transfer checkpoint")
    model = job.model(109)
    model.load_state_dict(state["model"])
    return model.eval().requires_grad_(False).to(device), info


def views(run):
    # No blending. Each candidate consists of a single projection and a single readout.
    for mode in ("asinh_signed", "asinh_profile", "asinh_min", "asinh_q05"):
        yield Inference(mode)
        if run != "wide" and mode in ("asinh_signed", "asinh_profile"):
            yield Inference(mode, .5)
            yield Inference(mode, .25)
            yield Inference(mode, 1., True)


def screen(model, tasks, info, device):
    for inference in views(info["run"]):
        norm = inference.configure(model, device)
        frame, checks = next(score(model, norm, tasks, 100, device))
        stats = selection_stats(frame)
        if inference == Inference(info["job"]["mode"]) and any(
                not np.isclose(info[key], value, rtol=1e-5) for key, value in stats.items()):
            raise ValueError("could not reproduce direct validation")
        yield dict(axis=info["axis"], seed=info["seed"], run=info["run"], **asdict(inference),
                   **checks, **stats)


def adapt(model, tasks, info, device):
    """Fit the support-set union once per step, using the same eight cells in every update."""
    inference = Inference(info["job"]["mode"])
    norm = inference.configure(model, device)
    for lr, mixed in ((2e-5, False), (2e-5, True), (5e-5, True)):
        checkpoints = (64, 256, 512, 1024, 2048) if lr == 5e-5 else (64, 256, 512)
        for rows, checks in score(model, norm, tasks, 100, device, checkpoints=checkpoints,
                                  lr=lr, mixed=mixed):
            yield dict(axis=info["axis"], seed=info["seed"], run=info["run"], **asdict(inference),
                       updates=int(rows.updates.iloc[0]), lr=lr, mixed=mixed, **checks, **selection_stats(rows))


def lock(screen_dir, pooled_dir, out):
    """Choose one validation recipe before accessing test predictions."""
    frozen = None
    for name, directory in (("screen", screen_dir), ("pooled", pooled_dir)):
        table = pd.concat([pd.read_csv(p) for p in sorted(directory.glob("*.csv"))], ignore_index=True)
        export(table, out / f"{name}.csv")
        order = rank_recipes(table[table.seed.eq(SEED)], AXES[1:], adaptation=name == "pooled")
        if order.empty:
            raise ValueError("missing complete validation panel")
        best = order.iloc[0]
        spec = dict(run=best.run, inference=asdict(Inference(best["mode"], float(best.gain), bool(best.center))))
        if name == "screen":
            frozen = spec
        elif spec != frozen:
            raise ValueError("fine-tuning must start from the selected frozen model")
    return dict(**frozen, updates=int(best.updates),
                lr=float(best.lr), mixed=bool(best.mixed))


def check_sources(args, axis, roster):
    """Check each source pair and the pin for each support budget against the release audit."""
    path = args.audit / axis
    if read(path / "queries.json") != read(REFERENCE):
        raise ValueError("changed support or queries")
    columns = ["category", "topology", "pdk", "train"]
    pd.testing.assert_frame_equal(pd.read_csv(path / "sources.csv.gz")[columns],
                                  roster[columns].reset_index(drop=True))
    counts = pd.read_csv(path / "coverage.csv")
    if counts[counts.split.eq("train")].designs.sum() != roster.train.sum():
        raise ValueError("mismatched source coverage")
    return counts.assign(axis=axis)


def evaluate_axis(args, tasks, selected, axis, device):
    if device.startswith("cuda"):
        torch.cuda.set_device(device)
    frames, records, costs, coverage, sizing = [], [], [], [], []
    roster = inventory(ROOT / "data/releases", axis=axis)[3]
    if axis != "joint":
        coverage.append(check_sources(args, axis, roster))
        sizing.append(pd.read_csv(args.fits / axis / "sizing.csv").assign(axis=axis))
    for seed in (SEED, SEED+1):
        names = ["uniform"] if axis == "joint" else ["uniform", selected["run"]]
        for run in names:
            model, info = restore(args.fits, axis, seed, run, roster, device)
            norm = Inference(**selected["inference"]).configure(model, device)
            if run == selected["run"] and info["sampled_pvts"] != 3 * roster.train.sum():
                raise ValueError("incomplete coverage for the selected recipe")
            if axis == "deployment" and run == selected["run"] and seed == SEED:
                path = args.out / "frozen.pt"
                save_checkpoint(path, dict(model=model.cpu().state_dict(), job=info["job"], axis=axis,
                                           inference=selected["inference"], manifests=MANIFESTS,
                                           checkpoint=info["checkpoint"]))
                model, norm = load_frozen(path, device)
            for tuned in ([False, True] if run == selected["run"] else [False]):
                mode = "pooled" if tuned else "frozen" if run == selected["run"] else "uniform"
                method = f"{axis}-{mode}" + ("-repeat" if seed != SEED else "")
                for k in BUDGETS:
                    steps = round(selected["updates"] * (k / 100) ** 1.5) if tuned else 0
                    rows, checks = next(score(model, norm, tasks, k, device, validation_only=False,
                                              checkpoints=(steps,) if steps else (), lr=selected["lr"],
                                              mixed=selected["mixed"]))
                    frames.append(rows.assign(method=method, axis=axis, seed=seed, recipe=mode))
                    costs.append(dict(method=method, support=k, updates=steps, **checks))
                print("evaluated", method, flush=True)
    for path in sorted((args.fits / axis).glob("*/*/result.json")):
        info = read(path)
        fields = ("axis", "seed", "run", "category_weight", "sampled_designs", "sampled_pvts", "parameters",
                  "passed", "pairs", "median_mape", "median_r2", "relative_mae", "violation", "train_seconds",
                  "evaluation_seconds", "checks", "empty_tasks", "episodes", "parent", "checkpoint", "scores")
        records.append(dict(**{k: info[k] for k in fields}, **info["tasks"]))
    return frames, records, costs, coverage, sizing


def evaluate_test(args, tasks, schema):
    selected = lock(args.screen, args.pooled, args.out)
    write_json(args.out / "selection.json", selected)
    print("frozen selection", selected, flush=True)
    devices = args.device.split(",")
    jobs = [(args, tasks, selected, axis, devices[i % len(devices)]) for i, axis in enumerate(AXES)]
    if len(devices) == 1:
        panels = [evaluate_axis(*job) for job in jobs]
    else:
        from multiprocessing import get_context
        with get_context("spawn").Pool(len(devices)) as pool:
            panels = pool.starmap(evaluate_axis, jobs)
    frames, records, costs, coverage, sizing = ([v for group in parts for v in group] for parts in zip(*panels))
    metrics = pd.concat(frames, ignore_index=True)
    same_population(metrics, "method")
    if len(metrics) != 20 * 2 * 40 * len(BUDGETS) or sum(c["checks"] for c in costs) != 20 * 8 * len(BUDGETS):
        raise ValueError("incomplete test evaluation")
    prior = REPO / "docs/performance/critical"
    controls = read(prior / "evaluation.json")
    if controls["manifests"] != MANIFESTS or controls["controls"]["tabpfn"] != TABPFN_SHA256:
        raise ValueError("incompatible historical controls")
    local = prior / "local-metrics.csv.gz"
    comparison = local_comparison(pd.read_csv(local), metrics, schema["partitions"], controls["support"])
    export(metrics, args.out / "metrics.csv.gz")
    export(final_curves(metrics), args.out / "curves.csv")
    export(summary(metrics, ["method", "split", "category", "support"]), args.out / "categories.csv")
    export(pd.DataFrame(records), args.out / "fits.csv")
    export(pd.DataFrame(costs), args.out / "cost.csv")
    export(comparison, args.out / "controls.csv")
    export(pd.concat(coverage, ignore_index=True), args.out / "coverage.csv")
    export(pd.concat(sizing, ignore_index=True), args.out / "sizing.csv")
    write_json(args.out / "evaluation.json", dict(manifests=MANIFESTS, queries=digest(REFERENCE),
               device=args.device, torch=str(torch.__version__), controls=digest(local), critical=CRITICAL,
               frozen=digest(args.out / "frozen.pt"), metrics=digest(args.out / "metrics.csv.gz")))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--fits", type=Path, required=True)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--device", default="cpu", help="one device, or a comma-separated list with --test")
    parser.add_argument("--axis", choices=AXES, nargs="+")
    parser.add_argument("--seeds", type=int, nargs="+", default=[SEED])
    parser.add_argument("--runs", choices=RUNS, nargs="+")
    parser.add_argument("--adapt", action="store_true")
    parser.add_argument("--test", action="store_true")
    parser.add_argument("--screen", type=Path)
    parser.add_argument("--pooled", type=Path)
    parser.add_argument("--audit", type=Path)
    args = parser.parse_args()
    if args.test and (not args.screen or not args.pooled or not args.audit or args.adapt):
        parser.error("provide the audit and both validation directories with --test")
    if not args.test and (not args.axis or not args.runs):
        parser.error("validation requires --axis and --runs")
    if not args.test and args.device.startswith("cuda"):
        torch.cuda.set_device(args.device)
    args.out.mkdir(exist_ok=True, parents=True)
    tasks, schema, _ = tasks_and_schema(ROOT / "data/releases")
    verify_tasks(tasks, schema)
    if args.test:
        return evaluate_test(args, tasks, schema)
    method = adapt if args.adapt else screen
    for axis in args.axis:
        roster = inventory(ROOT / "data/releases", axis=axis)[3]
        for seed in args.seeds:
            for run in args.runs:
                model, info = restore(args.fits, axis, seed, run, roster, args.device)
                data = pd.DataFrame(method(model, tasks, info, args.device))
                export(data, args.out / f"{axis}-{seed}-{run}.csv")
                print(data.sort_values(["passed", "pairs", "violation"], ascending=[False, False, True])
                      .head(2).to_string(index=False), flush=True)


if __name__ == "__main__":
    main()
