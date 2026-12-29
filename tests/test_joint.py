"""Physical targets, independent queries and paired scaling controls."""

from dataclasses import asdict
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
    from anakim.dataset.asap7 import assign, selection
    from anakim.dataset.encoding import bindings, compact_graph, tabular_devices
    from anakim.dataset.endpoints import ALL_PORTS, PerformanceCell
    from anakim.dataset.files import original_cells, read
    from anakim.dataset.phases import Dataset
    from anakim.dataset.joint import MANIFESTS, Task, partition
    from anakim.dataset.performance import SLOTS, TARGETS
    from anakim.dataset.transfer import connectivity
    from anakim.evaluation.joint import evaluate
    from anakim.evaluation.regression import curves, forecasts, physical, trials
    from anakim.models.circuit import CircuitEncoder
    from anakim.pdk.catalog import digest
    from anakim.training.joint import Fit, TIERS, arithmetic, decode, nested, schedule, transform
    from anakim.training.transfer import performance_loss


@unittest.skipUnless(AVAILABLE, "install training dependencies")
class JointTests(unittest.TestCase):
    def test_repeated_graph_messages_preserve_values_and_gradients(self):
        graph = read(ROOT / "data/releases/phase1/graphs.json")["pair_sum_29"]
        static = connectivity(graph, ALL_PORTS)
        keys = bindings(graph)
        compressed, indices = compact_graph(static, keys)
        self.assertLess(len(indices), len(keys) / 5)
        self.assertEqual(compressed[2].sum(), len(keys))
        torch.manual_seed(17)
        encoder = CircuitEncoder(len(ALL_PORTS)).double()
        params = {key: torch.randn(1, 3, 8, dtype=torch.double) for key in keys}
        devices = torch.stack([params[key] for key in keys], 2)

        def forward(graph, x):
            return encoder(tuple(torch.from_numpy(a).double()[None] for a in graph), x)
        expected = forward(static, devices)
        actual = forward(compressed, devices[:, :, indices])
        torch.testing.assert_close(expected, actual)
        for a, b in zip(torch.autograd.grad(expected.sum(), encoder.parameters()),
                        torch.autograd.grad(actual.sum(), encoder.parameters())):
            torch.testing.assert_close(a, b)
        tokens = tabular_devices(devices.numpy(), keys)
        np.testing.assert_equal(tokens, tabular_devices(devices.numpy()[:, :, ::-1], keys[::-1]))

    def test_queries_are_independent_of_siblings_padding_and_each_other(self):
        for name in ("tokens", "scratch", "graph"):
            if name == "scratch" and not find_spec("tabpfn"):
                continue
            torch.manual_seed(17)
            model = Fit(name, 16, 6, 17).model(86).eval()
            for k in (0, 5):
                x = torch.randn(2, 3+k, 86)
                x[:, :, 30:60] = 0
                x[:, :, 30:33] = 1
                dev = torch.randn(2, 3+k, 7, 20)
                dev[:, :, :, 2] = 1
                dev[:, :, -1] = 0
                graph = ()
                if name == "graph":
                    types = torch.eye(9)[:7].repeat(2, 1, 1)
                    types[:, -1] = 0
                    graph = (types, torch.zeros(2, 7, 10, 3), torch.ones(2, 3, 19))
                    dev = dev[..., :8]
                y = torch.zeros(2, k, SLOTS)
                y[:, :, 1:] = torch.nan
                out = model(graph, x, dev, y)
                x, dev = x.clone(), dev.clone()
                x[:, -1] += 77
                dev[:, -1] += 42
                if name != "graph":
                    x[:, :-1, 9] += 999
                dev[:, :-1, -1, 3:] += 999
                changed = model(graph, x, dev, y)
                torch.testing.assert_close(changed[:, :-1], out[:, :-1])
                out.sum().backward()
                self.assertTrue(all(p.grad is None or torch.isfinite(p.grad).all() for p in model.parameters()))

    def test_hidden_outcomes_and_contract(self):
        rng = np.random.default_rng(17)
        y = np.full((3, 10, SLOTS), np.nan)
        y[:, :, :7] = rng.normal(size=(3, 10, 7)) * 1e-9
        y[:, 0] = 0
        y[0, 1, 0] = np.nan
        c = PerformanceCell("delay", "t", "asap7", "expansion", np.array([f"{i:08x}" for i in range(10)]),
                            np.array(["train"] * 6 + ["validation"] * 2 + ["test"] * 2),
                            [dict(temperature_c=t, vdd_v=.7) for t in (-40, 25, 125)],
                            (), np.zeros((3, 10, 86), np.float32), np.zeros((3, 10, 7, 20), np.float32), y, True)
        job = Fit("tokens", 16, 6, 17)
        model = job.model(86)
        schema = dict(targets=TARGETS["delay"], split=partition(c))
        with TemporaryDirectory() as tmp:
            path = Path(tmp) / "model.pt"
            torch.save(dict(schema=schema, fit=asdict(job), state=model.state_dict()), path)
            with self.assertRaisesRegex(ValueError, "incompatible"):
                job.restore(path, dict(schema, targets=TARGETS["delay"][::-1]), 86, "cpu")
            frozen = job.restore(path, schema, 86, "cpu")
        scores, info = evaluate(frozen, job, [Task("asap7", "all", c)], (0, 5, 10), (17,), "cpu")
        self.assertEqual(set(scores.support), {0, 5})
        self.assertEqual(info["checks"], 2)
        self.assertEqual(scores.scored.sum(), 2*4*3*7)
        c.ids[-1] = c.ids[0]
        with self.assertRaises(ValueError):
            partition(c)

    def test_signed_transform_and_masked_loss(self):
        x = torch.tensor([-1e5, -1., 0., 1., 1e5, torch.nan], dtype=torch.double)
        for name in ("linear", "signed_log"):
            np.testing.assert_allclose(decode(transform(x[:-1], name).numpy(), name), x[:-1].numpy())
        pred = torch.tensor([[[1., float("nan")], [2., 3.]]], requires_grad=True)
        y = torch.tensor([[[0., float("nan")], [0., 0.]]])
        cost = performance_loss(pred, y, y[:, :0])
        cost.backward()
        torch.testing.assert_close(pred.grad, torch.tensor([[[.25, 0.], [.25, .5]]]))

    def test_nested_tiers_estimators_and_exclusions(self):
        roster = {}
        for phase, checksum in MANIFESTS.items():
            path = ROOT / "data/releases" / phase / "manifest.json"
            self.assertEqual(digest(path), checksum)
            roster.update(read(path)["scale"]["topologies"])
        for i in range(1, 7):
            names = nested(roster, 17, i)
            self.assertTrue(all(not roster[t]["holdout"] for t in names))
            self.assertEqual([sum(roster[t]["scale"] == tier for t in names) for tier in TIERS], [i]*4)
            self.assertLessEqual(set(names), set(nested(roster, 17, 6)))
        for name in ("graph", "tokens", "scratch"):
            jobs = list(schedule(name, 17))
            self.assertEqual(len(jobs), 15)
            for job in jobs:
                if job.steps != 4800:
                    self.assertEqual(job.steps % 6, 0)
                    ratio = job.steps * arithmetic(name, job.width) / (4800 * arithmetic(name, 192))
                    self.assertLess(abs(ratio - 1), .005)
        graphs = {t: {"cluster": t[0], "class": "ota"} for t in ("a1", "a2", "b", "c")}
        folds = assign(graphs, graphs, {"a1", "b", "c"})
        self.assertEqual(folds["a1"], folds["a2"])
        self.assertEqual(len(set(folds.values())), 3)

    def test_every_asap7_cell_rotates_out_with_its_cluster(self):
        from types import SimpleNamespace
        counts, graphs, reserved = [], {}, set()
        for phase in MANIFESTS:
            folder = ROOT / "data/releases" / phase
            graphs.update(read(folder / "graphs.json"))
            manifest = read(folder / "manifest.json")
            reserved.update(manifest["holdouts"].values())
            reserved.update(t for t, spec in manifest["scale"]["topologies"].items() if spec["holdout"])
            counts.append(original_cells(Dataset(phase, folder.parent)))
        census = pd.concat(counts)
        target = census[census.pdk.eq("asap7")]
        self.assertEqual((len(target), target.category.nunique(), target.test.sum()), (220, 42, 16888))
        self.assertEqual((target.train >= 10).sum(), 136)
        clusters = {t: graphs[t]["cluster"] for t in target.topology}
        banned = {clusters[t] for t in reserved}
        eligible = {r.topology for r in target.itertuples() if r.train >= 132 and clusters[r.topology] not in banned}
        schema = dict(folds=assign(graphs, target.topology, eligible), clusters=clusters)
        original = set(census.groupby("topology").pdk.nunique().loc[lambda n: n == 6].index)
        historical = assign(graphs, original, eligible)
        self.assertEqual(len(original), 202)
        self.assertEqual({t: schema["folds"][t] for t in original}, historical)
        sources = list(census[census.topology.isin(eligible) &
                              ~census.pdk.isin(["freepdk3", "asap7"])].itertuples())
        tasks = [Task("asap7", "all", r) for r in target.itertuples()]
        queries = []
        for fold in range(3):
            names, held = selection(sources, tasks, schema, fold)
            self.assertEqual(len(names), 42)
            queries.extend(t.cell.topology for t in held)
            self.assertFalse({clusters[t] for t in names} & {clusters[t.cell.topology] for t in held})
        self.assertCountEqual(queries, target.topology)
        for pdk in ("asap7", "freepdk3"):
            with self.assertRaises(ValueError):
                selection([*sources, SimpleNamespace(topology=sources[0].topology, pdk=pdk)], tasks, schema, 0)

    def test_physical_error_weights_pvts_then_metrics_topologies_and_categories(self):
        rows = []
        for kind, top, ratios in [("delay", "a", [.5, .125]), ("delay", "b", [1.]), ("ota", "c", [.125])]:
            for slot, ratio in enumerate(ratios):
                for temp, n, error in [(25, 1, 1.), (125, 3, 5.)]:
                    row = dict(category=kind, topology=top, metric=TARGETS[kind][slot], pdk="asap7",
                               support=5, split="test", tier="all", report="asap7", queries=4, draw=17,
                               temperature_c=temp, scored=n, measured=n, missing=4-n)
                    rows.append(dict(row, mae=error, ratio=ratio))
        frame = pd.DataFrame(rows)
        ref = trials(frame)
        pred = trials(frame.assign(mae=frame.mae * frame.ratio))
        cells = physical(pd.concat([ref.assign(method="mean"), pred.assign(method="graph")]).assign(
            seed=17, transform="linear", steps=6, parameters=1, batch=1, per_tier=0, width=16))
        np.testing.assert_allclose(cells.baseline, 4.)
        tops, categories, summary = curves(cells)

        def scores(data):
            return data[data.method.eq("graph") & data.targets.eq("all")].relative_mae
        np.testing.assert_allclose(scores(tops), [.25, 1., .125])
        np.testing.assert_allclose(scores(categories), [.5, .125])
        np.testing.assert_allclose(scores(summary), [.25])

    def test_power_forecast_ignores_test_scores_and_reserves_largest(self):
        data = pd.DataFrame([dict(method="graph", targets="all", report="original", tier="all", pdk="both",
                                  batch=job.batch, support=10, transform="signed_log", split=split,
                                  width=job.width, steps=job.steps, parameters=job.width**2, per_tier=job.per_tier,
                                  relative_mae=(job.width**2 * job.per_tier)**(-.2))
                             for job in schedule("graph", 17) for split in ("validation", "test")])
        expected = forecasts(data)
        self.assertEqual(set(expected.axis), {"compute", "parameters", "data"})
        np.testing.assert_allclose(expected.alpha, .2)
        data.loc[data.split.eq("test"), "relative_mae"] *= 99
        pd.testing.assert_frame_equal(expected, forecasts(data))
        data.loc[data.width.eq(512), "relative_mae"] *= 2
        changed = forecasts(data)
        np.testing.assert_array_equal(expected.predicted, changed.predicted)
        self.assertGreater(changed.power_ape.max(), .4)
