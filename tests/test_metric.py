"""Supervision and query isolation for metric-separable pretraining."""

from dataclasses import replace
from importlib.util import find_spec
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "src"))
AVAILABLE = all(find_spec(p) for p in ("torch", "numpy", "pandas", "scipy", "sklearn"))
if AVAILABLE:
    import numpy as np
    import torch

    from anakim.dataset.endpoints import PerformanceCell
    from anakim.dataset.focus import CRITICAL
    from anakim.dataset.performance import FINAL_TARGETS, SLOTS
    from anakim.evaluation.axes import Inference, pooled_updates, predict_cell
    from anakim.evaluation.joint import checked, subset
    from anakim.evaluation.paired import EvaluationGrid
    from anakim.models.metric import (COLUMNS, MetricRegressor, VARIANTS, homogeneous_geometry, kernel_skip,
                                      metric_geometry, ratio_coordinates)
    from anakim.training.metric import MetricJob, MetricNormalization
    from anakim.training.paired import episodes, train, training_cells, training_grids
    from anakim.training.transfer import performance_loss


@unittest.skipUnless(AVAILABLE, "install training dependencies")
class MetricTests(unittest.TestCase):
    def setUp(self):
        torch.manual_seed(62)
        self.model = MetricRegressor(109, 32, layers=2)
        self.model.eval()
        self.norm = MetricNormalization("asinh_signed", {}, "cpu", 2)
        self.x = torch.randn(1, 8, 109)
        self.x[..., 67:] = 0.
        self.x[..., 67] = 1.
        self.devices = torch.rand(1, 8, 2, 8)
        self.graph = torch.eye(11)[None, :2], torch.ones(1, 2, 10, 3), torch.zeros(1, 3, 19)
        self.y = torch.randn(1, 8, SLOTS)
        self.y[:, 0, 1] = 0.
        self.y[..., 17:] = torch.nan

    def cell(self):
        n = 144
        x = self.x.numpy().repeat(3, 0).repeat(18, 1)
        d = self.devices.numpy().repeat(3, 0).repeat(18, 1)
        y = self.y.numpy().repeat(3, 0).repeat(18, 1)
        return PerformanceCell("ota", "fixture", "sky130", "core", np.array([f"{i:08x}" for i in range(n)]),
                               np.array(["train"] * 140 + ["validation"] * 2 + ["test"] * 2),
                               [dict(temperature_c=t, vdd_v=1.8) for t in (-40, 25, 125)],
                               tuple(t[0].numpy() for t in self.graph), x, d, y)

    def test_sampler_only_uses_support_and_preserves_all_eval_labels(self):
        torch.manual_seed(31)
        labels, scale = self.norm.targets(self.y, 5)
        self.assertTrue(labels[:, :5].isfinite().any(1).sum() == 2)
        other = self.y.clone()
        other[:, 5:] = torch.nan
        torch.manual_seed(31)
        changed, repeat = self.norm.targets(other, 5)
        torch.testing.assert_close(labels[:, :5], changed[:, :5], equal_nan=True)
        torch.testing.assert_close(scale, repeat)
        complete, _ = self.norm.targets(self.y[:, :5], 5)
        torch.testing.assert_close(complete.isfinite(), self.y[:, :5].isfinite())
        zero, _ = self.norm.targets(self.y, 0)
        torch.testing.assert_close(zero.isfinite(), self.y.isfinite())

    def test_metric_isolation_and_empty_column_fallback(self):
        y = self.y[:, :5].clone()
        pred = self.model(self.graph, self.x, self.devices, y)
        y[..., 1:] = torch.nan
        changed = self.model(self.graph, self.x, self.devices, y)
        zero = self.model(self.graph, self.x[:, 5:], self.devices[:, 5:], y[:, :0])
        torch.testing.assert_close(changed[..., 0], pred[..., 0])
        torch.testing.assert_close(changed[..., 1:], zero[..., 1:])
        other = self.x.clone()
        other[:, 6:] += 100.
        together = self.model(self.graph, other, self.devices, y)
        torch.testing.assert_close(together[:, :1], changed[:, :1])
        for i, kind in enumerate(FINAL_TARGETS):
            if kind in CRITICAL:
                names = [FINAL_TARGETS[kind][j] for j in self.model.requested[i].tolist()]
                self.assertEqual(tuple(names), CRITICAL[kind])

    def test_only_measured_sampled_outputs_contribute_gradients(self):
        targets, _ = self.norm.targets(self.y, 5)
        prefix, query = targets[:, :5], targets[:, 5:]
        pred = self.model.train()(self.graph, self.x, self.devices, prefix)
        pred.retain_grad()
        loss = performance_loss(pred, query, prefix, objective="pooled")
        loss.backward()
        self.assertTrue(pred.grad.isfinite().all())
        self.assertTrue(pred.grad[query.isfinite()].ne(0.).all())
        self.assertTrue(pred.grad[~query.isfinite()].eq(0.).all())
        self.assertTrue(self.model.readout[-1].weight.grad.abs().sum() > 0)

    def test_geometry_preserves_ties_and_masks_unrelated_queries(self):
        x = self.x[..., :30].clone()
        x[:, :5, 1:] = 0.
        y = self.y[:, :5, :1]
        features, bias = metric_geometry(x, y, y.isfinite())
        self.assertTrue(features.isfinite().all())
        self.assertTrue(features[..., 1:30].eq(0.).all())
        torch.testing.assert_close(bias[:, 1], bias[:, 2])
        self.assertTrue(bias[:, :, 5, 6:].isneginf().all())

    def test_ratio_features_keep_absent_inputs_zero(self):
        x = torch.zeros(1, 2, 109)
        x[..., 20:23] = torch.tensor([3., 5., 2.])
        x[..., 50:53] = 1.
        z = ratio_coordinates(x)
        torch.testing.assert_close(z[0, 0, 20:23], torch.tensor([1., 3., 2.]))
        self.assertFalse(z[..., :20].any() or z[..., 23:].any())

    def test_kernel_skips_invalid_examples(self):
        valid = torch.tensor([[[True], [False]], [[False], [False]]])
        values = torch.tensor([[[1.], [0.]], [[0.], [0.]]])
        bias = torch.zeros((2, 4, 3, 3))
        pred = kernel_skip(bias, values, valid)
        torch.testing.assert_close(pred.flatten(), torch.tensor([1 / 1.001, 0.]))

    def test_homogeneous_rescaling_uses_only_sizes_and_requested_output(self):
        x = self.x.clone()
        x[..., COLUMNS["tail"]] = torch.arange(8.)
        slots = torch.tensor([[FINAL_TARGETS["ota"].index(m) for m in ("gm_s", "gain_db")]])
        coords, weights = homogeneous_geometry(x, slots, 5)
        torch.testing.assert_close(weights[0, :, 0], (torch.arange(8.) - 2).exp())
        self.assertTrue(weights[1].eq(1.).all())
        self.assertTrue(coords[..., COLUMNS["tail"]].eq(0.).all())
        x[:, -1, :30] += 1.
        _, changed = homogeneous_geometry(x, slots, 5)
        torch.testing.assert_close(weights[:, :-1], changed[:, :-1])

    def test_hidden_values_and_masks(self):
        grid = EvaluationGrid([self.cell()], "cpu", self.norm)
        for variant in VARIANTS:
            model = MetricRegressor(109, 32, layers=2, variant=variant).eval()
            for k in (0, 5, 100):
                self.assertTrue(np.isfinite(checked(grid, model, 140, k)).all())

    def test_one_pooled_update_uses_both_cells_and_ignores_hidden_rows(self):
        model = self.model.requires_grad_(False)
        norm = Inference(gain=.5).configure(model, "cpu")
        a, b = self.cell(), replace(self.cell(), pdk="asap7")
        before = model.readout[-1].weight.clone()

        def update():
            supports = [subset(c, c.indices("train")[:10]) for c in (a, b)]
            return next(pooled_updates(model, norm, supports, "cpu", steps=1, lr=1e-4))

        fitted = update()
        self.assertFalse(torch.equal(fitted.readout[-1].weight, before))
        torch.testing.assert_close(model.readout[-1].weight, before)
        b.y[:, 10:] = np.nan
        torch.testing.assert_close(fitted.state_dict(), update().state_dict(), equal_nan=True)
        b.y[:, :10] *= -1
        self.assertFalse(torch.equal(fitted.readout[-1].weight, update().readout[-1].weight))
        grid = EvaluationGrid([a, b], "cpu", norm)
        self.assertTrue(np.isfinite(checked(grid, fitted, 140, 10)).all())
        with self.assertRaises(ValueError):
            next(pooled_updates(model, norm, [a, b], "cpu", steps=1, lr=1e-4))
        with self.assertRaises(ValueError):
            next(pooled_updates(model, norm, [subset(a, np.arange(101))], "cpu", steps=1, lr=1e-4))

    def test_named_predictions_match_grid_and_do_not_read_query_values(self):
        c = self.cell()
        grid = EvaluationGrid([c], "cpu", self.norm)
        for k in (0, 10):
            output = checked(grid, self.model, 140, k)[0] * c.unit
            for chunk in (1, 4):
                result = predict_cell(self.model, self.norm, c, list(range(k)), [140, 141], CRITICAL["ota"],
                                      chunk=chunk)
                for name in result:
                    np.testing.assert_allclose(result[name], output[:, :2, c.metrics.index(name)],
                                               rtol=2e-5, atol=1e-10)
        extra = ["gm_span_s"]
        designed = predict_cell(self.model, self.norm, c, [0, 1], [140], extra)
        c.y[:, 140:] = 123456.
        changed = predict_cell(self.model, self.norm, c, [0, 1], [140], extra)
        np.testing.assert_equal(designed[extra[0]], changed[extra[0]])
        self.assertTrue(np.isnan(changed[extra[0]][[0, 2]]).all())
        with self.assertRaises(ValueError):
            predict_cell(self.model, self.norm, c, [140], [140], extra)

    def test_checkpoint_resume_with_sampled_metrics(self):
        job = MetricJob(steps=12, batch=2)
        cells = training_cells([self.cell()], 132)
        plan, counts = episodes(cells, job)
        full, _ = training_grids(cells, "cpu")

        def run(file, steps):
            torch.manual_seed(55)
            model = MetricRegressor(109, 16, layers=1)
            train(model, full, self.norm, plan, job, file, counts, interval=6, stop_after=steps)
            return model.state_dict()

        with TemporaryDirectory() as folder:
            expected = run(Path(folder) / "full.pt", 12)
            path = Path(folder) / "resume.pt"
            run(path, 6)
            torch.testing.assert_close(run(path, 12), expected, rtol=0, atol=0)


if __name__ == "__main__":
    unittest.main()
