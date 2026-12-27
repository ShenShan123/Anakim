"""Batched frozen-weight checks with physically scored validation and test partitions."""

from collections import defaultdict
from dataclasses import replace
import time

import numpy as np
import pandas as pd
import torch

from anakim.dataset.joint import SPLITS
from anakim.evaluation.performance import performance_scores
from anakim.training.joint import decode, prepare


def subset(c, ids):
    return replace(c, ids=c.ids[ids], splits=c.splits[ids], x=c.x[:, ids],
                   devices=None if c.devices is None else c.devices[:, ids], y=c.y[:, ids])


def batches(tasks, budgets, draws, *, validation_only=False):
    """Sort rows as nested train prefix followed by disjoint validation and test queries."""
    for draw in draws:
        groups = defaultdict(list)
        for task in tasks:
            c = task.cell
            support = c.support(draw)[:max(budgets)]
            queries = [c.indices(s) for s in (SPLITS[:1] if validation_only else SPLITS)]
            ids = np.concatenate([support, *queries])
            if len(set(c.ids[ids])) != len(ids) or not all(map(len, queries)):
                raise ValueError("support/query collision or missing queries")
            groups[(len(support), len(queries[0]), 0 if validation_only else len(queries[1]))].append(
                (task, subset(c, ids)))
        for (maximum, val, test), group in groups.items():
            ks = [k for k in budgets if k <= maximum and (k or draw == draws[0])]
            if not ks:
                continue
            limit = max(1, 3200 // (maximum + val + test))
            for start in range(0, len(group), limit):
                yield draw, ks, maximum, val, group[start:start+limit]


@torch.no_grad()
def checked(grid, model, maximum, k):
    """Mutate hidden values and their finite masks across *all* conditions."""
    b, _, n, _ = grid.y.shape
    device = grid.device
    cell = torch.arange(b, device=device).repeat_interleave(3)
    pvt = torch.arange(3, device=device).repeat(b)
    ids = torch.cat((torch.arange(k, device=device), torch.arange(maximum, n, device=device)))
    ids = ids.expand(b * 3, -1)
    hidden = grid.y[:, :, maximum:]
    original = hidden.clone()
    prediction = grid.predict(model, cell, pvt, ids, k)
    hidden.copy_(torch.where(original.isfinite(), -9999., torch.nan))
    changed = grid.predict(model, cell, pvt, ids, k)
    hidden.copy_(torch.where(original.isfinite(), torch.nan, 9999.))
    flipped = grid.predict(model, cell, pvt, ids, k)
    hidden.copy_(original)
    if not torch.equal(prediction, changed) or not torch.equal(prediction, flipped):
        raise ValueError("prediction depends on hidden query values or validity")
    return prediction.reshape(b, 3, n - maximum, -1).cpu().numpy()


def evaluate(model, job, tasks, budgets, draws, device):
    if model.training or any(p.requires_grad for p in model.parameters()):
        raise ValueError("evaluation requires a frozen regressor")
    rows, checks = [], 0
    start = time.monotonic()
    for draw, ks, maximum, val, group in batches(tasks, budgets, draws):
        grid = prepare([c for _, c in group], device, job, training=False)
        for k in ks:
            outputs = decode(checked(grid, model, maximum, k), job.transform)
            for (task, c), pred in zip(group, outputs):
                checks += 1
                for split, values in zip(SPLITS, np.split(pred, [val], axis=1)):
                    if job.method == "scalar":
                        values = np.pad(values, ((0, 0), (0, 0), (0, len(c.unit)-1)))
                    for row in performance_scores(c, values * c.unit, job.method, k, split):
                        if job.method != "scalar" or row["metric"] == c.metrics[0]:
                            rows.append(dict(row, report=task.report, tier=task.tier, split=split, draw=draw))
        del grid
    return pd.DataFrame(rows), dict(checks=checks, evaluation_seconds=time.monotonic() - start)
