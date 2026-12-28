"""Score every available physical target on the paired predictive holdout."""

import time

import numpy as np
import pandas as pd
import torch

from anakim.dataset.endpoints import COORDINATES
from anakim.dataset.joint import SPLITS, unit
from anakim.dataset.performance import ONCE
from anakim.evaluation.joint import batches, checked
from anakim.evaluation.performance import support_mean
from anakim.training.transfer import Grid


class EvaluationGrid(Grid):
    def __init__(self, cells, device, norm):
        super().__init__(cells, device, relative=True)
        self.norm = norm

    def predict(self, model, cell, pvt, indices, k):
        graph, x, d = self.inputs(cell, pvt, indices)
        x, d = self.norm.inputs(x, d)
        support, scale = self.norm.targets(self.y[cell[:, None], pvt[:, None], indices[:, :k]], k)
        return self.norm.decode(model(graph, x, d, support), scale)


class EnsembleGrid(EvaluationGrid):
    """Average frozen fits and undo each metric permutation before mixing predictions."""

    weights = (0., .25, .5, 1.)

    def __init__(self, cells, device, norm, orders):
        super().__init__(cells, device, norm)
        self.orders = orders

    def predict(self, models, cell, pvt, indices, k):
        graph, x, d = self.inputs(cell, pvt, indices)
        x, d = self.norm.inputs(x, d)
        support, scale = self.norm.targets(self.y[cell[:, None], pvt[:, None], indices[:, :k]], k)
        direct = sum(m(graph, x, d, support) for m in models) / len(models)
        mixed = direct
        if k:
            total = torch.zeros_like(direct)
            for order, inverse in self.orders:
                visible = support.index_select(-1, order)
                for model in models:
                    total.add_(model(graph, x, d, visible).index_select(-1, inverse))
            mixed = total / (len(self.orders) * len(models))
        return torch.cat([self.norm.decode(torch.lerp(direct, mixed, w), scale) for w in self.weights], -1)


def local_prediction(x, support):
    """Matérn-5/2 kernel ridge per task and PVT, in transformed target units.

    A single solve handles all complete metrics. Mark incomplete columns for
    neural fallback. No centering or kernel parameters depend on the queries.
    """
    k = support.shape[1]
    if not 0 < k < x.shape[1]:
        raise ValueError("expected a nonempty support prefix and queries")
    x = x[..., :COORDINATES].double()
    variance, center = torch.var_mean(x[:, :k], dim=1, correction=0, keepdim=True)
    varying = variance > 1e-8
    z = (x - center) * varying * variance.clamp_min(1e-8).rsqrt()
    dim = varying.sum(-1, keepdim=True).double().clamp_min(1)
    r = torch.cdist(z, z[:, :k]) * (5 / dim).sqrt() / 1.5
    kernel = (-r).exp() * (1 + r + r.square() / 3) + .01 * (z @ z[:, :k].transpose(1, 2))
    valid = support.isfinite().all(1, keepdim=True)
    y = support.double().masked_fill(~valid, 0.)
    mean = y.mean(1, keepdim=True)
    system = kernel[:, :k] + 1e-4 * torch.eye(k, dtype=x.dtype, device=x.device)
    prediction = mean + kernel[:, k:] @ torch.linalg.solve(system, y - mean)
    return prediction.float().masked_fill(~valid, torch.nan)


class BlendGrid(EvaluationGrid):
    """Average fixed seeds, then combine supported views before inverse scaling."""

    def __init__(self, cells, device, norm, weights):
        super().__init__(cells, device, norm)
        self.weights = weights

    def predict(self, models, cell, pvt, indices, k):
        graph, x, d = self.inputs(cell, pvt, indices)
        x, d = self.norm.inputs(x, d)
        support, scale = self.norm.targets(self.y[cell[:, None], pvt[:, None], indices[:, :k]], k)
        direct = sum(m(graph, x, d, support) for m in models) / len(models)
        if not k:
            return self.norm.decode(direct, scale)
        masked = direct
        if any(a for a, _ in self.weights[k]):
            masked = sum(m(graph, x, d, support, sizing_only=True) for m in models) / len(models)
        local = local_prediction(x, support) if any(b for _, b in self.weights[k]) else None
        results = []
        for a, b in self.weights[k]:
            pred = torch.lerp(direct, masked, a)
            if b:
                pred = torch.lerp(pred, torch.where(local.isnan(), pred, local), b)
            results.append(self.norm.decode(pred, scale))
        return torch.cat(results, -1)


def divide(total, count):
    return np.divide(total, count, out=np.full(np.shape(total), np.nan), where=count > 0)


def errors(truth, estimates):
    """Pool valid observations across PVTs within a single named metric."""
    if estimates.shape != truth.shape or np.isinf(estimates).any() or np.isinf(truth).any():
        raise ValueError("invalid prediction shape or nonfinite value")
    mask = np.isfinite(truth) & np.isfinite(estimates)
    count = mask.sum((0, 1))
    diff = np.where(mask, estimates - truth, 0.)
    absolute = np.abs(diff)
    pvt = divide(absolute.sum(1), mask.sum(1))
    nonzero = mask & (truth != 0)
    percentages = np.divide(absolute, np.abs(truth), out=np.zeros_like(absolute), where=nonzero)
    # Shift before centering to preserve small spreads and give constants exact zero SST.
    y = np.where(mask, truth, 0.)
    offset = np.min(np.where(mask, truth, np.inf), axis=(0, 1))
    shifted = np.where(mask, y - np.where(count, offset, 0.), 0.)
    center = shifted.sum((0, 1)) / np.maximum(count, 1)
    sst = np.where(mask, (shifted - center)**2, 0.).sum((0, 1))
    return dict(scored=count, mae=divide(absolute.sum((0, 1)), count),
                worst_pvt=np.fmax.reduce(pvt, axis=0), mape_n=nonzero.sum((0, 1)),
                mape=divide(100 * percentages.sum((0, 1)), nonzero.sum((0, 1))),
                r2=1 - divide((diff**2).sum((0, 1)), sst))


def scores(c, prediction, split, k, draw, ref):
    truth = c.y[:, c.indices(split)]
    if not np.isfinite(prediction).all():
        raise ValueError("nonfinite neural predictions")
    value = errors(truth, prediction)
    reference = errors(truth, ref)
    for j, name in enumerate(c.metrics):
        n = truth.shape[1]
        yield dict(category=c.kind, topology=c.topology, pdk=c.pdk, metric=name, unit=unit(name),
                   first=j == 0, support=k, split=split, draw=draw, queries=n,
                   missing=n * (1 if name in ONCE else 3) - value["scored"][j],
                   **{key: a[j] for key, a in value.items()},
                   **{"ref_" + key: a[j] for key, a in reference.items()})


def evaluate(model, norm, tasks, budgets, draws, device, *, validation_only=False):
    if model.training or any(p.requires_grad for p in model.parameters()):
        raise ValueError("evaluation requires frozen weights")
    start = time.monotonic()
    rows, checks = [], 0
    for draw, ks, maximum, val, group in batches(tasks, budgets, draws, validation_only=validation_only):
        grid = EvaluationGrid([c for _, c in group], device, norm)
        for k in ks:
            outputs = checked(grid, model, maximum, k)
            for (task, c), pred in zip(group, outputs):
                checks += 1
                for split, values in zip(SPLITS, [pred] if validation_only else np.split(pred, [val], axis=1)):
                    ref = support_mean(task.cell, 5 if k <= 5 else 10, draw, split)
                    rows.extend(scores(c, values * c.unit, split, k, draw, ref))
        del grid
    return pd.DataFrame(rows), dict(checks=checks, evaluation_seconds=time.monotonic() - start)
