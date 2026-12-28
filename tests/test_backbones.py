"""Numerical and masking checks for the extra circuit Transformer features."""

from importlib.util import find_spec
from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "src"))
AVAILABLE = all(find_spec(p) for p in ("torch", "numpy", "pandas", "scipy", "sklearn"))
if AVAILABLE:
    import numpy as np
    import torch
    from anakim.dataset.endpoints import PerformanceCell
    from anakim.evaluation.joint import checked
    from anakim.evaluation.paired import EvaluationGrid
    from anakim.models.circuit import (BACKBONES, CircuitRegressor, configure_backbone, distance_bias,
                                      linear_attention_features, retrieval_features, spline_features,
                                      support_coordinates)
    from anakim.training.normalization import Normalization


@unittest.skipUnless(AVAILABLE, "install training dependencies")
class BackboneTests(unittest.TestCase):
    def test_splines_ignore_ties_and_scale_with_support(self):
        x = torch.tensor([[[-1., 4.], [1., 4.], [.4, -10.]]])
        z, dim = support_coordinates(x, 2)
        self.assertEqual(dim.item(), 1)
        features = spline_features(z)
        torch.testing.assert_close(features, spline_features(support_coordinates(2 * x + 5, 2)[0]))
        torch.testing.assert_close(features[0, 2, :6], torch.tensor([0., 0., 0., .5, 0., 0.]))
        self.assertFalse(features[..., 6:].any())

    def test_retrieval_renormalizes_per_metric_and_retains_zero(self):
        x = torch.tensor([[[-1.], [1.], [0.]]])
        bias = distance_bias(x, 2, torch.ones(3, 3, dtype=torch.bool))
        values = torch.tensor([[[-1., 0., 0.], [1., 0., 0.]]])
        visible = torch.tensor([[[True, True, False], [True, False, False]]])
        features = retrieval_features(bias, values, visible)
        expected = torch.tensor([0., 0., 0., 1., 0., 0., 1., .5, 0.])
        torch.testing.assert_close(features[0, 0], expected.repeat(2))

    def test_linear_attention_uses_only_valid_residuals(self):
        x = torch.tensor([[[-1.], [1.], [2.]]])
        values = torch.tensor([[[-1., -1., 0.], [1., 0., 0.]]])
        visible = torch.tensor([[[True, True, False], [True, False, False]]])
        result = linear_attention_features(x, values, visible)
        torch.testing.assert_close(result[0, 0], torch.tensor([2., 1., 0., 2., 1.875, 0.]))

    def test_anchor_only_changes_attention_between_self_and_support(self):
        x = torch.tensor([[[-1.], [1.], [.5], [8.]]])
        allowed = torch.eye(4, dtype=torch.bool)
        allowed[:, :2] = True
        base = distance_bias(x, 2, allowed)
        anchored = distance_bias(x, 2, allowed, anchored=True)
        torch.testing.assert_close(anchored[..., :2, :], base[..., :2, :])
        torch.testing.assert_close(anchored[..., 2:], base[..., 2:])
        torch.testing.assert_close(anchored[..., 0] - anchored[..., 1], base[..., 0] - base[..., 1])
        self.assertTrue(anchored[..., 2:, :2].amax(-1).eq(0.).all())

    def test_zero_support_order_query_isolation_and_gradients(self):
        def make(name):
            torch.manual_seed(10)
            model = CircuitRegressor(8, 32, 2, True, ports=2, coordinates=3,
                                     outputs=3, numeric_only=True, device_types=2)
            model.distance_attention = True
            return configure_backbone(model, name).eval()

        base = make("base")
        graph = (torch.eye(2)[None], torch.ones(1, 2, 10, 3), torch.zeros(1, 3, 2))
        x, devices = torch.randn(1, 7, 8), torch.randn(1, 7, 2, 8)
        y = torch.randn(1, 5, 3)
        y[0, 0, :2] = 0.
        y[0, 1, 1] = torch.nan
        y[..., 2] = torch.nan
        order = torch.tensor([2, 4, 0, 3, 1, 5, 6])
        for name in BACKBONES:
            with self.subTest(name=name):
                model = make(name)
                torch.testing.assert_close(model(graph, x, devices, y[:, :0]), base(graph, x, devices, y[:, :0]))
                pred = model(graph, x, devices, y)
                permuted = model(graph, x[:, order], devices[:, order], y[:, order[:5]])
                torch.testing.assert_close(pred, permuted)
                alone = model(graph, x[:, :-1], devices[:, :-1], y)
                torch.testing.assert_close(pred[:, :1], alone)
                pred.square().mean().backward()
                gradient = (model.extra if model.extra is not None else model.readout[-1]).weight.grad
                self.assertTrue(gradient.isfinite().all() and gradient.abs().sum() > 0)
                if name == "gated":
                    for block in model.blocks:
                        for parameter in (block.gate.weight, block.log_scale):
                            self.assertTrue(parameter.grad.isfinite().all() and parameter.grad.abs().sum() > 0)

    def test_all_variants_hide_query_values_and_validity_across_pvts(self):
        rng = np.random.default_rng(18)
        y = np.full((3, 8, 24), np.nan)
        y[..., :7] = rng.normal(size=(3, 8, 7)) * 1e-9
        y[:, 0, 0] = 0.
        y[:, 1, 1] = np.nan
        cell = PerformanceCell("delay", "fixture", "sky130", "core", np.arange(8),
                               np.array(["train"] * 5 + ["validation"] * 3),
                               [dict(temperature_c=t, vdd_v=1.8) for t in (-40, 25, 125)],
                               (np.eye(2), np.ones((2, 10, 3)), np.zeros((3, 2))),
                               rng.normal(size=(3, 8, 8)), rng.normal(size=(3, 8, 2, 8)), y)
        grid = EvaluationGrid([cell], "cpu", Normalization("asinh_min", {}, "cpu"))
        for name in BACKBONES:
            with self.subTest(name=name):
                model = CircuitRegressor(8, 32, 2, True, ports=2, coordinates=3,
                                         outputs=24, numeric_only=True, device_types=2)
                model.distance_attention = True
                configure_backbone(model, name).eval().requires_grad_(False)
                for k in (0, 5):
                    self.assertTrue(np.isfinite(checked(grid, model, 5, k)).all())


if __name__ == "__main__":
    unittest.main()
