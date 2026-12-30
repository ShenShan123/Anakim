"""Single-pass inference and pooled support-only adaptation across the whole panel."""

from copy import deepcopy
from dataclasses import dataclass
from time import monotonic

import numpy as np
import pandas as pd
import torch

from anakim.dataset.focus import critical_rows
from anakim.dataset.transfer import BUDGETS
from anakim.evaluation.joint import subset
from anakim.evaluation.paired import evaluate
from anakim.training.normalization import Normalization
from anakim.training.transfer import Grid, performance_loss


def sizing_coverage(sources, tasks):
    """Compare log sizing on each split with its category's source and 100-support ranges."""
    records = []
    for task in tasks:
        c = task.cell
        training = [s for s in sources if s.kind == c.kind]
        if any(not np.all(s.splits == "train") for s in training):
            raise ValueError("sizing ranges require train-only cells")
        x = np.concatenate([s.x[1, :, :c.coordinates] for s in training])
        support = c.x[1, c.indices("train"), :c.coordinates]
        for split in ("validation", "test"):
            q = c.x[1, c.indices(split), :c.coordinates]
            record = dict(category=c.kind, topology=c.topology, pdk=c.pdk, split=split, designs=len(q))
            for name, ref in (("source", x), ("support", support)):
                outside = (q < ref.min(0)) | (q > ref.max(0))
                record["outside_" + name] = int(outside.any(1).sum())
            records.append(record)
    return pd.DataFrame(records)


@dataclass(frozen=True)
class Inference:
    mode: str = "asinh_signed"
    gain: float = 1.
    center: bool = False

    def configure(self, model, device):
        model.prior_gain = self.gain
        model.center_prior = self.center
        return Normalization(self.mode, {}, device)


def pooled_updates(model, norm, cells, device, *, steps, lr, mixed=True):
    """Optimize one model for all cells. Only accept the K support designs, including all PVTs."""
    k = len(cells[0].ids)
    if (not 4 <= k <= max(BUDGETS) or steps <= 0 or lr <= 0 or any(len(c.ids) != k or not np.all(c.splits == "train")
            or len(set(c.ids)) != k for c in cells)):
        raise ValueError("expected only distinct support designs at one positive budget")
    grid = Grid(cells, device, relative=True)
    active = deepcopy(model).eval().requires_grad_(True)
    optimizer = torch.optim.AdamW(active.parameters(), lr=lr, weight_decay=0., fused=grid.x.is_cuda)
    generator = torch.Generator().manual_seed(20261229 + k)
    order = torch.rand((steps, len(cells), k), generator=generator).argsort(-1).to(device)
    batch = torch.arange(len(cells), device=device).repeat_interleave(3)
    pvt = torch.arange(3, device=device).repeat(len(cells))
    large = k - k // 4
    for i, indices in enumerate(order):
        ids = indices.repeat_interleave(3, dim=0)
        graph, x, d = grid.inputs(batch, pvt, ids)
        x, d = norm.inputs(x, d)
        prefix = (k // 4, k // 2, large, large)[i % 4] if mixed else large
        labels = grid.y[batch[:, None], pvt[:, None], ids]
        targets, _ = norm.targets(labels, prefix)
        pred = active(graph, x, d, targets[:, :prefix])
        loss = performance_loss(pred, targets[:, prefix:], targets[:, :prefix], objective="pooled")
        optimizer.zero_grad(set_to_none=True)
        loss.backward()
        torch.nn.utils.clip_grad_norm_(active.parameters(), 1., error_if_nonfinite=True)
        optimizer.step()
        yield active


def score(model, norm, tasks, k, device, *, validation_only=True, checkpoints=(), lr=0., mixed=True):
    """Restart from the frozen checkpoint at each K. Return one predictor for the entire panel."""
    start = monotonic()
    active, seconds = model, 0.
    if not k or not checkpoints:
        trajectory = [(0, model)]
    else:
        cells = [subset(t.cell, t.cell.indices("train")[:k]) for t in tasks]
        if any(len(c.ids) != k for c in cells):
            raise ValueError("insufficient support")
        trajectory = enumerate(pooled_updates(model, norm, cells, device, steps=max(checkpoints),
                                              lr=lr, mixed=mixed), 1)
    for step, active in trajectory:
        if step and step not in checkpoints:
            continue
        if step:
            if torch.device(device).type == "cuda":
                torch.cuda.synchronize(device)
            seconds += monotonic() - start
            active.requires_grad_(False)
        rows, checks = evaluate(active, norm, tasks, [k], [None], device, validation_only=validation_only)
        yield critical_rows(rows).assign(draw="herding", updates=step), dict(checks, adapt_seconds=seconds)
        if step:
            active.requires_grad_(True)
        start = monotonic()


def rank_recipes(data, axes, *, adaptation=False):
    """Rank complete first-seed panels, giving each split the same weight."""
    keys = ["run", "mode", "gain", "center"]
    if adaptation:
        keys += ["updates", "lr", "mixed"]
    if (set(data.axis) != set(axes) or data.duplicated([*keys, "axis"]).any()
            or data.seed.nunique() != 1 or not data.checks.eq(8).all()):
        raise ValueError("expected one validation panel per split and recipe")
    grouped = data.assign(log_violation=np.log(data.violation), log_mae=np.log(data.relative_mae)).groupby(keys)
    totals = grouped.agg(passed=("passed", "sum"), pairs=("pairs", "sum"), axes=("axis", "size"),
                         log_violation=("log_violation", "mean"), log_mae=("log_mae", "mean"))
    return totals[totals["axes"].eq(len(axes))].sort_values(
        ["passed", "pairs", "log_violation", "log_mae"], ascending=[False, False, True, True]).reset_index()


def load_frozen(path, device="cpu", *, axis="deployment"):
    """Load an optimizer-free checkpoint, checking the intended pretraining split."""
    from pathlib import Path

    from anakim.dataset.files import read
    from anakim.dataset.focus import AXES
    from anakim.dataset.joint import MANIFESTS
    from anakim.pdk.catalog import digest
    from anakim.training.metric import MetricJob

    weights = torch.load(path, map_location="cpu", weights_only=True)
    if axis not in AXES or weights["axis"] != axis:
        raise ValueError("unexpected transfer checkpoint")
    if weights["manifests"] != MANIFESTS:
        # Existing inference exports remain usable after appending measurements.
        # Only the exact published files qualify. Training always checks the current pins.
        reports = Path(__file__).resolve().parents[3] / "docs/performance"
        previous = read(reports / "axes/evaluation.json")
        filename = f"{axis}-{weights['job']['seed']}.pt"
        extension = read(reports / "extension/validation.json")
        foundations = read(reports / "foundations/evaluation.json")
        switches = read(reports / "strict_transfer/evaluation.json")
        balance = read(reports / "full_transfer/prior.json")
        if weights["manifests"] == balance["manifests"]:
            expected = balance["weights"].get(filename)
        elif weights["manifests"] == switches["manifests"]:
            expected = switches["weights"].get(filename)
        elif weights["manifests"] == foundations["manifests"]:
            expected = foundations["weights"].get(filename)
        elif weights["manifests"] == extension["manifests"]:
            expected = extension["weights"].get(filename)
        elif weights["manifests"] == previous["manifests"]:
            expected = previous["frozen"] if axis == "deployment" else read(
                reports / "transfer_study/evaluation.json")["weights"].get(filename)
        else:
            expected = None
        if digest(Path(path)) != expected:
            raise ValueError("unrecognized earlier checkpoint")
    model = MetricJob(**weights["job"]).model(109)
    model.load_state_dict(weights["model"])
    norm = Inference(**weights["inference"]).configure(model, device)
    return model.to(device).eval().requires_grad_(False), norm


@torch.inference_mode()
def predict_cell(model, norm, cell, support, queries, metrics, *, chunk=128):
    """Predict named physical outputs at all three PVTs from a graph-encoded PerformanceCell.

    Support and query arrays are design row indices. Only support outcomes are read.
    """
    from anakim.dataset.performance import ONCE

    s, q = np.asarray(support), np.asarray(queries)
    if (s.ndim != 1 or q.ndim != 1 or not len(q) or len(s) > max(BUDGETS) or chunk < 1 or model.training
            or not len(metrics) or len(set(metrics)) != len(metrics)
            or any(len(a) and (a.dtype.kind not in "iu" or a.min() < 0 or a.max() >= len(cell.ids))
                   for a in (s, q))):
        raise ValueError("invalid design indices, metrics, budget or inference settings")
    s = s.astype(int)
    if len(set(cell.ids[np.r_[s, q]])) != len(s) + len(q) or not np.all(cell.splits[s] == "train"):
        raise ValueError("require distinct designs and training support")
    slots = [cell.metrics.index(name) for name in metrics]
    device = next(model.parameters()).device
    requested = torch.tensor(slots, device=device).expand(3, -1)
    graph = tuple(torch.as_tensor(a, dtype=torch.float32, device=device).expand(3, *a.shape) for a in cell.graph)
    y = np.full((3, len(s), cell.y.shape[-1]), np.nan, np.float32)
    y[..., slots] = cell.y[:, s][:, :, slots] / cell.unit[slots]
    visible, scale = norm.targets(torch.as_tensor(y, device=device), len(s))
    outputs = []
    for start in range(0, len(q), chunk):
        indices = np.r_[s, q[start:start+chunk]]
        x, d = norm.inputs(*(torch.as_tensor(a[:, indices], dtype=torch.float32, device=device)
                             for a in (cell.x, cell.devices)))
        pred = model(graph, x, d, visible, requested=requested)
        outputs.append(norm.decode(pred, scale)[..., slots].cpu().numpy())
    values = np.concatenate(outputs, axis=1) * cell.unit[slots]
    if not np.isfinite(values).all():
        raise ValueError("nonfinite predictions")
    for j, name in enumerate(metrics):
        if name in ONCE:
            values[[0, 2], :, j] = np.nan
    return {name: values[..., j] for j, name in enumerate(metrics)}
