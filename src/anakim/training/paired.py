"""Parameter-matched joint pretraining with resumable, identical circuit episodes."""

from dataclasses import dataclass
from hashlib import sha256
import math
from pathlib import Path
import time

import numpy as np
import torch

from anakim.dataset.endpoints import TEST_PDKS
from anakim.dataset.joint import fingerprint
from anakim.dataset.transfer import BUDGETS
from anakim.evaluation.joint import subset
from anakim.models.tabular import ScratchTabPFN
from anakim.training.joint import Fit
from anakim.training.scaling import QUERIES
from anakim.training.transfer import performance_loss

# Match the v2 encoder at width 192 with six heads. Other models use four layers.
# Each pair gives the nearest graph and token widths divisible by four.
WIDTHS = {2: (172, 172), 3: (208, 212), 4: (240, 244), 6: (292, 296),
          8: (336, 340), 12: (412, 420)}
# Larger graph-only experiments. The tier still denotes the nearest equivalent
# PFN parameter budget. No additional PFN layers or weights are needed.
GRAPH_TIERS = {41: 768, 165: 1536}
GRAPHS = ("graph", "distance", "permuted", "distance_permuted", "distance_shuffled")
PERMUTATION = {"permuted": .25, "distance_permuted": .25, "distance_shuffled": 1.}
METHODS = ("graph", "tokens", "scratch", "tabpfn_init", *GRAPHS[1:])
CAPS = (132, 264, 528, 1056, 2112, 0)


@dataclass(frozen=True)
class Experiment:
    method: str
    depth: int = 2
    cap: int = 0
    fold: int = -1
    mode: str = "asinh"
    seed: int = 20261221
    steps: int = 9600
    batch: int = 24
    peak_lr: float = .0002

    @property
    def name(self):
        return (f"{self.method}-{self.mode}-d{self.depth}-n{self.cap}-f{self.fold}"
                f"-s{self.steps}-b{self.batch}-{self.seed}")

    @property
    def width(self):
        if self.depth in GRAPH_TIERS:
            if self.method not in GRAPHS:
                raise ValueError("extended tiers are for the graph regressor only")
            return GRAPH_TIERS[self.depth]
        if self.method in GRAPHS:
            return WIDTHS[self.depth][0]
        return WIDTHS[self.depth][1] if self.method == "tokens" else 192

    def model(self, features, pretrained=None):
        if self.method in GRAPHS:
            model = Fit("graph", self.width, self.steps, self.seed).model(features)
            model.distance_attention = self.method.startswith("distance")
            return model
        if self.method == "tokens":
            return Fit(self.method, self.width, self.steps, self.seed).model(features)
        if self.method not in METHODS:
            raise ValueError("unknown backbone")
        model = ScratchTabPFN(features, self.width, self.depth, heads=6)
        if self.method == "tabpfn_init":
            if pretrained is None:
                raise ValueError("the pinned TabPFN v2 regression weights are required")
            model.blocks.load_state_dict(pretrained[:self.depth].state_dict(), strict=True)
        return model


def training_cells(sources, cap):
    """Nested train-only samples, independent of model, training seed and labels."""
    selected = []
    for c in sources:
        if c.pdk in TEST_PDKS:
            raise ValueError("test process in training")
        rng = np.random.default_rng([20261227, int(str(c.ids[0])[:8], 16)])
        ids = rng.permutation(c.indices("train"))[:cap or None]
        if len(ids) < max(BUDGETS) + QUERIES:
            raise ValueError("too few distinct training designs")
        selected.append(subset(c, ids))
    return selected


def source_ids(cells):
    return {f"{c.topology}/{c.pdk}": [len(c.ids), fingerprint(c.ids)] for c in cells}


def episodes(cells, job):
    """Balance cells and PVTs at each K, using shuffled decks without replacement.

    The data RNG is independent of all model and augmentation draws. Materialize
    the integer indices once so resume is a seek, including under CUDA graphs.
    """
    rng = np.random.default_rng(job.seed + 1)
    sizes = np.array([len(c.ids) for c in cells])
    if job.steps % len(BUDGETS) or min(sizes) < max(BUDGETS) + QUERIES:
        raise ValueError("incomplete training cycle or insufficient data")
    shape = (job.steps, job.batch, max(BUDGETS) + QUERIES + 2)
    plan = np.zeros(shape, dtype=np.int32)
    seen = np.zeros((len(cells), 3, max(sizes)), dtype=bool)
    for offset, k in enumerate(BUDGETS):
        length = k + QUERIES
        count = job.steps // len(BUDGETS) * job.batch
        task = rng.permuted(np.broadcast_to(np.arange(3 * len(cells)),
                            (math.ceil(count / (3 * len(cells))), 3 * len(cells))), axis=1).ravel()[:count]
        rows = np.zeros((count, shape[2]), dtype=np.int32)
        rows[:, 0], rows[:, 1] = np.divmod(task, 3)
        groups = np.split(np.argsort(task), np.cumsum(np.bincount(task, minlength=3 * len(cells)))[:-1])
        for i, where in enumerate(groups):
            cell, pvt = divmod(i, 3)
            n = sizes[cell]
            take = (n // length) * length
            decks = math.ceil(len(where) * length / take)
            order = rng.permuted(np.broadcast_to(np.arange(n), (decks, n)), axis=1)
            # At the longest prefix, deal the first deck's unused tail first
            # in the next shuffle. This covers all PVT rows even at full size.
            if k == max(BUDGETS) and decks > 1 and take < n:
                tail = order[0, take:]
                order[1] = np.r_[tail, order[1, ~np.isin(order[1], tail)]]
            ids = order[:, :take].reshape(-1, length)[:len(where)]
            rows[where, 2:2 + length] = ids
            seen[cell, pvt, ids] = True
        plan[offset::len(BUDGETS)] = rows.reshape(-1, job.batch, shape[2])
    return torch.from_numpy(plan), dict(episodes=sha256(plan).hexdigest(),
                                       sampled_designs=int(seen.any(1).sum()), sampled_pvts=int(seen.sum()))


def learning_rate(step, steps, peak):
    """Linear warm-up for 5%, cosine decay to 5% of peak. Steps are zero-based."""
    warm = max(1, round(.05 * steps))
    if step < warm:
        return peak * (step + 1) / warm
    return peak * (.525 + .475 * math.cos(math.pi * (step - warm + 1) / (steps - warm)))


def save_checkpoint(path: Path, bundle):
    temporary = path.with_suffix(".tmp")
    torch.save(bundle, temporary)
    temporary.replace(path)


def permute_metrics(targets, probability=.25):
    """Move the same slot and its mask for every support and query in an episode."""
    batch, _, slots = targets.shape
    indices = torch.rand(batch, 1, slots, device=targets.device).argsort(-1)
    choose = torch.rand(batch, 1, 1, device=targets.device) < probability
    return torch.where(choose, targets.gather(2, indices.expand_as(targets)), targets)


def train(model, grid, norm, plan, job, path, contract, *, interval=600, stop_after=None):
    """Persist the next episode, optimizer, weights, RNGs, and cumulative counters."""
    device = grid.x.device
    cuda = device.type == "cuda"
    model.train().to(device)
    lr = torch.tensor(job.peak_lr, device=device) if cuda else job.peak_lr
    optimizer = torch.optim.AdamW(model.parameters(), lr=lr, fused=cuda, capturable=cuda)
    empty = torch.zeros((), device=device, dtype=torch.long)
    running = torch.zeros((), device=device)
    first, elapsed, history = 0, 0., []
    if path.is_file():
        state = torch.load(path, map_location="cpu", weights_only=True)
        if state["contract"] != contract:
            raise ValueError("incompatible checkpoint settings, schema or data")
        first, history = state["step"], state["history"]
        model.load_state_dict(state["model"])
        # Keep optimizer backend settings local if a job moves between CPU and CUDA.
        state["optimizer"]["param_groups"][0].update(capturable=cuda, fused=cuda)
        optimizer.load_state_dict(state["optimizer"])
        # With set_to_none=False, previously active parameters keep zero
        # gradients on tasks that skip them (e.g. the PFN prior at k > 0).
        for parameter in optimizer.state:
            parameter.grad = torch.zeros_like(parameter)
        if cuda:
            optimizer.param_groups[0]["lr"] = lr
            if state["cuda_rng"] is not None:
                torch.cuda.set_rng_state(state["cuda_rng"], device)
        torch.set_rng_state(state["cpu_rng"])
        empty.fill_(state["empty_tasks"])
        elapsed = history[-1]["seconds"]
        print("resuming", job.name, first, flush=True)
        del state
    start = time.monotonic()
    plan = plan.to(device)
    current = torch.empty_like(plan[0], dtype=torch.long)

    def update(k):
        cell, pvt = current[:, 0], current[:, 1]
        ids = current[:, 2:2 + k + QUERIES]
        graph, x, d = grid.inputs(cell, pvt, ids)
        x, d = norm.inputs(x, d)
        targets, _ = norm.targets(grid.y[cell[:, None], pvt[:, None], ids], k)
        if k and job.method in PERMUTATION:
            targets = permute_metrics(targets, PERMUTATION[job.method])
        optimizer.zero_grad(set_to_none=False)
        with torch.autocast("cuda", dtype=torch.bfloat16, enabled=cuda):
            pred = model(graph, x, d, targets[:, :k])
        loss = performance_loss(pred, targets[:, k:], targets[:, :k])
        empty.add_((~torch.isfinite(targets[:, k:]).any(dim=(1, 2))).sum())
        loss.backward()
        torch.nn.utils.clip_grad_norm_(model.parameters(), 1.)
        optimizer.step()
        running.add_(loss.detach())

    graphs = {}
    since = first
    end = min(job.steps, stop_after or job.steps)
    for step in range(first, end):
        k = BUDGETS[step % len(BUDGETS)]
        current.copy_(plan[step])
        rate = learning_rate(step, job.steps, job.peak_lr)
        if cuda:
            lr.fill_(rate)
        else:
            optimizer.param_groups[0]["lr"] = rate
        if cuda and step - first >= len(BUDGETS):
            if k not in graphs:
                pool = next(iter(graphs.values())).pool() if graphs else None
                graphs[k] = torch.cuda.CUDAGraph()
                with torch.cuda.graph(graphs[k], pool=pool):
                    update(k)
            graphs[k].replay()
        else:
            update(k)
        if (step + 1) % interval == 0 or step + 1 == end:
            error = running.item() / (step + 1 - since)
            if not math.isfinite(error):
                raise ValueError("nonfinite training loss")
            since = step + 1
            history.append(dict(step=since, loss=error, lr=rate, seconds=elapsed + time.monotonic() - start))
            print(job.name, history[-1], flush=True)
            save_checkpoint(path, dict(contract=contract, model=model.state_dict(), optimizer=optimizer.state_dict(),
                                       step=since, history=history, empty_tasks=empty.item(),
                                       cpu_rng=torch.get_rng_state(),
                                       cuda_rng=torch.cuda.get_rng_state(device) if cuda else None))
            running.zero_()
    model.eval().requires_grad_(False)
    return dict(history=history, train_seconds=history[-1]["seconds"], empty_tasks=empty.item())
