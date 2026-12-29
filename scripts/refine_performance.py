"""Fixed 100-example validation sweeps for the joint and metric-conditioned graph models."""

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

from anakim.dataset.files import read
from anakim.dataset.focus import CRITICAL, critical_tasks, focused_transfer
from anakim.dataset.joint import MANIFESTS, fingerprint
from anakim.dataset.transfer import BUDGETS
from anakim.evaluation.accuracy import passes
from anakim.evaluation.focus import goal_ratio
from anakim.evaluation.refinement import Recipe, evaluate_recipe
from anakim.evaluation.support import herd
from anakim.pdk.catalog import digest
from anakim.simulation.qualification import write_json
from anakim.training.metric import MetricJob
from anakim.training.paired import Experiment

SEED = 20261221
CONTROL = Experiment("distance_physical", depth=41, mode="asinh_profile", context="sparse", objective="pooled")
METRIC = MetricJob()
REFERENCE = REPO / "docs/performance/challenge/queries.json"
GROUPS = ("views", "joint", "metric", "duration", "extended", "frozen", "prefixes", "long", "plateau")
CHECKPOINTS = (32, 64, 128, 256, 512, 1024)


def tasks_and_schema(releases, *, final=False):
    sources, tasks, schema = focused_transfer(releases, "graph", targets_only=not final)
    tasks = list(critical_tasks(herd(tasks, max(BUDGETS))))
    ids = {}
    for task in tasks:
        c = task.cell
        name = f"{c.topology}/{c.pdk}"
        ids[name] = dict(partitions=schema["partitions"][name],
                         support={str(k): fingerprint(c.ids[:k]) for k in BUDGETS})
    if ids != read(REFERENCE):
        raise ValueError("changed target compositions")
    return tasks, schema, sources


def load_fit(path, schema, device):
    info = read(path / "result.json")
    for filename, key in (("contract.json", "contract"), ("resume.pt", "checkpoint"), ("scores.csv.gz", "scores")):
        if digest(path / filename) != info[key]:
            raise ValueError(f"changed {filename} in {path}")
    state = torch.load(path / "resume.pt", map_location="cpu", weights_only=True)
    contract = read(path / "contract.json")
    settings = contract["settings"]
    designs = sum(count for count, _ in settings["sources"].values())
    fields = settings["job"]
    job = (MetricJob if fields["method"] == "metric" else Experiment)(**fields)
    expected = contract["schema"].copy()
    expected["partitions"] = {k: expected["partitions"][k] for k in schema["partitions"]}
    if (job.name != path.name or state["contract"] != contract or state["step"] != job.steps
            or schema != expected or schema["manifests"] != MANIFESTS
            or job.cap or job.fold != -1 or job.batch != 24 or not settings.get("validation_only")
            or settings["critical"] != {kind: list(v) for kind,v in CRITICAL.items()}
            or settings["support_prefixes"] != {k: v["support"] for k,v in read(REFERENCE).items()}
            or designs != sum(settings["phases"].values())
            or settings["sampled_designs"] != designs or settings["sampled_pvts"] != 3 * designs
            or not pd.read_csv(path / "scores.csv.gz").split.eq("validation").all()
            or info["checks"] != 48 or state["empty_tasks"] != info["empty_tasks"]):
        raise ValueError(f"unexpected source, checks or schema in {path}")
    model = job.model(109)
    model.load_state_dict(state["model"])
    if sum(p.numel() for p in model.parameters()) != info["parameters"]:
        raise ValueError("changed model dimensions")
    return model.eval().requires_grad_(False).to(device), job, settings, info


def selection_stats(frame):
    """Count complete passes, then rank remaining violations without excluding hard outputs."""
    if (len(frame) != 40 or frame.duplicated(["category", "pdk", "metric"]).any()
            or not frame.split.eq("validation").all() or not frame.support.eq(100).all()
            or not np.isfinite(frame[["mae", "mape", "r2"]]).all().all()
            or not frame.scored.eq(frame.ref_scored).all()):
        raise ValueError("selection requires all 40 validation scores at 100 examples")
    ok = passes(frame)
    both = ok.groupby([frame.category, frame.metric]).all()
    return dict(passed=int(ok.sum()), pairs=int(both.sum()), median_mape=frame.mape.median(),
                median_r2=frame.r2.median(), relative_mae=np.exp(np.log(frame.mae / frame.ref_mae).mean()),
                violation=np.exp(np.log(goal_ratio(frame).clip(lower=1.)).mean()))


def trials(group):
    if group == "frozen":
        variants = ["direct", "sizing", "neighbors", "bounded", "sizing+neighbors+bounded"]
        candidates = [replace(METRIC, mode=m) for m in ("asinh_profile", "asinh_min")]
        candidates += [replace(METRIC, backbone=b) for b in ("ratio", "kernel", "ratio_kernel", "homogeneous")]
        for job in candidates:
            for view in variants:
                yield job, Recipe(job.mode, view=view)
        for job in (METRIC, replace(METRIC, steps=38400)):
            for size in ("native", "input", "scale", "combined", "ratio"):
                for view in (variants + ["sizing+neighbors"] if size == "native" else variants[:4]):
                    yield job, Recipe(job.mode, sizing=size, view=view)
    elif group == "prefixes":
        for size in ("native", "ratio"):
            yield replace(METRIC, steps=38400), Recipe(METRIC.mode, sizing=size, updates=512, lr=2e-5,
                                                      prompt="mixed")
    elif group == "plateau":
        yield replace(CONTROL, steps=38400), Recipe(CONTROL.mode, updates=1024, lr=2e-5, prompt="mixed")
    elif group == "views":
        for size in ("native", "scale", "input", "ratio", "combined"):
            for mode in ("asinh_profile", "asinh_signed", "asinh_geo"):
                for view in ("direct", "permutation", "neighbors"):
                    yield CONTROL, Recipe(mode, sizing=size, view=view)
    elif group == "joint":
        for lr, updates in ((1e-5, 512), (4e-5, 256)):
            yield CONTROL, Recipe(CONTROL.mode, updates=updates, lr=lr)
        yield CONTROL, Recipe("asinh_signed", updates=256, lr=1e-5, objective="default")
        for prompt in ("mixed", "siblings", "siblings_mixed", "siblings_joint"):
            yield CONTROL, Recipe(CONTROL.mode, updates=256, lr=2e-5, prompt=prompt)
        for size in ("input", "scale", "ratio", "combined"):
            yield CONTROL, Recipe(CONTROL.mode, sizing=size, updates=256, lr=1e-5)
    elif group == "metric":
        for size in ("native", "ratio", "combined"):
            yield METRIC, Recipe(METRIC.mode, sizing=size, updates=256, lr=4e-5)
        long = replace(METRIC, steps=38400)
        for size in ("native", "ratio"):
            yield long, Recipe(long.mode, sizing=size, updates=256, lr=2e-5)
        yield long, Recipe(long.mode, updates=256, lr=2e-5, prompt="mixed")
    elif group == "duration":
        yield replace(CONTROL, steps=38400), Recipe(CONTROL.mode, updates=256, lr=2e-5, prompt="mixed")
    elif group == "long":
        joint = replace(CONTROL, steps=38400)
        for view in ("direct", "permutation", "neighbors", "sizing", "sizing+neighbors"):
            yield joint, Recipe(joint.mode, view=view)
        for mode in (joint.mode, "asinh_signed"):
            for size in ("native", "ratio"):
                yield joint, Recipe(mode, sizing=size, updates=512, lr=1e-5, prompt="mixed")
    elif group == "extended":
        for scale in ("native", "ratio"):
            for mode in ("asinh_signed", "asinh_profile"):
                yield replace(METRIC, steps=38400), Recipe(mode, sizing=scale, updates=512, lr=4e-5)


def screen(group, paths, tasks, schema, device, out):
    label = None
    tables = []
    records = []
    for job, recipe in trials(group):
        if label != job.name:
            model, actual, _, info = load_fit(paths[job.name], schema, device)
            if actual != job:
                raise ValueError("unmatched screening job")
            label = job.name
        steps = [s for s in CHECKPOINTS if s <= recipe.updates]
        scores, costs = evaluate_recipe(model, tasks, device, recipe, budgets=(100,), checkpoints=steps or None)
        trial_id = f"{group}-{len(records)+1}"
        records.append(dict(trial=trial_id, checkpoint=info["checkpoint"], fit=job.name,
                            **asdict(recipe), **costs))
        for count, curve in scores.groupby("updates"):
            print(trial_id, count, selection_stats(curve), flush=True)
        tables.append(scores.assign(trial=trial_id))
    out.mkdir(parents=True, exist_ok=True)
    file = out / f"{group}.csv.gz"
    pd.concat(tables, ignore_index=True).to_csv(file, index=False, compression={"method": "gzip", "mtime": 0})
    write_json(out / f"{group}.json", dict(trials=records, scores=digest(file), manifests=MANIFESTS))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--fits", nargs="+", type=Path, required=True)
    parser.add_argument("--groups", nargs="+", choices=GROUPS, required=True)
    parser.add_argument("--device", default="cpu")
    parser.add_argument("--out", type=Path, required=True)
    args = parser.parse_args()
    if args.device.startswith("cuda"):
        torch.cuda.set_device(args.device)
    paths = {f.parent.name: f.parent for directory in args.fits for f in directory.glob("*/result.json")}
    root = Path(os.getenv("ANAKIM_WORKDIR") or REPO)
    tasks, schema, _ = tasks_and_schema(root / "data/releases")
    for group in args.groups:
        screen(group, paths, tasks, schema, args.device, args.out)


if __name__ == "__main__":
    main()
