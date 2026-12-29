"""Two-stage comparison only. Fit one residual network to out-of-fold support predictions."""

from time import monotonic

import numpy as np
import torch
from torch import nn
from torch.nn import functional as F

from anakim.dataset.endpoints import COORDINATES
from anakim.dataset.performance import SLOTS
from anakim.models.circuit import support_coordinates, support_stats
from anakim.training.transfer import Grid


def features(x, support, pred):
    """Build support statistics and input features without consulting query labels."""
    k = support.size(1)
    mean, scale = support_stats(support)
    z = (pred - mean) / scale
    sizes, _ = support_coordinates(x[..., :COORDINATES], k)
    rows = torch.cat((sizes[:, k:].clamp(-5, 5), x[:, k:, 2 * COORDINATES:]), -1)
    slots = torch.eye(SLOTS, device=x.device).expand(*pred.shape, -1)
    stats = torch.stack(torch.broadcast_tensors(z, pred.asinh(), mean.asinh(), scale.log1p(),
                                               support.isfinite().float().mean(1, keepdim=True)), -1)
    data = torch.cat((rows.unsqueeze(2).expand(*pred.shape, -1), slots, stats), -1)
    return data, scale, support.isfinite().sum(1, keepdim=True) >= 2


class Calibrated(nn.Module):
    """The first model stays frozen. Stage two pools all metrics, cells and PVTs."""

    def __init__(self, model, calibrator):
        super().__init__()
        self.model = model
        self.calibrator = calibrator

    def forward(self, graph, x, devices, support):
        pred = self.model(graph, x, devices, support)
        if not support.size(1):
            return pred
        data, scale, eligible = features(x, support, pred)
        residual = self.calibrator(data).squeeze(-1)
        return torch.where(eligible, pred + residual * scale, pred)


@torch.no_grad()
def cross_fit(model, norm, cells, device, seed):
    """Hold out each support design once, with all three PVT observations together."""
    k = len(cells[0].ids)
    if (k < 5 or k % 5 or model.training or any(p.requires_grad for p in model.parameters())
            or any(len(c.ids) != k or not np.all(c.splits == "train")
                   or len(set(c.ids)) != k for c in cells)):
        raise ValueError("expected a frozen predictor and distinct, train-only support per cell")
    grid = Grid(cells, device, relative=True)
    order = torch.rand(len(cells), k, generator=torch.Generator().manual_seed(seed)).argsort(-1)
    order = order.to(device).repeat_interleave(3, dim=0)
    cell = torch.arange(len(cells), device=device).repeat_interleave(3)
    pvt = torch.arange(3, device=device).repeat(len(cells))
    prefix = k - k // 5
    examples, residuals = [], []
    for i in range(5):
        indices = order.roll(i * (k // 5), dims=1)
        graph, x, devices = grid.inputs(cell, pvt, indices)
        x, devices = norm.inputs(x, devices)
        y = grid.y[cell[:, None], pvt[:, None], indices]
        support, multiplier = norm.targets(y[:, :prefix], prefix)
        pred = model(graph, x, devices, support)
        data, scale, eligible = features(x, support, pred)
        truth = (y[:, prefix:] / multiplier).asinh()
        valid = eligible & truth.isfinite()
        examples.append(data[valid])
        residuals.append(((truth - pred) / scale)[valid])
    return torch.cat(examples), torch.cat(residuals)


def train_calibrator(model, norm, cells, device, steps, seed=20261229):
    """Use only supports to learn the standardized residual of a frozen first pass."""
    start = monotonic()
    data, target = cross_fit(model, norm, cells, device, seed)
    if not len(data) or not (data.isfinite().all() and target.isfinite().all()):
        raise ValueError("empty or invalid calibration examples")
    with torch.random.fork_rng(devices=[]):
        torch.random.default_generator.manual_seed(seed)
        net = nn.Sequential(nn.Linear(data.shape[1], 64), nn.SiLU(), nn.Linear(64, 64),
                            nn.SiLU(), nn.Linear(64, 1)).to(device)
    nn.init.zeros_(net[-1].weight)
    nn.init.zeros_(net[-1].bias)
    optimizer = torch.optim.AdamW(net.parameters(), lr=.002)
    indices = torch.randint(len(data), (max(steps), 512), generator=torch.Generator().manual_seed(seed)).to(device)
    elapsed = 0.
    for step, ids in enumerate(indices, 1):
        optimizer.zero_grad(set_to_none=True)
        loss = F.smooth_l1_loss(net(data[ids]).squeeze(-1), target[ids], beta=.05)
        loss.backward()
        torch.nn.utils.clip_grad_norm_(net.parameters(), 1., error_if_nonfinite=True)
        optimizer.step()
        if step in steps:
            if data.is_cuda:
                torch.cuda.synchronize(device)
            elapsed += monotonic() - start
            yield Calibrated(model, net).eval().requires_grad_(False), dict(
                updates=step, examples=len(data), adapt_seconds=elapsed,
                parameters=sum(p.numel() for p in net.parameters()))
            net.train().requires_grad_(True)
            start = monotonic()
