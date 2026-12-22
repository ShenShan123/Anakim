"""Fixed topology and process exclusions and nested final-performance sweeps."""

import numpy as np

from anakim.dataset.endpoints import ENDPOINTS, FEATURES, TEST_PDKS, EndpointCell
from anakim.dataset.transfer import BUDGETS
from anakim.training.scaling import STEPS, Scale, flops_per_step
from anakim.training.transfer import Fold

# The three stricter folds keep related blocks together (docs/dataset.md#splits-and-holdouts).
# No selected test schematic is a source in any fold.
EXCLUSIONS = {
    "topology": (),
    "amplifiers": ("ota", "opamp", "ldo"),
    "pairs": ("sensor", "differential", "comparator", "bandgap", "buck"),
    "switches": ("filter", "adc", "dac", "converter", "sampler", "mux", "delay"),
}
HOLDOUT = Fold("", TEST_PDKS[0], variants=True, paired_pdk=TEST_PDKS[1])
ANCHOR = 192
WIDTHS = (96, 128, 192, 256, 384, 512)
DENSITIES = (25920, 51840, 103680, 207360)
DRAWS = (17, 29, 43)
PADDED_DEVICES = 37


def targets(group: str) -> tuple[str, ...]:
    return EXCLUSIONS[group] or tuple(ENDPOINTS)


def source(cell: EndpointCell, group: str) -> bool:
    return (HOLDOUT.source(cell) and cell.topology != ENDPOINTS[cell.kind][0]
            and cell.kind not in EXCLUSIONS[group])


def compute(width: int) -> float:
    return flops_per_step(width, FEATURES, PADDED_DEVICES, 1)


def schedule(group: str) -> list[Scale]:
    full = 667584 if group == "topology" else 384000
    jobs = [Scale(ANCHOR, n) for n in (*DENSITIES, full)]
    for width in WIDTHS:
        if width != ANCHOR:
            jobs.append(Scale(width, full))
            cycles = round(STEPS * compute(ANCHOR) / compute(width) / len(BUDGETS))
            jobs.append(Scale(width, full, cycles * len(BUDGETS)))
    return jobs


def counts(cells: list[EndpointCell], group: str, designs: int) -> np.ndarray:
    """Distribute a total budget evenly in fixed cell order, or use the entire pool."""
    available = np.array([len(c.indices("train")) if source(c, group) else 0 for c in cells])
    if designs == available.sum():
        return available
    active = np.flatnonzero(available)
    take, remainder = divmod(designs, len(active))
    selected = np.zeros_like(available)
    selected[active] = take
    selected[active[:remainder]] += 1
    if (selected > available).any():
        raise ValueError("a source cell cannot supply the requested nested prefix")
    return selected
