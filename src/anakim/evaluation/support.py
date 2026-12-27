"""Support selection and matched controls for the paired study."""

from dataclasses import replace

import numpy as np
from scipy.spatial.distance import cdist

from anakim.dataset.joint import fingerprint, unit
from anakim.evaluation.joint import checked, subset
from anakim.evaluation.paired import EvaluationGrid, errors
from anakim.evaluation.performance import fixed_topology, support_mean


def select(x, count, rule):
    """Return nested distinct indices using only the candidate sizing coordinates."""
    if rule not in ("gsx", "herding") or not 0 < count <= len(x) or not np.isfinite(x).all():
        raise ValueError("invalid sampling rule, budget or coordinates")
    a = x[:, np.ptp(x, axis=0) > 0].astype(float)
    if not a.shape[1]:
        return np.arange(count)
    a = (a - a.mean(0)) / a.std(0)
    if rule == "herding":
        # Mean Gaussian similarity to the train pool. Avoid a full N x N matrix.
        bandwidth = 2 * a.shape[1]
        density = np.concatenate([np.exp(-cdist(a[i:i+256], a, "sqeuclidean") / bandwidth).mean(1)
                                  for i in range(0, len(a), 256)])
        rank = density.copy()
    else:
        rank = -(a**2).sum(1)
    order = []
    for i in range(count):
        j = rank.argmax()
        order.append(j)
        distance = ((a - a[j])**2).sum(1)
        if rule == "herding":
            rank += density - np.exp(-distance / bandwidth)
        else:
            rank = np.minimum(rank, distance) if i else distance
        rank[order] = -np.inf
    return np.array(order)


def ordered_cell(cell, rule, maximum, *, include_test=False):
    train = cell.indices("train")
    if len(train) < maximum:
        raise ValueError("unavailable support budget")
    if rule == "random":
        order = cell.support(17)[:maximum]
    else:
        order = train[select(cell.x[1, train, :cell.coordinates], maximum, rule)]
    ids = np.r_[order, cell.indices("validation")]
    if include_test:
        ids = np.r_[ids, cell.indices("test")]
    if len(set(cell.ids[ids])) != len(ids) or not np.isin(order, train).all():
        raise ValueError("overlap or invalid support")
    return subset(cell, ids)


def herd(tasks, maximum):
    """Pass draw=None to the paired evaluator to use these prefixes in order."""
    for task in tasks:
        c = task.cell
        n = min(maximum, len(c.indices("train")))
        yield replace(task, cell=ordered_cell(c, "herding", n, include_test=True))


def compare(cell, rule, budgets, model, norm, device, estimator=None, timings=None):
    """The graph and all local controls see precisely the same prefix at each K."""
    if model.training or any(p.requires_grad for p in model.parameters()):
        raise ValueError("freeze weights before validation")
    maximum = max(budgets)
    c = ordered_cell(cell, rule, maximum)
    grid = EvaluationGrid([c], device, norm)
    truth = c.y[:, maximum:]
    for k in budgets:
        pred = checked(grid, model, maximum, k)[0] * c.unit
        if not np.isfinite(pred).all():
            raise ValueError("nonfinite graph output")
        forecasts = {"graph": pred, "mean": support_mean(c, k, None, "validation"),
                     "gp": fixed_topology(c, k, None, "gp", split="validation")}
        if estimator is not None:
            forecasts["tabpfn"] = fixed_topology(c, k, None, "tabpfn", estimator, "validation", timings)
        for method, prediction in forecasts.items():
            result = errors(truth, prediction)
            for j, name in enumerate(c.metrics):
                yield dict(category=c.kind, topology=c.topology, pdk=c.pdk, metric=name, unit=unit(name),
                           method=method, rule=rule, support=k, queries=truth.shape[1],
                           prefix=fingerprint(c.ids[:k]), measured=np.isfinite(truth[:, :, j]).sum(),
                           **{key: value[j] for key, value in result.items()})
