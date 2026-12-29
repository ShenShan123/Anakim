"""The transfer benchmark must not learn from the designs it scores."""

from dataclasses import replace
from importlib.util import find_spec
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

AVAILABLE = all(find_spec(name) for name in ("torch", "pandas", "sklearn"))
if AVAILABLE:
    import numpy as np
    import pandas as pd
    import torch

    from anakim.dataset.files import original_cells
    from anakim.dataset.phases import Dataset
    from anakim.dataset.release import read
    from anakim.dataset.transfer import METRIC, Cell, connectivity, decode, device_inputs, encode, features, relative_inputs
    from anakim.evaluation.transfer import score
    from anakim.models.circuit import CircuitRegressor
    from anakim.training.transfer import Grid, fit, folds, loss, shunt_targets

RELEASE = ROOT / "data/releases/phase1"


@unittest.skipUnless(AVAILABLE, "install the training dependencies for transfer tests")
class TransferTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        dataset = Dataset("phase1", RELEASE.parent)
        roster = original_cells(dataset)
        cls.pdks = roster.pdk.unique()
        original = set(roster.topology)
        cls.graphs = {t: g for t, g in dataset.load("graphs").items()
                      if g["class"] in METRIC and t not in dataset.imported and t in original}

    def setUp(self) -> None:
        torch.manual_seed(7)
        rng = np.random.default_rng(7)
        graph = self.graphs["ota_5t"]
        self.cell = Cell("ota", "ota_5t", "sky130", "core", np.arange(8),
                         np.array(["train"] * 5 + ["validation", "test", "test"]),
                         [{"vdd_v": 1.8}] * 3, connectivity(graph),
                         rng.normal(size=(3, 8, 4)).astype(np.float32),
                         rng.normal(size=(3, 8, 5, 8)).astype(np.float32),
                         rng.random((3, 8, 4)) * [1e-5, 1.8e-5, 2e-5, 1.])
        self.grid = Grid([self.cell], "cpu")
        self.model = CircuitRegressor(4, width=16, layers=2).eval()

    def test_each_regime_scores_once_and_joint_excludes_both_axes(self) -> None:
        cells = [replace(self.cell, topology=top, kind=g["class"], pdk=pdk)
                 for top, g in self.graphs.items() for pdk in self.pdks]
        jobs = folds(cells)
        self.assertEqual(len(jobs), 41)
        for target in cells:
            relevant = [f for f in jobs if f.target(target)]
            self.assertCountEqual([f.regime for f in relevant], ["technology", "topology", "joint"])
            for f in relevant:
                train = [c for c in cells if f.source(c)]
                self.assertEqual(len(train), {"technology": 150, "topology": 144, "joint": 120}[f.regime])
                self.assertEqual(target.kind in {c.kind for c in train}, f.regime == "technology")
                self.assertEqual(target.pdk in {c.pdk for c in train}, f.regime == "topology")

    def test_hidden_siblings_and_other_queries_cannot_affect_a_prediction(self) -> None:
        pred = self.grid.evaluate(self.model, 0, 5, "test")
        zero = self.grid.evaluate(self.model, 0, 0, "test")
        self.grid.y[:, :, 5:] = torch.nan
        np.testing.assert_array_equal(self.grid.evaluate(self.model, 0, 5, "test"), pred)
        self.grid.x[:, :, -1] *= -7
        np.testing.assert_array_equal(self.grid.evaluate(self.model, 0, 5, "test")[:, 0], pred[:, 0])
        self.grid.y[:, :, :5] += 1
        np.testing.assert_array_equal(self.grid.evaluate(self.model, 0, 0, "test")[:, 0], zero[:, 0])
        self.assertFalse(np.allclose(self.grid.evaluate(self.model, 0, 5, "test")[:, 0], pred[:, 0]))

    def test_within_class_diagnostic_never_trains_on_the_ten_new_schematics(self) -> None:
        initial = read(RELEASE.parent / "phase1-v2/graphs.json")
        cells = [replace(self.cell, topology=top, kind=g["class"], new_topology=top not in initial)
                 for top, g in self.graphs.items()]
        fold, = folds(cells, "variants")
        train = [c for c in cells if fold.source(c)]
        test = [c for c in cells if fold.target(c)]
        self.assertEqual((len(train), len(test)), (20, 10))
        self.assertFalse({c.topology for c in train} & {c.topology for c in test})
        self.assertEqual({c.kind for c in train}, {c.kind for c in test})

    def test_familiar_folds_never_drop_a_class_or_leak_either_held_axis(self) -> None:
        initial = read(RELEASE.parent / "phase1-v2/graphs.json")
        cells = [replace(self.cell, topology=top, kind=g["class"], pdk=pdk, new_topology=top not in initial)
                 for top, g in self.graphs.items() for pdk in self.pdks]
        jobs = folds(cells, "familiar")
        self.assertEqual(len(jobs), 13)
        for fold in jobs:
            train = [c for c in cells if fold.source(c)]
            test = [c for c in cells if fold.target(c)]
            self.assertEqual({c.kind for c in train}, {c.kind for c in test})
            if fold.pdk:
                self.assertFalse({c.pdk for c in train} & {c.pdk for c in test})
            if fold.variants:
                self.assertFalse({c.topology for c in train} & {c.topology for c in test})
            if fold.regime == "variants_technology":
                self.assertEqual((len(train), len(test)), (100, 10))
        for c in cells:
            self.assertEqual(sum(f.target(c) for f in jobs), 3 if c.new_topology else 1)
        full, = folds(cells, "all")
        self.assertTrue(all(full.source(c) and full.target(c) for c in cells))
        self.assertNotIn(full, jobs)

    def test_relative_features_preserve_zero_bias_and_effective_sizes(self) -> None:
        model = read(RELEASE / "models.json")["sky130"]
        point = dict(vdd_v=1.8, corner="TT", temperature_c=25)
        rows = pd.DataFrame([dict(inp=600, minp=2, vb=0.), dict(inp=1200, minp=1, vb=0.)])
        x = relative_inputs(features(rows, "ota", model, point))
        np.testing.assert_allclose(x[0], x[1])
        self.assertNotEqual(x[0, 0], 0.)
        self.assertEqual(relative_inputs(features(rows.drop(columns="vb"), "ota", model, point))[0, 0], 0.)

    def test_supply_predictions_agree_even_if_the_two_readouts_disagree(self) -> None:
        for vdd in (.7, 1.8, 3.3):
            amps = np.array([-1e-7, 0., 2e-3])
            y = np.column_stack((amps, vdd * amps, np.full(3, .5), np.ones(3)))
            z = encode(y, "ldo", vdd, relative=True)
            np.testing.assert_allclose(decode(z, "ldo", vdd, relative=True), y, rtol=1e-6)
            z[:, 1] += .3
            pred = decode(z, "ldo", vdd, relative=True)
            np.testing.assert_array_equal(pred[:, 1], pred[:, 0] * vdd)

    def test_shunt_is_shared_by_support_and_queries_and_preserves_supply_units(self) -> None:
        model = read(RELEASE / "models.json")["sky130"]
        point = dict(vdd_v=1.8, corner="TT", temperature_c=25)
        rows = pd.DataFrame(dict(drive=[600, 600, 1200], sink=[900, 900, 1800], vb=[.2, .5, .2]))
        x = torch.from_numpy(relative_inputs(features(rows, "opamp", model, point))).repeat(64, 1, 1)
        amps = np.array([0., 5e-6, 2e-6])
        raw = np.column_stack((amps, point["vdd_v"] * amps, np.arange(3), [0., 1., 0.]))
        y = torch.from_numpy(encode(raw, "opamp", point["vdd_v"], relative=True)).repeat(64, 1, 1)
        original = y.clone()
        eligible = torch.arange(64) % 2 == 0
        augmented = shunt_targets(x, y, eligible)
        torch.testing.assert_close(y, original)
        torch.testing.assert_close(augmented[~eligible], original[~eligible])
        torch.testing.assert_close(augmented[..., 2:], original[..., 2:])
        # Doubling both widths doubles the added conductance regardless of mix or bias.
        delta = torch.sinh(3 * augmented[..., :2]) - torch.sinh(3 * original[..., :2])
        current = delta[..., 0] * point["vdd_v"]
        power = delta[..., 1] * 10 * point["vdd_v"]**2
        self.assertTrue((current > 0).any())
        self.assertTrue((current[eligible] == 0).any())
        torch.testing.assert_close(current[:, 0], current[:, 1])
        torch.testing.assert_close(current[:, 2], 2 * current[:, 0])
        torch.testing.assert_close(power, point["vdd_v"] * current)

    def test_shunt_training_keeps_measured_labels_and_zero_shot_tasks_intact(self) -> None:
        rng = np.random.default_rng(2)
        cell = replace(self.cell, kind="opamp", ids=np.arange(120), splits=np.array(["train"]*110 + ["test"]*10),
                       x=rng.random((3, 120, 34), dtype=np.float32),
                       devices=rng.random((3, 120, 5, 8), dtype=np.float32),
                       y=rng.random((3, 120, 4)) * [1e-5, 1.8e-5, 1., 1.])
        fold, = folds([cell], "all")
        with self.assertRaisesRegex(ValueError, "relative"):
            fit(self.grid, fold, 1, 71, 16, 1, 8, 8, shunt=True)
        grid = Grid([cell], "cpu", relative=True)
        original = grid.y.clone()
        for steps in (1, 6):
            base, _ = fit(grid, fold, steps, 71, 16, 1, 8, 8)
            model, _ = fit(grid, fold, steps, 71, 16, 1, 8, 8, shunt=True)
            # The first step has no support. Only subsequent steps may use the synthetic task.
            same = all(torch.equal(a, b) for a, b in zip(base.parameters(), model.parameters()))
            self.assertEqual(same, steps == 1)
        torch.testing.assert_close(grid.y, original)
        before = grid.evaluate(model, 0, 10, "test")
        grid.y[:, :, 110:] = torch.nan
        np.testing.assert_array_equal(before, grid.evaluate(model, 0, 10, "test"))

    def test_frozen_relative_predictions_ignore_query_features_of_other_rows_and_all_labels(self) -> None:
        rng = np.random.default_rng(17)
        x = rng.random((3, 8, 34), dtype=np.float32)
        grid = Grid([replace(self.cell, x=x)], "cpu", relative=True)
        model = CircuitRegressor(34, width=16, layers=2, relative=True).eval()
        for k in (0, 5):
            before = grid.evaluate(model, 0, k, "test")
            grid.y[:, :, 6:] = torch.nan
            grid.x[:, :, 7] += 10
            after = grid.evaluate(model, 0, k, "test")
            np.testing.assert_array_equal(before[:, 0], after[:, 0])
            grid.y[:, :, 6:] = -50
        repeated = torch.ones(4, 7, 66)
        augmented = model.train().coordinates(repeated, 5)
        torch.testing.assert_close(augmented, augmented[:, :1].expand_as(augmented))

    def test_training_and_resampling_use_only_eligible_designs(self) -> None:
        rng = np.random.default_rng(2)
        cell = replace(self.cell, ids=np.arange(120), splits=np.array(["train"]*110 + ["test"]*10),
                       x=rng.random((3, 120, 34), dtype=np.float32),
                       devices=rng.random((3, 120, 5, 8), dtype=np.float32),
                       y=rng.random((3, 120, 4)) * [1e-5, 1.8e-5, 2e-5, 1.])
        np.testing.assert_array_equal(cell.support(), np.arange(100))
        np.testing.assert_array_equal(cell.support(10), cell.support(10))
        self.assertFalse(np.array_equal(cell.support(10), cell.support(11)))
        self.assertEqual(len(set(cell.support(10)) & set(cell.indices("train"))), 100)
        grid = Grid([cell, replace(cell, new_topology=True)], "cpu", relative=True)
        grid.y[1] = torch.nan
        fold, = folds(grid.cells, "variants")
        model, stats = fit(grid, fold, steps=6, seed=71, width=16, layers=1, batch=4, queries=8)
        self.assertEqual(stats["train_designs"], 110)
        self.assertLessEqual(stats["sampled_designs"], 110)
        self.assertFalse(any(p.requires_grad for p in model.parameters()))
        self.assertTrue(np.isfinite(grid.evaluate(model, 1, 10, "test")).all())

    def test_padding_and_permutation_do_not_change_the_circuit_or_support_set(self) -> None:
        grid = self.grid
        pred = grid.evaluate(self.model, 0, 5, "test")
        order = [2, 0, 1, 4, 3]
        types, pins, ports = grid.graph
        pad = torch.nn.functional.pad
        grid.graph = (pad(types[:, order], (0, 0, 0, 2)), pad(pins[:, order], (0, 1, 0, 0, 0, 2)),
                      pad(ports, (0, 0, 0, 1)))
        grid.devices = pad(grid.devices[:, :, :, order], (0, 0, 0, 2), value=500)
        indices = torch.tensor(order + [6, 7]).expand(3, -1)
        actual = grid.predict(self.model, torch.zeros(3, dtype=torch.long), torch.arange(3), indices, 5)
        np.testing.assert_allclose(actual.detach().numpy(), pred, atol=1e-6)

    def test_polarity_width_and_multiplicity_are_bound_before_pooling(self) -> None:
        graph = read(RELEASE / "graphs.json")["ota_5t"]
        model = read(RELEASE / "models.json")["sky130"]
        row = pd.DataFrame([dict(inp=600, mir=750, tail=900, minp=2, mmir=1, mtail=3, vb=.5)])
        curves = pd.read_csv(RELEASE / "device_curves.csv")
        sub = curves[curves.condition_id == curves.condition_id.iloc[0]]
        lut = sub.pivot(index=["model", "size"], columns="abs_vgs_v", values="id_a")
        before = device_inputs(row, graph, model, lut)
        row.minp = 4
        model["models"]["unused"] = "uncharacterized"
        after = device_inputs(row, graph, model, lut.sample(frac=1, random_state=7))
        np.testing.assert_array_equal(before[..., 3:], after[..., 3:])
        self.assertEqual(np.count_nonzero(before != after), 2)
        for i, part in enumerate(graph["instances"].values()):
            single = lut.loc[(model["models"][part["model"]], row[part["size"]][0])].to_numpy()
            np.testing.assert_allclose(after[0, i, 3:], np.arcsinh(single * 1e12) / 20, rtol=1e-6)
        with self.assertRaises(KeyError):
            device_inputs(row, graph, model, lut.drop(index=model["models"]["pmos"]))

    def test_no_outcomes_or_identifiers_in_global_features(self) -> None:
        point = dict(vdd_v=1.8, corner="TT", temperature_c=25)
        model = read(RELEASE / "models.json")["sky130"]
        rows = pd.DataFrame([dict(inp=600, mir=750, tail=900, vb=.5)])
        changed = rows.assign(idd_a=10, functionality="functional", gm_s=1, status="failed", split="test",
                              design_id=12, batch_warning_count=4)
        np.testing.assert_array_equal(features(rows, "ota", model, point), features(changed, "ota", model, point))

    def test_missing_labels_are_masked_but_zero_is_measured(self) -> None:
        truth = torch.tensor([[[0., torch.nan, -1., torch.nan]]])
        for relative in (False, True):
            pred = torch.ones_like(truth, requires_grad=True)
            loss(pred, truth, relative).backward()
            self.assertEqual(pred.grad.ne(0).tolist(), [[[True, False, True, False]]])
        for kind in ("ota", "ldo", "opamp", "buck", "bandgap"):
            y = np.array([[0., -2e-7, 1.02, 1.]])
            np.testing.assert_allclose(decode(encode(y, kind, 1.8), kind, 1.8), y, rtol=1e-6)

    def test_zero_error_for_exact_physical_predictions_even_on_failures(self) -> None:
        self.cell.y[..., 3] = 0
        pred = self.cell.y[:, -2:].copy()
        pred[1, 0, 0] += 2e-6
        rows = score(self.cell, pred, "joint", 5)
        self.assertEqual(len(rows), 9)
        self.assertAlmostEqual(sum(r["mae"] for r in rows), 1e-6)
