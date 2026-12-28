"""Physical coordinates, robust source statistics and reversible episode transforms."""

import numpy as np
import torch

from anakim.dataset.endpoints import COORDINATES
from anakim.training.joint import transform

SUPPORT_SCALES = {"asinh": 1., "asinh_mid": .2, "asinh_small": .05,
                  "asinh_1e-3": .001, "asinh_1e-5": .00001, "asinh_geo": .05, "asinh_min": .2,
                  "asinh_q05": .2, "asinh_signed": 1., "asinh_profile": 1.}
MODES = ("signed_log", "robust", *SUPPORT_SCALES, "adaptive", "design", "pdk")
CONTINUOUS = [*range(COORDINATES), *range(2 * COORDINATES, 2 * COORDINATES + 3)]
DEVICE = [0, 1, 3, 4, 5, 6, 7]


def robust(values):
    """Median and normal-consistent IQR with a fallback for tied or absent inputs."""
    if not len(values):
        return 0., 1.
    lo, center, hi = np.quantile(values, [.25, .5, .75])
    scale = (hi - lo) / 1.349
    if scale < 1e-6:
        scale = np.std(values, dtype=np.float64)
    return float(center), float(scale) if scale >= 1e-6 else 1.


def fit_inputs(cells):
    """Fit on a common calibration prefix from each selected training cell.

    Every scale contains these 132 designs or the full shorter cell. Count each characterized device
    vector once, independently of how often its binding occurs in a graph.
    """
    xs, devices = [], []
    for c in cells:
        ids = c.indices("train")[:132]
        if not len(ids):
            raise ValueError("empty source cell")
        xs.append(c.x[:, ids].reshape(-1, c.x.shape[-1]))
        d = c.devices[:, ids, :, :8].reshape(-1, 8)
        devices.append(d[d[:, 2] > 0])
    x = np.concatenate(xs)
    d = np.unique(np.concatenate(devices), axis=0)
    coords = [robust(x[x[:, j + COORDINATES] > 0, j]) for j in range(COORDINATES)]
    pvt = x[:, 2 * COORDINATES:2 * COORDINATES + 3].copy()
    pvt[:, 2] = np.log(pvt[:, 2])
    return dict(global_stats=coords + [robust(v) for v in pvt.T],
                device_stats=[robust(d[:, j]) for j in DEVICE])


def profile_scale(values, valid, count, minimum, geometric):
    """Compare Gaussian profile likelihoods on support, including the Jacobian."""
    average = values.abs().sum(1, keepdim=True) / count
    scales = torch.stack([average, .2 * average, .05 * geometric, .2 * minimum], dim=-1)
    # Constrain the longest tail. Near-zero clusters can otherwise make an
    # arbitrarily small scale attractive to the fitted density.
    floor = 1e-8 * values.abs().amax(1, keepdim=True)
    scales = torch.maximum(scales, floor[..., None]).clamp_min(1e-12)
    z = torch.asinh(values[..., None] / scales)
    mean = z.sum(1, keepdim=True) / count[..., None]
    variance = ((z - mean).square() * valid[..., None]).sum(1, keepdim=True) / count[..., None]
    # -2 log |d asinh(x/s) / dx| = log(x² + s²).
    penalty = (values[..., None].square() + scales.square()).log()
    score = (variance + 1e-6).log() + (penalty * valid[..., None]).sum(1, keepdim=True) / count[..., None]
    return scales.gather(-1, score.argmin(-1, keepdim=True)).squeeze(-1)


def support_scale(visible, mode):
    """Compute the per-output statistic with a zero sentinel for empty columns."""
    valid = visible.isfinite()
    magnitude = visible.abs().masked_fill(~valid, 0.)
    count = valid.sum(1, keepdim=True).clamp_min(1)
    if not visible.size(1) or mode not in ("asinh_geo", "asinh_min", "asinh_q05", "asinh_signed", "asinh_profile"):
        return magnitude.sum(1, keepdim=True) / count

    positive = magnitude > 0
    observed = positive.any(1, keepdim=True)
    nonzero = magnitude.masked_fill(~positive, torch.inf)
    if mode == "asinh_q05":
        # Lower order statistic. This remains a witnessed magnitude even
        # for a sparse column with widely separated support observations.
        index = (positive.sum(1, keepdim=True) - 1).clamp_min(0) // 20
        return nonzero.sort(1).values.gather(1, index).masked_fill(~observed, 0.)
    minimum = nonzero.amin(1, keepdim=True).masked_fill(~observed, 0.)
    if mode == "asinh_min":
        return minimum

    values = visible.masked_fill(~valid, 0.)
    if mode == "asinh_signed":
        # Keep log-like scaling for one-sided responses. For signed or
        # zero-inflated columns widen the linear region around zero.
        pos = values.clamp_min(0.).sum(1, keepdim=True) / count
        neg = (-values).clamp_min(0.).sum(1, keepdim=True) / count
        zeros = visible.eq(0.).sum(1, keepdim=True) / count
        return .2 * minimum + 2 * torch.minimum(pos, neg) + zeros * (pos + neg)

    total = magnitude.masked_fill(~positive, 1.).log().sum(1, keepdim=True)
    geometric = (total / positive.sum(1, keepdim=True).clamp_min(1)).exp()
    if mode == "asinh_profile":
        return profile_scale(values, valid, count, minimum, geometric).masked_fill(~observed, 0.)
    return geometric.masked_fill(~observed, 0.)


class Normalization:
    def __init__(self, mode, stats, device):
        if mode not in MODES:
            raise ValueError("unknown normalization")
        self.mode = mode
        self.rescale = mode != "signed_log" and mode not in SUPPORT_SCALES
        self.multiplier = SUPPORT_SCALES.get(mode, 1.)
        self.adaptive = mode not in ("signed_log", "robust")
        self.design = mode != "pdk"
        self.pdk = mode != "design"
        if self.rescale:
            self.x = torch.tensor(stats["global_stats"], device=device).T
            self.d = torch.tensor(stats["device_stats"], device=device).T
            self.columns = torch.tensor(CONTINUOUS, device=device)
            self.channels = torch.tensor(DEVICE, device=device)

    @staticmethod
    def smooth(values, stats):
        z = (values - stats[0]) / stats[1]
        return z / (1 + (z / 4).square()).sqrt()

    def inputs(self, x, devices):
        if not self.rescale:
            return x, devices
        a = x.index_select(-1, self.columns)
        a[..., -1] = a[..., -1].log()
        v = self.smooth(a, self.x)
        v[..., :COORDINATES] *= x[..., COORDINATES:2 * COORDINATES]
        if not self.design:
            v[..., :COORDINATES] = x[..., :COORDINATES]
        if not self.pdk:
            return torch.cat((v[..., :COORDINATES], x[..., COORDINATES:]), -1), devices
        d = self.smooth(devices.index_select(-1, self.channels), self.d)
        d = d.masked_fill(devices[..., 2:3] == 0, 0.)
        return x.index_copy(-1, self.columns, v), devices.index_copy(-1, self.channels, d)

    def targets(self, y, k):
        """Inputs are already in fixed reference units. Never estimate from a query."""
        if not self.adaptive:
            return transform(y, "signed_log"), None
        scale = support_scale(y[:, :k], self.mode)
        scale = torch.where(scale > 0, (self.multiplier * scale).clamp_min(1e-12), 1.)
        return torch.asinh(y / scale), scale

    def decode(self, pred, scale):
        z = pred.double()
        return z.sinh() * scale if self.adaptive else z.sign() * z.abs().expm1()
