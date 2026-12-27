"""Matched episodes, scaling schedules and checkpoint contract for multi-output fits."""

from dataclasses import asdict, dataclass

import numpy as np
import torch

from anakim.dataset.asap7 import DEVICE_TYPES
from anakim.dataset.endpoints import ALL_PORTS, COORDINATES
from anakim.dataset.performance import SLOTS, TARGETS
from anakim.dataset.transfer import BUDGETS
from anakim.models.circuit import CircuitRegressor
from anakim.training.endpoints import ANCHOR, WIDTHS
from anakim.training.scaling import BATCH, LAYERS, QUERIES, STEPS
from anakim.training.transfer import Grid

TIERS = ("simple", "medium", "large", "very_large")
METHODS = ("graph", "tokens", "scratch", "scalar")


@dataclass(frozen=True)
class Fit:
    method: str
    width: int
    steps: int
    seed: int
    transform: str = "signed_log"
    per_tier: int = 6
    batch: int = BATCH
    fold: int = -1

    @property
    def name(self):
        return (f"{self.method}-{self.transform}-w{self.width}-s{self.steps}-b{self.batch}"
                f"-n{self.per_tier}-f{self.fold}-{self.seed}")

    def model(self, features):
        if self.method in ("graph", "scalar"):
            return CircuitRegressor(features, self.width, LAYERS, relative=True, ports=len(ALL_PORTS),
                                    coordinates=COORDINATES, outputs=1 if self.method == "scalar" else SLOTS,
                                    numeric_only=True, device_types=len(DEVICE_TYPES) if features == 67 + len(TARGETS) else 9)
        from anakim.models.tabular import ScratchTabPFN, TokenTransformer
        return {"tokens": TokenTransformer, "scratch": ScratchTabPFN}[self.method](features, self.width)

    def restore(self, path, schema, features, device):
        bundle = torch.load(path, map_location="cpu", weights_only=True)
        if bundle["schema"] != schema or bundle["fit"] != asdict(self):
            raise ValueError("incompatible checkpoint schema, split or experiment")
        model = self.model(features)
        model.load_state_dict(bundle["state"])
        return model.eval().requires_grad_(False).to(device)


def nested(roster, seed, n):
    """Add one schematic per tier at a time, keeping all four source processes."""
    rng = np.random.default_rng(seed)
    selected = []
    for tier in TIERS:
        names = sorted(t for t, v in roster.items() if not v["holdout"] and v["scale"] == tier)
        if not 1 <= n <= len(names):
            raise ValueError("invalid tier quota")
        selected.extend(rng.permutation(names)[:n].tolist())
    return sorted(selected)


def arithmetic(method, width, batch=BATCH):
    """Estimated training FLOPs, mean over the six support lengths.

    Include dense attention, linear projections and their backward passes.
    Exclude static graph encoding, normalization, optimizer and elementwise ops.
    """
    w, q = width, QUERIES
    t = np.array(BUDGETS, dtype=float) + q
    if method in ("graph", "scalar"):
        # 82 distinct device messages after factoring the source graphs.
        m = SLOTS if method == "graph" else 1
        macs = t * ((86 + 32 + 3*m + 1)*w + w*w + 82*(8*32 + 32**2)) + q*w*m
    else:
        from anakim.models.tabular import tabular_macs
        macs = tabular_macs(method, w, t, q)
    if method != "scratch":
        macs += LAYERS * (10*t*w*w + 2*t*t*w)
    return float(6 * batch * macs.mean())


def schedule(method, seed, batch=BATCH, steps=STEPS):
    """Nested coverage, fixed updates, then fixed estimated arithmetic, sharing the anchor."""
    def job(w, s=steps, n=6):
        return Fit(method, w, s, seed, per_tier=n, batch=batch)

    yield job(ANCHOR)
    for w in WIDTHS:
        if w != ANCHOR:
            yield job(w)
    for n in (1, 2, 3, 4):
        yield job(ANCHOR, n=n)
    cycle = len(BUDGETS)
    for w in WIDTHS:
        if w != ANCHOR:
            count = max(1, round(steps * arithmetic(method, ANCHOR) / arithmetic(method, w) / cycle))
            if count * cycle != steps:
                yield job(w, count * cycle)


def transform(y, name):
    if name == "linear":
        return y
    if name != "signed_log":
        raise ValueError("unknown transform")
    return y.sign() * y.abs().log1p()


def decode(pred, name):
    pred = pred.astype(np.float64)
    if name == "signed_log":
        pred = np.sign(pred) * np.expm1(np.abs(pred))
    if not np.isfinite(pred).all():
        raise ValueError("nonfinite decoded prediction")
    return pred


def prepare(cells, device, job, *, training):
    grid = Grid(cells, device, relative=True)
    if job.method == "scalar":
        grid.y = grid.y[..., :1]
    if training:
        for i, c in enumerate(cells):
            grid.y[i, :, np.flatnonzero(c.splits != "train")] = torch.nan
    grid.y = transform(grid.y, job.transform)
    return grid
