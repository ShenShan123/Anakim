"""Support-only local regressors for the four fixed circuit variants.

Use the existing encoded design columns and physical, untransformed CRITICAL
labels. Each fit sees a single topology and PDK and the same K designs at
all three PVTs. Fitting and prediction receive no query outcomes or masks.
"""

import numpy as np
from scipy.linalg import cho_factor, cho_solve
from scipy.optimize import minimize
from scipy.spatial.distance import cdist
from scipy.special import log_ndtr

from anakim.dataset.focus import CRITICAL


def _inputs(kind, support_x, support_y, query_x):
    x, y, q = (np.asarray(v, dtype=np.float64) for v in (support_x, support_y, query_x))
    if (kind not in CRITICAL or x.ndim != 3 or x.shape[0] != 3 or x.shape[2] < 63 or not x.shape[1]
            or q.ndim != 3 or q.shape[::2] != x.shape[::2] or y.shape != (*x.shape[:2], len(CRITICAL[kind]))
            or not np.isfinite(x).all() or not np.isfinite(q).all() or np.isinf(y).any()):
        raise ValueError("expected PVT-aligned designs and a positive support budget")
    return x, y, q


def _ratios(kind, x, metric):
    """Log width differences remove a common sizing factor in matched branches."""
    bias = x[:, 0] / 6 + .32
    cap = x[:, 1]
    inp, mir, tail, drive, sink, biasw, branch = x[:, 20:27].T
    offset = np.zeros(len(x))
    if kind == "ota":
        parts = [bias, inp - tail, mir - tail]
        if metric in ("gm_s", "gbw_hz", "supply_power_w"):
            offset = tail
    elif kind == "opamp":
        parts = [bias, inp - tail, mir - tail, drive - sink, tail - sink]
        if metric != "gain_db":
            parts.extend([cap - tail, tail])
        if metric == "supply_power_w":
            # One tail, the two middle-stage legs and the doubled output sink.
            offset = np.logaddexp(tail, np.log(4) + sink)
        if metric == "gbw_hz":
            offset = tail - cap
    elif kind == "ldo":
        parts = [bias, inp - tail, mir - tail, drive, tail]
        if metric in ("load_regulation_v", "supply_power_w"):
            parts.append(cap - inp)
    else:
        # The gate is set by Rbias times mirror width. The ideal voltage
        # summer draws no direct power from the supply.
        parts = [x[:, 2] + biasw, branch, x[:, 3]]
        if metric == "supply_power_w":
            parts = [x[:, 2] + biasw, branch - biasw, branch]
            offset = biasw
    return np.column_stack(parts), np.exp(offset)


def _matern(distance2):
    radius = np.sqrt(5 * distance2)
    decay = np.exp(-radius)
    return (1 + radius + 5 * distance2 / 3) * decay, (5 / 3) * (1 + radius) * decay


def _kernel(x, y, query):
    """Matérn-5/2 with anisotropic lengths and noise fitted by profile likelihood."""
    if len(y) < 4 or np.ptp(y) == 0:
        return np.full(len(query), y.mean())
    sd = np.maximum(x.std(axis=0), .1)
    x = x / sd
    query = query / sd
    center, spread = y.mean(), max(y.std(), 1e-15)
    y = (y - center) / spread
    delta = (x[:, None] - x[None]) ** 2
    n, d = x.shape
    eye = np.eye(n)

    def loss(params):
        weights, noise = np.exp(-2 * params[:-1]), np.exp(2 * params[-1])
        gram, slope = _matern(delta @ weights)
        factor = cho_factor(gram + eye * (noise + 1e-5))
        inv = cho_solve(factor, eye)
        alpha = inv @ y
        error = max(alpha @ y, 1e-12)
        cost = .5 * n * np.log(error / n) + np.log(np.diag(factor[0])).sum() + .05 * (params @ params)
        adjoint = .5 * (inv - n / error * np.outer(alpha, alpha))
        lengths = (delta.reshape(-1, d).T @ (adjoint * slope).ravel()) * weights
        gradient = np.r_[lengths, 2 * noise * np.trace(adjoint)] + .1 * params
        return cost, gradient

    fitted = minimize(loss, np.r_[np.zeros(d), -3.], jac=True, method="L-BFGS-B",
                      bounds=[(-3, 4)] * d + [(-8, 0)], options=dict(maxiter=50))
    weights, noise = np.exp(-2 * fitted.x[:-1]), np.exp(2 * fitted.x[-1])
    gram, _ = _matern(delta @ weights)
    alpha = cho_solve(cho_factor(gram + eye * (noise + 1e-5)), y)
    cross, _ = _matern(cdist(query * np.sqrt(weights), x * np.sqrt(weights), "sqeuclidean"))
    return (cross @ alpha) * spread + center


def kernel_predict(kind, support_x, support_y, query_x):
    """Fit each component separately by PVT. Output shape is (3, Q, 5)."""
    x, y, q = _inputs(kind, support_x, support_y, query_x)
    out = np.zeros((*q.shape[:2], y.shape[-1]))
    for j, name in enumerate(CRITICAL[kind]):
        features, factor = _ratios(kind, x[1], name)
        future, restore = _ratios(kind, q[1], name)
        magnitude = name in ("supply_power_w", "gm_s", "gbw_hz", "dropout_v")
        for i in range(3):
            known = np.isfinite(y[i, :, j])
            if not known.any():
                continue
            values = y[i, known, j] / factor[known]
            if magnitude:
                values = np.log(np.maximum(abs(values), 1e-24))
            prediction = _kernel(features[known], values, future)
            out[i, :, j] = (np.exp(prediction) if magnitude else prediction) * restore
    return out


def _folded_features(x):
    """Compare exponential weak-inversion drive with the two width ratios."""
    bias = x[:, 0] / 6 + .32
    inp, mir, tail = x[:, 20:23].T
    u, v = inp - tail, mir - tail
    slope = 2 * x[:, 60] / (8.61733e-5 * (273.15 + 100 * x[:, 61]))
    a = slope * bias
    # Two smooth knees per branch, at zero and one third of nominal VDD.
    return np.column_stack([bias, u, v, a - u, a - v, u - v, np.logaddexp(0, a - u - .33 * slope),
                            np.logaddexp(0, a - v - .33 * slope), np.logaddexp(0, u - a),
                            np.logaddexp(0, v - a)])


def _pole_features(x, response):
    """Measured on the prefix, estimated by the first-stage kernels at query time."""
    bias = x[:, 0] / 6 + .32
    inp, mir, tail = x[:, 20:23].T
    u, v = inp - tail, mir - tail
    bandwidth = np.log(response[:, 2]) - tail
    power = np.log(response[:, 4]) - tail
    return np.column_stack([u, v, bias, bandwidth, power, bandwidth - power, power - u, power - v,
                            bandwidth - u, bandwidth - v])


def _phase(x, y, q, estimates):
    """Two approximations to the dominant-pole relation sin(PM − 90°) = 1 / gain."""
    usable = np.isfinite(y[:, 1]) & (y[:, 2] > 0) & (y[:, 4] > 0)
    known = np.isfinite(y[:, 3])
    if (known & usable).sum() < 4:
        return np.full(len(q), y[known, 3].mean() if known.any() else 90.)
    observed = _pole_features(x[usable], y[usable])
    future = _pole_features(q, estimates)
    known = known[usable]
    phase = y[usable, 3][known]

    def loop_gain(offset):
        return -20 * np.log10(np.maximum(1 / 60, np.sin(np.deg2rad(phase - offset))))

    def angle(db, offset):
        # Smooth the transition near a unity loop gain.
        positive = .25 * np.logaddexp(0, db / .25)
        return offset + np.rad2deg(np.arcsin(np.minimum(.99, 10 ** (-positive / 20))))

    # A missing unity crossing often indicates sub-unity loop gain. Use
    # a left-censored estimate of latent gain on those supports.
    # No missing phase measurement is promoted to a label.
    latent = np.empty(len(observed))
    latent[known] = loop_gain(90.)
    if not known.all():
        mean = _kernel(observed[known], latent[known], observed[~known])
        # Conditional mean below 0 dB under a normal approximation with σ = 4 dB.
        z = -mean / 4
        latent[~known] = mean - 4 * np.exp(-.5 * z**2 - .5 * np.log(2 * np.pi) - log_ndtr(z))
    direct = angle(_kernel(observed, latent, future), 90.)
    # Independently regress the discrepancy from the midrail gain, with
    # a two-degree allowance for extra lag beyond the dominant pole.
    residual = loop_gain(88.) - y[usable, 1][known]
    adjusted = angle(_kernel(observed[known], residual, future) + estimates[:, 1], 88.)
    return .5 * (direct + adjusted)


def _folded_predict(x, y, query):
    out = np.zeros((*query.shape[:2], 5))
    for i, (support, labels, q) in enumerate(zip(x, y, query, strict=True)):
        features = _folded_features(support)
        future = _folded_features(q)
        for j in (0, 1, 2, 4):
            known = np.isfinite(labels[:, j])
            if not known.any():
                continue
            values = labels[known, j]
            if j != 1:  # gm, GBW and power scale approximately with tail size.
                values = np.log(np.maximum(abs(values), 1e-24)) - support[known, 22]
            prediction = _kernel(features[known], values, future)
            out[i, :, j] = prediction if j == 1 else np.exp(prediction + q[:, 22])
        out[i, :, 3] = _phase(support, labels, q, out[i])
    return out


def physical_predict(kind, support_x, support_y, query_x):
    """Apply the schematic-specific response law where available."""
    if kind == "bandgap":
        from anakim.evaluation.shunt import shunt_predict
        return shunt_predict(*_inputs(kind, support_x, support_y, query_x))
    if kind == "ota":
        return _folded_predict(*_inputs(kind, support_x, support_y, query_x))
    if kind == "ldo":
        return _regulator(*_inputs(kind, support_x, support_y, query_x))
    result = kernel_predict(kind, support_x, support_y, query_x)
    if kind == "opamp":
        x, y, q = _inputs(kind, support_x, support_y, query_x)
        for i in range(3):
            known = np.isfinite(y[i, :, 4])
            if known.sum() >= 20:
                result[i, :, 4] = _amplifier_power(x[i, known], y[i, known, 4], q[i])
    return result


def _regulator(x, y, q):
    """Thermal bias coordinates for the PMOS-input regulator. Outputs are in physical units."""
    def basis(rows):
        bias = rows[:, 0] / 6 + .32
        cap = rows[:, 1]
        inp, mir, tail, drive = rows[:, 20:24].T
        u, v = inp - tail, mir - tail
        ratio = 2 * rows[:, 60] / (8.61733e-5 * (273.15 + 100 * rows[:, 61]))
        gate = bias * ratio
        base = [bias, u, v, drive, tail, gate - u, gate - v, gate + tail - drive]
        dc = [*base, u - v, gate - drive, gate + tail]
        knees = [np.logaddexp(0, term - .3 * ratio) for term in base[5:]]
        ac = [gate, inp, mir, tail, drive, cap, gate + tail - cap, gate - u, gate - v, gate + tail - drive]
        return np.column_stack(base), np.column_stack(dc + knees), np.column_stack(ac)

    output = np.zeros((*q.shape[:2], 5))
    for pvt in range(3):
        fields, future = basis(x[pvt]), basis(q[pvt])
        for j, coordinate in enumerate((2, 1, 0, 0, 2)):
            known = np.isfinite(y[pvt, :, j])
            if not known.any():
                continue
            v = y[pvt, known, j]
            if j in (0, 1):
                scale = .005 if j == 0 else .15
                v = np.arcsinh(v / scale)
            if j == 2:
                v = np.log(abs(v).clip(min=1e-12))
            pred = _kernel(fields[coordinate][known], v, future[coordinate])
            if j in (0, 1):
                pred = scale * np.sinh(pred)
            if j == 2:
                pred = np.exp(pred)
            output[pvt, :, j] = pred
    return output


def _amplifier_power(x, y, query):
    """Factor out a common current scale, then model residuals around the bias trend."""
    from scipy.optimize import least_squares

    def basis(rows):
        bias = rows[:, 0] / 6 + .32
        temp = rows[:, 61] * 100
        thermal = 2 * rows[:, 60] / ((temp + 273.15) * 8.61733e-5)
        inp, mir, tail, drive, sink = rows[:, 20:25].T
        cap = rows[:, 1]
        size = np.logaddexp(tail, np.log(4.) + sink)
        prior = np.vander((bias - .35) * 3, 5, increasing=True)
        ratios = np.column_stack([inp - tail, mir - tail, drive - sink, tail - sink])
        scaled = bias * thermal
        contrasts = scaled[:, None] - ratios[:, :3]
        knees = np.logaddexp(0, contrasts - .33 * thermal[:, None])
        return size, prior, np.column_stack([bias, ratios, cap - tail, contrasts, knees])

    scale, polynomial, features = basis(x)
    new_scale, new_poly, future = basis(query)
    response = np.log(np.maximum(np.abs(y), 1e-24))
    base = np.linalg.lstsq(polynomial, response - scale, rcond=1e-7)[0]
    coeff = least_squares(lambda b: polynomial @ b + scale - response, base, loss="soft_l1", f_scale=.08).x
    remainder = response - scale - polynomial @ coeff
    correction = _kernel(features, 1.5 * np.tanh(remainder / 1.5), future)
    return np.exp(new_scale + new_poly @ coeff + correction)


def folded_gain_candidates(support, values, query, scales):
    """Use out-of-fold gain residuals on support to estimate uncertainty near 0 dB."""
    if len(support) != 100 or values.shape != (100,) or not np.isfinite(values).all():
        raise ValueError("expected all 100 support gains")
    x = _folded_features(support.astype(float))
    future = _folded_features(query.astype(float))
    estimate = _kernel(x, values, future)
    residual = np.empty(100)
    for fold in range(5):
        held = np.arange(100) % 5 == fold
        residual[held] = values[held] - _kernel(x[~held], values[~held], x[held])
    sigma = np.median(abs(residual)) / .67449
    return np.stack([np.where(abs(estimate) < scale * sigma, 0., estimate) for scale in scales])
