"""Replay the published transfer study without a simulator, GPU or saved weights."""

from importlib.util import find_spec
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT / "src"), str(ROOT / "scripts")]
REPORTS = ROOT / "docs/performance"
TRAIN = REPORTS / "pretraining"
FINAL = REPORTS / "full_transfer"
AVAILABLE = all(find_spec(p) for p in ("torch", "numpy", "pandas", "scipy", "sklearn"))

if AVAILABLE:
    import numpy as np
    import pandas as pd
    import torch
    from anakim.dataset.asap7 import make_cell
    from anakim.dataset.endpoints import COORDINATES, TEST_PDKS
    from anakim.dataset.files import read
    from anakim.dataset.focus import AXES, CRITICAL, INDEPENDENT
    from anakim.dataset.joint import MANIFESTS, SPLITS, fingerprint, unit
    from anakim.dataset.performance import FINAL_TARGETS, ONCE, SLOTS, performance
    from anakim.dataset.phases import Dataset, PHASES, TRANSFER_HOLDOUTS
    from anakim.dataset.transfer import BUDGETS, device_table
    from anakim.evaluation.focus import require_panel
    from anakim.models.metric import MetricRegressor
    from anakim.pdk.catalog import digest
    from refine_performance import REFERENCE, selection_stats
    from report_critical import final_curves
    from report_precision import same_population
    from transfer_axes import study_job


@unittest.skipUnless(AVAILABLE, "install training dependencies")
class StudyContractTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.metrics = pd.read_csv(FINAL / "metrics.csv.gz")
        cls.report = read(FINAL / "evaluation.json")
        cls.audit = read(TRAIN / "audit.json")

    def test_only_current_release_inputs_and_final_slots(self):
        self.assertEqual(PHASES, ("phase1", "phase5"))
        self.assertEqual({p: digest(ROOT / "data/releases" / p / "manifest.json") for p in PHASES}, MANIFESTS)
        for record in (self.audit, self.report):
            self.assertEqual(record["manifests"], MANIFESTS)
            self.assertEqual(record["queries"], digest(REFERENCE))
        self.assertEqual(self.audit["limits"], digest(ROOT / "configs/performance_limits.csv"))
        self.assertEqual(self.audit["holdouts"], digest(TRAIN / "holdouts.csv.gz"))
        self.assertEqual(self.audit["sampling"], digest(TRAIN / "sampling.csv"))
        for axis in INDEPENDENT:
            self.assertEqual(digest(TRAIN / f"{axis}.csv.gz"), self.audit["rosters"][axis])
        for name, checksum in self.audit["design_audits"].items():
            self.assertEqual(digest(TRAIN / name), checksum, name)
        registry = pd.read_csv(TRAIN / "outputs.csv").drop(columns="train_measured").sort_values(
            ["category_index", "slot"])
        expected = [(i, kind, j, name, unit(name), name in ONCE)
                    for i, (kind, names) in enumerate(FINAL_TARGETS.items())
                    for j, name in enumerate(names, 1)]
        self.assertEqual((len(FINAL_TARGETS), len(expected), SLOTS), (42, 591, 24))
        self.assertListEqual(list(registry.itertuples(index=False, name=None)), expected)

    def test_dataset_guide_counts_match_both_manifests(self):
        guide = (ROOT / "docs/dataset.md").read_text().splitlines()
        for phase in PHASES:
            data = read(ROOT / "data/releases" / phase / "manifest.json")
            label = f"Phase {phase[-1]}"
            totals = (len(data["targets"]), sum(map(len, data["topologies"].values())),
                      data["designs"], data["observations"], sum(map(len, data["targets"].values())))
            splits = tuple(data["splits"][s] for s in ("train", *SPLITS))
            for prefix, expected in ((f"| [{label} ", totals), (f"| {label} |", splits)):
                row, = [line for line in guide if line.startswith(prefix)]
                self.assertEqual(tuple(int(x.replace(",", "")) for x in row.split("|")[2:-1]), expected)

    def test_the_same_eight_cells_and_nested_support_prefixes(self):
        self.assertEqual(BUDGETS, (0, 5, 10, 20, 50, 100))
        self.assertEqual(set(CRITICAL), set(TRANSFER_HOLDOUTS))
        self.assertEqual(self.report["metrics"], {k: list(v) for k, v in CRITICAL.items()})
        self.assertEqual({len(set(v)) for v in CRITICAL.values()}, {5})
        panel = pd.read_csv(TRAIN / "holdouts.csv.gz")
        self.assertFalse(panel.design_id.duplicated().any())
        self.assertTrue(panel.category.map(TRANSFER_HOLDOUTS).eq(panel.topology).all())
        self.assertEqual(set(zip(panel.topology, panel.pdk)),
                         {(t, k) for t in TRANSFER_HOLDOUTS.values() for k in TEST_PDKS})
        pins = {}
        for (top, kit), rows in panel.groupby(["topology", "pdk"]):
            ranked = rows.dropna(subset=["support_rank"]).sort_values("support_rank")
            self.assertTrue(ranked.split.eq("train").all())
            self.assertEqual(ranked.support_rank.tolist(), list(range(1, max(BUDGETS) + 1)))
            pins[f"{top}/{kit}"] = dict(
                partitions={s: fingerprint(part.design_id) for s, part in rows.groupby("split")},
                support={str(k): fingerprint(ranked.design_id.iloc[:k]) for k in BUDGETS})
        self.assertEqual(pins, read(REFERENCE))
        keys = ["topology", "pdk", "split"]
        count = panel.groupby(keys).size()
        scores = self.metrics.join(count.rename("expected"), on=keys)
        self.assertTrue(scores.queries.eq(scores.expected).all())
        guide = (ROOT / "docs/dataset.md").read_text()
        totals = panel.split.value_counts()
        summary = " | ".join(f"**{totals[s]:,}**" for s in ("train", *SPLITS))
        self.assertIn(f"| **Both** | **4 categories** | **4 topologies** | {summary} |", guide)
        for kind, top in TRANSFER_HOLDOUTS.items():
            for kit in TEST_PDKS:
                sizes = " | ".join(f"{count[top, kit, s]:,}" for s in ("train", *SPLITS))
                self.assertIn(f"| {kind} | `{top}` | {sizes} |", guide)

    def test_sensorhub_example_from_the_release(self):
        ds = Dataset("phase5", ROOT / "data/releases")
        top = "sys_sensorhub_direct_96"
        rows = performance(ds, "sensorhub", features=True)
        rows = rows[rows.topology.eq(top) & rows.pdk.eq("sky130")]
        cell = make_cell(rows, "sensorhub", ds.load("graphs")[top], ds.load("models")["sky130"],
                         ds.load("conditions"), device_table(ds), "graph")
        j = cell.indices("train")[0]
        self.assertTrue(cell.ids[j].startswith("14e0c7f0"))
        self.assertEqual([g.shape for g in cell.graph],
                         [(24, 11), (24, 10, 17), (24,), (17, 10, 11), (17, 19)])
        x = np.zeros(109)
        x[[12, 21, 29]] = [np.log(40 / 5), np.log(1400 / 500) - 1.3, np.log(1800 / 500) - 1.3]
        x[[42, 51, 59, 108]] = 1
        x[60:67] = [.9, .25, 1, 0, 1, 0, 0]
        np.testing.assert_allclose(cell.x[1, j], x, atol=1e-6)
        mos = cell.devices[1, j, cell.devices[1, j, :, 2] > 0][0]
        np.testing.assert_allclose(mos, [.96346, 0, 1, .04448, .51969, .90018, .98691, 1.02442], atol=5e-6)
        self.assertEqual((cell.metrics[0], cell.metrics[5]), ("dc_gain", "supply_power_w"))
        np.testing.assert_allclose(cell.y[1, j, [0, 5]], [.70217255, .00388816276], rtol=1e-7)

    def test_one_architecture_and_two_independent_fits(self):
        self.assertEqual(INDEPENDENT, ("technology", "topology"))
        self.assertEqual(set(AXES), {*INDEPENDENT, "deployment", "joint"})
        self.assertEqual(self.report["initialization"], "scratch")
        fits = pd.read_csv(FINAL / "fits.csv").set_index("axis", verify_integrity=True)
        self.assertEqual(set(fits.index), set(INDEPENDENT))
        self.assertEqual(fits.checkpoint.nunique(), 2)
        self.assertEqual(len(set(self.report["weights"].values())), 2)
        schedule = pd.read_csv(TRAIN / "sampling.csv").set_index(["axis", "seed"])
        jobs = []
        for axis in INDEPENDENT:
            fit = fits.loc[axis]
            plan = schedule.loc[(axis, fit.seed)]
            self.assertEqual((plan.initialization, plan.recipe, plan.episodes), ("scratch", fit.run, fit.episodes))
            self.assertEqual(fit.run, self.report["recipe"])
            self.assertEqual(fit.seed, self.report["seed"])
            self.assertEqual(fit.sampled_pvts, 3 * fit.sampled_designs)
            self.assertEqual(fit.sampled_designs, plan.sampled_designs)
            self.assertEqual(fit.checks, len(TRANSFER_HOLDOUTS) * len(TEST_PDKS) * len(BUDGETS))
            jobs.append(study_job(axis, fit.run, fit.seed))
            self.assertEqual(jobs[-1].steps, plan.steps)
        self.assertEqual(jobs[0], jobs[1])
        with self.assertRaises(ValueError):
            study_job("typo", fit.run, fit.seed)
        features = 2 * COORDINATES + 7 + len(FINAL_TARGETS)
        with torch.device("meta"):
            model = jobs[0].model(features)
        self.assertIsInstance(model, MetricRegressor)
        self.assertEqual((features, len(model.blocks), model.slot.embedding_dim), (109, 4, 336))
        self.assertEqual((model.metrics, model.example[0].in_features, model.slot.num_embeddings), (2, 6, SLOTS))
        scalar = [layer for layer in model.modules() if isinstance(layer, torch.nn.Linear)
                  and layer.out_features == 1]
        self.assertEqual(scalar, [model.readout[-1]])
        self.assertFalse(model.kernel or model.homogeneous)
        self.assertEqual(set(fits.parameters), {sum(p.numel() for p in model.parameters())})
        self.assertEqual(fits.checks.sum(), self.report["checks"])

    def test_recompute_all_validation_and_test_curves(self):
        self.assertEqual(digest(FINAL / "metrics.csv.gz"), self.report["scores"])
        self.assertEqual(set(self.metrics.method), set(INDEPENDENT))
        for _, rows in self.metrics.groupby("method"):
            require_panel(rows)
        same_population(self.metrics, "method")
        computed = final_curves(self.metrics)
        saved = pd.read_csv(FINAL / "curves.csv")
        keys = ["method", "split", "support", "pdk"]
        self.assertEqual(set(computed.split), set(SPLITS))
        pd.testing.assert_frame_equal(computed.set_index(keys).sort_index(), saved.set_index(keys).sort_index(),
                                      rtol=1e-8, atol=1e-12)

    def test_validation_rejects_substitutions_even_at_40_rows(self):
        valid = self.metrics.query("method == 'technology' and support == 100 and split == 'validation'")
        self.assertEqual(len(valid), 40)
        selection_stats(valid)
        for field, value in dict(topology="removed_variant", pdk="sky130", metric="unreported_probe",
                                 category="buck", unit="V", queries=42, missing=13, mape_n=-1,
                                 mae=-1., mape=-1., r2=1.1, split="test", support=101, draw="random",
                                 method="topology", first=False, worst_pvt=np.nan, ref_mae=0).items():
            with self.subTest(field=field), self.assertRaises(ValueError):
                bad = valid.copy()
                bad.loc[bad.index[0], field] = value
                selection_stats(bad)

    def test_agreeing_on_the_wrong_panel_is_still_invalid(self):
        rows = self.metrics[self.metrics.method.eq("topology")]
        for bad in (rows[rows.metric.ne("gm_s")], rows.replace({"metric": {"gm_s": "probe"}}),
                    rows.replace({"support": {50: 49}}), rows.assign(mape_n=rows.mape_n - rows.support)):
            with self.assertRaises(ValueError):
                require_panel(bad)
