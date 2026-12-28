"""Fit a compact response model for the shunt_trim reference to measured supports.

This is a circuit-specific adaptation baseline. The geometry, PNP constants,
shunt, output load and summer come from the published schematic. Effective
PMOS parameters, PVT corrections and temperature slopes use critical labels
of the supplied K designs only. No simulator or operating-point data enter.
"""

import numpy as np
from scipy.optimize import least_squares


# 10 kΩ output resistor driving 10 MΩ. Gain loss at 1 kHz due to the 2 pF
# capacitor is below 1e-7 dB. Approximate the small-signal slope at DC.
LOAD = 1.001
TEMPERATURES = (-40, 25, 125)


def _sizing(x):
    """Recover the integer kΩ, PTAT weight and fin counts from encoded inputs."""
    r = np.rint(500 * np.exp(x[:, 2]))
    k = np.rint(20 * np.exp(x[:, 3]))
    fins = np.rint(np.exp(x[:, 25:27] + 1.3) * x[:, 62:63] * 500 / 15)
    if not (np.all(fins > 0) and np.all(r > 0)):
        raise ValueError("expected the shunt_trim FinFET sizing grid")
    # Center the log of resistance times bias-device size on the native grid.
    z = (np.log(r * fins[:, 0]) - 6.5) / 2.5
    return np.column_stack((z, r, k, fins))


def _response(params, sizing, supply, temperature, delta=0.):
    """Unclamped reference and supply power from two positive branch currents.

    Current unit is µA. A polynomial approximates the diode-connected PMOS
    gate. The other PMOS legs share its current per fin, modified by a fitted
    output conductance and a knee at low source-drain voltage.
    """
    z, r, k, biasw, branch = sizing.T
    g0, g1, g2, g3, g4, d0, d1, d2, w0, w1, w2, c0, c1, q0, q1 = params
    vd = supply + delta

    def gate_voltage(u):
        return g0 + u * (g1 + u * (g2 + u * (g3 + u * g4)))

    if delta:
        # Shift the diode operating point along the same fitted curve.
        # Keeping its source-gate voltage fixed would add delta to the
        # resistor voltage, so adjust the effective resistance inversely.
        original = z
        for _ in range(3):
            z = original - .4 * np.log1p(delta / np.maximum(gate_voltage(z), .05))
    gate = np.clip(gate_voltage(z) + delta, .001, vd - .001)
    bias = gate * 1e3 / r
    conductance = np.exp(d0 + z * (d1 + z * d2))
    knee = np.exp(w0 + z * (w1 + z * w2))
    exponent = np.exp(c0 + z * c1)
    log_drive = np.log(bias * branch / biasw) - exponent * np.log(-np.expm1((gate - vd) / knee))

    # Nominal 1 µA VBE, using the ideal matched pair's IS=1 fA, BF=100,
    # EG=1.11 and XTI=3, with a fitted intercept and thermal slope.
    kelvin = temperature + 273.15
    thermal = 8.61733e-5 * kelvin
    vbe = thermal * (np.log(1e9 / 1.01) - 3 * np.log(kelvin / 300.15)
                     + 1.11 * (1 / thermal - 1 / (8.61733e-5 * 300.15)))
    vbe = vbe + q0 * .01
    thermal = thermal * np.exp(.03 * q1)
    anchors = np.stack([np.broadcast_to(level, gate.shape) for level in (vbe, vbe - thermal * np.log(8))])
    voltage = np.clip(anchors, .001, vd * .93)

    # Newton steps on the log current ratio avoid subtracting small currents.
    # The two rows correspond to the shunted small leg and the 8x leg.
    for _ in range(10):
        vds = (vd - voltage) / knee
        log_source = log_drive + conductance * (gate - voltage) + exponent * np.log(-np.expm1(-vds))
        slope = conductance + exponent / knee / np.expm1(np.minimum(vds, 700.))
        log_load = (voltage - anchors) / thermal
        small = np.logaddexp(log_load[0], np.log(2 * voltage[0]))  # 500 kΩ shunt
        fraction = np.exp(log_load[0] - small)
        slope[0] += fraction / thermal + (1 - fraction) / voltage[0]
        slope[1] += 1 / thermal
        log_load[0] = small
        voltage += np.clip((log_source - log_load) / slope, -.85 * voltage, .85 * (vd - voltage))
    reference = .4 * (voltage[0] + k * (voltage[0] - voltage[1]))
    power = vd * 1e-6 * (bias + np.exp(log_source).sum(axis=0))
    return reference, power


def _sensitivity(params, sizing, vd, temperature, reference):
    low, _ = _response(params, sizing, vd, temperature, -.01 * vd)
    shifted, _ = _response(params, sizing, vd, temperature, -1e-4)
    line = (np.clip(reference, 0, vd) - np.clip(low, 0, .99 * vd)) / (.01 * vd * LOAD)
    return line, (reference - shifted) / 1e-4


def _fit_corner(points, vd, temp, labels):
    reference, _, line, psrr, power = labels.T
    initial = np.array([vd - .33 + .0006 * (temp - 25), .13, 0., 0., 0., 0., 0., 0.,
                        -3., -.3, 0., 0., 0., 0., 0.])
    scales = np.array([.15, .1, .05, .03, .01, 1., .75, .5, .7, .7, .3, .3, .2, .7, .5])
    low, high = initial - 3 * scales, initial + 3 * scales
    low[0], high[0] = .2, vd - .05
    # The derivative on the high clamp is unity before output loading.
    active = np.isfinite(psrr) & (abs(psrr - 20 * np.log10(LOAD)) > 5e-5)
    interior = (reference > .0001) & (reference < vd / LOAD - .0001)

    def residual(params, stage):
        raw, watts = _response(params, points, vd, temp)
        error = np.clip(raw, 0, vd) / LOAD - reference
        ratio = np.log(watts / power)
        prior = .08 * (params - initial) / scales
        if stage == 0:
            return np.r_[ratio / .01, error / .05, prior]
        difference = np.where(interior, raw - reference * LOAD, error)
        values = np.r_[ratio / .003, difference / .003, prior]
        if stage == 1:
            return values
        dc, gain = _sensitivity(params, points, vd, temp, raw)
        db = -20 * np.log10(np.maximum(1e-7, abs(gain[active])) / LOAD)
        return np.r_[values, (np.arcsinh(dc) - np.arcsinh(line)) / .01, (db - psrr[active]) / .08]

    # Start with current and output, then add sensitivity to the same fit.
    valid = np.isfinite(reference) & np.isfinite(line) & np.isfinite(power) & (power > 0)
    points, reference, line, psrr, power, active, interior = (
        a[valid] for a in (points, reference, line, psrr, power, active, interior))
    fitted = initial
    if len(points):
        for stage, limit in enumerate((20, 35, 30)):
            fitted = least_squares(residual, fitted, args=(stage,), bounds=(low, high), max_nfev=limit,
                                   diff_step=1e-5, x_scale=scales, loss="soft_l1" if stage else "linear").x
    return fitted


def _temperature_coeff(params, points, vd, correction, same_corner):
    """Box coefficient on the 12 temperature samples in tb_temp.sp."""
    temp = np.arange(-40, 126, 15)[:, None]
    h = (temp - 25) / 100
    cold, nominal, hot = params[:, :, None, None]
    # Quadratic through the three fitted temperatures.
    slope = (.65**2 * (hot - nominal) + nominal - cold) / (.65 + .65**2)
    profile = nominal + h * slope + h**2 * (hot - nominal - slope)
    if same_corner:
        # All three observed PVTs are TT. Corrections vanish at each anchor.
        a = h * (h + .65) * (h - 1)
        b = a * h
        local = a * np.exp(-((h - .1) / .23)**2)
        profile[0] += local * correction[10] * .2
        profile[1] += local * correction[11] * .1
        profile[5] += local * correction[12]
    else:
        # FF and SS add a process shift. Only 25 °C is a TT anchor.
        a, b = h, h**2
    profile[0] += a * correction[0] * .03 + b * correction[1] * .02
    profile[1] += a * correction[2] * .02 + b * correction[3] * .02
    profile[2] += a * correction[4] * .02
    profile[5] += a * correction[5] * .3 + b * correction[6] * .2
    profile[6] += a * correction[7] * .2
    profile[8] += a * correction[8] * .4
    profile[9] += a * correction[9] * .3
    values = np.clip(_response(profile, points, vd, temp)[0], 0, vd)
    mean = (values.sum(axis=0) - .5 * (values[0] + values[-1])) / 11
    return 1e6 / 165 * np.ptp(values, axis=0) / np.maximum(mean, 1e-5)


def shunt_predict(x, labels, query):
    """The input order is ref_v, tempco_ppm_c, line_regulation, psrr_1khz_db and supply_power_w."""
    vd = round(float(2 * x[1, 0, 60]), 5)
    if not .6 <= vd <= 1 or not np.allclose(x[:, :, 61] * 100, np.asarray(TEMPERATURES)[:, None]):
        raise ValueError("expected the shunt_trim circuit with all three PVTs")
    same_corner = np.all(x[:, :, 64] == 1)
    support, future = _sizing(x[1]), _sizing(query[1])
    params = np.stack([_fit_corner(support, vd, temp, labels[i]) for i, temp in enumerate(TEMPERATURES)])
    observed = np.isfinite(labels[1, :, 1])
    coefficients = labels[1, observed, 1]

    def residual(u):
        est = _temperature_coeff(params, support[observed], vd, u, same_corner)
        return np.r_[(np.log(50 + est) - np.log(50 + coefficients)) / .05,
                     (5 if same_corner else 8) * (est - coefficients) / 5000., .4 * u]

    correction = np.zeros(13 if same_corner else 10)
    if len(coefficients):
        limit = 5. if same_corner else 3.
        correction = least_squares(residual, correction, bounds=(-limit, limit), max_nfev=35,
                                   diff_step=2e-5, loss="soft_l1").x
    out = np.zeros((3, len(future), 5))
    for i, temp in enumerate(TEMPERATURES):
        raw, out[i, :, 4] = _response(params[i], future, vd, temp)
        out[i, :, 0] = np.clip(raw, 0, vd) / LOAD
        out[i, :, 2], gain = _sensitivity(params[i], future, vd, temp, raw)
        gain = np.where(raw >= vd, 1., gain)
        out[i, :, 3] = -20 * np.log10(np.maximum(abs(gain), 1e-12) / LOAD)
    out[1, :, 1] = _temperature_coeff(params, future, vd, correction, same_corner)
    return out


def weighted_median(y, weights):
    """Independent weighted medians by row. Empty neighborhoods predict zero."""
    order = np.argsort(y)
    cumulative = np.cumsum(weights[:, order], axis=1)
    index = (cumulative >= .5 * cumulative[:, -1:]).argmax(axis=1)
    return np.where(cumulative[:, -1] > 0, y[order[index]], 0.)


def reference_candidates(x, labels, query, widths):
    """Estimate signed residuals close to the low clamp. No query voltages are provided."""
    from scipy.spatial.distance import cdist

    x, labels, query = (np.asarray(a, dtype=float) for a in (x, labels, query))
    if x.shape[:2] != (3, 100) or labels.shape != (3, 100, 5) or query.shape[0] != 3:
        raise ValueError("expected 100 supports with all three operating points")
    vd = round(float(2 * x[1, 0, 60]), 5)
    seen, future = _sizing(x[1]), _sizing(query[1])
    panels = []
    for j, temp in enumerate(TEMPERATURES):
        params = _fit_corner(seen, vd, temp, labels[j])

        def voltage(rows):
            return _response(params, rows, vd, temp)[0].clip(0, vd) / LOAD

        fitted, pred = voltage(seen), voltage(future)
        support = labels[j, :, 0]
        observed = np.isfinite(support)
        deviation = abs(fitted[observed] - support[observed]).max(initial=0.)
        use = (fitted == 0) & observed & (support != 0)
        tail = np.zeros_like(pred)
        if use.sum() >= 4:
            response = support[use] / seen[use, 2]
            cols = [1, 3, 4]
            distances = cdist(np.log(future[:, cols]), np.log(seen[use][:, cols]), "sqeuclidean")
            match = distances == 0
            weights = np.where(match.any(1, keepdims=True), match, np.exp(-.5 * distances / .7**2))
            tail = future[:, 2] * weighted_median(response, weights / abs(response))
        panels.append(np.stack([np.where(pred <= width * deviation, tail, pred) for width in widths]))
    return np.stack(panels, axis=1)
