"""Support-calibrated approximation for the PMOS-input LDO load-step window."""

import numpy as np
from scipy.optimize import least_squares
from scipy.special import expit


def regulator_power(support, values, query):
    """Estimate watts at one PVT using the last 200 ns of the heavy-load regime as the target."""
    x, y, q = (np.asarray(a, dtype=float) for a in (support, values, query))
    if len(x) != 100 or y.shape != (100,) or not np.isfinite(y).all() or not (y > 0).all():
        raise ValueError("expected 100 positive measured powers")
    vd = x[0, 60] * 2
    # The load draws 15 µS and the feedback divider another 2 µS.
    unit = vd**2 * 17e-6
    target = y / unit

    def response(p, rows):
        h = (rows[:, 0] / 6 + .32) * vd
        c = rows[:, 1]
        i, m, t, d = rows[:, 20:24].T
        u, v = i - t, m - t
        (g0, g1, g2, g3, bias, inp, mirror, tau, ui, vm, du, dv, dd, db, attenuation,
         v0, v1, v2, v3, v4, v5, v6, edge, center, offset, low, peak, width) = p
        b = (h - .28) * 8
        tail = t + g0 + b * (g1 + b * (g2 + b * g3))
        headroom = tail - t + bias - inp * u - mirror * v
        log_current = tail - attenuation * np.logaddexp(0, headroom) + ui * u + vm * v
        # A current-to-capacitance ratio approximates how far the gate has
        # charged. Allow a localized dip around the settling transition.
        delay = tail - c + tau + du * u + dv * v + dd * d + db * b
        settled = v0 + v1 * u + v2 * v + v3 * d + v4 * b + v5 * np.tanh(headroom) + v6 * t
        fraction = expit(np.exp(edge) * (delay - center))
        dip = peak * np.exp(-.5 * ((delay - center - offset) / np.exp(width))**2)
        return ((1 - fraction) * (1 - low * np.exp(-d)) + fraction * settled
                + dip + np.exp(log_current.clip(-25, 5)))

    initial = np.array([-3.5, 3, -.4, -.1, 2, 1., 0., 2.8, .05, 0., 0., 0., -.15, 0., .75,
                        .70, 0., 0., .01, .02, 0., 0., 1., 0., .4, .004, -.12, -.85])
    scales = np.array([2., 1.7, .6, .2, 2., .6, .6, 1.5, .15, .15, .2, .2, .3, .6, .18,
                       .04, .018, .018, .018, .018, .025, .015, .8, .5, .5, .005, .18, .4])

    def objective(params):
        return np.r_[response(params, x) / target - 1, .05 * (params - initial) / scales]

    fit = least_squares(objective, initial, loss="soft_l1", f_scale=.02, max_nfev=90)
    return response(fit.x, q) * unit
