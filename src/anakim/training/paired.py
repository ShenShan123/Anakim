"""Parameter-matched joint pretraining with resumable, identical circuit episodes."""

from dataclasses import dataclass
from hashlib import sha256
import math
from pathlib import Path
import time

import numpy as np
import torch

from anakim.dataset.asap7 import SHORT_QUERIES, SHORT_SUPPORT
from anakim.dataset.endpoints import TEST_PDKS
from anakim.dataset.focus import AXES, CRITICAL
from anakim.dataset.phases import TRANSFER_HOLDOUTS
from anakim.dataset.joint import fingerprint
from anakim.dataset.transfer import BUDGETS
from anakim.evaluation.joint import subset
from anakim.models.circuit import configure_backbone
from anakim.models.tabular import ScratchTabPFN
from anakim.training.joint import Fit
from anakim.training.scaling import QUERIES
from anakim.training.transfer import Grid, performance_loss

# Match the v2 encoder at width 192 with six heads. Other models use four layers.
# Each pair gives the nearest graph and token widths divisible by four.
WIDTHS = {2: (172, 172), 3: (208, 212), 4: (240, 244), 6: (292, 296),
          8: (336, 340), 12: (412, 420)}
# Larger graph-only experiments. The tier still denotes the nearest equivalent
# PFN parameter budget. No additional PFN layers or weights are needed.
GRAPH_TIERS = {41: 768, 165: 1536}
GRAPHS = ("graph", "distance", "permuted", "distance_permuted", "distance_shuffled", "distance_physical")
PERMUTATION = {"permuted": .25, "distance_permuted": .25, "distance_shuffled": 1., "distance_physical": .25}
METHODS = ("graph", "tokens", "scratch", "tabpfn_init", *GRAPHS[1:])
CAPS = (132, 264, 528, 1056, 2112, 0)
FULL_LENGTH = max(BUDGETS) + QUERIES
SHORT_PERIOD = 4 * len(BUDGETS)
CONTEXTS = ("all", "sparse", "critical", "critical90")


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
    backbone: str = "base"
    objective: str = "default"
    context: str = "all"

    @property
    def name(self):
        extra = "".join(f"-{value}" for value, default in (
            (self.backbone, "base"), (self.objective, "default"), (self.context, "all")) if value != default)
        return (f"{self.method}-{self.mode}{extra}-d{self.depth}-n{self.cap}-f{self.fold}"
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
            return configure_backbone(model, self.backbone)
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


def training_cells(sources, cap, *, axis="joint"):
    """Nested train-only samples, independent of model, training seed and labels."""
    if axis not in AXES:
        raise ValueError("unknown transfer split")
    selected = []
    for c in sources:
        target = c.pdk in TEST_PDKS
        reserved = c.topology in TRANSFER_HOLDOUTS.values()
        if reserved and axis in ("joint", "topology"):
            raise ValueError("reserved topology in training")
        if target and (axis in ("joint", "technology") or reserved):
            raise ValueError("test process in training")
        rng = np.random.default_rng([20261227, int(str(c.ids[0])[:8], 16)])
        ids = rng.permutation(c.indices("train"))[:cap or None]
        if len(ids) < SHORT_SUPPORT + SHORT_QUERIES:
            raise ValueError("too few distinct training designs")
        selected.append(subset(c, ids))
    # Preserve order within each pool. The plan always indexes this complete list.
    return sorted(selected, key=lambda c: len(c.ids) < FULL_LENGTH)


def pool_boundary(cells):
    full = [len(c.ids) >= FULL_LENGTH for c in cells]
    if not any(full) or full != sorted(full, reverse=True):
        raise ValueError("expected full source cells followed by short cells")
    return sum(full)


def training_grids(cells, device):
    """Separate the short tasks and pack the actual designs in each pool."""
    boundary = pool_boundary(cells)
    return (Grid(cells[:boundary], device, relative=True, pack_designs=True),
            Grid(cells[boundary:], device, relative=True, pack_designs=True) if boundary < len(cells) else None)


def source_ids(cells):
    return {f"{c.topology}/{c.pdk}": [len(c.ids), fingerprint(c.ids)] for c in cells}


def task_weights(cells, category_weight):
    """Integer frequencies per cell. Short cells repeat whole passes at K=5."""
    if isinstance(category_weight, int):
        category_weight = dict.fromkeys(CRITICAL, category_weight)
    short = category_weight.get("short", 1)
    if isinstance(short, dict):
        names = {c.topology for c in cells if len(c.ids) < FULL_LENGTH and c.kind in CRITICAL}
        if not short.keys() <= names:
            raise ValueError("unknown short training topology")
    values = [v for key, v in category_weight.items() if key != "short"]
    values.extend(short.values() if isinstance(short, dict) else [short])
    if (not set(category_weight) <= {*CRITICAL, "matched", "short"}
            or any(type(v) is not int or v < 1 for v in values)):
        raise ValueError("expected positive integer sampling weights")

    def weight(c):
        if c.kind not in CRITICAL:
            return 1
        if len(c.ids) < FULL_LENGTH:
            return short.get(c.topology, 1) if isinstance(short, dict) else short
        if "matched" in category_weight and (c.pdk in TEST_PDKS or c.topology == TRANSFER_HOLDOUTS[c.kind]):
            return category_weight["matched"]
        return category_weight.get(c.kind, 1)

    return np.array([weight(c) for c in cells])


def cover_unseen(task, remaining, length, rng):
    """Give large cells enough final-budget tasks to visit unseen designs at each PVT."""
    needed = (remaining.ravel() + length - 1) // length
    counts = np.bincount(task, minlength=len(needed))
    spare = counts - needed
    if not (spare < 0).any() or needed.sum() > len(task):
        # Preserve existing schedules, including deliberately partial smoke runs.
        return
    missing = np.repeat(np.arange(len(needed)), np.maximum(0, -spare))
    # Reserve the required number of tasks for every donor. Replace only the deficit.
    order = np.argsort(task, kind="stable")
    rank = np.arange(len(task)) - np.repeat(counts.cumsum() - counts, counts)
    available = order[rank >= needed[task[order]]]
    task[rng.choice(available, len(missing), replace=False)] = missing


def episodes(cells, job, *, cover_short=False, category_weight=1, budgets=BUDGETS):
    """Balance cells and PVTs at each K, using shuffled decks without replacement.

    The data RNG is independent of all model and augmentation draws. Materialize
    the integer indices once so resume is a seek, including under CUDA graphs.
    """
    rng = np.random.default_rng(job.seed + 1)
    sizes = np.array([len(c.ids) for c in cells])
    boundary = pool_boundary(cells)
    weights = task_weights(cells, category_weight)
    if (set(budgets) != set(BUDGETS) or budgets.count(SHORT_SUPPORT) != 1 or job.steps % len(budgets)
            or min(sizes) < SHORT_SUPPORT + SHORT_QUERIES):
        raise ValueError("incomplete training cycle or insufficient data")
    shape = (job.steps, job.batch, FULL_LENGTH + 2)
    plan = np.zeros(shape, dtype=np.int32)
    seen = np.zeros((len(cells), 3, max(sizes)), dtype=bool)

    short_length = SHORT_SUPPORT + SHORT_QUERIES
    short_repeats = weights[boundary:] * ((sizes[boundary:] + short_length - 1) // short_length)

    def deal(steps, start, stop, k, q, *, cover=False):
        length = k + q
        count = len(steps) * job.batch
        tasks = 3 * (stop - start)
        deck = np.arange(tasks)
        if cover:
            deck = np.repeat(deck, np.repeat(short_repeats, 3))
        elif start == 0:
            deck = np.repeat(deck, np.repeat(weights[start:stop], 3))
        task = rng.permuted(np.broadcast_to(deck,
                            (math.ceil(count / len(deck)), len(deck))), axis=1).ravel()[:count]
        if cover_short and k == max(BUDGETS):
            remaining = sizes[start:stop, None] - seen[start:stop].sum(axis=2)
            cover_unseen(task, remaining, length, rng)
        rows = np.zeros((count, shape[2]), dtype=np.int32)
        rows[:, 0], rows[:, 1] = np.divmod(task, 3)
        rows[:, 0] += start
        groups = np.split(np.argsort(task), np.cumsum(np.bincount(task, minlength=tasks))[:-1])
        for i, where in enumerate(groups):
            cell, pvt = divmod(i, 3)
            cell += start
            n = sizes[cell]
            take = (math.ceil(n / length) if cover else n // length) * length
            decks = math.ceil(len(where) * length / take)
            order = rng.permuted(np.broadcast_to(np.arange(n), (decks, n)), axis=1)
            if take > n:
                # Finish the last short task with the start of the same shuffle.
                # n >= length guarantees distinct support and query IDs in that task.
                order = np.concatenate([order, order[:, :take - n]], axis=1)
            # The largest budget is dealt last. If it cannot cover a cell
            # alone, visit designs missed at earlier budgets first, keeping
            # the seeded order within both groups and the task ratios intact.
            if cover_short and k == max(BUDGETS) and decks == 1 and len(where) * length < n:
                done = seen[cell, pvt, order[0]]
                order[0] = np.r_[order[0, ~done], order[0, done]]
            elif k == max(BUDGETS) and decks > 1 and take < n:
                tail = order[0, take:]
                order[1] = np.r_[tail, order[1, ~np.isin(order[1], tail)]]
            ids = order[:, :take].reshape(-1, length)[:len(where)]
            rows[where, 2:2 + length] = ids
            seen[cell, pvt, ids] = True
        plan[steps] = rows.reshape(len(steps), job.batch, shape[2])

    # Historical folds used one in four K=5 updates. With thousands of new
    # single-process cells, spread one complete pass over the K=5 updates.
    short = boundary < len(cells)
    extra = {}
    schedule = np.tile(budgets, job.steps // len(budgets))
    for offset, k in enumerate(BUDGETS):
        steps = np.flatnonzero(schedule == k)
        if short and k == SHORT_SUPPORT:
            if cover_short:
                needed = math.ceil(3 * int(short_repeats.sum()) / job.batch)
                if needed > len(steps) and np.any(weights[boundary:] > 1):
                    raise ValueError("insufficient K=5 steps for repeated short cells")
                # A smoke run may have fewer K=5 updates than a complete deck.
                updates = min(needed, len(steps))
                small = steps[np.arange(updates) * len(steps) // updates]
            else:
                small = steps[steps % SHORT_PERIOD == offset]
            deal(small, boundary, len(cells), k, SHORT_QUERIES, cover=cover_short)
            extra = dict(short_updates=len(small), short_support=k, short_queries=SHORT_QUERIES,
                         short_designs=int(seen[boundary:].any(1).sum()), short_pvts=int(seen[boundary:].sum()))
            steps = np.setdiff1d(steps, small)
        if len(steps):
            deal(steps, 0, boundary, k, QUERIES)
    return torch.from_numpy(plan), dict(episodes=sha256(plan).hexdigest(), **extra,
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


def context_slots(grid):
    """Keep all source classes. On the four relevant classes use the named output subset."""
    return torch.tensor([[m in CRITICAL.get(c.kind, c.metrics) for m in c.metrics]
                         + [False] * (grid.y.size(-1) - len(c.metrics)) for c in grid.cells],
                        device=grid.y.device)


def sample_context(y, k, slots=None, *, probability=.5):
    """Train a fraction of supported tasks with a smaller set of outputs.

    Select from supported columns only for the random ablation. Apply the same
    mask to every design before normalization and permutations.
    """
    if slots is None:
        available = y[:, :k].isfinite().any(1)
        keys = torch.rand(available.shape, device=y.device).masked_fill(~available, 2.)
        slots = keys.argsort().argsort() < 5
        slots = (slots & available) | ~available.any(-1, keepdim=True)
    reduce = torch.rand((len(y), 1), device=y.device) < probability
    return y.masked_fill((reduce & ~slots)[:, None], torch.nan)


def train(model, grid, norm, plan, job, path, contract, *, short_grid=None, interval=600, stop_after=None,
          budgets=BUDGETS, query_weights=None):
    """Persist the next episode, optimizer, weights, RNGs, and cumulative counters."""
    device = grid.x.device
    physical = job.method == "distance_physical"
    if (physical or job.objective != "default") and not norm.adaptive:
        raise ValueError("physical loss requires asinh targets")
    if job.context not in CONTEXTS:
        raise ValueError("unknown context sampling")
    subsets = {g: context_slots(g) for g in (grid, short_grid) if g is not None and job.context.startswith("critical")}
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
    short_steps = plan[:, 0, 0] >= len(grid.cells)
    if (not torch.equal(short_steps[:, None].expand_as(plan[:, :, 0]), plan[:, :, 0] >= len(grid.cells))
            or bool(short_steps.any()) != (short_grid is not None)):
        raise ValueError("episode plan and source grids disagree")
    short_steps = short_steps.tolist()
    plan = plan.to(device)
    current = torch.empty_like(plan[0], dtype=torch.long)

    def update(k, short):
        source = short_grid if short else grid
        cell, pvt = current[:, 0], current[:, 1]
        if short:
            cell = cell - len(grid.cells)
        ids = current[:, 2:2 + k + (SHORT_QUERIES if short else QUERIES)]
        graph, x, d = source.inputs(cell, pvt, ids)
        x, d = norm.inputs(x, d)
        y = source.targets(cell, pvt, ids)
        if k and job.context != "all":
            y = sample_context(y, k, subsets[source][cell] if subsets else None,
                               probability=.9 if job.context == "critical90" else .5)
        targets, _ = norm.targets(y, k)
        if k and job.method in PERMUTATION:
            targets = permute_metrics(targets, PERMUTATION[job.method])
        optimizer.zero_grad(set_to_none=False)
        with torch.autocast("cuda", dtype=torch.bfloat16, enabled=cuda):
            pred = model(graph, x, d, targets[:, :k])
        weights = None if query_weights is None else query_weights[source][cell[:, None], ids[:, k:], None]
        loss = performance_loss(pred, targets[:, k:], targets[:, :k], physical=physical,
                                objective=job.objective, query_weight=weights)
        empty.add_((~torch.isfinite(targets[:, k:]).any(dim=(1, 2))).sum())
        loss.backward()
        torch.nn.utils.clip_grad_norm_(model.parameters(), 1.)
        optimizer.step()
        running.add_(loss.detach())

    graphs = {}
    warmed = set()
    since = first
    end = min(job.steps, stop_after or job.steps)
    for step in range(first, end):
        k = budgets[step % len(budgets)]
        short = short_steps[step]
        key = (k, short)
        current.copy_(plan[step])
        rate = learning_rate(step, job.steps, job.peak_lr)
        if cuda:
            lr.fill_(rate)
        else:
            optimizer.param_groups[0]["lr"] = rate
        if cuda and key in warmed:
            if key not in graphs:
                pool = next(iter(graphs.values())).pool() if graphs else None
                graphs[key] = torch.cuda.CUDAGraph()
                with torch.cuda.graph(graphs[key], pool=pool):
                    update(k, short)
            graphs[key].replay()
        else:
            update(k, short)
            warmed.add(key)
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
