"""Nested Miller power. One per-condition calibration using only measured support power."""

import numpy as np
from scipy.optimize import least_squares
from scipy.special import expit


def nested_power(support, values, query):
    """Return predicted watts. Use the encoded sizing columns and the same 100 supports per PVT."""
    x, y, q = np.asarray(support, float), np.asarray(values, float), np.asarray(query, float)
    if len(x) != 100 or y.shape != (100,) or not np.isfinite(y).all() or not (y > 0).all():
        raise ValueError("the nonlinear fit requires 100 measured, positive support powers")

    def features(rows):
        inp, mir, tail, drive, sink = rows[:, 20:25].T
        return rows[:, 0] / 6 + .32, tail, sink, inp - tail, mir - tail, drive - sink

    # Model the common per-size current curve plus deviations from a
    # single tail and four effective sink currents.
    bias, tail, sink, _, _, _ = features(x)
    target = np.log(y)
    size = np.logaddexp(tail, np.log(4.) + sink)
    trend = np.vander(3 * (bias - .35), 5, increasing=True)
    start = np.linalg.lstsq(trend, target - size, rcond=1e-7)[0]
    poly = least_squares(lambda b: trend @ b + size - target, start, loss="soft_l1", f_scale=.05)
    weights = np.linalg.lstsq(np.vander(5 * (bias - .4), 6, increasing=True), trend @ poly.x, rcond=None)[0]
    initial = np.r_[weights, -.05, 0., 0., .1, .25, 3., 2., 4., 0., 0., 0., 0.]
    scale = np.r_[np.full(6, 5.), .2, .3, .2, .3, .25, 2., 1., 1.5, .1, .1, .1, .1]

    def curve(params, rows):
        h, t, s, u, v, r = features(rows)
        b = (h - .4) * 5
        base = np.vander(b, 6, increasing=True) @ params[:6]
        off, tilt, slope, knee, limit, rise, fall, level, hi, lo, left, right = params[6:]
        tail_current = t - knee * np.logaddexp(0, 15 * (h - .45) - u - .5 * v - 4) + slope * b
        gate = expit(20 * (h - .38))
        sink_current = s + (np.log(4.) + off + tilt * b) - limit * np.logaddexp(0, rise * b - fall * r - level)
        sink_current += hi * gate * r + lo * (1 - gate) * r
        power = base + np.logaddexp(tail_current, sink_current)
        power += left * np.logaddexp(0, 5 * b - u - 4) + right * np.logaddexp(0, 5 * b - v - 4)
        return power

    def objective(params):
        delta = curve(params, x) - target
        return np.r_[np.expm1(delta.clip(-30, 30)), (params - initial) / scale * .005]

    fit = least_squares(objective, initial, loss="soft_l1", f_scale=.01, max_nfev=80)

    # Additional dissipation at intermediate bias and large tail/sink.
    def envelope(rows):
        h, t, s, _, _, r = features(rows)
        return (expit(6 * (t - s - np.log(2.))) * expit(5 * (r + 1))
                * expit(50 * (h - .4)) * expit(45 * (.55 - h)))

    candidates = np.linspace(0, 1, 201)
    err = curve(fit.x, x) - target
    cost = np.abs(np.expm1(err[:, None] + envelope(x)[:, None] * candidates)).sum(0) + candidates**2
    best = candidates[cost.argmin()]
    return np.exp(curve(fit.x, q) + best * envelope(q))
