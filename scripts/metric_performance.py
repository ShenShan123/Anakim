"""Train and validate a graph Transformer with metric-separable examples."""

import argparse
from dataclasses import asdict
import json
import os
from pathlib import Path
import sys

import torch

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.files import read
from anakim.dataset.focus import CRITICAL, critical_rows, critical_tasks, focused_transfer
from anakim.dataset.joint import fingerprint
from anakim.dataset.phases import PHASES
from anakim.dataset.transfer import BUDGETS
from anakim.evaluation.paired import evaluate
from anakim.evaluation.support import herd
from anakim.models.metric import VARIANTS
from anakim.pdk.catalog import digest
from anakim.simulation.qualification import write_json
from anakim.training.metric import MetricJob, MetricNormalization
from anakim.training.normalization import SUPPORT_SCALES, fit_inputs
from anakim.training.paired import WIDTHS, episodes, source_ids, train, training_cells, training_grids
from anakim.training.transfer import OBJECTIVES

ROOT = Path(os.getenv("ANAKIM_WORKDIR") or REPO)


def parse_args(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", default="precision-metric")
    parser.add_argument("--device", default="cpu")
    parser.add_argument("--mode", choices=SUPPORT_SCALES, default="asinh_signed")
    parser.add_argument("--objective", choices=("default", *OBJECTIVES), default="pooled")
    parser.add_argument("--backbone", choices=VARIANTS, default="base")
    parser.add_argument("--metrics", type=int, default=2, choices=range(1, 6))
    parser.add_argument("--depth", type=int, default=8, choices=WIDTHS)
    parser.add_argument("--seed", type=int, default=20261221)
    parser.add_argument("--steps", type=int, default=9600)
    parser.add_argument("--interval", type=int, default=2400)
    parser.add_argument("--peak-lr", type=float, default=.0004)
    args = parser.parse_args(argv)
    if (not args.run_id or args.run_id == ".." or Path(args.run_id).name != args.run_id
            or min(args.interval, args.steps, args.peak_lr) <= 0 or args.steps % len(BUDGETS)):
        parser.error("use a valid run ID, positive settings and complete budget cycles")
    return args


def run(args, cells, held, schema, stats, grids):
    job = MetricJob(depth=args.depth, mode=args.mode, seed=args.seed, steps=args.steps,
                    peak_lr=args.peak_lr, objective=args.objective, metrics=args.metrics, backbone=args.backbone)
    out = ROOT / "runs/experiments" / args.run_id / job.name
    out.mkdir(parents=True, exist_ok=True)
    path = out / "resume.pt"
    plan, counts = episodes(cells, job, cover_short=True)
    prefixes = {f"{t.cell.topology}/{t.cell.pdk}": {str(k): fingerprint(t.cell.ids[:k]) for k in BUDGETS}
                for t in held}
    queries = {key: dict(support=ids, partitions=schema["partitions"][key]) for key, ids in prefixes.items()}
    if queries != read(REPO / "docs/performance/challenge/queries.json"):
        raise ValueError("changed challenge support or query IDs")
    phases = {p: sum(len(c.ids) for c in cells if schema["phases"][c.kind] == p) for p in PHASES}
    if not all(phases.values()):
        raise ValueError("both releases must contribute")
    settings = dict(job=asdict(job), sources=source_ids(cells), **counts, phases=phases,
                    calibration=stats, budgets=list(BUDGETS), draws=[None], initialization=None, final_only=True,
                    support_prefixes=prefixes, validation_only=True, critical=CRITICAL)
    contract = json.loads(json.dumps(dict(schema=schema, settings=settings)))
    if (out / "contract.json").is_file():
        if read(out / "contract.json") != contract:
            raise ValueError("incompatible existing contract")
        if (out / "result.json").is_file():
            result = read(out / "result.json")
            for file, key in (("resume.pt", "checkpoint"), ("contract.json", "contract"), ("scores.csv.gz", "scores")):
                if digest(out / file) != result[key]:
                    raise ValueError(f"changed {file}")
            print("verified", job.name, flush=True)
            return
    else:
        write_json(out / "contract.tmp", contract)
        (out / "contract.tmp").replace(out / "contract.json")
    torch.manual_seed(job.seed)
    model = job.model(cells[0].x.shape[-1])
    norm = MetricNormalization(job.mode, stats, args.device, job.metrics)
    torch.manual_seed(job.seed + 2)
    print("fitting", job.name, phases, counts, flush=True)
    result = train(model, grids[0], norm, plan, job, path, contract, short_grid=grids[1], interval=args.interval)
    saved = torch.load(path, map_location="cpu", weights_only=True)
    if saved["step"] != job.steps or saved["contract"] != contract:
        raise ValueError("inconsistent checkpoint")
    model.load_state_dict(saved["model"])
    del saved
    scores, checks = evaluate(model, norm, held, BUDGETS, [None], args.device, validation_only=True)
    scores = critical_rows(scores).assign(draw="herding")
    if not scores.split.eq("validation").all() or len(scores) != 240:
        raise ValueError("incomplete validation scores")
    scores.to_csv(out / "scores.csv.gz", index=False, compression={"method": "gzip", "mtime": 0})
    result.update(checks, parameters=sum(p.numel() for p in model.parameters()), width=job.width,
                  torch=str(torch.__version__), device=args.device, checkpoint=digest(path),
                  contract=digest(out / "contract.json"), scores=digest(out / "scores.csv.gz"))
    write_json(out / "result.tmp", result)
    (out / "result.tmp").replace(out / "result.json")
    print("finished", job.name, result["train_seconds"], checks, result["empty_tasks"], flush=True)


def main():
    args = parse_args()
    if args.device.startswith("cuda"):
        torch.cuda.set_device(args.device)
    sources, tasks, schema = focused_transfer(ROOT / "data/releases", "graph")
    cells = training_cells(sources, 0)
    del sources
    held = list(herd(critical_tasks(tasks), max(BUDGETS)))
    run(args, cells, held, schema, fit_inputs(cells), training_grids(cells, args.device))


if __name__ == "__main__":
    main()
