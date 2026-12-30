"""Pretrain each single-axis regressor from scratch. Score validation only."""

import argparse
from dataclasses import asdict, replace
from hashlib import sha256
import json
import os
from pathlib import Path
import sys

import numpy as np
import torch

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from refine_performance import CONTROL, REFERENCE, SEED, load_fit, selection_stats
from anakim.dataset.files import read
from anakim.dataset.endpoints import COORDINATES, PARAMETERS
from anakim.dataset.focus import (AXES, CRITICAL, INDEPENDENT, Axis, critical_rows, critical_tasks,
                                  focused_transfer, inventory)
from anakim.dataset.operation import require_quality, study_counts
from anakim.dataset.joint import MANIFESTS, fingerprint
from anakim.dataset.ranges import far_designs
from anakim.dataset.transfer import BUDGETS
from anakim.evaluation.axes import sizing_coverage
from anakim.evaluation.paired import evaluate
from anakim.evaluation.support import herd
from anakim.pdk.catalog import digest
from anakim.simulation.qualification import write_json
from anakim.training.metric import MetricJob, MetricNormalization
from anakim.training.normalization import Normalization
from anakim.training.paired import episodes, source_ids, train, training_cells, training_grids

ROOT = Path(os.getenv("ANAKIM_WORKDIR") or REPO)
BASE = MetricJob(steps=38400)
CONTINUE = MetricJob(steps=9600, peak_lr=.00008)
FOCUSED = replace(CONTINUE, context="critical")
SENSITIVITY = ("outer", "random", "kptat")
MATCHED = dict.fromkeys(CRITICAL, 2) | {"matched": 12}
# Four PMOS-input alternatives identified by audit_transfer_variants.py.
PMOS_INPUTS = ("git_alfio_raffc_deg", "git_fan_smc_deg", "ag_basic", "git_lead_ldo")
# (job, frequency of long tasks in the four benchmark categories)
RUNS = {
    "uniform": (CONTINUE, 1),
    "balanced": (CONTINUE, 4),
    "critical": (replace(CONTINUE, context="critical"), 1),
    "combined": (replace(CONTINUE, context="critical"), 4),
    "long": (CONTINUE, 4),
    "focused": (FOCUSED, 4),
    "causal": (replace(FOCUSED, backbone="causal"), 4),
    "drive": (replace(FOCUSED, backbone="drive"), 4),
    "rebalance": (FOCUSED, dict(ota=3, opamp=5, bandgap=5, ldo=3)),
    "matched": (FOCUSED, MATCHED),
    "matched_drive": (replace(FOCUSED, backbone="drive"), MATCHED),
    "matched_outputs": (replace(FOCUSED, context="critical90"), MATCHED),
    "matched_both": (replace(FOCUSED, context="critical90", backbone="drive"), MATCHED),
    "matched_drive_15": (replace(FOCUSED, backbone="drive"), MATCHED | {"matched": 15}),
    "matched_both_15": (replace(FOCUSED, context="critical90", backbone="drive"), MATCHED | {"matched": 15}),
    "matched_pmos": (FOCUSED, MATCHED | {"short": dict.fromkeys(PMOS_INPUTS, 32)}),
    "short": (FOCUSED, dict.fromkeys(CRITICAL, 4) | {"short": 2}),
    **{name: (FOCUSED, 4) for name in SENSITIVITY},
    "profile": (replace(CONTINUE, mode="asinh_profile"), 4),
    "wide": (replace(CONTROL, context="critical", peak_lr=.00004), 4),
}
LONG = tuple(run for run in RUNS if run not in ("uniform", "balanced", "critical", "combined"))


def study_job(axis: Axis, run, seed):
    if axis not in AXES:
        raise ValueError("unknown transfer split")
    template, _ = RUNS[run]
    if axis in INDEPENDENT:
        # Match the historical total update count in one uninterrupted learning-rate schedule.
        template = replace(template, steps=BASE.steps + template.steps, peak_lr=BASE.peak_lr)
    return replace(template, seed=seed)


def initialize(job, axis: Axis, schema, device, identity, parent_run):
    if axis not in AXES:
        raise ValueError("unknown transfer split")
    if axis in INDEPENDENT:
        if parent_run is not None:
            raise ValueError("single-axis training starts from scratch")
        torch.manual_seed(job.seed)
        return job.model(109).to(device), None
    model, checkpoint = parent(schema, job.seed, device, identity, wide=job.depth == 41, parent_run=parent_run)
    if job.backbone != "base":
        variant = job.model(109)
        variant.load_state_dict(model.state_dict(), strict=True)
        model = variant.to(device)
    return model, checkpoint


def sensitivity_weights(grids, run, seed):
    """Reduce the loss weight of selected training queries. Keep the support and all tasks fixed."""
    if run not in SENSITIVITY:
        return None, {}
    rng = np.random.default_rng(seed + 3)
    result, flags = {}, []
    for grid in grids:
        if grid is None:
            continue
        weights = np.ones((len(grid.cells), max(len(c.ids) for c in grid.cells)), dtype=np.float32)
        for i, cell in enumerate(grid.cells):
            if not np.all(cell.splits == "train"):
                raise ValueError("sensitivity check requires train-only inputs")
            x = cell.x[0, :, :COORDINATES]
            if run == "kptat":
                # Original levels are <=18, the extension starts at 24. Input is log(kptat/20).
                flag = (cell.kind == "bandgap") & (x[:, list(PARAMETERS).index("kptat")] > 0)
            else:
                flag = far_designs(x)
                if run == "random":
                    rng.shuffle(flag)
            flags.append(flag)
            weights[i, np.flatnonzero(flag)] = .25
        result[grid] = torch.as_tensor(weights, device=grid.x.device)
    mask = np.concatenate(flags)
    return result, dict(downweighted=int(mask.sum()), weight=.25, mask=sha256(mask).hexdigest())


def verify_tasks(tasks, schema):
    pins = {}
    for task in tasks:
        c = task.cell
        key = f"{c.topology}/{c.pdk}"
        hashes = schema["partitions"][key]
        if any(fingerprint(c.ids[c.indices(split)]) != hashes[split] for split in ("validation", "test")):
            raise ValueError("changed query IDs")
        pins[key] = dict(partitions=hashes, support={str(k): fingerprint(c.ids[:k]) for k in BUDGETS})
    if pins != read(REFERENCE) or len(tasks) != 8 or schema["manifests"] != MANIFESTS:
        raise ValueError("changed transfer panel")


def parent(schema, seed, device, identity=None, *, wide=False, parent_run=None):
    """The joint checkpoint saw neither the target processes nor the target clusters."""
    job = replace(CONTROL if wide else BASE, steps=38400, seed=seed)
    expected = schema.copy()
    expected.pop("axis", None)
    expected["partitions"] = {key: schema["partitions"][key] for key in read(REFERENCE)}
    name = parent_run or ("precision-duration" if wide else "precision-metric")
    if name == ".." or Path(name).name != name:
        raise ValueError("expected a plain joint run ID")
    path = ROOT / "runs/experiments" / name / job.name
    model, actual, settings, info = load_fit(path, expected, device)
    if actual != job or (identity is not None and any(identity.get(key) != ids
                                                     for key, ids in settings["sources"].items())):
        raise ValueError("invalid joint initialization or common source designs")
    return model, info["checkpoint"]


def fit(cells, tasks, schema, grids, out, run, seed, device, *, parent_run=None):
    axis = schema.get("axis", "joint")
    job = study_job(axis, run, seed)
    _, weight = RUNS[run]
    verify_tasks(tasks, schema)
    identity = source_ids(cells)
    model, checkpoint = initialize(job, axis, schema, device, identity, parent_run)
    model.requires_grad_(True)
    budgets = (*BUDGETS, 100, 100) if run in LONG else BUDGETS
    plan, counts = episodes(cells, job, cover_short=True, category_weight=weight, budgets=budgets)
    designs = sum(len(c.ids) for c in cells)
    if counts["sampled_designs"] != designs or counts["sampled_pvts"] != 3 * designs:
        raise ValueError("schedule omits training designs or conditions")
    query_weights, sensitivity = sensitivity_weights(grids, run, seed)
    counts.update(sensitivity)
    # Actual frequency includes the complete short-cell pass.
    counts["tasks"] = {kind: 0 for kind in schema["categories"]}
    for c, n in zip(cells, torch.bincount(plan[:, :, 0].flatten(), minlength=len(cells)).tolist()):
        counts["tasks"][c.kind] += n
    settings = dict(job=asdict(job), sources=identity, **counts, axis=axis, parent=checkpoint, run=run,
                    category_weight=weight, budgets=budgets, validation_only=True, critical=CRITICAL,
                    queries=read(REFERENCE))
    contract = json.loads(json.dumps(dict(schema=schema, settings=settings)))
    folder = out / axis / str(seed) / run
    folder.mkdir(exist_ok=True, parents=True)
    path = folder / "resume.pt"
    if (folder / "result.json").is_file():
        info = read(folder / "result.json")
        state = torch.load(path, map_location="cpu", weights_only=True)
        state["contract"]["settings"].setdefault("budgets", list(BUDGETS))
        if (state["contract"] != contract or state["step"] != job.steps or digest(path) != info["checkpoint"]
                or digest(folder / "validation.csv") != info["scores"]):
            raise ValueError("changed completed fit")
        print("verified", axis, seed, run, flush=True)
        return
    norm = (MetricNormalization(job.mode, {}, device, job.metrics) if isinstance(job, MetricJob)
            else Normalization(job.mode, {}, device))
    torch.manual_seed(job.seed + 2)
    print("fitting", axis, seed, run, counts["sampled_designs"], counts["sampled_pvts"], flush=True)
    result = train(model, grids[0], norm, plan, job, path, contract, short_grid=grids[1], interval=2400,
                   budgets=budgets, query_weights=query_weights)
    scores, checks = evaluate(model, norm, tasks, [100], [None], device, validation_only=True)
    scores = critical_rows(scores).assign(draw="herding")
    metrics = selection_stats(scores)
    scores.to_csv(folder / "validation.csv", index=False)
    result.update(checks, **metrics, **counts, job=asdict(job), category_weight=weight, run=run, axis=axis,
                  parameters=sum(p.numel() for p in model.parameters()), seed=seed, torch=str(torch.__version__),
                  device=device, parent=checkpoint, checkpoint=digest(path), scores=digest(folder / "validation.csv"))
    write_json(folder / "result.json", result)
    print("validation", axis, seed, run, metrics, flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--device", default="cpu")
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--axis", choices=AXES, required=True)
    parser.add_argument("--parent-run", help="joint run ID for control or deployment only")
    parser.add_argument("--runs", choices=RUNS, nargs="+", required=True)
    parser.add_argument("--seeds", type=int, nargs="+", default=[SEED])
    args = parser.parse_args()
    if args.axis in INDEPENDENT:
        if args.parent_run is not None:
            parser.error("single-axis training starts from scratch")
        datasets = inventory(ROOT / "data/releases", axis=args.axis)[0]
        require_quality(study_counts(datasets)[0])
    if args.device.startswith("cuda"):
        torch.cuda.set_device(args.device)
    sources, tasks, schema = focused_transfer(ROOT / "data/releases", "graph", axis=args.axis)
    cells = training_cells(sources, 0, axis=args.axis)
    del sources
    tasks = list(herd(critical_tasks(tasks), max(BUDGETS)))
    verify_tasks(tasks, schema)
    (args.out / args.axis).mkdir(parents=True, exist_ok=True)
    sizing_coverage(cells, tasks).to_csv(args.out / args.axis / "sizing.csv", index=False)
    grids = training_grids(cells, args.device)
    for seed in args.seeds:
        for run in args.runs:
            fit(cells, tasks, schema, grids, args.out, run, seed, args.device, parent_run=args.parent_run)


if __name__ == "__main__":
    main()
