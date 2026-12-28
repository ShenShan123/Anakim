"""Invariants and units of support-only physical baselines."""

from importlib.util import find_spec
from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "src"))

AVAILABLE = all(find_spec(m) for m in ("numpy", "pandas", "scipy"))
if AVAILABLE:
    import numpy as np

    from anakim.dataset.focus import CRITICAL
    from anakim.evaluation.physical import kernel_predict, physical_predict
    from anakim.evaluation.shunt import LOAD, _response, _sizing, _temperature_coeff


@unittest.skipUnless(AVAILABLE, "install training dependencies")
class LocalPhysicsTests(unittest.TestCase):
    @staticmethod
    def designs(n=14):
        rng = np.random.default_rng(16)
        x = np.zeros((3, n, 109))
        x[..., 0] = rng.uniform(-.6, 1.2, n)
        x[..., 1] = np.log(rng.choice([.18, .68, 1.5], n))
        x[..., 2] = np.log(rng.choice([80, 180, 270, 390], n) / 500)
        x[..., 3] = np.log(rng.choice([4, 8, 12, 20], n) / 20)
        x[..., 20:27] = np.log(rng.integers(1, 12, size=(n, 7)) * .75) - 1.3
        x[..., 60] = .35
        x[..., 61] = np.array([-.4, .25, 1.25])[:, None]
        x[..., 62] = .04
        x[..., 63] = 1
        x[..., 64:67] = np.eye(3)[[2, 0, 1], None]
        return x

    def test_kernel_unseen_inputs_cannot_change_existing_forecasts(self):
        x = self.designs()
        y = np.random.default_rng(12).uniform(.1, 1., (3, 5, 5))
        y[0, :, 3] = np.nan
        y[1, 0, 0] = 0.
        before = y.copy()
        for kind in CRITICAL:
            pred = kernel_predict(kind, x[:, :5], y, x[:, 5:])
            again = kernel_predict(kind, x[:, :5], y, x[:, [8, 6]])
            self.assertEqual(pred.shape, (3, 9, 5))
            self.assertTrue(np.isfinite(pred).all())
            np.testing.assert_allclose(again, pred[:, [3, 1]], atol=1e-11)
        with self.assertRaises(ValueError):
            physical_predict("ota", x[:, :6], y, x[:, 6:])
        np.testing.assert_equal(y, before)

    def test_shunt_geometry_and_fixed_summer(self):
        x = self.designs(3)
        x[..., 2] = np.log(180 / 500)
        x[..., 3] = np.log(np.array([4, 8, 12]) / 20)
        x[..., 25:27] = np.log(np.array([2, 3]) * .75) - 1.3
        sizing = _sizing(x[1])
        np.testing.assert_array_equal(sizing[:, 1:], [[180, k, 2, 3] for k in (4, 8, 12)])
        param = np.array([.4, .12, 0., 0., 0., 0., 0., 0., -3., 0., 0., 0., 0., 0., 0.])
        reference, power = _response(param, sizing, .7, 25)
        np.testing.assert_allclose(np.diff(reference, 2), 0., atol=1e-12)
        self.assertTrue((power > 0).all())
        np.testing.assert_array_equal(power, np.repeat(power[0], 3))
        temperatures = _temperature_coeff(np.stack([param] * 3), sizing, .7, np.zeros(10), False)
        self.assertTrue(np.isfinite(temperatures).all() and (temperatures >= 0).all())

    def test_folded_ota_keeps_missing_phase_and_unknown_queries_separate(self):
        x = self.designs()
        rng = np.random.default_rng(77)
        y = rng.uniform(.1, 1., (3, 9, 5)) * [1e-4, 25, 1e8, 50, 1e-5]
        y[..., 3] += 90.
        y[0, :3, 3] = np.nan
        y[1, :, 3] = np.nan
        y[2, 2, 2] = np.nan
        kept = y.copy()
        pred = physical_predict("ota", x[:, :9], y, x[:, 9:])
        second = physical_predict("ota", x[:, :9], y, x[:, [12, 10]])
        np.testing.assert_allclose(second, pred[:, [3, 1]], rtol=1e-8, atol=5e-10)
        np.testing.assert_equal(y, kept)
        self.assertTrue(np.isfinite(pred).all())
        self.assertTrue((pred[1, :, 3] == 90.).all())

    def test_high_clamp_uses_loaded_supply_sensitivity(self):
        from unittest.mock import patch
        from anakim.evaluation.shunt import shunt_predict
        x = self.designs()
        y = np.full((3, 5, 5), np.nan)

        def high(_, sizing, vd, temperature, delta=0.):
            shape = np.broadcast_shapes(np.shape(temperature), (len(sizing),))
            return np.full(shape, 2. * vd), np.full(shape, 1e-6)

        with patch("anakim.evaluation.shunt._response", side_effect=high):
            pred = shunt_predict(x[:, :5], y, x[:, 5:])
        np.testing.assert_allclose(pred[..., 0], .7 / LOAD)
        np.testing.assert_allclose(pred[..., 2], 1 / LOAD)
        np.testing.assert_allclose(pred[..., 3], 20 * np.log10(LOAD))
        np.testing.assert_allclose(pred[..., 1], 0.)

    def test_no_observations_fall_back_without_using_queries(self):
        x = self.designs()
        y = np.full((3, 5, 5), np.nan)
        out = physical_predict("bandgap", x[:, :5], y, x[:, 5:])
        self.assertEqual(out.shape, (3, 9, 5))
        self.assertTrue(np.isfinite(out).all())
        self.assertTrue((out[..., 0] >= 0).all() and (out[..., 0] <= .7 / LOAD).all())
        self.assertTrue((out[[0, 2], :, 1] == 0.).all())
