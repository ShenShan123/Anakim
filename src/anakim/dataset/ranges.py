"""Input-only sensitivity check for one topology and process at a time."""

import numpy as np

from anakim.dataset.endpoints import COORDINATES


def far_designs(x):
    """Flag the outer decile of one train cell, counting each design once.

    Use the model's sizing coordinates, excluding flags, process and outcomes.
    A large radius measures unusual inputs within the sampled grid, not a
    device violation. Keep ties together, independent of the shuffled order.
    """
    values = np.asarray(x, dtype=np.float64)
    if (values.ndim != 2 or not len(values) or values.shape[1] != COORDINATES
            or not np.isfinite(values).all()):
        raise ValueError("expected one finite row of sizing coordinates per training design")
    centered = values - values.mean(axis=0)
    variance = np.mean(centered**2, axis=0)
    active = variance > 1e-8
    radius = np.sum(centered[:, active]**2 / variance[active], axis=1).round(10)
    if np.ptp(radius) == 0:
        return np.zeros(len(radius), dtype=bool)
    return (radius > 0) & (radius >= np.quantile(radius, .9))
