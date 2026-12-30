"""Fit independent source models and evaluate on disjoint held-out cells."""

from dataclasses import dataclass
import time

import numpy as np
import torch
from torch import Tensor
from torch.nn import functional as F

from anakim.dataset.transfer import BUDGETS, Cell, METRIC, PARAMS, SIZES
from anakim.models.circuit import CircuitRegressor, support_stats

OBJECTIVES = ("pooled", "multiscale", "cauchy")


@dataclass(frozen=True)
class Fold:
    kind: str
    pdk: str
    variants: bool = False
    paired_pdk: str = ""

    @property
    def regime(self) -> str:
        if self.variants:
            return "variants_technology" if self.pdk else "variants"
        if not self.kind and not self.pdk:
            return "all"
        return "joint" if self.kind and self.pdk else "topology" if self.kind else "technology"

    @property
    def name(self) -> str:
        if self.regime == "all":
            return "all"
        processes = "+".join(filter(None, (self.pdk, self.paired_pdk)))
        return f"{self.regime}-{self.kind or 'all'}-{processes or 'all'}"

    def source(self, cell: Cell) -> bool:
        return (cell.kind != self.kind and cell.pdk not in (self.pdk, self.paired_pdk)
                and not (self.variants and cell.new_topology))

    def target(self, cell: Cell) -> bool:
        return ((not self.variants or cell.new_topology) and (not self.kind or cell.kind == self.kind)
                and (not self.pdk or cell.pdk in (self.pdk, self.paired_pdk)))


def folds(cells: list[Cell], regime: str | None = None) -> list[Fold]:
    if regime == "all":
        return [Fold("", "")]
    processes = sorted({c.pdk for c in cells})
    if regime in ("variants", "variants_technology", "familiar"):
        jobs = [Fold("", pdk, variants=True) for pdk in ["", *processes]]
        if regime == "familiar":
            return jobs + [Fold("", pdk) for pdk in processes]
    else:
        jobs = [Fold(kind, pdk) for kind in ["", *METRIC] for pdk in ["", *processes] if kind or pdk]
    return [f for f in jobs if not regime or f.regime == regime]


def pad_stack(arrays: list[np.ndarray]) -> np.ndarray:
    shape = np.max([a.shape for a in arrays], axis=0)
    result = np.zeros((len(arrays), *shape), dtype=np.float32)
    for out, a in zip(result, arrays):
        out[tuple(slice(n) for n in a.shape)] = a
    return result


class Grid:
    """Keep the grid resident. Each episode samples one cell and one PVT per task."""

    def __init__(self, cells: list[Cell], device: str, lut: bool = True, relative: bool = False,
                 *, pack_designs=False) -> None:
        self.cells = cells
        self.device = device
        self.relative = relative
        self.offsets = None
        if pack_designs:
            # A few cells contain tens of thousands of designs. Share their offsets
            # across inputs, device features and targets, with no padding along design.
            offsets = np.cumsum([0, *(len(c.ids) for c in cells)])
            self.x = torch.as_tensor(np.concatenate([c.model_inputs(relative) for c in cells],
                                                    axis=1, dtype=np.float32), device=device)
            self.y = torch.as_tensor(np.concatenate([c.model_targets(relative) for c in cells],
                                                    axis=1, dtype=np.float32), device=device)
            shape = np.max([c.devices.shape for c in cells], axis=0)
            shape[1] = offsets[-1]
            packed = np.zeros(shape, dtype=np.float32)
            for c, start, stop in zip(cells, offsets[:-1], offsets[1:]):
                packed[:, start:stop, :c.devices.shape[2]] = c.devices
            self.devices = torch.as_tensor(packed, device=device)
            self.offsets = torch.as_tensor(offsets[:-1], device=device)
        else:
            self.x = torch.as_tensor(pad_stack([c.model_inputs(relative) for c in cells]), device=device)
            self.y = torch.as_tensor(pad_stack([c.model_targets(relative) for c in cells]), device=device)
            for i, cell in enumerate(cells):
                self.y[i, :, len(cell.ids):] = torch.nan
            self.devices = torch.as_tensor(pad_stack([c.devices for c in cells]), device=device)
        if not lut:
            self.devices[..., 3:] = 0
        self.graph = tuple(torch.as_tensor(pad_stack(items), device=device)
                           for items in zip(*(c.graph for c in cells)))
        ids = [torch.as_tensor(c.indices("train")) for c in cells]
        self.train = torch.nn.utils.rnn.pad_sequence(ids, batch_first=True).to(device)
        self.count = torch.tensor([len(i) for i in ids], device=device)

    def inputs(self, cell: Tensor, pvt: Tensor, indices: Tensor) -> tuple[tuple[Tensor, ...], Tensor, Tensor]:
        if self.offsets is None:
            x = self.x[cell[:, None], pvt[:, None], indices]
            devices = self.devices[cell[:, None], pvt[:, None], indices]
        else:
            rows = self.offsets[cell, None] + indices
            x = self.x[pvt[:, None], rows]
            devices = self.devices[pvt[:, None], rows]
        return tuple(a[cell] for a in self.graph), x, devices

    def targets(self, cell: Tensor, pvt: Tensor, indices: Tensor) -> Tensor:
        if self.offsets is None:
            return self.y[cell[:, None], pvt[:, None], indices]
        return self.y[pvt[:, None], self.offsets[cell, None] + indices]

    def predict(self, model: CircuitRegressor, cell: Tensor, pvt: Tensor, indices: Tensor, k: int) -> Tensor:
        support = self.targets(cell, pvt, indices[:, :k])
        return model(*self.inputs(cell, pvt, indices), support)

    def sample(self, source: Tensor, batch: int, n: int) -> tuple[Tensor, Tensor, Tensor]:
        cell = source[torch.randint(len(source), (batch,), device=self.device)]
        pvt = torch.randint(3, (batch,), device=self.device)
        # Random keys give distinct train designs without replacement, including all PVT siblings.
        keys = torch.rand(batch, self.train.size(1), device=self.device)
        invalid = torch.arange(keys.size(1), device=self.device) >= self.count[cell, None]
        order = keys.masked_fill(invalid, 2.).topk(n, largest=False).indices
        return cell, pvt, self.train[cell[:, None], order]

    @torch.no_grad()
    def evaluate(self, model: CircuitRegressor, i: int, k: int, split: str,
                 support_seed: int | None = None) -> np.ndarray:
        model.eval()
        c = self.cells[i]
        support = c.support(support_seed)[:k]
        queries = c.indices(split)
        if len(support) != k or not len(queries) or np.intersect1d(support, queries).size:
            raise ValueError("invalid support/query partition")
        cell = torch.full((3,), i, device=self.device)
        pvt = torch.arange(3, device=self.device)
        ids = torch.as_tensor(np.r_[support, queries], device=self.device).expand(3, -1)
        return self.predict(model, cell, pvt, ids, k).cpu().numpy()


def shunt_targets(x: Tensor, y: Tensor, eligible: Tensor) -> Tensor:
    """Add a synthetic parallel load to some training tasks with measured support."""
    # One conductance law per episode, evaluated independently at every design.
    drive = x[..., len(PARAMS) + SIZES.index("drive")]
    sink = x[..., len(PARAMS) + SIZES.index("sink")]
    mix = torch.rand_like(drive[:, :1])
    log_scale = 5 * torch.rand_like(mix) - 1
    conductance = (log_scale + mix * drive + (1 - mix) * sink).exp()  # µS
    active = eligible[:, None] & (torch.rand_like(mix) < .35)
    # Relative targets encode I/V in µS and P/V² in units of 10 µS.
    delta = torch.stack((conductance, .1 * conductance), dim=-1)
    supply = torch.asinh(torch.sinh(3 * y[..., :2]) + delta) / 3
    return torch.cat((torch.where(active[..., None], supply, y[..., :2]), y[..., 2:]), dim=-1)


def loss(pred: Tensor, truth: Tensor, relative: bool = False) -> Tensor:
    mask = torch.isfinite(truth)
    y = torch.where(mask, truth, 0.)
    reg = F.smooth_l1_loss(pred[..., :3], y[..., :3], beta=.04 if relative else .1, reduction="none")
    aux = F.binary_cross_entropy_with_logits(pred[..., 3], y[..., 3], reduction="none")
    if relative:
        # Counteract compression of high currents, keeping isolated extremes bounded in weight.
        weights = 1 + (.05 * torch.sinh(3 * y[..., :2]).abs()).sqrt().clamp(max=3.)
        supply = (reg[..., :2] * weights * mask[..., :2]).sum() / mask[..., :2].sum().clamp_min(1)
        bench = (reg[..., 2] * mask[..., 2]).sum() / mask[..., 2].sum().clamp_min(1)
        return .4 * supply + .45 * bench + .12 * (aux * mask[..., 3]).sum() / mask[..., 3].sum().clamp_min(1)
    return ((reg * mask[..., :3]).sum() / mask[..., :3].sum().clamp_min(1)
            + .1 * (aux * mask[..., 3]).sum() / mask[..., 3].sum().clamp_min(1))


def performance_loss(pred: Tensor, truth: Tensor, support: Tensor, *, physical=False, objective="default",
                     query_weight=None) -> Tensor:
    """Weight observed metrics equally. New objectives all require asinh targets."""
    if objective != "default" and objective not in OBJECTIVES:
        raise ValueError("unknown objective")
    mask = torch.isfinite(truth)
    observed = mask if query_weight is None else mask * query_weight
    floor = 1 if query_weight is None else 1e-8
    count = observed.sum(1)
    _, scale = support_stats(support)
    delta = torch.where(mask, pred - truth, 0.) / scale
    if objective == "cauchy":
        # The influence peaks at one for |delta| = 0.5 and then tapers.
        costs = .5 * (2 * delta).square().log1p()
    else:
        costs = F.smooth_l1_loss(delta, torch.zeros_like(delta), reduction="none", beta=.05)
    if physical or objective != "default":
        # Inverse asinh restores the physical ratios. The per-slot reference
        # and support multiplier cancel in both terms. Bound only this
        # auxiliary training calculation so that squared float32 errors fit.
        values = truth.masked_fill(~mask, 0.).clamp(-32., 32.).sinh()
        estimate = pred.masked_fill(~mask, 0.).clamp(-32., 32.).sinh()
        error = estimate - values
        _, spread = support_stats(support.clamp(-32., 32.).sinh())
        relative = error.abs() / values.abs().clamp_min(.001)
        if objective == "pooled":
            # Penalize the mean error per slot before taking logarithms.
            # A zero target contributes through the residual and squared terms.
            nonzero = values.ne(0.) if query_weight is None else values.ne(0.) * query_weight
            percentage = (relative * nonzero).sum(1) / nonzero.sum(1).clamp_min(floor)
            square = (error / spread).square()
            if query_weight is not None:
                square = square * query_weight
            squared = square.sum(1) / count.clamp_min(floor)
            costs = costs + .1 * (percentage.log1p() + squared.log1p())[:, None]
        elif objective == "multiscale":
            # Judge the same prediction at a coarser resolution to preserve
            # absolute differences in the upper tail of broad distributions.
            coarse = F.smooth_l1_loss((estimate / spread).asinh(), (values / spread).asinh(),
                                      reduction="none", beta=.05)
            costs = costs + .1 * relative.log1p() + .25 * coarse
        else:
            costs = costs + .1 * (relative.log1p() + (error / spread).square().log1p())
    metrics = (costs * observed).sum(1) / count.clamp_min(floor)
    active = (count > 0).sum(1)
    return (metrics.sum(1) / active.clamp_min(1)).sum() / (active > 0).sum().clamp_min(1)


def fit(grid: Grid, fold: Fold, steps: int, seed: int, width: int, layers: int,
        batch: int, queries: int, episode_seed: int | None = None,
        topologies: list[str] | None = None, shunt: bool = False,
        model_factory=None) -> tuple[torch.nn.Module, dict]:
    numeric = getattr(grid.cells[0], "numeric_only", False)
    if numeric and (shunt or not grid.relative):
        raise ValueError("performance labels require relative mode without shunt augmentation")
    if shunt and not grid.relative:
        raise ValueError("shunt augmentation requires relative inputs and targets")
    eligible = torch.tensor([c.kind == "opamp" for c in grid.cells], device=grid.device)
    torch.manual_seed(seed)
    source = torch.tensor([i for i, c in enumerate(grid.cells)
                           if fold.source(c) and (topologies is None or c.topology in topologies)], device=grid.device)
    if not len(source) or max(BUDGETS) + queries > grid.count[source].min().item():
        raise ValueError("insufficient training designs")
    if model_factory is None:
        model = CircuitRegressor(grid.x.size(-1), width, layers, grid.relative, ports=grid.graph[-1].size(-1),
                                 coordinates=grid.cells[0].coordinates, outputs=grid.y.size(-1),
                                 numeric_only=numeric, device_types=grid.graph[0].size(-1))
    else:
        model = model_factory()
    model = model.to(grid.device)
    if episode_seed is not None:
        # Model initialization consumes different numbers of draws as width changes.
        torch.manual_seed(episode_seed)
    cuda = grid.x.is_cuda
    lr = torch.tensor(8e-4, device=grid.device) if cuda else 8e-4
    optimizer = torch.optim.AdamW(model.parameters(), lr=lr, fused=cuda, capturable=cuda)
    schedule = torch.optim.lr_scheduler.OneCycleLR(optimizer, 8e-4, steps, pct_start=.1)
    stats = dict(parameters=sum(p.numel() for p in model.parameters()),
                 source_cells=len(source), train_designs=grid.count[source].sum().item(), history=[])
    start = time.monotonic()
    running = torch.zeros((), device=grid.device)
    skipped = torch.zeros((), device=grid.device, dtype=torch.long)
    seen = torch.zeros(grid.x.shape[0], grid.x.shape[2], dtype=torch.bool, device=grid.device)
    recorded = torch.ones((), dtype=torch.bool, device=grid.device)
    since = 0

    def update(k: int) -> None:
        cell, pvt, ids = grid.sample(source, batch, k + queries)
        seen[cell[:, None], ids] = recorded
        optimizer.zero_grad(set_to_none=False)
        graph, x, devices = grid.inputs(cell, pvt, ids)
        targets = grid.y[cell[:, None], pvt[:, None], ids]
        if shunt and k:
            targets = shunt_targets(x, targets, eligible[cell])
        with torch.autocast("cuda", dtype=torch.bfloat16, enabled=cuda):
            pred = model(graph, x, devices, targets[:, :k])
        if numeric:
            value = performance_loss(pred, targets[:, k:], targets[:, :k])
            skipped.add_((~torch.isfinite(targets[:, k:]).any(dim=(1, 2))).sum())
        elif targets.size(-1) == 1:
            # Equalize regression tasks using only the visible examples at this PVT.
            scale = targets[:, :k].std(1, keepdim=True).clamp_min(.01) if k else 1.
            value = F.smooth_l1_loss((pred - targets[:, k:]) / scale, torch.zeros_like(pred), beta=.05)
        else:
            value = loss(pred, targets[:, k:], grid.relative)
        value.backward()
        torch.nn.utils.clip_grad_norm_(model.parameters(), 1.)
        optimizer.step()
        running.add_(value.detach())

    # Warm up each support length once. Captured steps share gradient buffers and
    # the tensor learning rate. The random draws are refreshed on every replay.
    graphs: dict[int, torch.cuda.CUDAGraph] = {}
    for step in range(steps):
        k = BUDGETS[step % len(BUDGETS)]
        if cuda and step >= len(BUDGETS):
            if k not in graphs:
                graphs[k] = torch.cuda.CUDAGraph()
                # Replays are serial. Every update writes its own intermediates.
                with torch.cuda.graph(graphs[k], pool=graphs[BUDGETS[0]].pool() if k else None):
                    update(k)
            graphs[k].replay()
        else:
            update(k)
        schedule.step()
        if (step + 1) % 300 == 0 or step + 1 == steps:
            error = running.item() / (step + 1 - since)
            if not np.isfinite(error):
                raise ValueError("nonfinite training loss")
            stats["history"].append(dict(step=step + 1, loss=error, seconds=time.monotonic() - start))
            print(fold.name, stats["history"][-1], flush=True)
            running.zero_()
            since = step + 1
    stats["train_seconds"] = time.monotonic() - start
    stats["sampled_designs"] = seen.sum().item()
    stats["empty_tasks"] = skipped.item()
    model.eval().requires_grad_(False)
    return model, stats
