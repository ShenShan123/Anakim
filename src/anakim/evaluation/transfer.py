"""Matched fixed-topology baselines and scoring in physical units."""

from __future__ import annotations

from pathlib import Path
import time
from typing import TYPE_CHECKING

import numpy as np
from sklearn.ensemble import ExtraTreesRegressor
from sklearn.gaussian_process import GaussianProcessRegressor
from sklearn.gaussian_process.kernels import Matern
from sklearn.preprocessing import StandardScaler

from anakim.dataset.transfer import Cell, decode, encode
from anakim.pdk.catalog import digest

if TYPE_CHECKING:
    from tabpfn import TabPFNRegressor

TABPFN_SHA256 = "2ab5a07d5c41dfe6db9aa7ae106fc6de898326c2765be66505a07e2868c10736"


def tabpfn(path: Path, device: str) -> TabPFNRegressor:
    from tabpfn import TabPFNRegressor
    from tabpfn.base import RegressorModelSpecs, initialize_tabpfn_model

    if digest(path) != TABPFN_SHA256:
        raise ValueError("expected the pinned TabPFN v2 regression checkpoint")
    specs = RegressorModelSpecs(*initialize_tabpfn_model(path, "regressor", "fit_preprocessors"))
    return TabPFNRegressor(model_path=specs, device=device, n_estimators=2, n_jobs=1, random_state=0)


def baseline(c: Cell, k: int, method: str, regressor: TabPFNRegressor | None = None,
             support_seed: int | None = None, split: str = "test", *, timings=None) -> np.ndarray:
    """Fit solely to the k support designs (all three PVTs). Return physical predictions."""
    s, q = c.support(support_seed)[:k], c.indices(split)
    if not k or len(s) != k or np.intersect1d(s, q).size:
        raise ValueError("a local model needs measured support")
    if method == "mean":
        return np.broadcast_to(c.y[:, s].mean(1, keepdims=True), (3, len(q), c.y.shape[-1]))
    x = c.x[:, s].reshape(3 * k, -1)
    varies = np.ptp(x, axis=0) > 0
    x = x[:, varies]
    query = c.x[:, q].reshape(3 * len(q), -1)[:, varies]
    vdd = c.conditions[0]["vdd_v"]
    scalar = c.y.shape[-1] == 1
    if scalar:
        # Use support statistics only. Tiny units such as seconds can look constant in float32.
        values = c.y[:, s].reshape(-1)
        # A crossing may be undefined at just one of the support PVTs.
        valid = np.isfinite(values)
        if not valid.any():
            return np.full((3, len(q), 1), np.nan)
        x, values = x[valid], values[valid]
        mean, scale = values.mean(), values.std()
        if not scale:
            return np.full((3, len(q), 1), mean)
        y = (values - mean) / scale
    else:
        y = encode(c.y[:, s], c.kind, vdd).reshape(3 * k, 4)
    start = time.monotonic()
    if method == "trees":
        model = ExtraTreesRegressor(n_estimators=64, random_state=0)
    elif method == "gp":
        scaler = StandardScaler().fit(x)
        model = GaussianProcessRegressor(Matern(np.sqrt(x.shape[1]), nu=1.5),
                                         normalize_y=True, optimizer=None, alpha=.01)
        x, query = scaler.transform(x), scaler.transform(query)
    elif method == "tabpfn" and regressor is not None:
        model = regressor
        if not scalar:
            y = y[:, 0]
    else:
        raise ValueError(f"unknown baseline or missing model for {method}")
    model.fit(x, y)
    fitted = time.monotonic()
    pred = model.predict(query)
    if timings is not None:
        timings["predict_seconds"] += time.monotonic() - fitted
        timings["fit_seconds"] += fitted - start
        timings["fits"] += 1
    if method == "tabpfn" and not scalar:
        return (np.sinh(3 * pred.astype(np.float64)) * 1e-6).reshape(3, len(q), 1)
    if scalar:
        return (pred.astype(np.float64) * scale + mean).reshape(3, len(q), 1)
    return decode(pred.reshape(3, len(q), 4), c.kind, vdd)


def score(c: Cell, pred: np.ndarray, method: str, k: int, split: str = "test") -> list[dict]:
    truth = c.y[:, c.indices(split)]
    if pred.shape[:2] != truth.shape[:2] or pred.shape[-1] not in (1, 4) or not np.isfinite(pred).all():
        raise ValueError("incomplete predictions")
    records = []
    for i, condition in enumerate(c.conditions):
        row = dict(method=method, circuit=c.kind, topology=c.topology, pdk=c.pdk,
                   pool=c.pool, support=k, queries=len(truth[i]), **condition)
        if pred.shape[-1] == 4:
            positive = pred[i, :, 3] >= .5
            functional = truth[i, :, 3] == 1
            row.update(tp=int((positive & functional).sum()), fp=int((positive & ~functional).sum()),
                       fn=int((~positive & functional).sum()))
        for j, metric in enumerate(c.metrics[:pred.shape[-1]]):
            diff = pred[i, :, j] - truth[i, :, j]
            records.append(dict(row, metric=metric, mae=float(np.abs(diff).mean()),
                                mse=float((diff ** 2).mean())))
    return records
