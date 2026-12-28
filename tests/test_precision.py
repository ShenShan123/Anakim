"""Support-only repeatability bounds and sweep matching."""

from importlib.util import find_spec
from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "src"))
AVAILABLE = all(find_spec(p) for p in ("torch", "numpy", "pandas", "scipy", "sklearn"))
if AVAILABLE:
    import numpy as np
    import pandas as pd
    from anakim.evaluation.precision import compare, mape_bound, precision_summary


@unittest.skipUnless(AVAILABLE, "install training dependencies")
class PrecisionTests(unittest.TestCase):
    def test_weighted_bound_is_attained_for_two_scales_and_opposite_signs(self):
        # A common prediction of 4/3 attains 1/3 relative error for both 1 and 2.
        for unit in (1., 1e-26):
            a = unit * np.array([1., -1.])
            lower, weight = mape_bound(a, 2 * a)
            self.assertAlmostEqual(lower, 100 / 3)
            self.assertAlmostEqual(weight, 1 / 3)
            self.assertAlmostEqual(mape_bound(a, -a)[0], 100.)
            self.assertAlmostEqual(mape_bound(a, a)[0], 0.)

    def test_zero_denominators_are_omitted_separately_and_missingness_must_match(self):
        a = np.array([1., 0., np.nan])
        b = np.array([2., 1., np.nan])
        scores = compare(a, b)
        self.assertEqual((scores["first_nonzero"], scores["second_nonzero"]), (1, 2))
        self.assertEqual((scores["missing"], scores["mae"], scores["mape"]), (1, 1., 100.))
        # Predict 1.2 and 1, giving 20% on both columns with distinct denominator counts.
        self.assertAlmostEqual(scores["mape_lower_bound"], 20.)
        self.assertAlmostEqual(compare(b, a)["mape_lower_bound"], 20.)
        with self.assertRaisesRegex(ValueError, "unmatched"):
            compare(a, np.nan_to_num(b))

    def test_order_and_singleton_are_independent_checks(self):
        frame = pd.DataFrame(dict(topology="shunt_trim", pdk="asap7", metric="psrr_1khz_db",
                                  row_id=np.tile(np.arange(1, 101), 3), temperature_c=np.repeat([-40, 25, 125], 100),
                                  design_id=np.tile(np.arange(100), 3), release=np.arange(300, dtype=float)))
        for level in ("base", "tight", "fine"):
            frame[f"{level}_batch"] = frame[f"{level}_reverse"] = frame.release
            frame[f"{level}_single"] = frame.release.where(frame.row_id.eq(1))
        self.assertEqual(len(precision_summary(frame)), 6)
        for altered in ("base_single", "fine_reverse"):
            with self.assertRaisesRegex(ValueError, "order-dependent"):
                precision_summary(frame.assign(**{altered: frame[altered] + 1}))
        with self.assertRaisesRegex(ValueError, "incomplete"):
            precision_summary(frame.iloc[1:])
