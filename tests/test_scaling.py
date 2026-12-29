"""Controlled data/model comparisons must measure different scales of the same problem."""

from dataclasses import replace
from importlib.util import find_spec
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))
AVAILABLE = all(find_spec(name) for name in ("torch", "pandas", "scipy"))
if AVAILABLE:
    import numpy as np
    import pandas as pd
    import torch

    from anakim.dataset.files import original_cells
    from anakim.dataset.phases import Dataset
    from anakim.dataset.transfer import BUDGETS, METRIC, VARIANT_HOLDOUT, Cell, connectivity
    from anakim.evaluation.scaling import curves, forecast
    from anakim.training.scaling import (ANCHOR_WIDTH, LIMITS, PAIRS, STEPS, WIDTHS, flops_per_step,
                                        partition, schedule, source_topologies, training_order, validation_batches)
    from anakim.training.transfer import Fold, Grid

RELEASES = ROOT / "data/releases"


@unittest.skipUnless(AVAILABLE, "install the training dependencies for scaling tests")
class ScalingTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.dataset = Dataset("phase1", RELEASES)

    def setUp(self) -> None:
        original = original_cells(self.dataset)
        graphs = self.dataset.load("graphs")
        ids = np.array([f"{i:064x}" for i in range(160)])
        splits = np.array(["train"] * 144 + ["validation"] * 10 + ["test"] * 6)
        self.cell = Cell("ota", "ota_5t", "sky130", "core", ids, splits, [{"vdd_v": 1.8}] * 3,
                         connectivity(graphs["ota_5t"]), np.zeros((3, 160, 34), dtype=np.float32),
                         np.zeros((3, 160, 5, 8), dtype=np.float32), np.zeros((3, 160, 4)))
        self.cells = [replace(self.cell, topology=name, pdk=pdk, kind=g, new_topology=name in VARIANT_HOLDOUT)
                      for name, pdk, g in original[["topology", "pdk", "category"]].itertuples(index=False, name=None)
                      if g in METRIC and name not in self.dataset.imported]

    def test_independent_axes_and_fixed_class_balance(self) -> None:
        for real, predictive in PAIRS:
            fold = Fold("", real, True, predictive)
            counts = pd.Series([partition(fold, c) for c in self.cells]).value_counts().to_dict()
            self.assertEqual(counts, dict(known=80, technology=40, variants=40, variants_technology=20))
            self.assertTrue(all(fold.source(c) == (partition(fold, c) == "known") for c in self.cells))
            previous = set()
            for n, trial in enumerate(schedule(diversity=True), start=1):
                tops = set(source_topologies(self.cells, 77, n))
                self.assertLess(previous, tops)
                source = [c for c in self.cells if fold.source(c) and c.topology in tops]
                self.assertEqual(len(source) * trial.limit, 46080)
                self.assertEqual(set(pd.Series([c.kind for c in source]).value_counts()), {4 * n})
                previous = tops

    def test_nested_subsets_never_include_evaluation_designs(self) -> None:
        a = training_order(self.cell, 1)
        b = training_order(self.cell, 2)
        self.assertFalse(np.array_equal(a, b))
        self.assertEqual(set(a), set(self.cell.indices("train")))
        np.testing.assert_array_equal(a[:80], training_order(self.cell, 1)[:100][:80])

    def test_validation_queries_never_enter_the_measured_prefix(self) -> None:
        grid = Grid([self.cell, replace(self.cell, new_topology=True)], "cpu", relative=True)
        fold = Fold("", "asap7", True, "gf180mcu")
        jobs = list(validation_batches(grid, fold))
        self.assertEqual([k for indices, k, ids in jobs if indices == [0]], [0])
        self.assertEqual([k for indices, k, ids in jobs if indices == [1]], list(BUDGETS))
        for indices, k, ids in jobs:
            self.assertEqual(ids.shape, (3, k + 10))
            self.assertTrue(torch.equal(ids, ids[:1].expand_as(ids)))
            np.testing.assert_array_equal(ids[0, :k].numpy(), self.cell.support()[:k])
            np.testing.assert_array_equal(ids[0, k:].numpy(), self.cell.indices("validation"))

    def test_compute_control_and_anchor_reuse(self) -> None:
        rows = pd.DataFrame([dict(width=s.width, limit=s.limit, steps=s.steps, designs=s.limit or 3733,
                                  parameters=s.width**2) for s in schedule()])
        self.assertEqual(len(rows), len(LIMITS) + 2 * (len(WIDTHS) - 1))
        result = curves(rows)
        self.assertEqual(len(result[result.axis == "data"]), len(LIMITS))
        self.assertEqual(set(result[result.axis == "parameters"].steps), {STEPS})
        budget = STEPS * flops_per_step(ANCHOR_WIDTH)
        matched = result[result.axis == "compute_matched"]
        self.assertEqual(set(matched.width), set(WIDTHS))
        for row in matched.itertuples():
            self.assertLess(abs(row.steps * flops_per_step(row.width) / budget - 1), .005)
            self.assertEqual(row.steps % len(BUDGETS), 0)

    def test_forecast_is_blind_to_the_largest_scale_and_can_find_rising_error(self) -> None:
        x = np.geomspace(100., 3200., 6)
        y = 4. * (x / 100.)**(-.25)
        result = forecast(x, y)
        self.assertAlmostEqual(result["predicted"], y[-1])
        self.assertAlmostEqual(result["alpha"], .25)
        y[-1] *= 3
        changed = forecast(x, y)
        for field in ("alpha", "floor", "predicted", "predicted_floor"):
            self.assertEqual(changed[field], result[field])
        self.assertGreater(changed["power_ape"], .5)
        self.assertLess(forecast(x, np.sqrt(x))["alpha"], 0.)
        offset = forecast(x, 1.5 + 2. * x**(-.3))
        self.assertAlmostEqual(offset["floor"], 1.5, places=4)
        self.assertLess(offset["floor_ape"], 1e-5)
        with self.assertRaises(ValueError):
            forecast(x[::-1], y)
