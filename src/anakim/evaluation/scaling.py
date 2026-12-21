"""Descriptive validation curves and one-step forecasts for a reserved largest scale."""

import numpy as np
import pandas as pd
from scipy.optimize import least_squares

from anakim.training.scaling import ANCHOR_WIDTH, STEPS


def curves(results: pd.DataFrame) -> pd.DataFrame:
    """Use the same reference model at the intersection of the three sweeps."""
    same_steps = results.steps == STEPS
    same_size = results.width == ANCHOR_WIDTH
    full = results.limit.isna()
    return pd.concat([
        results[same_size & same_steps].assign(axis="data", scale=lambda d: d.designs),
        results[full & same_steps].assign(axis="parameters", scale=lambda d: d.parameters),
        results[full & (~same_steps | same_size)].assign(axis="compute_matched", scale=lambda d: d.parameters),
    ], ignore_index=True)


def power(x: np.ndarray, y: np.ndarray) -> tuple[float, float]:
    """E(x) = A (x / x_min)^(-alpha), allowing rising as well as falling error."""
    slope, intercept = np.polyfit(np.log(x / x[0]), np.log(y), 1)
    return float(np.exp(intercept)), float(-slope)


def floor_power(x: np.ndarray, y: np.ndarray) -> tuple[float, float, float]:
    """Fit a nonnegative error floor and decaying term to log error."""
    # Scale to order one so optimizer tolerances do not depend on amperes vs microamperes.
    scale = y.mean()
    def residual(params: np.ndarray) -> np.ndarray:
        floor, a, exponent = params
        return np.log(floor + a * (x / x[0])**(-exponent)) - np.log(y / scale)

    fits = [least_squares(residual, initial, bounds=(0., np.inf)) for initial in
            ((.1, .9, .1), (.9, .1, 1.))]
    best = min(fits, key=lambda result: result.cost)
    if not best.success:
        raise ValueError("floor fit failed to converge")
    floor, a, exponent = best.x
    return float(floor * scale), float(a * scale), float(exponent)


def forecast(x: np.ndarray, y: np.ndarray) -> dict:
    """Reserve the largest point. Never use its error to estimate coefficients."""
    if (len(x) != len(y) or len(x) < 5 or np.any(np.diff(x) <= 0) or min(x) <= 0
            or min(y) <= 0 or not np.isfinite(x).all() or not np.isfinite(y).all()):
        raise ValueError("expected increasing scales and positive finite errors")
    amplitude, alpha = power(x[:-1], y[:-1])
    floor, a, exponent = floor_power(x[:-1], y[:-1])
    ratio = x[-1] / x[0]
    simple = amplitude * ratio**(-alpha)
    offset = floor + a * ratio**(-exponent)
    log_y = np.log(y[:-1])
    residual = log_y - np.log(amplitude) + alpha * np.log(x[:-1] / x[0])
    total = np.sum((log_y - log_y.mean())**2)
    r2 = 1 - residual @ residual / total if total else np.nan
    return dict(x_min=x[0], held_out=x[-1], observed=y[-1], amplitude=amplitude, alpha=alpha,
                train_log_r2=r2,
                floor=floor, floor_amplitude=a, floor_alpha=exponent,
                predicted=simple, predicted_floor=offset, previous=y[-2],
                power_ape=abs(simple / y[-1] - 1), floor_ape=abs(offset / y[-1] - 1),
                previous_ape=abs(y[-2] / y[-1] - 1))
