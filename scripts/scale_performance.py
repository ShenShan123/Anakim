"""Pretrain and evaluate a multi-metric model or its planned scaling sweep."""

import argparse
from dataclasses import asdict, replace
import os
from pathlib import Path
import sys

import torch

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.encoding import convert
from anakim.dataset.asap7 import FOLDS, all_asap7, selection
from anakim.dataset.files import read
from anakim.dataset.joint import benchmark
from anakim.dataset.phases import PHASES
from anakim.dataset.transfer import BUDGETS
from anakim.evaluation.joint import evaluate
from anakim.pdk.catalog import digest
from anakim.simulation.qualification import write_json
from anakim.training.endpoints import ANCHOR, DRAWS, HOLDOUT
from anakim.training.joint import METHODS, Fit, arithmetic, nested, prepare, schedule
from anakim.training.scaling import BATCH, LAYERS, QUERIES, SEEDS, STEPS
from anakim.training.transfer import fit


def run(out, sources, tasks, schema, selected, job, args, grid=None):
    out = out / job.name
    settings = dict(fit=asdict(job), sources=selected, draws=list(args.draws), budgets=list(args.budgets))
    if (out / "result.json").is_file():
        old = read(out / "result.json")
        if (old["settings"] != settings or read(out / "schema.json") != schema or
                any(old[k] != digest(out / path) for k, path in
                    [("schema", "schema.json"), ("checkpoint", "model.pt"), ("scores", "scores.csv.gz")])):
            raise ValueError(f"incompatible existing fit in {out}")
        print("verified", job.name, flush=True)
        return
    print("fitting", job.name, flush=True)
    out.mkdir(parents=True, exist_ok=True)
    write_json(out / "schema.json", schema)
    train = [c for c in sources if c.topology in selected]
    if set(selected) != {c.topology for c in train} or not all(map(HOLDOUT.source, train)):
        raise ValueError("inconsistent source selection")
    features = train[0].x.shape[-1]
    if grid is None:
        grid = prepare(train, args.device, job, training=True)
    model, stats = fit(grid, HOLDOUT, job.steps, job.seed, job.width, LAYERS, job.batch, QUERIES,
                       episode_seed=job.seed + 1, model_factory=lambda: job.model(features))
    del grid
    stats["observations"] = 3 * stats["train_designs"]
    if job.fold == -1:
        stats["estimated_flops"] = job.steps * arithmetic(job.method, job.width, job.batch)
    torch.save(dict(schema=schema, fit=asdict(job), state=model.state_dict()), out / "model.pt")
    del model
    model = job.restore(out / "model.pt", schema, features, args.device)
    scores, stats_eval = evaluate(model, job, tasks, args.budgets, args.draws, args.device)
    scores.to_csv(out / "scores.csv.gz", index=False)
    write_json(out / "result.json", dict(settings=settings, stats=stats, **stats_eval,
               device=args.device, torch=str(torch.__version__), schema=digest(out / "schema.json"),
               checkpoint=digest(out / "model.pt"), scores=digest(out / "scores.csv.gz")))
    print(job.name, stats["parameters"], stats["train_seconds"], stats_eval, flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--device", default="cpu")
    parser.add_argument("--method", choices=METHODS, required=True)
    parser.add_argument("--steps", type=int, default=STEPS)
    parser.add_argument("--batch", type=int, default=BATCH)
    parser.add_argument("--seeds", nargs="+", type=int, default=SEEDS)
    parser.add_argument("--draws", nargs="+", type=int, default=DRAWS)
    parser.add_argument("--budgets", nargs="+", type=int, choices=BUDGETS, default=BUDGETS)
    parser.add_argument("--widths", nargs="+", type=int, default=[ANCHOR])
    parser.add_argument("--transforms", nargs="+", choices=("linear", "signed_log"), default=["signed_log"])
    parser.add_argument("--sweep", action="store_true")
    parser.add_argument("--axis", choices=["data", "compute", "parameters"],
                        help="run one part of --sweep, reusing the anchor")
    parser.add_argument("--asap7", action="store_true", help="rotate clusters over every available ASAP7 topology")
    args = parser.parse_args()
    if not args.run_id or args.run_id == ".." or Path(args.run_id).name != args.run_id:
        parser.error("invalid run ID")
    if args.steps <= 0 or args.steps % len(BUDGETS) or args.batch < 1 or any(w <= 0 or w % 4 for w in args.widths):
        parser.error("use complete six-step cycles, positive batch and widths divisible by four")
    if args.axis and not args.sweep:
        parser.error("--axis requires --sweep")
    if args.device.startswith("cuda"):
        torch.cuda.set_device(args.device if ":" in args.device else "cuda:0")
    root = Path(os.getenv("ANAKIM_WORKDIR") or REPO)
    releases = root / "data/releases"
    out = root / "runs/experiments" / args.run_id
    if args.asap7:
        if args.sweep:
            parser.error("the balanced scaling schedule is separate from --asap7")
        sources, tasks, schema = all_asap7(releases, args.method)
        for fold in range(FOLDS):
            selected, held = selection(sources, tasks, schema, fold)
            for seed in args.seeds:
                for transform in args.transforms:
                    aligned = None
                    for w in args.widths:
                        job = Fit(args.method, w, args.steps, seed, transform, 0, args.batch, fold)
                        if len(args.widths) > 1 and aligned is None and not (out / job.name / "result.json").exists():
                            train = [c for c in sources if c.topology in selected]
                            aligned = prepare(train, args.device, job, training=True)
                        run(out, sources, held, schema, selected, job, args, aligned)
                    del aligned
        return
    sources, tasks, schema = benchmark(releases)
    graphs = {t: g for p in PHASES for t, g in read(releases / p / "graphs.json").items()}
    roster = {t: s for p in PHASES for t, s in read(releases / p / "manifest.json")["scale"]["topologies"].items()}
    sources = [convert(c, graphs[c.topology], args.method) for c in sources]
    tasks = [replace(t, cell=convert(t.cell, graphs[t.cell.topology], args.method)) for t in tasks]
    for seed in args.seeds:
        for transform in args.transforms:
            if args.sweep:
                jobs = [replace(j, transform=transform) for j in schedule(args.method, seed, args.batch, args.steps)]
                if args.axis == "data":
                    jobs = [j for j in jobs if j.width == ANCHOR]
                elif args.axis == "compute":
                    jobs = [j for j in jobs if j.per_tier == 6 and (j.steps != args.steps or j.width == ANCHOR)]
                elif args.axis == "parameters":
                    jobs = [j for j in jobs if j.per_tier == 6 and j.steps == args.steps]
            else:
                jobs = [Fit(args.method, w, args.steps, seed, transform, batch=args.batch) for w in args.widths]
            for job in jobs:
                run(out, sources, tasks, schema, nested(roster, seed, job.per_tier), job, args)


if __name__ == "__main__":
    main()
