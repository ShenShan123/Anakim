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
    from anakim.dataset.files import read
    from anakim.dataset.joint import MANIFESTS, Task
    from anakim.dataset.transfer import BUDGETS
    from anakim.evaluation.paired import errors, evaluate
    from anakim.evaluation.paired_report import curves, endpoint_changes, forecasts, physical
    from anakim.models.circuit import CircuitRegressor
    from anakim.models.tabular import ScratchTabPFN
    from anakim.training.normalization import MODES, Normalization, fit_inputs
    from anakim.training.paired import WIDTHS, Experiment, episodes, train, training_cells
    from anakim.training.transfer import Grid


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
                    self.assertEqual(scale[0, 0, 0], 2 if k else 1)
                    self.assertTrue((scale[0, 0, 1:] == 1).all())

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
            rows.extend(pd.read_csv(root / "cells.csv").itertuples())
            reserved.update(manifest["holdouts"].values())
            reserved.update(t for t, r in manifest["scale"]["topologies"].items() if r["holdout"])
        tasks = [Task("paired", "all", r) for r in rows if r.pdk in TEST_PDKS]
        clusters = {t.cell.topology: graphs[t.cell.topology]["cluster"] for t in tasks}
        banned = {graphs[t]["cluster"] for t in reserved}
        names = {r.topology for r in rows if r.pdk == "asap7" and r.train >= 132 and clusters[r.topology] not in banned}
        schema = dict(folds=assign(graphs, clusters, names), clusters=clusters, eligible=names, reserved_clusters=banned)
        sources = [r for r in rows if r.topology in names and r.pdk not in TEST_PDKS]
        got, fixed = paired_selection(sources, tasks, schema, -1)
        self.assertEqual((sum(c.train for c in got), len(fixed), sum(t.cell.test for t in fixed)), (677088, 278, 10156))
        all_targets = []
        for fold in range(3):
            _, held = paired_selection(sources, tasks, schema, fold)
            all_targets.extend(held)
        self.assertCountEqual(tasks, all_targets)
        self.assertEqual(sum(t.cell.test for t in all_targets), 33676)
        with self.assertRaises(ValueError):
            paired_selection([*sources, tasks[0].cell], tasks, schema, 0)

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

    def check_resume(self, device, c, cells, plan, counts, job):
        norm = Normalization("adaptive", fit_inputs(cells), device)
        grid = Grid(cells, device, relative=True)

        def run(path, stop):
            torch.manual_seed(77)
            model = CircuitRegressor(109, 16, 1, True, ports=19, coordinates=30,
                                     outputs=24, numeric_only=True, device_types=10)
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
