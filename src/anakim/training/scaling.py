"""Controlled pretraining sweeps on familiar circuit classes."""

from collections.abc import Iterator
from dataclasses import dataclass

import numpy as np
import torch

from anakim.dataset.transfer import BUDGETS, Cell
from anakim.training.transfer import Fold, Grid

PAIRS = (("sky130", "asap7"), ("gf180mcu", "freepdk3"), ("ihp_sg13g2", "freepdk45"))
WIDTHS = (64, 96, 128, 192, 256, 320)
LIMITS = (144, 288, 576, 1152, 2304, None)
SEEDS = (20261221, 20261222)
LAYERS, BATCH, QUERIES = 4, 96, 32
ANCHOR_WIDTH, STEPS = 128, 4800


def flops_per_step(width: int, features: int = 34, devices: int = 22, outputs: int = 4) -> float:
    """Approximate training multiply-add FLOPs, including masked dense attention.

    Count the design, context and metric projections, decoder and per-device
    binding/pooling projections. Omit small static graph and elementwise ops.
    """
    tokens = np.array(BUDGETS) + QUERIES
    per_token = (features + 32 + 3 * outputs + 1) * width + width**2 + devices * (8 * 32 + 32**2)
    per_token += LAYERS * 10 * width**2
    attention = 2 * LAYERS * tokens**2 * width
    macs = per_token * tokens + attention + QUERIES * width * outputs
    return float(6 * BATCH * macs.mean())


@dataclass(frozen=True)
class Scale:
    width: int
    limit: int | None
    steps: int = STEPS

    @property
    def name(self) -> str:
        return f"w{self.width}-d{self.limit or 'full'}-s{self.steps}"


def schedule(diversity: bool = False) -> list[Scale]:
    """Share the reference fit between data, equal-token and equal-compute slices."""
    if diversity:
        # The four-schematics-per-class point already exists in the density sweep.
        return [Scale(ANCHOR_WIDTH, 46080 // (20 * n)) for n in (1, 2, 3)]
    jobs = [Scale(ANCHOR_WIDTH, limit) for limit in LIMITS]
    budget = flops_per_step(ANCHOR_WIDTH) * STEPS
    for width in WIDTHS:
        if width != ANCHOR_WIDTH:
            cycles = round(budget / flops_per_step(width) / len(BUDGETS))
            jobs.extend([Scale(width, None), Scale(width, None, cycles * len(BUDGETS))])
    return jobs


def source_topologies(cells: list[Cell], seed: int, per_class: int) -> list[str]:
    """Nested, class-balanced subsets of the original schematics."""
    rng = np.random.default_rng(seed)
    selected = []
    for kind in sorted({c.kind for c in cells}):
        names = sorted({c.topology for c in cells if c.kind == kind and not c.new_topology})
        selected.extend(rng.permutation(names)[:per_class].tolist())
    return selected


def training_order(c: Cell, seed: int) -> np.ndarray:
    """One permutation per cell and seed. Data levels take nested prefixes."""
    rng = np.random.default_rng([seed, int(c.ids[0][:8], 16)])
    return rng.permutation(c.indices("train"))


def partition(fold: Fold, cell: Cell) -> str:
    unseen_pdk = cell.pdk in (fold.pdk, fold.paired_pdk)
    if cell.new_topology:
        return "variants_technology" if unseen_pdk else "variants"
    return "technology" if unseen_pdk else "known"


def validation_batches(grid: Grid, fold: Fold) -> Iterator[tuple[list[int], int, torch.Tensor]]:
    """Group equal query lengths without padding measured outcomes."""
    groups = {}
    for i, c in enumerate(grid.cells):
        key = partition(fold, c), len(c.indices("validation"))
        groups.setdefault(key, []).append(i)
    for indices in groups.values():
        cells = [grid.cells[i] for i in indices]
        for k in ((0,) if fold.source(cells[0]) else BUDGETS):
            ids = np.stack([np.r_[c.support()[:k], c.indices("validation")] for c in cells])
            yield indices, k, torch.as_tensor(ids, device=grid.device).repeat_interleave(3, dim=0)
