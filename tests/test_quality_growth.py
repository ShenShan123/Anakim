"""Checks for train-only growth, reference coverage and a paired wiring comparison."""

from copy import deepcopy
from importlib.util import find_spec
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
from types import SimpleNamespace
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT / "src"), str(ROOT / "scripts")]
AVAILABLE = all(find_spec(p) for p in ("numpy", "pandas"))

if AVAILABLE:
    import numpy as np
    import pandas as pd

    from anakim.dataset.extension import appended_rows
    from anakim.dataset.files import read
    from anakim.dataset.phases import read_targets, target_files
    from anakim.dataset.quality import distinct_wiring
    from anakim.dataset.updates import write_table
    from anakim.pdk.catalog import digest
    from anakim.simulation import quality, references
    from anakim.simulation.icsprout55 import KIT


@unittest.skipUnless(AVAILABLE, "install the data dependencies")
class GrowthTests(unittest.TestCase):
    def test_fine_width_draw_preserves_bounds_and_never_reuses_the_coarse_grid(self):
        config = read(ROOT / quality.SPACE)
        graph = read(ROOT / "data/releases/phase5/graphs.json")["tg_hold"]
        model = read(ROOT / "configs/pdks/icsprout55.json")
        params = ["width", "rsk", "cpf", "leakmeg"]

        def draw(settings):
            return quality.draw(ROOT, settings, "tg_hold", graph, KIT, model, params)

        config["circuits"]["tg_hold"]["train"] = 32
        rows = draw(config)
        pd.testing.assert_frame_equal(rows, draw(config))
        self.assertTrue(rows.split.eq("train").all() and rows.width.between(200, 1000).all())
        self.assertTrue(rows.width.mod(10).ne(0).all())
        self.assertFalse(rows.duplicated(params).any())
        for bad in (dict(widths={"width": [190, 500]}), dict(widths={"width": [500, 500]}),
                    dict(levels={"rsk": [3.14]}), dict(widths={"unknown": [300, 400]})):
            plan = deepcopy(config)
            plan["circuits"]["tg_hold"].update(bad)
            with self.assertRaises(ValueError):
                draw(plan)

    def test_reference_wiring_and_training_geometries(self):
        plan = read(ROOT / references.SPACE)
        models = read(ROOT / "data/releases/phase1/models.json")
        graphs = read(ROOT / "data/releases/phase1/graphs.json")
        names = set(plan["circuits"])
        self.assertEqual(len(names), 8)
        self.assertEqual(set(plan["pdks"]), models.keys())
        held = graphs["shunt_trim"]["cluster"]
        for top in names:
            dut = (ROOT / "circuits/bandgap" / top / "dut.sp").read_text()
            graph = references.reference_graph(ROOT, top, dut)
            self.assertNotEqual(graph["cluster"], held)
            graphs[top] = graph
            for kit, model in models.items():
                params = ["biasw", "branch", "rbk", "kptat"]
                rows = references.draw(ROOT, plan, top, graph, kit, model, params)
                self.assertTrue(rows.split.eq("train").all())
                self.assertEqual(rows.design_id.nunique(), 512)
                self.assertFalse(rows.duplicated(params).any())
        self.assertTrue(distinct_wiring(g for g in graphs.values() if g["class"] == "bandgap"))

    def test_table_parts_are_pinned_ordered_and_excluded_at_prior_boundary(self):
        with TemporaryDirectory() as root:
            folder = Path(root)
            a, b = folder / "ota.csv.gz", folder / "ota_part2.csv.gz"
            write_table(pd.DataFrame({"reading": [1.25, -2.5]}), a)
            prior = {a.name: (a.stat().st_size, digest(a))}
            write_table(pd.DataFrame({"reading": [4.25]}), b)
            manifest = dict(topologies=["ota"], table_parts={"ota": [b.name]}, sha256={b.name: digest(b)})
            self.assertEqual(read_targets(folder, manifest, "ota").reading.tolist(), [1.25, -2.5, 4.25])
            self.assertEqual(appended_rows(a, prior, extra=[b]).reading.tolist(), [4.25])
            self.assertTrue(appended_rows(a, prior, until=prior, extra=[b]).empty)
            manifest["sha256"].clear()
            with self.assertRaises(ValueError):
                target_files(folder, manifest, "ota")

    @unittest.skipUnless(find_spec("torch") and find_spec("sklearn"), "install the training dependencies")
    def test_thinning_preserves_size_and_leaves_shared_topologies_alone(self):
        from audit_variant_impact import representatives, treatment

        names = ["first", "other", "larger", "shared"]
        cells = [SimpleNamespace(kind="biasref", topology=t, pdk="sky130", ids=range(8),
                                 splits=np.repeat("train", 8)) for t in names]
        graphs = {t: {"instances": {"1": {"model": "pmos"}}} for t in names}
        graphs["larger"]["instances"]["2"] = {"model": "nmos"}
        roster = pd.DataFrame(dict(category="biasref", topology=[*names, "shared"],
                                   pdk=["sky130"] * 4 + [KIT], train=8, validation=2, test=2))
        mapping = representatives(cells, roster, graphs, 7)
        self.assertEqual(mapping[0], mapping[1])
        self.assertEqual(mapping[2], 2)
        self.assertNotIn(3, mapping)
        self.assertEqual(treatment(cells, "gainstage", mapping), list(range(4)))
        self.assertEqual(treatment(cells, "biasref", mapping), [mapping[0], mapping[0], 2, 3])
        self.assertEqual(treatment(cells, "omit_gainstage", mapping), list(range(4)))
        self.assertEqual(treatment(cells, "omit_biasref", mapping), [])

    @unittest.skipUnless(find_spec("torch") and find_spec("sklearn"), "install the training dependencies")
    def test_paired_audit_keeps_both_studies_and_all_seed_results(self):
        from anakim.dataset.extension import QUALITY_PARENTS
        from anakim.evaluation.focus import require_panel
        from report_variant_impact import ARMS, INDEPENDENT, SEEDS, paired_effects
        from report_precision import same_population

        folder = ROOT / "docs/dataset/variants"
        report = read(folder / "audit.json")
        self.assertEqual(report["manifests"], QUALITY_PARENTS)
        self.assertEqual(report["queries"], digest(ROOT / "docs/performance/challenge/queries.json"))
        for name, pin in report["sha256"].items():
            self.assertEqual(digest(folder / name), pin)
        metrics = pd.read_csv(folder / "metrics.csv.gz", float_precision="round_trip")
        groups = metrics.groupby(["axis", "seed", "method"])
        self.assertEqual(set(groups.groups), {(a, s, m) for a in INDEPENDENT for s in SEEDS for m in ARMS})
        for _, frame in groups:
            require_panel(frame)
        same_population(metrics.assign(run=groups.ngroup()), "run")
        paired, summary = paired_effects(metrics)
        for expected, filename in ((paired, "paired.csv"), (summary, "effects.csv")):
            pd.testing.assert_frame_equal(pd.read_csv(folder / filename), expected, check_dtype=False,
                                          atol=1e-9, rtol=1e-9)


if __name__ == "__main__":
    unittest.main()
