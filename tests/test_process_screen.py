"""Offline checks for the process audit, validation decision and out-of-study sizing trials."""

from importlib.util import find_spec
import json
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
from types import SimpleNamespace
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT / "src"), str(ROOT / "scripts")]

from check_project import changed_guides, inventory

AVAILABLE = all(find_spec(p) for p in ("torch", "numpy", "pandas", "scipy", "sklearn"))
if AVAILABLE:
    import numpy as np
    import pandas as pd
    from anakim.dataset.files import read
    from anakim.dataset.focus import INDEPENDENT
    from anakim.dataset.operation import require_quality
    from anakim.evaluation.accuracy import passes
    from anakim.simulation.screen import check_sizes, draw, evaluate, grids
    from audit_processes import shortlist
    from audit_variant_impact import representatives
    from port_topologies import combine
    from report_ports import trials, unpack
    from report_variant_impact import paired_effects, prefer_reduced, proportional_sample
    from screen_processes import pilot_cells


class ProjectChecks(unittest.TestCase):
    def test_document_inventory_includes_nested_rules_and_skill_bytes(self):
        with TemporaryDirectory() as tmp:
            folder = Path(tmp)
            files = [Path(p) for p in ["AGENTS.md", "a/.cursorrules", "README.md", ".agents/a/SKILL.md"]]
            for p in files:
                (folder / p).parent.mkdir(parents=True, exist_ok=True)
                (folder / p).write_bytes("≤".encode())
            self.assertEqual({p: (size, kind) for p, size, kind in inventory(folder, files)},
                             dict(zip(files, [(3, "rule"), (3, "rule"), (3, "document"), (3, "skill")])))

    def test_dataset_diffs_require_the_guide(self):
        self.assertEqual(len(list(changed_guides({"src/anakim/training/paired.py"}))), 2)
        changed = {"docs/plan.md", "docs/CHANGELOG.md", "data/releases/phase1/cells.csv"}
        self.assertEqual(len(list(changed_guides(changed))), 1)
        self.assertFalse(list(changed_guides(changed | {"docs/dataset.md"})))
        self.assertFalse(list(changed_guides(set())))


@unittest.skipUnless(AVAILABLE, "install training dependencies")
class ScreenTests(unittest.TestCase):
    def test_only_ranked_supports_can_seed_target_cells(self):
        status = pd.DataFrame(dict(topology="nested_miller", pdk=["freepdk3"] * 4 + ["sky130"],
                                   split=["test", "train", "train", "validation", "train"],
                                   design_id=list("abcde"), working=True, original_working=True,
                                   full_pass=[True, True, False, True, False], points=3,
                                   missing_metrics=0, outside_limits=[0, 0, 1, 0, 1]))
        best, _ = shortlist(status, {"a", "c", "d"})
        self.assertEqual(set(best.design_id), {"c", "e"})

    def test_pilots_only_use_sky_only_training_counts(self):
        data = pd.DataFrame(dict(category="gainstage", topology=["shared", "shared", "a", "b"],
                                 pdk=["sky130", "asap7", "sky130", "sky130"], measured=True,
                                 train_working=[8, 8, 1, 2], train_full_pass=[8, 8, 1, 0]))
        self.assertEqual(pilot_cells(data).topology.tolist(), ["b"])

    def test_check_every_temperature_on_one_sizing(self):
        jobs = [dict(pdk="asap7", names=["a"], sizes=[dict(width=1), dict(width=2)], category="opamp")]
        readings = pd.DataFrame(dict(pdk="asap7", topology="a", row=[1, 1, 2, 2, 2],
                                     temperature_c=[-40, 25, -40, 25, 125], working=True,
                                     original_working=False, checked=[True, True, False, True, True],
                                     limits_tested=False, limits_passed=False))
        result = trials(jobs, readings)
        self.assertEqual(result.working.tolist(), [2, 2])
        with self.assertRaises(ValueError):
            trials(jobs, pd.concat([readings, readings.head(1)]))

    def test_fine_step_ringing_is_not_a_pass(self):
        raw = pd.DataFrame(dict(before_v=[.48, .48], after_v=.56, low_v=[.55, .43],
                                high_v=[.57, .63], i_vdd=-1e-6))
        result = evaluate("opamp", raw, .8)
        self.assertEqual(result.working.tolist(), [True, False])
        self.assertEqual(result.original_working.tolist(), [False, False])

    def test_grouped_fixtures_keep_global_tones_and_private_nodes(self):
        def deck(name, kit):
            return (f".subckt {name} x\n.ends {name}\nVsup out 0 1\n.DATA candidates rid width\n"
                    ".ENDDATA\nVrefas refas 0 1\n.measure tran row_id param='rid'\n"
                    ".measure tran tone avg par('v(out)*v(refas)') from=0 to=1n\n.end\n", ["width"], "tran")
        source, _, _ = combine(SimpleNamespace(deck=deck), ["a", "b"], "asap7")
        self.assertIn("v(xf1.out)*v(refas)", source)
        self.assertEqual(source.count("Vrefas refas"), 1)
        raw = unpack(["a", "b"], {1: dict(a1_tone=2., a0_tone=1.)})
        self.assertEqual(raw.tone.tolist(), [1., 2.])

    def test_draw_uses_legal_bias_and_pdk_sizes(self):
        fields = ["width", "mir", "vb"]
        for kit in ("icsprout55", "freepdk3", "asap7", "sky130", "ihp_sg13g2", "freepdk45", "gf180mcu"):
            grid, bounds = grids(ROOT, "samplebank", kit, fields)
            draws = draw(ROOT, "samplebank", "example", kit, fields, 64, 23)
            self.assertEqual(len({(r["width"], r["mir"]) for r in draws}), 64)
            check_sizes(ROOT, "samplebank", kit, fields, draws)
            for invalid in (dict(draws[0], vb=bounds[1]+.01), dict(draws[0], mir=.5), draws[0]):
                with self.assertRaises(ValueError):
                    check_sizes(ROOT, "samplebank", kit, fields, [draws[0], invalid])
            for r in draws:
                self.assertTrue(bounds[0] <= r["vb"] <= bounds[1])
                self.assertTrue(r["width"] in grid["width"] and r["mir"] in grid["mir"])

    def test_proportional_sampling_keeps_size_strata_and_exposure(self):
        names = [f"top{i}" for i in range(41)]
        cells = [SimpleNamespace(kind="gainstage", topology=t, pdk="sky130", ids=range(8),
                                 splits=np.repeat("train", 8)) for t in names]
        graphs = {t: {"instances": {"1": {"model": "pmos"}}} for t in names}
        roster = pd.DataFrame(dict(category="gainstage", topology=names, pdk="sky130", train=8,
                                   validation=2, test=2))
        mapping = representatives(cells, roster, graphs, 20261221, proportional=True)
        self.assertEqual(sorted(pd.Series(mapping).value_counts()), [13, 14, 14])
        self.assertTrue(all(mapping[i] == i for i in set(mapping.values())))

    def test_improvement_on_both_validations_is_required(self):
        scores = pd.DataFrame(dict(axis=[*INDEPENDENT, *INDEPENDENT], split=["validation"]*2+["test"]*2,
                                   full_passes=10, other_passes=[10, 11, 22, 30], support=100, method="proportional"))
        self.assertFalse(prefer_reduced(scores))
        scores.loc[0, "other_passes"] = 11
        self.assertTrue(prefer_reduced(scores))
        with self.assertRaises(ValueError):
            prefer_reduced(scores.iloc[1:])

    def test_pass_requires_both_thresholds_at_once(self):
        scores = pd.DataFrame(dict(mape=[10., 10.1, 9.5, np.nan], r2=[.9, .92, .89, 1.]))
        self.assertEqual(passes(scores).tolist(), [True, False, False, False])

    def test_preliminary_passes_do_not_enter_the_confirmed_set(self):
        from report_candidates import by_category, combine, KITS
        pairs = pd.DataFrame(dict(category="gainstage", topology="a", pdk=list(KITS),
                                  measured=False, train_working=np.nan))
        selected = pd.DataFrame(columns=["category", "topology", "pdk", "strict", "source", "sizing"])
        scan = pairs.assign(row=1, sizing="{}", working=3, original_working=3, checked=3,
                            limits_tested=3, limits_passed=3)
        first = combine(pairs, selected, scan)
        self.assertTrue(first.status.eq("screen_only").all())
        self.assertEqual(by_category(first).all_seven.sum(), 1)
        scan.loc[0, ["checked", "working", "original_working", "limits_tested", "limits_passed"]] = 2
        second = combine(pairs, selected, scan)
        self.assertEqual(second.status.eq("incomplete").sum(), 1)
        self.assertEqual(by_category(second).all_seven.sum(), 0)


@unittest.skipUnless(AVAILABLE, "install training dependencies")
class PublishedScreenTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.root = ROOT / "docs/dataset/ports"
        cls.pairs = pd.read_csv(cls.root / "coverage.csv.gz")
        cls.choices = pd.read_csv(cls.root / "choices.csv.gz")
        cls.candidates = pd.read_csv(cls.root / "candidates.csv.gz")

    def test_all_pairs_and_released_counts(self):
        keys = ["category", "topology", "pdk"]
        inventory = pd.read_csv(ROOT / "docs/dataset/scales/topologies.csv")
        expected = inventory.drop(columns="designs").melt(id_vars=keys[:2], value_vars=sorted(set(self.pairs.pdk)),
                                  var_name="pdk", value_name="designs").set_index(keys)
        actual = self.pairs.set_index(keys, verify_integrity=True)
        self.assertEqual((len(actual), actual.measured.sum()), (49763, 8319))
        self.assertTrue(actual.rendered.all())
        self.assertTrue(actual.measured.eq(actual.designs.notna()).all())
        pd.testing.assert_series_equal(actual.designs.fillna(0).astype(int).sort_index(), expected.designs.sort_index())
        self.assertEqual(len(self.choices), actual.measured.sum())
        self.assertTrue(self.choices.split.eq("train").all())
        self.assertTrue(self.choices.set_index(keys).working.sort_index().equals(
            actual.loc[actual.measured, "train_working"].gt(0).sort_index()))
        for pdk, part in self.pairs[self.pairs.measured].groupby("pdk"):
            line = " | ".join(f"{int(x):,}" for x in (len(part), len(inventory)-len(part), part.working.gt(0).sum(),
                                                 part.full_pass.gt(0).sum(), part.full_pass.sum()))
            self.assertTrue(f"| {line} |" in (ROOT / "docs/dataset.md").read_text(), pdk)

    def test_single_runs_reproduce_from_raw_probes(self):
        from report_candidates import MODES
        for mode in ("baseline", *MODES):
            waves = pd.read_csv(self.root / f"{mode}-waves.csv.gz", float_precision="round_trip")
            for (kind, rail), rows in waves.groupby(["category", "vdd_v"]):
                raw = pd.DataFrame([json.loads(x) for x in rows.measurements])
                computed = evaluate(kind, raw, rail)
                for field in ("working", "original_working"):
                    np.testing.assert_array_equal(rows[field], computed[field])
                expected = [v[name] for v, name in zip(map(json.loads, rows.measurements), rows.metric)]
                np.testing.assert_array_equal(rows.measured, expected)
                tolerance = np.where(rows.signal.str.startswith("i("), 1e-11, 1e-6)
                np.testing.assert_array_equal(rows.agrees, np.isclose(rows.reconstructed, rows.measured,
                                                                      rtol=1e-3, atol=tolerance))

    def test_confirmed_designs_require_independent_agreement(self):
        from report_candidates import confirmed, CELL
        from anakim.dataset.phases import TRANSFER_HOLDOUTS
        from audit_processes import support_ids
        best, checks = confirmed(self.root)
        self.assertFalse((checks.accepted & ~(checks.working & checks.working_single & checks.agrees)).any())
        pd.testing.assert_frame_equal(self.candidates.fillna(""), best.sort_values(CELL).reset_index(drop=True).fillna(""))
        tested = self.candidates[self.candidates.pdk.isin(["asap7", "freepdk3"])]
        panel = tested[tested.topology.isin(TRANSFER_HOLDOUTS.values())]
        self.assertEqual((len(panel), panel.strict.sum(), panel.original.sum()), (8, 2, 7))
        self.assertTrue(set(panel.design_id.dropna()) <= support_ids())
        self.assertTrue(tested[tested.source.eq("baseline")].design_id.notna().all())
        self.assertFalse(self.candidates.loc[~self.candidates.source.isin(["baseline", "release"]), "strict"].any())

    def test_reference_supply_uses_the_whole_grid(self):
        from check_reference_supply import grid
        from anakim.dataset.specifications import limits
        space = read(ROOT / "configs/spaces/references.json")
        cold = pd.read_csv(self.root / "cold.csv")
        self.assertEqual(set(zip(cold.topology, cold.pdk)),
                         {(t, p) for t in space["circuits"] for p in ("asap7", "freepdk3")})
        self.assertEqual(len(cold), 16)
        rule, = [r for r in limits()["bandgap"] if r.metric == "min_supply_v"]
        for record in cold.itertuples():
            self.assertEqual(record.designs, len(grid(space, record.pdk)))
            self.assertEqual(record.temperature_c, -40)
            self.assertGreater(record.fraction, rule.maximum)
            self.assertEqual(record.passes, 0)
            self.assertAlmostEqual(record.limit_v, record.vdd_v*rule.maximum)

    def test_paired_validation_replay(self):
        from anakim.dataset.joint import MANIFESTS
        from anakim.evaluation.focus import require_panel
        from anakim.pdk.catalog import digest
        path = ROOT / "docs/dataset/variants/current"
        info = read(path / "audit.json")
        self.assertEqual(info["manifests"], MANIFESTS)
        for file, value in info["sha256"].items():
            self.assertEqual(digest(path / file), value)
        sample = pd.read_csv(path / "sample.csv.gz")
        expected = proportional_sample(pd.read_csv(path / "schematics.csv.gz")).reset_index(drop=True)
        pd.testing.assert_frame_equal(sample, expected)
        fits = pd.read_csv(path / "fits.csv")
        self.assertEqual(fits.checkpoint.nunique(), 12)
        for (axis, _), group in fits.groupby(["axis", "seed"]):
            sizes = group.set_index("method").designs
            self.assertEqual(sizes.full - sizes.proportional, (~sample.retained).sum()*8)
        require_quality(pd.read_csv(path / "quality.csv"))
        scores = pd.read_csv(path / "metrics.csv.gz")
        for _, panel in scores.groupby(["axis", "seed", "method"]):
            require_panel(panel)
        reference = pd.read_csv(ROOT / "docs/performance/full_transfer/metrics.csv.gz")
        replay = scores[scores.seed.eq(20261221) & scores.method.eq("full")].copy()
        replay["method"] = replay.axis
        keys = ["method", "split", "support", "category", "topology", "pdk", "metric"]
        pd.testing.assert_frame_equal(replay[reference.columns].set_index(keys).sort_index(),
                                      reference.set_index(keys).sort_index(), check_exact=True)
        _, effects = paired_effects(scores)
        self.assertEqual(set(effects.axis), set(INDEPENDENT))
        self.assertEqual(info["selected"], "proportional" if prefer_reduced(effects) else "full")
        pd.testing.assert_frame_equal(effects, pd.read_csv(path / "effects.csv"), rtol=1e-7, atol=1e-8,
                                      check_dtype=False)

    def test_seven_kit_results_recompute_from_every_trial(self):
        from xml.etree import ElementTree
        from anakim.dataset.joint import MANIFESTS
        from anakim.pdk.catalog import digest
        from report_candidates import by_category, combine, chart
        audit = read(self.root / "audit.json")
        self.assertEqual(audit["manifests"], MANIFESTS)
        self.assertEqual(audit["limits"], digest(ROOT / "configs/performance_limits.csv"))
        self.assertEqual(audit["queries"], digest(ROOT / "docs/performance/challenge/queries.json"))
        for filename, pin in audit["sha256"].items():
            self.assertEqual(digest(self.root / filename), pin)
        table = pd.read_csv(self.root / "trials.csv.gz")
        points = table[["working_-40C", "working_25C", "working_125C"]]
        self.assertTrue(points.isin([-1, 0, 1]).all().all())
        self.assertTrue(points.ne(-1).sum(axis=1).eq(table.checked).all())
        self.assertTrue(points.eq(1).sum(axis=1).eq(table.working).all())
        self.assertEqual((len(table), table.groupby(["topology", "pdk"]).ngroups), (270308, 44426))
        status = combine(self.pairs, self.candidates, table)
        stored = pd.read_csv(self.root / "status.csv.gz")
        pd.testing.assert_frame_equal(status.reset_index(drop=True), stored, check_dtype=False)
        categories = by_category(status)
        pd.testing.assert_frame_equal(categories, pd.read_csv(self.root / "categories.csv", index_col=0),
                                      check_names=False)
        self.assertEqual(chart(categories), (self.root / "operation.svg").read_text())
        ElementTree.parse(self.root / "operation.svg")
        logs = pd.read_csv(self.root / "runs.csv.gz")
        joins = pd.read_csv(self.root / "bindings.csv.gz")
        waves = pd.read_csv(self.root / "traces.csv.gz")
        self.assertFalse(joins.duplicated(["pdk", "topology", "temperature_c"]).any())
        self.assertTrue(logs.batch.is_unique)
        self.assertEqual(set(logs.batch), set(waves.batch))
        self.assertEqual(set(logs.batch), set(joins.batch))
        self.assertFalse(waves.duplicated(["batch", "row"]).any())
