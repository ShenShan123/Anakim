"""Per-metric accuracy on identical frozen queries at every support budget."""

from dataclasses import replace

import numpy as np

from anakim.dataset.performance import FINAL_TARGETS, ONCE, TARGETS, schema_targets


def support_mean(cell, k, seed, split="test"):
    ids = cell.support(seed)[:k]
    if not k or len(ids) != k or np.intersect1d(ids, cell.indices(split)).size:
        raise ValueError("invalid measured support")
    examples = cell.y[:, ids]
    count = np.isfinite(examples).sum(1, keepdims=True)
    mean = np.divide(np.nansum(examples, axis=1, keepdims=True), count,
                     out=np.full(count.shape, np.nan), where=count > 0)
    return np.broadcast_to(mean, (3, len(cell.indices(split)), cell.y.shape[-1]))


def fixed_topology(cell, k, seed, method, regressor=None, split="test", timings=None):
    """Fit each metric to the same support IDs, dropping only missing observations."""
    from anakim.evaluation.transfer import baseline

    pred = np.full((3, len(cell.indices(split)), cell.y.shape[-1]), np.nan)
    for j in range(len(cell.metrics)):
        scalar = replace(cell, y=cell.y[..., j:j+1])
        pred[..., j:j+1] = baseline(scalar, k, method, regressor, seed, split, timings=timings)
    return pred


def balanced_cell(cell, limits):
    """Use the same sorted design-ID prefixes as Dataset.balanced for both support and query."""
    selected = []
    for name, count in limits.items():
        candidates = cell.indices(name)
        if len(candidates) < count:
            raise ValueError(f"insufficient {name} designs in {cell.topology}")
        selected.extend(candidates[np.argsort(cell.ids[candidates])[:count]])
    selected = np.sort(selected)
    return replace(cell, ids=cell.ids[selected], splits=cell.splits[selected], x=cell.x[:, selected],
                   devices=cell.devices[:, selected], y=cell.y[:, selected])


def performance_scores(cell, pred, method, k, split="test"):
    truth = cell.y[:, cell.indices(split)]
    schemas = (FINAL_TARGETS[cell.kind], TARGETS[cell.kind], schema_targets(cell.kind, array_ports=False))
    if cell.metrics not in schemas or pred.shape != truth.shape:
        raise ValueError("unexpected performance schema")
    for i, point in enumerate(cell.conditions):
        for j, metric in enumerate(cell.metrics):
            if metric in ONCE and point["temperature_c"] != 25:
                continue
            mask = np.isfinite(truth[i, :, j])
            estimates = pred[i, mask, j]
            available = np.isfinite(estimates).all()
            if not available and not (method in ("mean", "gp", "trees", "tabpfn") and np.isnan(estimates).all()):
                raise ValueError("incomplete performance predictions")
            diff = estimates - truth[i, mask, j]
            yield dict(method=method, category=cell.kind, topology=cell.topology, pdk=cell.pdk,
                       support=k, metric=metric, queries=len(mask), measured=int(mask.sum()),
                       missing=int((~mask).sum()), scored=len(diff) if available else 0,
                       mae=float(np.abs(diff).mean()) if available and len(diff) else None, **point)
