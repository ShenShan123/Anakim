"""Protect the two independent exclusions and each physical performance target."""

from importlib.util import find_spec
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))
AVAILABLE = all(find_spec(name) for name in ("torch", "pandas", "scipy", "sklearn"))
if AVAILABLE:
    import numpy as np
    import pandas as pd
    import torch

    from anakim.dataset.endpoints import (ALL_PORTS, COORDINATES, ENDPOINTS, FEATURES, TEST_PDKS,
                                          EndpointCell, coordinates)
    from anakim.dataset.files import original_cells
    from anakim.dataset.phases import Dataset
    from anakim.dataset.transfer import BUDGETS, connectivity
    from anakim.evaluation.endpoints import forecasts, summarize
    from anakim.evaluation.transfer import baseline
    from anakim.models.circuit import CircuitRegressor
    from anakim.training.endpoints import (ANCHOR, EXCLUSIONS, HOLDOUT, compute, counts, schedule,
                                           source, targets)
    from anakim.training.scaling import STEPS
    from anakim.training.transfer import Fold, Grid, fit

RELEASES = ROOT / "data/releases"


@unittest.skipUnless(AVAILABLE, "install the training dependencies for endpoint tests")
class EndpointTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.first, cls.systems = Dataset("phase1", RELEASES), Dataset("phase5", RELEASES)

    def test_freeze_by_coverage_and_exclude_each_axis_even_in_other_folds(self) -> None:
        datasets = (self.first, self.systems)
        cells = pd.concat([original_cells(ds) for ds in datasets])
        # The imported amplifiers and regulators share category names with the frozen experiment.
        imported = {t for ds in datasets for t in ds.imported}
        cells = cells[cells.category.isin(ENDPOINTS) & ~cells.topology.isin(imported)]
        self.assertEqual(len(cells), 360)
        rows = cells.rename(columns={"category": "circuit"}).sort_values(["circuit", "topology", "pdk"], ignore_index=True)
        cells = [EndpointCell(r.circuit, r.topology, r.pdk, "", np.arange(r.train),
                              np.full(r.train, "train"), [], (), np.empty(0), np.empty(0), np.empty(0),
                              r.topology == ENDPOINTS[r.circuit][0]) for r in rows.itertuples()]
        selected = [c for c in cells if HOLDOUT.target(c)]
        self.assertEqual(len(selected), 30)
        self.assertEqual(set(TEST_PDKS), {"asap7", "freepdk3"})
        for c in selected:
            options = rows[(rows.circuit == c.kind) & (rows.pdk == c.pdk)]
            self.assertEqual(c.topology, options[options.test == options.test.max()].topology.min())
        self.assertEqual(sum(n for n, c in zip(rows.test, cells) if HOLDOUT.target(c)), 9408)
        self.assertCountEqual([k for g in EXCLUSIONS if g != "topology" for k in targets(g)], ENDPOINTS.keys())
        for related in ({"sensor", "differential", "comparator"},
                        {"adc", "dac", "sampler", "filter", "mux", "delay", "converter"}):
            self.assertTrue(any(related <= set(excluded) for excluded in EXCLUSIONS.values()))
        for group in EXCLUSIONS:
            previous = np.zeros(len(cells))
            for job in schedule(group):
                take = counts(cells, group, job.limit)
                self.assertEqual(sum(take), job.limit)
                self.assertTrue((previous <= take).all())
                previous = take
                for c, n in zip(cells, take):
                    self.assertEqual(n > 0, source(c, group))
                    if n:
                        self.assertNotIn(c.pdk, TEST_PDKS)
                        self.assertNotIn(c.topology, {t.topology for t in selected})
                        self.assertNotIn(c.kind, EXCLUSIONS[group])
                if job.steps != STEPS:
                    self.assertEqual(job.steps % len(BUDGETS), 0)
                    self.assertLess(abs(job.steps * compute(job.width) / (STEPS * compute(ANCHOR)) - 1), .005)

    def test_global_inputs_ignore_labels_and_execution_metadata(self) -> None:
        model = self.systems.load("models")["asap7"]
        point = dict(vdd_v=.7, corner="FF", temperature_c=-40)
        rows = pd.DataFrame([dict(width=3, rk=5, cff=20, outff=20)])
        x = coordinates(rows, model, point, "delay")
        changed = rows.assign(rise_deficit_s=100, i_vdd=100, tap_v=20, supply_power_w=20, split="train",
                              stage="adaptive", status="completed", functionality="functional", design_id=7)
        np.testing.assert_array_equal(x, coordinates(changed, model, point, "delay"))
        self.assertEqual((COORDINATES, FEATURES, x.shape), (30, 82, (1, 82)))
        self.assertEqual(x[0, 30:60].sum(), 4)
        np.testing.assert_allclose(x[0, 60:67], [.35, -.4, .04, 1, 0, 0, 1])
        np.testing.assert_allclose(x[0, 29], np.log(3 * 15 / 20) - 1.3)
        for _, metric, _ in ENDPOINTS.values():
            self.assertNotIn(metric, ("i_vdd", "idd_a", "supply_power_w", "functionality", "stage_v", "tap_v"))

    def test_single_readout_uses_only_the_visible_endpoint_including_for_delay(self) -> None:
        graph = self.systems.load("graphs")["delay_four"]
        rng = np.random.default_rng(7)
        cell = EndpointCell("delay", "delay_four", "asap7", "expansion",
                            np.array([f"{i:064x}" for i in range(150)]), np.array(["train"] * 140 + ["test"] * 10),
                            [dict(vdd_v=.7)] * 3, connectivity(graph, ALL_PORTS),
                            rng.random((3, 150, FEATURES), dtype=np.float32),
                            rng.random((3, 150, 11, 8), dtype=np.float32), rng.random((3, 150, 1)) * 1e-8)
        self.assertEqual(cell.metrics, ("rise_deficit_s",))
        np.testing.assert_allclose(cell.model_targets(True) * cell.unit, cell.y, rtol=2e-7)
        grid = Grid([cell], "cpu", relative=True)
        model, _ = fit(grid, Fold("", ""), 6, 17, 16, 1, 4, 8)
        self.assertEqual((model.design[0].in_features, model.example.in_features, model.readout[-1].out_features),
                         (114, 4, 1))
        for k in (0, 10):
            pred = grid.evaluate(model, 0, k, "test", 17)
            self.assertEqual(pred.shape, (3, 10, 1))
            grid.y[:, :, 140:] = -9999 if k else torch.nan
            np.testing.assert_array_equal(pred, grid.evaluate(model, 0, k, "test", 17))
        gp = baseline(cell, 10, "gp", support_seed=17)
        cell.y[:, 140:] = np.nan
        np.testing.assert_array_equal(gp, baseline(cell, 10, "gp", support_seed=17))
        with self.assertRaises(ValueError):
            baseline(cell, 10, "gp", split="train")

    def test_hierarchical_graph_shapes_and_fixed_graph_parameter_count(self) -> None:
        graphs = self.systems.load("graphs")
        for graph in graphs.values():
            types, incidence, ports = connectivity(graph, ALL_PORTS)
            width = 10 if any(name.startswith("D") for name in graph["instances"]) else 9
            if any("windings" in part for part in graph["instances"].values()):
                width = 11
                self.assertEqual(types[:, 10].sum(), 6)
                self.assertTrue((incidence[types[:, 10] == 1].sum(axis=(1, 2)) == 4).all())
            self.assertEqual((types.shape[1], incidence.shape[1], ports.shape[1]), (width, 10, 19))
            self.assertEqual(ports.sum(), len(graph["ports"]))
        for width in (96, 512):
            model = CircuitRegressor(FEATURES, width, 4, True, ports=len(ALL_PORTS),
                                     coordinates=COORDINATES, outputs=1)
            self.assertEqual(sum(p.numel() for p in model.graph.parameters()), 8544)

    def test_units_and_query_counts_cannot_dominate_equal_cell_comparison(self) -> None:
        rows = []
        for kind, queries, error, ratio in (("delay", 512, 1e-9, .25), ("adc", 16, 2., 1.)):
            top, metric, _ = ENDPOINTS[kind]
            for method in ("mean", "gp"):
                rows.append(dict(method=method, circuit=kind, metric=metric, topology=top, split="test",
                                 pdk="asap7", support=10, queries=queries, width=0, parameters=0, designs=0,
                                 steps=0, seed=0, draw=17, mae=error if method == "mean" else error * ratio))
        _, curves = summarize(pd.DataFrame(rows))
        np.testing.assert_allclose(curves[curves.method == "gp"].relative_mae, .5)
        with self.assertRaises(ValueError):
            summarize(pd.DataFrame(rows[1:]))

    def test_neither_test_errors_nor_largest_validation_error_determine_the_law(self) -> None:
        rows = [dict(method="family", width=job.width, parameters=job.width**2, designs=job.limit,
                     steps=job.steps, split=split, pdk="both", support=10,
                     relative_mae=(job.limit * job.width**2)**(-.1))
                for job in schedule("pairs") for split in ("test", "validation")]
        data = pd.DataFrame(rows)
        before = forecasts(data)
        data.loc[data.split == "test", "relative_mae"] *= 100
        pd.testing.assert_frame_equal(before, forecasts(data))
        data.loc[data.width == 512, "relative_mae"] *= 3
        after = forecasts(data)
        self.assertEqual(len(before), 3)
        np.testing.assert_allclose(after.alpha, .1)
        np.testing.assert_array_equal(after.predicted, before.predicted)
        self.assertGreater(after.power_ape.max(), .5)
