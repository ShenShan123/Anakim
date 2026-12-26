"""Three-point DC measurements for the transistor arrays, with signed gain and power."""

import numpy as np
import pandas as pd

# Span of the input sweep as a fraction of the nominal rail.
SPAN = {"linearizer": .2, "shunt": .6, "flash": .5, "rdac": .5}
PROBES = ("vminput", "vcenter", "vpinput", "i_minus", "i_center", "i_plus")
METRICS = ("dc_gain", "output_low_input_v", "output_mid_input_v", "output_high_input_v",
           "midpoint_error_v", "supply_power_w", "peak_power_w")


def transfer(kind, raw, vd):
    """Compare the central output with endpoint interpolation. Power is drawn from Vsup only."""
    lo, mid, hi = raw.vminput, raw.vcenter, raw.vpinput
    power = -raw[["i_minus", "i_center", "i_plus"]].mul(vd, axis=0)
    direction = -1 if kind == "shunt" else 1
    valid = lo.notna() & mid.notna() & hi.notna()
    monotone = ((mid-lo)*direction >= 0) & ((hi-mid)*direction >= 0)
    swing = (hi-lo)*direction >= .01*vd
    result = pd.DataFrame(dict(dc_gain=(hi-lo)/(SPAN[kind]*vd),
                               output_low_input_v=lo, output_mid_input_v=mid, output_high_input_v=hi,
                               midpoint_error_v=mid-(hi+lo)/2, supply_power_w=power.i_center,
                               peak_power_w=power.max(axis=1, skipna=False)))
    result["functionality"] = np.select([~valid, monotone & swing], ["unknown", "functional"], "nonfunctional")
    return result


def check_transfer(kind, rows):
    result = transfer(kind, rows, rows.vdd_v)
    if (not np.allclose(result[list(METRICS)], rows[list(METRICS)], equal_nan=True, rtol=1e-12, atol=1e-18)
            or not result.functionality.equals(rows.functionality)):
        raise ValueError(f"{kind} DC targets or functionality disagree with probes")
