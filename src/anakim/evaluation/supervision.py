"""Count source measurements that actually enter the paired pretraining loss."""

import numpy as np
import pandas as pd
import torch

from anakim.dataset.asap7 import SHORT_QUERIES, SHORT_SUPPORT
from anakim.dataset.performance import NEW_TARGETS
from anakim.dataset.transfer import BUDGETS
from anakim.training.paired import PERMUTATION, episodes, permute_metrics, pool_boundary, sample_context
from anakim.training.scaling import QUERIES


def query_visits(cells, plan):
    """Return a PVT × train-design multiplicity table per cell, excluding support and padding."""
    boundary = pool_boundary(cells)
    lengths = np.array([len(c.ids) for c in cells])
    offsets = np.cumsum(np.r_[0, lengths])
    visits = np.zeros((3, offsets[-1]), dtype=np.int32)
    for step, k in enumerate(BUDGETS):
        tasks = plan[step::len(BUDGETS)].reshape(-1, plan.shape[-1])
        short = tasks[:, 0] >= boundary
        if k != SHORT_SUPPORT and short.any():
            raise ValueError("short cell at wrong support budget")
        for rows, q in ((tasks[~short], QUERIES), (tasks[short], SHORT_QUERIES)):
            cell, pvt = rows[:, :2].T
            ids = rows[:, 2:2 + k + q]
            if (np.any(cell < 0) or np.any(cell >= len(cells)) or np.any((pvt < 0) | (pvt >= 3))
                    or ids.shape[1] != k + q or np.any(ids < 0) or np.any(ids >= lengths[cell, None])
                    or np.any(np.diff(np.sort(ids, axis=1), axis=1) == 0)):
                raise ValueError("invalid or repeated design in episode")
            np.add.at(visits, (pvt[:, None], offsets[cell, None] + ids[:, k:]), 1)
    return np.split(visits, offsets[1:-1], axis=1)


def restored_mask(cell, restored):
    mask = np.zeros(cell.y.shape[:2], dtype=bool)
    if cell.kind == "ota":
        for j, point in enumerate(cell.conditions):
            mask[j] = [(design, point["temperature_c"]) in restored for design in cell.ids]
    return mask


def replay_labels(cell, prior):
    """In the counterfactual only, remove this round's labels before drawing support columns."""
    y = cell.model_targets(True)
    if prior is not None:
        y = y.copy()
        for name in NEW_TARGETS.get(cell.kind, ()):
            y[..., cell.metrics.index(name)] = np.nan
        if cell.kind == "ota":
            y[..., cell.metrics.index("offset_v")][restored_mask(cell, prior)] = np.nan
    return y


@torch.no_grad()
def sparse_visits(cells, job, plan, device, *, prior=None):
    """Replay the graph trainer's random operations in order, counting before slot shuffling."""
    cuda = torch.device(device).type == "cuda"
    short = (plan[:, 0, 0] >= pool_boundary(cells)).tolist()
    sizes = torch.tensor([len(c.ids) for c in cells], device=device)
    start = 3 * (sizes.cumsum(0) - sizes)
    labels = torch.as_tensor(np.concatenate([replay_labels(c, prior) for c in cells], axis=1),
                             device=device).transpose(0, 1).flatten(0, 1)
    totals = torch.zeros_like(labels, dtype=torch.int32)
    coordinates = torch.zeros(job.batch, plan.shape[2] - 2, cells[0].x.shape[-1] + 32, device=device)
    with torch.random.fork_rng(devices=[device] if cuda else []):
        model = job.model(cells[0].x.shape[-1]).train()
        if cuda:
            with torch.cuda.device(device):
                torch.cuda.manual_seed(job.seed + 2)
        else:
            torch.random.default_generator.manual_seed(job.seed + 2)
        for i, row in enumerate(plan.to(device=device, dtype=torch.long)):
            k = BUDGETS[i % len(BUDGETS)]
            q = SHORT_QUERIES if short[i] else QUERIES
            cell, pvt = row[:, :2].T
            ids = (start[cell] + pvt)[:, None] + 3 * row[:, 2:2 + k + q]
            y = labels[ids]
            if k:
                y = sample_context(y, k)
                # The remaining draws depend only on tensor shapes. Actual
                # sizing values and model parameters cannot affect the stream.
                permute_metrics(y, PERMUTATION[job.method])
                model.coordinates(coordinates[:, :k + q], k)
            totals.index_add_(0, ids[:, k:].reshape(-1), y[:, k:].isfinite().flatten(0, 1).int())
        rng = torch.cuda.get_rng_state(device) if cuda else torch.get_rng_state()
    by_design = totals.view(-1, 3, labels.size(-1)).transpose(0, 1).cpu().numpy()
    return np.split(by_design, sizes.cumsum(0)[:-1].cpu().numpy(), axis=1), rng


def supervision(cells, job, restored, *, device="cpu", expected_rng=None):
    """Count finite query masks on the full-label or checkpoint-verified sparse schedule."""
    if job.context not in ("all", "sparse") or any((c.splits != "train").any() for c in cells):
        raise ValueError("expected a supported schedule and only training designs")
    plan, info = episodes(cells, job, cover_short=True)
    visits_by_cell = query_visits(cells, plan.numpy())
    sparse = job.context == "sparse"
    if sparse:
        if expected_rng is None:
            raise ValueError("sparse replay requires the final checkpoint RNG")
        by_slot, rng = sparse_visits(cells, job, plan, device)
        previous, prior_rng = sparse_visits(cells, job, plan, device, prior=restored)
        if not torch.equal(expected_rng, rng) or not torch.equal(expected_rng, prior_rng):
            raise ValueError("different sparse replay RNG")
    rows = []
    for i, (c, visits) in enumerate(zip(cells, visits_by_cell, strict=True)):
        valid = np.isfinite(c.y[..., :len(c.metrics)])
        if not valid.any(-1).all():
            raise ValueError("source observation lacks any final target")
        added = [c.metrics.index(m) for m in NEW_TARGETS.get(c.kind, ())]
        available = valid * visits[..., None]
        counts = by_slot[i][..., :len(c.metrics)] if sparse else available
        if np.any(counts > available):
            raise ValueError("unmeasured supervision")
        supervised = counts > 0
        used = supervised.any(-1)
        offsets = restored_mask(c, restored)
        restored_count = 0
        if c.kind == "ota":
            slot = c.metrics.index("offset_v")
            if not valid[..., slot][offsets].all():
                raise ValueError("unmeasured restored offset")
            restored_count = supervised[..., slot][offsets].sum()
        rows.append(dict(category=c.kind, pdk=c.pdk, source_designs=len(c.ids), source_pvts=visits.size,
                         source_values=valid.sum(), source_new_values=valid[..., added].sum(),
                         source_restored_offsets=offsets.sum(), query_visits=visits.sum(), label_visits=counts.sum(),
                         query_designs=used.any(0).sum(), query_pvts=used.sum(), query_values=supervised.sum(),
                         query_new_values=supervised[..., added].sum(), query_restored_offsets=restored_count))
        if sparse:
            prior_count = np.count_nonzero(previous[i])
            rows[-1].update(prior_query_values=prior_count, net_gain=supervised.sum() - prior_count)
    table = pd.DataFrame(rows).groupby(["category", "pdk"], as_index=False).sum()
    if table.source_restored_offsets.sum() != len(restored):
        raise ValueError("restored offsets outside source training cells")
    return table.assign(seed=job.seed, episodes=info["episodes"])
