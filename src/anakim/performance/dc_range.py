"""Accept a clamp null or 1 dB point only after checking the extended DC response."""

import math


def close(a, b, atol):
    return math.isclose(a, b, rel_tol=1e-3, abs_tol=atol)


def interpolate(points):
    """First crossing, using linear interpolation of current or gain as in the original sweeps."""
    for (x0, y0), (x1, y1) in zip(points, points[1:]):
        if y0 != y1 and y0 * y1 <= 0:
            return x0 - y0 * (x1 - x0) / (y1 - y0)
    return None


def crossing(metric, raw, lo, ota, vd, parts=20):
    edge = abs(lo) / 1000
    floor = 1e-12 if ota else 1e-6
    x = [vd * (edge + 0.1 * i / parts) for i in range(parts + 1)]
    if metric == "offset_v":
        sign = "neg" if lo < 0 else "pos"
        points = [(v, raw[f"{sign}{i}"]) for i, v in enumerate(x, 2)]
        if lo < 0:
            points = [(-v, y) for v, y in reversed(points)]
        if min(abs(points[0][1]), abs(points[-1][1])) <= floor:
            return None
    else:
        def response(i):
            v = raw[f"pos{i}"]
            return (v - raw[f"neg{i}"]) / 2 if ota else v
        if response(1) <= floor:
            return None
        limit = response(1) * 10 ** (-1/20) / (vd * (.002 if ota else .001))
        points = [(v, response(i) / v - limit) for i, v in enumerate(x, 2)]
        if points[0][1] * x[0] <= floor or points[-1][1] * x[-1] >= -floor:
            return None
    return interpolate(points[::2]), interpolate(points)


def resolve(metric, lo, ota, vd, scan, samples, parts=20):
    """Check the reference and endpoints against the scan and compare both orders and grids."""
    floor = 1e-12 if ota else 1e-6
    if len(samples) < 2:
        raise ValueError("both sweep orders are required")
    anchors = ((1, 2 if ota else 1), (2, abs(lo)), (parts + 2, abs(lo) + 100))
    for raw in samples:
        for sign in (("neg", "pos") if ota else ("pos",)):
            for i, old in anchors:
                if not close(raw[f"{sign}{i}"], scan[f"{sign}{old}"], floor):
                    return "solver_disagreement", None, None
        if raw.keys() != samples[0].keys() or any(not close(v, samples[0][k], floor) for k, v in raw.items()):
            return "solver_disagreement", None, None
    points = [crossing(metric, raw, lo, ota, vd, parts) for raw in samples]
    if any(pair is None for pair in points):
        return "below_dc_resolution", None, None
    if any(v is None for pair in points for v in pair):
        return "dc_grid_disagreement", None, None
    coarse, fine = points[0]
    if any(not close(fine, pair[1], 1e-6) for pair in points):
        return "solver_disagreement", None, None
    if any(not close(fine, pair[0], 1e-6) for pair in points):
        return "dc_grid_disagreement", None, None
    return "recovered", coarse, fine
