"""Offline invariants for matched two-process scaling."""

from dataclasses import replace
from importlib.util import find_spec
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))
AVAILABLE = all(find_spec(p) for p in ("torch", "numpy", "pandas", "scipy", "sklearn"))
if AVAILABLE:
    import numpy as np
    import pandas as pd
    import torch
    from anakim.dataset.asap7 import assign, paired_selection
    from anakim.dataset.endpoints import PerformanceCell, TEST_PDKS
    from anakim.dataset.files import original_cells, read
    from anakim.dataset.phases import Dataset
    from anakim.dataset.focus import inventory, split_roster
    from anakim.dataset.joint import MANIFESTS, Task
    from anakim.dataset.phases import TRANSFER_HOLDOUTS
    from anakim.dataset.transfer import BUDGETS
    from anakim.evaluation.axes import rank_recipes
    from anakim.evaluation.joint import checked
    from anakim.evaluation.focus import rank_variants, scaling_curves, scaling_forecasts
    from anakim.evaluation.paired import BlendGrid, EnsembleGrid, errors, evaluate, local_prediction
    from anakim.evaluation.paired_report import curves, endpoint_changes, forecasts, physical
    from anakim.models.circuit import CircuitRegressor, distance_bias
    from anakim.models.tabular import ScratchTabPFN
    from anakim.training.normalization import MODES, Normalization, fit_inputs
    from anakim.training.paired import (WIDTHS, Experiment, episodes, permute_metrics, train,
                                        training_cells, training_grids)
    from anakim.training.transfer import OBJECTIVES, Grid, performance_loss


@unittest.skipUnless(AVAILABLE, "install training dependencies")
class PairedTests(unittest.TestCase):
    def cell(self):
        rng = np.random.default_rng(21)
        n = 144
        x = np.zeros((3, n, 109), np.float32)
        x[:, :, 0] = rng.normal(size=(3, n))
        x[:, :, 30] = 1
        x[:, :, 62] = .5
        d = np.ones((3, n, 2, 8), np.float32)
        d[:, :, -1] = 0
        y = np.full((3, n, 24), np.nan)
        y[:, :, :7] = rng.normal(size=(3, n, 7)) * 1e-9
        y[:, 0, 0] = 0.
        y[:, 1, 1] = np.nan
        graph = (np.eye(10)[:2], np.ones((2, 10, 3)), np.zeros((3, 19)))
        return PerformanceCell("delay", "test", "sky130", "core", np.array([f"{i:08x}" for i in range(n)]),
                               np.array(["train"]*140 + ["validation"]*2 + ["test"]*2),
                               [dict(temperature_c=t, vdd_v=.7) for t in (-40, 25, 125)], graph, x, d, y)

    def test_robust_fit_and_support_only_transform(self):
        c = self.cell()
        stats = fit_inputs([c])
        c.x[:, 140:] = 100
        c.devices[:, 140:] = 100
        self.assertEqual(stats, fit_inputs([c]))
        x, d = torch.from_numpy(c.x[:1, :2]), torch.from_numpy(c.devices[:1, :2])
        y = torch.tensor([[[-3., 0., torch.nan], [1., 0., torch.nan], [100., -2., 1.]]])
        for name in MODES:
            norm = Normalization(name, stats, "cpu")
            a, b = norm.inputs(x, d)
            self.assertFalse(a[..., 1:30].any() or b[..., -1, :].any())
            for k in (0, 2):
                z, scale = norm.targets(y, k)
                torch.testing.assert_close(norm.decode(z, scale), y.double(), equal_nan=True, atol=1e-6, rtol=1e-6)
                short, other = norm.targets(y[:, :k], k)
                torch.testing.assert_close(short, z[:, :k], equal_nan=True)
                if norm.adaptive:
                    torch.testing.assert_close(other, scale)
                    expected = {"asinh_small": .1, "asinh_mid": .4, "asinh_geo": .05 * np.sqrt(3),
                                "asinh_min": .2, "asinh_q05": .2, "asinh_signed": 1.2,
                                "asinh_1e-3": .002, "asinh_1e-5": .00002}.get(name, 2.)
                    self.assertAlmostEqual(scale[0, 0, 0].item(), expected if k else 1)
                    self.assertTrue((scale[0, 0, 1:] == 1).all())

    def test_magnitude_scales_keep_zeros_and_ignore_missing_and_query(self):
        y = torch.tensor([[[0., 0., torch.nan], [1e-6, torch.nan, torch.nan],
                           [-1., 0., torch.nan], [1e-20, 1., 1.]]])
        for mode, expected in (("asinh_min", 2e-7), ("asinh_geo", 5e-5)):
            norm = Normalization(mode, {}, "cpu")
            z, scale = norm.targets(y, 3)
            torch.testing.assert_close(scale, torch.tensor([[[expected, 1., 1.]]]), atol=1e-12, rtol=1e-6)
            torch.testing.assert_close(z.isfinite(), y.isfinite())
            self.assertEqual(z[0, 0, 0], 0.)
            torch.testing.assert_close(scale, norm.targets(y[:, :3], 3)[1])

    def test_signed_and_quantile_scales_preserve_sparse_columns(self):
        y = torch.arange(1., 22.).view(1, 21, 1).repeat(1, 1, 4)
        y[:, -1, 1] = torch.nan
        y[:, -1, 2] = 0.
        y[:, 0, 3] = -1.
        for mode, expected in (("asinh_q05", [.4, .2, .2, .4]),
                               ("asinh_signed", [.2, .2, .2 + 10/21, .2 + 2/21])):
            norm = Normalization(mode, {}, "cpu")
            z, scale = norm.targets(y, 21)
            torch.testing.assert_close(scale[0, 0], torch.tensor(expected))
            torch.testing.assert_close(norm.targets(-y.flip(1), 21)[1], scale)
            torch.testing.assert_close(norm.decode(z, scale), y.double(), equal_nan=True, rtol=1e-6, atol=0.)

    def test_profile_scale_includes_derivative_and_ignores_missing_support(self):
        norm = Normalization("asinh_profile", {}, "cpu")
        for values in ([1e-6, .001, .1, 1., 10.], [-2., -1., 0., 1., 2.], [0., 1e-25, 1., 1.]):
            v = np.array(values)
            nonzero = np.abs(v[v != 0])
            levels = [np.abs(v).mean(), .2 * np.abs(v).mean(),
                      .05 * np.exp(np.log(nonzero).mean()), .2 * nonzero.min()]
            levels = np.maximum(levels, np.abs(v).max() * 1e-8)
            costs = [np.log(np.var(np.arcsinh(v / s)) + 1e-6) + np.log(v*v + s*s).mean() for s in levels]
            y = torch.tensor([*values, torch.nan, -1e9], dtype=torch.float64).view(1, -1, 1)
            z, scale = norm.targets(y, len(values) + 1)
            self.assertAlmostEqual(scale.item(), levels[np.argmin(costs)], places=12)
            torch.testing.assert_close(norm.decode(z, scale), y, equal_nan=True)

    def test_physical_loss_is_finite_and_has_no_gradient_on_hidden_slots(self):
        y = torch.tensor([[[0., -1., torch.nan, 72.], [1., torch.nan, 1e-10, -40.]]])
        for support in (y[:, :0], y[:, :1], y):
            pred = torch.full_like(y, .5, requires_grad=True)
            loss = performance_loss(pred, y, support, physical=True)
            self.assertTrue(torch.isfinite(loss))
            loss.backward()
            self.assertTrue(pred.grad.isfinite().all())
            self.assertTrue(pred.grad[y.isfinite()].ne(0).all())
            self.assertTrue(pred.grad[y.isnan()].eq(0).all())
            self.assertEqual(loss, performance_loss(pred.masked_fill(y.isnan(), 1000.), y, support, physical=True))

    def test_objectives_skip_empty_padding_and_have_finite_signed_gradients(self):
        y = torch.tensor([[[0., -1., torch.nan, 72.], [1., torch.nan, 1e-10, -40.]]])
        for objective in OBJECTIVES:
            for support in (y[:, :0], y[:, :1], y):
                pred = torch.full_like(y, .5, requires_grad=True)
                loss = performance_loss(pred, y, support, objective=objective)
                loss.backward()
                self.assertTrue(torch.isfinite(loss) and pred.grad.isfinite().all())
                self.assertTrue((pred.grad * (pred - y))[y.isfinite()].gt(0).all())
                self.assertTrue(pred.grad[y.isnan()].eq(0).all())
                # Pad with a missing task, query and target. Missing values
                # must not alter any of the per-slot or per-task denominators.
                padded = torch.full((2, 3, 5), torch.nan)
                padded[0, :2, :4] = y
                estimate = torch.where(padded.isfinite(), .5, 1000.)
                context = padded[:, :support.size(1)]
                extra = performance_loss(estimate, padded, context, physical=True, objective=objective)
                torch.testing.assert_close(extra, loss)
                empty = performance_loss(estimate, padded.fill_(torch.nan), context, objective=objective)
                self.assertEqual(empty.item(), 0.)
        with self.assertRaisesRegex(ValueError, "unknown objective"):
            performance_loss(y, y, y, objective="typo")

    def test_pooled_loss_averages_before_robustification(self):
        truth = torch.asinh(torch.tensor([0., 1., -2., torch.nan]).view(1, -1, 1))
        pred = torch.asinh(torch.tensor([1., 2., -4., 1e6]).view_as(truth))
        base = performance_loss(pred, truth, truth[:, :0])
        pooled = performance_loss(pred, truth, truth[:, :0], objective="pooled")
        # Relative errors 1 and 1, squared errors 1, 1 and 4.
        self.assertAlmostEqual((pooled - base).item(), .1 * (np.log(2.) + np.log(3.)), places=6)

    def test_distance_bias_uses_only_varying_support_coordinates(self):
        x = torch.tensor([[[0., 4.], [2., 4.], [1., -15.], [2., 8.]]])
        allowed = torch.eye(4, dtype=torch.bool)
        allowed[:, :2] = True
        bias = distance_bias(x, 2, allowed)
        torch.testing.assert_close(bias[0, :, 2, 0], torch.tensor([0., -.5, -2., -8.]))
        self.assertTrue(bias[..., ~allowed].isneginf().all())
        self.assertTrue(bias.diagonal(dim1=2, dim2=3).eq(0).all())
        x[:, -1] += 100
        torch.testing.assert_close(distance_bias(x, 2, allowed)[:, :, :-1], bias[:, :, :-1])
        self.assertTrue(distance_bias(torch.ones_like(x), 2, allowed)[..., allowed].eq(0).all())

    def test_permutation_moves_targets_and_masks_together(self):
        original = torch.arange(24.).expand(8, 5, 24).clone()
        original[:, 2:, :] += 10
        original[..., 21:] = torch.nan
        torch.manual_seed(17)
        shuffled = permute_metrics(original, probability=1.)
        torch.testing.assert_close(shuffled.sort().values, original.sort().values, equal_nan=True)
        torch.testing.assert_close(shuffled[:, 1] + 10, shuffled[:, 3], equal_nan=True)
        self.assertTrue(shuffled[..., -3:].isfinite().any())
        torch.testing.assert_close(permute_metrics(original, 0.), original, equal_nan=True)

    def test_distance_model_hides_query_labels_and_excludes_test_in_development(self):
        c = self.cell()
        c.graph = (np.eye(11)[:2], *c.graph[1:])
        job = Experiment("distance_permuted", depth=2, mode="asinh_small")
        model = job.model(109).eval().requires_grad_(False)
        for mode in (job.mode, "asinh_signed", "asinh_q05", "asinh_profile"):
            norm = Normalization(mode, {}, "cpu")
            data, checks = evaluate(model, norm, [Task("paired", "all", c)], [0, 5], [None], "cpu",
                                    validation_only=True)
            self.assertEqual(checks["checks"], 2)
            self.assertEqual(set(data.split), {"validation"})
            full, _ = evaluate(model, norm, [Task("paired", "all", c)], [0, 5], [None], "cpu")
            np.testing.assert_allclose(data.mae, full[full.split.eq("validation")].mae, rtol=1e-5, atol=1e-16)

    def test_ensemble_restores_metric_positions_and_uses_only_the_prefix(self):
        class Echo:
            def __init__(self, factor):
                self.factor = factor

            def __call__(self, graph, x, d, support):
                value = support[:, :1].nan_to_num() * self.factor
                return value.expand(-1, x.size(1) - support.size(1), -1)

        c = self.cell()
        c.y[:, 0, :7] = np.arange(1, 8) * c.unit[:7]
        c.y[:, 0, 4] = np.nan
        order = torch.arange(24).roll(3)
        grid = EnsembleGrid([c], "cpu", Normalization("asinh_mid", {}, "cpu"), [(order, order.argsort())])
        output = checked(grid, [Echo(.5), Echo(1.5)], 140, 5)
        expected = np.nan_to_num(c.y[:, :1] / c.unit)
        for view in np.split(output[0], len(grid.weights), axis=-1):
            np.testing.assert_allclose(view, np.broadcast_to(expected, view.shape), rtol=1e-5)

    def test_mape_and_r2_keep_negatives_and_skip_undefined(self):
        y = np.array([[-2., 0., np.nan, 1.], [0., 0., 2., 1.], [2., 0., np.nan, 3.]])[:, None]
        p = np.ones_like(y)
        p[1, 0, 3] = 20.
        got = errors(y, p)
        np.testing.assert_allclose(got["mae"], [5/3, 1, 1, 7])
        np.testing.assert_equal(got["mape_n"], [2, 0, 1, 3])
        np.testing.assert_allclose(got["mape"][:3], [100, np.nan, 50])
        np.testing.assert_allclose(got["r2"][:3], [1-11/8, np.nan, np.nan])
        self.assertLess(got["r2"][3], -1)
        self.assertEqual(got["worst_pvt"][3], 19)

    def test_kernel_uses_only_support_and_preserves_constants(self):
        x = torch.zeros(1, 6, 109)
        x[0, :, 0] = torch.tensor([-2., -1., 1., 2., 1., 3.])
        y = torch.tensor([[[0., 0., 1.], [1., 0., 2.], [2., 0., torch.nan], [3., 0., 4.]]])
        pred = local_prediction(x, y)
        self.assertTrue(pred[..., 2].isnan().all())
        self.assertTrue(pred[..., 1].eq(0).all())
        # The ridge penalty means even a repeated coordinate need not interpolate.
        from sklearn.gaussian_process.kernels import Matern
        z = x[0, :, :1].double().numpy()
        z = (z - z[:4].mean()) / z[:4].std()
        kernel = Matern(length_scale=1.5, nu=2.5)(z, z[:4]) + .01 * z @ z[:4].T
        alpha = np.linalg.solve(kernel[:4] + np.eye(4) * 1e-4, np.arange(4) - 1.5)
        np.testing.assert_allclose(pred[0, :, 0], 1.5 + kernel[4:] @ alpha, rtol=1e-6)
        # Neither a different query nor an unsupported coordinate can affect this row.
        x[0, -1] += 42
        x[0, -2, 1:] += 5
        torch.testing.assert_close(local_prediction(x, y)[:, :1], pred[:, :1], equal_nan=True)

    def test_blends_hide_all_queries_and_fall_back_on_incomplete_metrics(self):
        c = self.cell()
        c.graph = (np.eye(11)[:2], *c.graph[1:])
        model = Experiment("distance_permuted").model(109).eval().requires_grad_(False)
        grid = BlendGrid([c], "cpu", Normalization("asinh_mid", {}, "cpu"),
                         {0: [(0., 0.)], 5: [(0., 0.), (0., .5), (.5, .5)]})
        self.assertEqual(checked(grid, [model], 140, 0).shape, (1, 3, 4, 24))
        direct, hybrid, masked = np.split(checked(grid, [model], 140, 5), 3, axis=-1)
        self.assertTrue(np.isfinite(masked).all())
        np.testing.assert_array_equal(direct[..., 1], hybrid[..., 1])
        self.assertFalse(np.array_equal(direct[..., 0], hybrid[..., 0]))
        x, d, y = grid.x[0, :, :6], grid.devices[0, :, :6], grid.y[0, :, :5]
        graph = tuple(a.expand(3, *a.shape[1:]) for a in grid.graph)
        first = model(graph, x, d, y, sizing_only=True)
        changed = x.clone()
        changed[..., 30:] += 50
        torch.testing.assert_close(first, model(graph, changed, d + 99, y, sizing_only=True))

    def test_physical_coverage_is_common_and_split_specific(self):
        rows = []
        for method in ("graph", "scratch"):
            for split in ("validation", "test"):
                for pdk in TEST_PDKS:
                    for i, mae in enumerate([.25, .5]):
                        row = dict(population="fixed", method=method, mode="asinh", depth=2, parameters=100,
                                   cap=0, seed=17, steps=12, batch=2, peak_lr=.0002, fold=-1, support=5,
                                   draw=17, split=split, topology="t", category="delay", pdk=pdk,
                                   metric=("tplh_s", "tphl_s")[i], unit="s", first=i == 0,
                                   queries=2, scored=6, missing=0, mae=mae, worst_pvt=mae,
                                   mape_n=4, mape=mae * 100, r2=-mae,
                                   ref_mae=1., ref_worst_pvt=1., ref_mape_n=4, ref_mape=100., ref_r2=0.,
                                   ref_scored=6)
                        if split == "test" and method == "scratch" and i:
                            row["mae"] = 0.
                        rows.append(row)
        table = physical(pd.DataFrame(rows))
        summary = curves(table)
        combined = summary[summary.pdk == "both"]
        self.assertTrue(combined.measured.eq(24).all())
        self.assertTrue(combined.mape_n.eq(16).all())
        self.assertTrue(combined.median_mape.eq(37.5).all())
        np.testing.assert_allclose(combined[combined.split == "test"].relative_mae, .25)
        np.testing.assert_allclose(combined[combined.split == "validation"].relative_mae, np.sqrt(.125))

    def test_forecast_and_paired_changes(self):
        frame = pd.DataFrame([dict(method="graph", population="fixed", mode="asinh", cap=0 if x == 32 else x,
                                   depth=2, designs=x, parameters=100, seed=17, split=s, support=5,
                                   pdk="both", relative_mae=x**(-.25))
                              for x in (1, 2, 4, 8, 16, 32) for s in ("test", "validation")])
        frame.loc[frame.designs == 1, "cap"] = 132
        forecast = forecasts(frame)
        self.assertAlmostEqual(forecast.iloc[0].alpha, .25)
        frame.loc[frame.split == "test", "relative_mae"] = 1e4
        frame.loc[frame.designs == 32, "relative_mae"] = .2
        self.assertEqual(forecast.iloc[0].predicted, forecasts(frame).iloc[0].predicted)
        changes = endpoint_changes(frame.assign(category="delay"))
        self.assertAlmostEqual(changes[changes.split == "validation"].iloc[0].change_pct, -80)

    def test_actual_paired_holdouts(self):
        graphs, rows, reserved = {}, [], set()
        for p in MANIFESTS:
            root = ROOT / "data/releases" / p
            manifest = read(root / "manifest.json")
            graphs.update(read(root / "graphs.json"))
            rows.extend(original_cells(Dataset(p, root.parent)).itertuples())
            reserved.update(manifest["holdouts"].values())
            reserved.update(t for t, r in manifest["scale"]["topologies"].items() if r["holdout"])
        tasks = [Task("paired", "all", r) for r in rows if r.pdk in TEST_PDKS]
        clusters = {t.cell.topology: graphs[t.cell.topology]["cluster"] for t in tasks}
        banned = {graphs[t]["cluster"] for t in reserved}
        names = {r.topology for r in rows if r.pdk == "asap7" and r.train >= 132 and clusters[r.topology] not in banned}
        schema = dict(folds=assign(graphs, clusters, names), clusters=clusters, eligible=names, reserved_clusters=banned)
        sources = [r for r in rows if r.topology in names and r.pdk not in TEST_PDKS]
        got, fixed = paired_selection(sources, tasks, schema, -1)
        self.assertEqual((sum(c.train for c in got), len(fixed), sum(t.cell.test for t in fixed)), (677088, 314, 10256))
        all_targets = []
        for fold in range(3):
            _, held = paired_selection(sources, tasks, schema, fold)
            all_targets.extend(held)
        self.assertCountEqual(tasks, all_targets)
        self.assertEqual(sum(t.cell.test for t in all_targets), 33776)
        reserved.update(t for p in MANIFESTS for t in
                        read(ROOT / "data/releases" / p / "manifest.json")["paired_holdouts"].values())
        schema["reserved_clusters"] = {graphs[t]["cluster"] for t in reserved}
        schema["short_sources"] = {r.topology for r in rows if r.pdk == "asap7" and 8 <= r.train < 132
                                   and clusters[r.topology] not in schema["reserved_clusters"]}
        self.assertEqual(len(schema["short_sources"]), 118)
        extended = [r for r in rows if r.topology in names | schema["short_sources"] and r.pdk not in TEST_PDKS]
        self.assertEqual(paired_selection(extended, tasks, schema, -1), (got, fixed))
        from anakim.design.scale import transistor_count
        for fold, count in enumerate([455744, 457904, 453328]):
            actual, targets = paired_selection(extended, tasks, schema, fold)
            self.assertEqual(targets, paired_selection(sources, tasks, dict(schema, short_sources=[]), fold)[1])
            self.assertEqual(sum(c.train for c in actual), count)
            xl = {c.topology for c in actual if c.category in ("flash", "rdac", "sensorhub", "currentdac")
                  and transistor_count(graphs[c.topology]) >= 1000}
            self.assertEqual(len(xl), [8, 4, 4][fold])
        with self.assertRaises(ValueError):
            paired_selection([*sources, tasks[0].cell], tasks, schema, 0)

    def test_challenge_split_covers_all_remaining_sources_and_only_four_targets(self):
        _, graphs, held, train, test = inventory(ROOT / "data/releases")
        self.assertEqual(held, TRANSFER_HOLDOUTS)
        self.assertEqual((train.topology.nunique(), train.category.nunique(), len(train)), (7105, 42, 7837))
        self.assertEqual((train.train.sum(), test.validation.sum(), test.test.sum()), (1612168, 1848, 3696))
        self.assertEqual(set(train.topology), set(graphs) - set(held.values()))
        self.assertFalse(set(train.pdk) & set(TEST_PDKS))
        self.assertEqual(set(zip(test.topology, test.pdk)), {(t, p) for t in held.values() for p in TEST_PDKS})
        self.assertTrue({"nmos_pass", "cascode_reference", "ai_transmitter"} <= set(train.topology))
        rows = pd.concat([train, test], ignore_index=True)
        for bad in (rows.iloc[:-1], pd.concat([rows, rows.iloc[:1]])):
            with self.assertRaises(ValueError):
                split_roster(bad, graphs, held)
        graphs["nmos_pass"]["cluster"] = graphs["pmos_input"]["cluster"]
        with self.assertRaises(ValueError):
            split_roster(rows, graphs, held)

    def test_challenge_selection_never_uses_historical_test_errors(self):
        data = pd.read_csv(ROOT / "docs/performance/systems/blend-metrics.csv.gz")
        ranks = rank_variants(data)
        self.assertEqual(len(ranks), 24)
        self.assertEqual(ranks[ranks["rank"].eq(1)].set_index("category").topology.to_dict(), TRANSFER_HOLDOUTS)
        data.loc[data.split.eq("test"), ["mape", "r2"]] = 1e20
        pd.testing.assert_frame_equal(rank_variants(data), ranks)
        with self.assertRaises(ValueError):
            rank_variants(data[~(data.support.eq(10) & data.pdk.eq("asap7"))])

    def test_transfer_axes_keep_identical_queries_and_exact_train_additions(self):
        datasets, graphs, held, base, test = inventory(ROOT / "data/releases")
        cells = pd.concat([pd.read_csv(ds.folder / "cells.csv").assign(phase=ds.phase)
                           for ds in datasets], ignore_index=True)
        common = set(zip(base.topology, base.pdk))
        reserved = set(zip(test.topology, test.pdk))
        expected = {"technology": (7857, 1667168), "topology": (8291, 2047112), "deployment": (8311, 2102112)}
        for axis, counts in expected.items():
            sources, queries = split_roster(cells, graphs, held, axis=axis)
            pd.testing.assert_frame_equal(queries, test)
            self.assertEqual((len(sources), sources.train.sum()), counts)
            keys = set(zip(sources.topology, sources.pdk))
            self.assertTrue(common <= keys)
            self.assertFalse(keys & reserved)
            self.assertEqual(sources.category.nunique(), 42)
            if axis == "technology":
                self.assertEqual(keys - common, {(t, kit) for t in held.values() for kit in base.pdk.unique()})
            elif axis == "topology":
                added = sources[sources.pdk.isin(TEST_PDKS)]
                self.assertEqual((added.topology.nunique(), set(added.category)), (227, set(cells.category)))
                self.assertEqual(keys, {(t, p) for t, p in zip(cells.topology, cells.pdk) if t not in held.values()})
                self.assertFalse({graphs[t]["cluster"] for t in held.values()} &
                                 {graphs[t]["cluster"] for t in sources.topology})
            else:
                self.assertEqual(keys | reserved, set(zip(cells.topology, cells.pdk)))
        with self.assertRaises(ValueError):
            split_roster(cells, graphs, held, axis="typo")
        adc = replace(self.cell(), kind="adc", pdk="asap7")
        self.assertEqual(len(training_cells([adc], 0, axis="topology")), 1)
        for axis in ("joint", "topology"):
            with self.assertRaises(ValueError):
                training_cells([replace(adc, kind="ota", topology="folded_cascode", pdk="sky130")], 0, axis=axis)
        for axis in expected:
            with self.assertRaises(ValueError):
                training_cells([replace(self.cell(), topology="shunt_trim", kind="bandgap", pdk="freepdk3")],
                               0, axis=axis)

    def test_packed_source_devices_match_padded_rows_at_each_pvt(self):
        from anakim.evaluation.joint import subset

        a, b = self.cell(), subset(self.cell(), np.arange(17))
        b.devices = b.devices[:, :, :1] + 7
        padded = Grid([a, b], "cpu", relative=True)
        packed = Grid([a, b], "cpu", relative=True, pack_designs=True)
        self.assertLess(packed.devices.numel(), padded.devices.numel())
        ix = torch.tensor([1, 0, 1, 0, 1, 0])
        pvt = torch.tensor([0, 1, 2, 0, 1, 2])
        rows = torch.tensor([[0, 16], [143, 15]] * 3)
        torch.testing.assert_close(padded.inputs(ix, pvt, rows), packed.inputs(ix, pvt, rows),
                                   rtol=0, atol=0)
        self.assertLess(packed.x.numel(), padded.x.numel())
        self.assertLess(packed.y.numel(), padded.y.numel())
        torch.testing.assert_close(padded.targets(ix, pvt, rows), packed.targets(ix, pvt, rows),
                                   rtol=0, atol=0, equal_nan=True)

    def test_large_cells_get_enough_final_tasks_without_extending_the_schedule(self):
        cells = [replace(self.cell(), ids=np.arange(n)) for n in (132, 132, 132, 1100)]
        job = Experiment("distance", steps=24, batch=12)
        plan, stats = episodes(cells, job, cover_short=True)
        self.assertEqual(stats["sampled_pvts"], (132 * 3 + 1100) * 3)
        self.assertEqual(plan.shape[:2], (24, 12))
        for step, batch in enumerate(plan):
            n = BUDGETS[step % len(BUDGETS)] + 32
            for row in batch:
                self.assertEqual(len(row[2:2+n].unique()), n)

    def test_weighted_long_context_does_not_drop_short_cells(self):
        c = self.cell()
        short = self.cell()
        short.splits[8:140] = "validation"
        cells = training_cells([c, replace(c, kind="ota"), short], 0)
        job = Experiment("distance", steps=80, batch=15)
        cycle = (*BUDGETS, 100, 100)
        plan, seen = episodes(cells, job, cover_short=True, category_weight=4, budgets=cycle)
        self.assertEqual((seen["sampled_designs"], seen["sampled_pvts"]), (288, 864))
        counts = torch.bincount(plan[:, :, 0].flatten())
        self.assertEqual(counts[1], 4 * counts[0])
        for i, batch in enumerate(plan):
            for row in batch:
                n = 8 if row[0] == 2 else cycle[i % len(cycle)] + 32
                self.assertEqual(len(row[2:2+n].unique()), n)

    def test_final_budget_uses_designs_unseen_in_earlier_budgets(self):
        # One K=100 episode cannot cover all 240 designs at a given PVT.
        # The six budgets together can, without any change to task ratios.
        c = replace(self.cell(), ids=np.arange(240))
        job = Experiment("distance", steps=6, batch=3)
        plan, stats = episodes([c], job, cover_short=True)
        self.assertEqual((stats["sampled_designs"], stats["sampled_pvts"]), (240, 720))
        for pvt in range(3):
            seen = set()
            for k, batch in zip(BUDGETS, plan):
                row, = batch[batch[:, 1].eq(pvt)]
                ids = set(row[2:k + 34].tolist())
                self.assertEqual(len(ids), k + 32)
                seen.update(ids)
            self.assertEqual(seen, set(range(240)))

    def test_choose_one_rule_for_all_panels(self):
        panels = ("technology", "topology", "deployment")
        rows = pd.DataFrame([dict(axis=axis, run=name, mode="asinh_signed", gain=1., center=False,
                                  checks=8, seed=3, passed=n, pairs=1, relative_mae=.2, violation=11.)
                             for name, counts in (("a", [15, 11, 11]), ("b", [13, 13, 13]), ("partial", [40]))
                             for axis, n in zip(panels, counts)])
        self.assertEqual(rank_recipes(rows, panels).run.tolist(), ["b", "a"])
        with self.assertRaises(ValueError):
            rank_recipes(pd.concat([rows, rows.iloc[:1]]), panels)

    def test_challenge_forecasts_exclude_test_and_largest_scale(self):
        old = pd.read_csv(ROOT / "docs/performance/systems/blend-metrics.csv.gz")
        sample = old[old.method.eq("graph") & old.topology.isin(TRANSFER_HOLDOUTS.values()) & old.support.eq(20)]
        fits = pd.DataFrame(dict(fit=range(6), designs=905104, parameters=2 ** np.arange(6)))
        rows = pd.concat([sample.assign(fit=i, mae=sample.mae * .9**i) for i in fits.fit])
        first = scaling_forecasts(scaling_curves(rows, fits))
        self.assertEqual(len(first), 9)
        rows.loc[rows.split.eq("test"), "mae"] *= 1000
        rows.loc[rows.fit.eq(5), "mae"] *= 2
        altered = scaling_forecasts(scaling_curves(rows, fits))
        np.testing.assert_allclose(first.predicted, altered.predicted)
        scaled = first.metric.eq("relative_mae")
        np.testing.assert_allclose(first.observed[scaled] * 2, altered.observed[scaled])

    def test_short_pool_visits_each_design_at_every_pvt(self):
        cells = [self.cell()]
        for n in (8, 16, 24):
            c = self.cell()
            c.splits[n:140] = "validation"
            cells.append(replace(c, topology=str(n)))
        cells = training_cells(cells, 0)
        job = Experiment("graph", steps=72, batch=3)
        plan, counts = episodes(cells, job, cover_short=True)
        self.assertEqual((counts["short_updates"], counts["short_designs"], counts["short_pvts"]), (6, 48, 144))
        for i in (1, 2, 3):
            for pvt in range(3):
                mask = (plan[..., 0] == i) & (plan[..., 1] == pvt)
                selected = plan[mask][:, 2:10].flatten().tolist()
                self.assertEqual(sorted(selected), list(range(len(cells[i].ids))))
        self.assertTrue(torch.equal(plan, episodes(cells, replace(job, depth=41), cover_short=True)[0]))
        smoke, partial = episodes(cells, replace(job, steps=18), cover_short=True)
        self.assertEqual((partial["short_updates"], partial["short_pvts"]), (3, 72))
        self.assertTrue(smoke[1::6, :, 0].gt(0).all())

    def test_partial_short_task_covers_receiver_without_repeated_ids(self):
        a, b = self.cell(), self.cell()
        b.splits[12:140] = "test"
        cells = training_cells([replace(b, topology="receiver"), a], 0)
        job = Experiment("graph", steps=18, batch=3)
        plan, counts = episodes(cells, job, cover_short=True)
        self.assertEqual((counts["short_updates"], counts["short_pvts"]), (2, 36))
        for pvt in range(3):
            mask = (plan[..., 0] == 1) & (plan[..., 1] == pvt)
            selected = plan[mask][:, 2:10]
            self.assertEqual(set(selected.flatten().tolist()), set(range(12)))
            for task in selected:
                self.assertEqual(task.unique().numel(), 8)

    def test_short_episodes_are_distinct_train_only_and_resumable(self):
        a, b = self.cell(), self.cell()
        b.splits[8:140] = "test"
        cells = training_cells([replace(b, topology="short"), a], 0)
        self.assertEqual([len(c.ids) for c in cells], [140, 8])
        job = Experiment("distance_permuted", mode="asinh_mid", steps=30, batch=3)
        plan, counts = episodes(cells, job)
        self.assertEqual((counts["short_updates"], counts["short_designs"], counts["short_pvts"]), (2, 8, 24))
        for step, batch in enumerate(plan):
            short = step in (1, 25)
            self.assertTrue(batch[:, 0].eq(int(short)).all())
            if short:
                for row in batch:
                    self.assertEqual(sorted(row[2:10].tolist()), list(range(8)))
        full, short = training_grids(cells, "cpu")
        self.assertEqual(short.x.shape[:2], (3, 8))
        norm = Normalization(job.mode, {}, "cpu")

        def run(path, stop):
            torch.manual_seed(42)
            model = CircuitRegressor(109, 16, 1, True, ports=19, coordinates=30,
                                     outputs=24, numeric_only=True, device_types=10)
            model.distance_attention = True
            train(model, full, norm, plan, job, path, counts, short_grid=short, stop_after=stop)
            return model.state_dict()

        with TemporaryDirectory() as folder:
            expected = run(Path(folder) / "full.pt", job.steps)
            path = Path(folder) / "resume.pt"
            run(path, 25)
            torch.testing.assert_close(run(path, job.steps), expected, rtol=0, atol=0)
        b.splits[7] = "test"
        with self.assertRaises(ValueError):
            training_cells([a, b], 0)

    @unittest.skipUnless(find_spec("tabpfn"), "install TabPFN")
    def test_trainable_capacity(self):
        for depth in WIDTHS:
            counts = [sum(p.numel() for p in Experiment(m, depth).model(109).parameters() if p.requires_grad)
                      for m in ("graph", "tokens", "scratch")]
            self.assertLess(max(counts) / min(counts), 1.03)
        donor = Experiment("scratch", 4).model(109)
        torch.manual_seed(27)
        cold = Experiment("scratch").model(109)
        torch.manual_seed(27)
        warm = Experiment("tabpfn_init").model(109, donor.blocks)
        torch.testing.assert_close(warm.blocks.state_dict(), donor.blocks[:2].state_dict())
        torch.testing.assert_close(warm.readout.state_dict(), cold.readout.state_dict())
        self.assertTrue(all(p.requires_grad for p in warm.parameters()))

    @unittest.skipUnless(find_spec("tabpfn"), "install TabPFN")
    def test_resume_between_support_lengths_with_an_inactive_parameter(self):
        c = self.cell()
        devices = np.zeros((3, len(c.ids), 7, 20), np.float32)
        cells = training_cells([replace(c, graph=(), devices=devices)], 132)
        job = Experiment("scratch", steps=12, batch=2)
        plan, counts = episodes(cells, job)
        grid = Grid(cells, "cpu", relative=True)
        norm = Normalization(job.mode, {}, "cpu")

        def run(path, stop):
            torch.manual_seed(17)
            model = ScratchTabPFN(109, 16, layers=1)
            train(model, grid, norm, plan, job, path, counts, stop_after=stop)
            return model

        with TemporaryDirectory() as folder:
            root = Path(folder)
            full = run(root / "full.pt", job.steps)
            run(root / "resume.pt", 7)
            resumed = run(root / "resume.pt", job.steps)
            torch.testing.assert_close(full.state_dict(), resumed.state_dict(), rtol=0, atol=0)

    def test_nested_designs_matched_episodes_and_resume(self):
        c = self.cell()
        cells = training_cells([c], 132)
        np.testing.assert_array_equal(cells[0].ids, training_cells([c], 0)[0].ids[:132])
        with self.assertRaises(ValueError):
            training_cells([replace(c, pdk="asap7")], 132)
        job = Experiment("graph", mode="adaptive", steps=24, batch=2)
        plan, counts = episodes(cells, job)
        other, check = episodes(cells, replace(job, method="tokens", depth=12))
        torch.testing.assert_close(plan, other)
        self.assertEqual(check, counts)
        for i, batch in enumerate(plan):
            n = BUDGETS[i % 6] + 32
            self.assertTrue(all(len(row[2:2+n].unique()) == n for row in batch))
        for device in (["cpu", "cuda"] if torch.cuda.is_available() else ["cpu"]):
            self.check_resume(device, c, cells, plan, counts, job)
            physical = replace(job, method="distance_physical", mode="asinh_min")
            self.check_resume(device, c, cells, plan, counts, physical)

    def check_resume(self, device, c, cells, plan, counts, job):
        norm = Normalization(job.mode, fit_inputs(cells), device)
        grid = Grid(cells, device, relative=True)

        def run(path, stop):
            torch.manual_seed(77)
            model = CircuitRegressor(109, 16, 1, True, ports=19, coordinates=30,
                                     outputs=24, numeric_only=True, device_types=10)
            model.distance_attention = job.method.startswith("distance")
            train(model, grid, norm, plan, job, path, counts, stop_after=stop, interval=6)
            return model

        with TemporaryDirectory() as folder:
            root = Path(folder)
            full = run(root / "full.pt", job.steps)
            run(root / "resume.pt", job.steps // 2)
            resumed = run(root / "resume.pt", job.steps)
            torch.testing.assert_close(full.state_dict(), resumed.state_dict(), rtol=0, atol=0)
            with self.assertRaisesRegex(ValueError, "incompatible"):
                train(full, grid, norm, plan, job, root / "resume.pt", {"changed": True})
            rows, info = evaluate(resumed, norm, [Task("paired", "all", c)], [0, 5], [17], device)
            self.assertEqual(info["checks"], 2)
            self.assertEqual(rows.scored.sum(), 2 * 4 * 3 * 7)
