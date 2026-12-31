"""Check the split-free catalog and qualification of each seven-process panel."""

from importlib.util import find_spec
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT / "src"), str(ROOT / "scripts")]

AVAILABLE = all(find_spec(p) for p in ("numpy", "pandas", "scipy"))
if AVAILABLE:
    import pandas as pd
    from anakim.dataset import Dataset
    from anakim.dataset.endpoints import TEST_PDKS
    from anakim.dataset.files import read
    from anakim.dataset.joint import MANIFESTS
    from anakim.dataset.phases import TRANSFER_HOLDOUTS
    from anakim.dataset.unified import CELL, qualify, split_ids
    from anakim.pdk.catalog import digest
    from report_tuning import POINT, candidates, consistent, exclusion, parse_table
    from unify_dataset import fill_measurements, panel_ids
    from report_companions import recover
    from search_ports import search_rows
    from anakim.simulation.performance import slew_endpoints


@unittest.skipUnless(AVAILABLE, "install dataset dependencies")
class QualificationTests(unittest.TestCase):
    def test_thresholds_apply_per_topology_across_seven_distinct_kits(self):
        kits = list("abcdefg")
        good = pd.DataFrame(dict(category="ota", topology="A", pdk=kits, designs=1, candidate_id=kits,
                                 working=True, original_working=[True] * 4 + [False] * 3, full_pass=[True] * 3 + [False] * 4))
        short = good.assign(topology="B", full_pass=[True] * 2 + [False] * 5)
        basic = good.assign(topology="C", original_working=good.full_pass)
        gap = good.assign(topology="D")
        gap.loc[6, ["candidate_id", "working"]] = [None, False]
        data = pd.concat([good, short, basic, gap], ignore_index=True)
        totals = qualify(data, kits)
        self.assertEqual(totals.qualified.tolist(), [True, False, False, False])
        self.assertEqual(totals.gaps.tolist(), ["", "", "", "g"])
        for bad in (good.iloc[:-1], good.assign(pdk="a"), good.assign(full_pass=True)):
            with self.assertRaises(ValueError):
                qualify(bad, kits)

    def test_withheld_cluster_and_process_are_independent(self):
        graphs = {top: {"cluster": top} for top in TRANSFER_HOLDOUTS.values()}
        graphs.update(sibling={"cluster": "shunt_trim"}, plain={"cluster": "other"})
        designs = pd.DataFrame(dict(topology=["sibling", "plain", "shunt_trim", "shunt_trim", "shunt_trim"],
                                    pdk=["sky130", "asap7", "asap7", "freepdk3", "sky130"], design_id=list("abcde")))
        panel = designs.iloc[2:4].assign(role=["support", "query"])

        def roles(axis):
            return split_ids(designs, axis, panel, graphs, TEST_PDKS).split_id.tolist()
        self.assertEqual(roles("technology"), ["source", "held_out", "support", "query", "source"])
        self.assertEqual(roles("topology"), ["held_out", "source", "support", "query", "held_out"])
        with self.assertRaises(ValueError):
            roles("joint")
        with self.assertRaises(ValueError):
            split_ids(designs, "technology", designs.head(1).assign(role="query"), graphs, TEST_PDKS)

    def test_one_setting_must_reproduce_at_all_three_points(self):
        data = pd.DataFrame(dict(category="gainstage", topology="a", pdk="asap7", row=[1] * 3 + [2] * 3,
                                 temperature_c=[-40, 25, 125] * 2, vdd_v=.7, raw=[{"v_pre": .2}] * 6,
                                 working=[True, True, False, True, True, True], original_working=True,
                                 full_pass=[True] * 3 + [False] * 3)).set_index(POINT)
        self.assertEqual(list(candidates(consistent(data, data)).values()), [2])
        changed = data.copy()
        changed.iat[4, changed.columns.get_loc("raw")] = {"v_pre": .25}
        self.assertFalse(candidates(consistent(data, changed)))
        self.assertFalse(candidates(consistent(data, data.iloc[:-1])))

    def test_only_improvements_on_existing_cells_advance(self):
        rows = pd.DataFrame(dict(category="gainstage", topology="stage", pdk="asap7", row=[1]*3 + [2]*3,
                                 temperature_c=[-40, 25, 125]*2, working=True, original_working=True,
                                 full_pass=[True, True, False] + [False]*3)).set_index(POINT)
        jobs = [dict(category="gainstage", pdk="asap7", cells=[dict(top="stage", goal="full")])]
        self.assertTrue(candidates(rows))
        self.assertFalse(candidates(rows, jobs))
        rows.loc[rows.index.get_level_values("row") == 2, "full_pass"] = True
        self.assertEqual(list(candidates(rows, jobs).values()), [2])

    def test_sizing_search_is_reproducible_and_skips_the_current_design(self):
        parent = dict(width=1, mir=3, vb=.4)
        args = ("passbank", "stage", "asap7", list(parent), 40, parent)
        rows = search_rows(*args)
        self.assertEqual(search_rows(*args), rows)
        self.assertNotIn(parent, rows)
        self.assertEqual(len(rows), 40)

    def test_companions_preserve_existing_values_and_check_geometry_and_temperature(self):
        rows = pd.DataFrame(dict(design_id="A", topology="stage", pdk="asap7", width=2,
                                 temperature_c=[-40, 25, 125], gain_db=[0., None, None]))
        roster = pd.DataFrame([dict(design_id="A", topology="stage", pdk="asap7", sizing='{"width":2}')])
        extra = rows.iloc[[2, 0]].set_index(["design_id", "temperature_c"])[["gain_db"]].copy()
        extra["gain_db"] = [24., 2.]
        fill_measurements("opamp", rows, extra, roster, ["width"])
        self.assertEqual(rows.gain_db.dropna().tolist(), [0., 24.])
        with self.assertRaisesRegex(ValueError, "sizing"):
            fill_measurements("opamp", rows, extra, roster.assign(sizing='{"width":3}'), ["width"])
        with self.assertRaisesRegex(ValueError, "point"):
            fill_measurements("opamp", rows, extra.rename(index={125: 126}), roster, ["width"])

    def test_printed_endpoint_rounding_is_bounded(self):
        log = (" row_id= 1\n fall_s= 1.3114224443e-07  targ= 2.0171979858e-05   trig= 2.0040837614e-05\n")
        rows = {1: {"fall_s": 1.311422444e-7}}
        self.assertEqual(slew_endpoints(log, rows, "test"), rows)
        with self.assertRaisesRegex(ValueError, "inconsistent"):
            slew_endpoints(log.replace("9858e", "9868e"), rows, "test")

    def test_table_needs_correct_case_order_and_printed_values(self):
        text = "header\ntitle\nrow_id cell_id used_width v_pre temper alter#\n1 3 12 .2 25 3\n"
        log = " row_id= 1\n cell_id= 3\n used_width= 12\n v_pre= 0.2\n"

        def parse(raw, printed, number=3):
            return parse_table(raw, printed, {1: dict(width=12)}, ["cell_id", "used_width", "v_pre"], 25, (), number)
        self.assertEqual(parse(text, log), {1: {"v_pre": .2}})
        for args in [(text, log, 2), (text, log.replace("0.2", "0.3")), (text.replace("25 3", "27 3"), log)]:
            with self.assertRaises(ValueError):
                parse(*args)
        for phrase in ("**error**", "rebuilding matrix", "it did converge to a gmindc", "autoconvergence is invoked"):
            self.assertTrue(exclusion(phrase + " job concluded job ended"))


@unittest.skipUnless(AVAILABLE, "install dataset dependencies")
class UnifiedReleaseTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.ds = Dataset(root=ROOT / "data/releases")
        cls.evidence = ROOT / "docs/dataset/ports"

    def test_all_original_cells_and_new_ports_are_accounted_for(self):
        ds = self.ds
        self.assertEqual(ds.manifest["sources"], MANIFESTS)
        self.assertEqual(ds.manifest["limits"], digest(ROOT / "configs/performance_limits.csv"))
        self.assertEqual((len(ds.categories), len(ds.topologies), len(ds.cells)), (42, 7109, 49763))
        coverage = pd.read_csv(self.evidence / "coverage.csv.gz").set_index(CELL)
        cells = ds.cells.set_index(CELL).sort_index()
        base = coverage.designs.reindex(cells.index).fillna(0)
        self.assertEqual(int(base.sum()), 2310184)
        ports = pd.concat([pd.read_csv(p, usecols=["design_id", "topology", "pdk"]).assign(
            category=p.name.split(".")[0]) for p in sorted((ds.folder / "ports").glob("*.csv.gz"))])
        self.assertTrue(ports.groupby("design_id").size().eq(3).all())
        added = ports.drop_duplicates().groupby(CELL).size().reindex(cells.index, fill_value=0)
        self.assertTrue((cells.designs - base).eq(added).all())
        self.assertEqual(len(ports), 3 * (ds.designs - base.sum()))
        self.assertEqual(ds.designs, cells.designs.sum())
        self.assertEqual(3 * ds.designs, ds.observation_count)
        self.assertTrue(cells.candidate_id.dropna().is_unique)
        missing = coverage[~coverage.measured].index
        self.assertTrue(cells.loc[missing].tried.ge(2).all())
        self.assertTrue(cells.loc[missing].groupby("pdk").size().gt(0).all())
        self.assertEqual(set(ds.load("graphs")), set(ds.topologies.topology))
        pd.testing.assert_frame_equal(qualify(ds.cells, ds.load("models")), ds.topologies)

    def test_all_eight_cells_are_included_and_have_the_original_support_and_query_ids(self):
        panel = pd.read_csv(self.ds.folder / "test_ids.csv.gz", dtype={"support_rank": "Int64"})
        pd.testing.assert_frame_equal(panel, panel_ids().reset_index(drop=True))
        self.assertEqual(panel.role.value_counts().to_dict(), {"query": 3696, "support": 800})
        archive = pd.read_csv(ROOT / "docs/performance/pretraining/holdouts.csv.gz")
        for kind, top in TRANSFER_HOLDOUTS.items():
            expected = archive[archive.topology.eq(top)]
            for kit in TEST_PDKS:
                cell = self.ds.cells.query("topology == @top and pdk == @kit")
                self.assertEqual(len(cell), 1)
                self.assertGreaterEqual(cell.designs.item(), expected.pdk.eq(kit).sum())
                self.assertTrue(cell.working.item())

    def test_qualified_view_is_exactly_one_design_per_process(self):
        ds = self.ds
        kind = "gainstage"
        samples = ds.samples(kind, qualified=True)
        self.assertEqual(list(samples.keys), ["design_id", "condition_id"])
        self.assertNotIn("split", samples.inputs)
        self.assertTrue(samples.keys.groupby("design_id").size().eq(3).all())
        names = ds.topologies.query("category == @kind and qualified").topology
        self.assertGreater(len(names), 0)
        self.assertEqual(len(samples.keys), len(names) * 21)
        self.assertEqual(set(samples.keys.design_id), set(ds.cells[ds.cells.topology.isin(names)].candidate_id))
        self.assertTrue(samples.inputs.groupby("topology").pdk.nunique().eq(7).all())
        self.assertTrue(samples.target_mask.equals(samples.targets.notna()))
        for axis in ("technology", "topology"):
            ids = ds.split_ids(kind, axis=axis)
            self.assertTrue(ids.design_id.is_unique)
            self.assertEqual(len(ids), ds.manifest["categories"][kind])
            if axis == "technology":
                self.assertFalse(ids[ids.split_id.eq("source")].pdk.isin(TEST_PDKS).any())
            else:
                self.assertTrue(ids.split_id.eq("source").all())

    def test_named_topologies_remain_visible_when_not_qualified(self):
        results = self.ds.topologies.set_index("topology")
        self.assertTrue(results.loc[["folded_cascode", "shunt_trim"], "qualified"].all())
        self.assertEqual(results.loc["nested_miller", ["working", "full_pass"]].tolist(), [7, 1])
        self.assertEqual(results.loc["pmos_input", "gaps"], "sky130")
        self.assertTrue(results.loc["ai_tx_match", "qualified"])
        self.assertTrue(results.loc["stacked_pair", "qualified"])
        samples = self.ds.samples("ldo", topology="pmos_input", pdk="sky130")
        cold = samples.inputs.temperature_c.eq(-40)
        error = samples.targets.loc[cold, "transient_error_v"]
        self.assertEqual(error.count(), 4096)
        self.assertTrue(error.gt(.12 * samples.inputs.loc[cold, "vdd_v"]).all())
        self.assertAlmostEqual(error.min(), .477, places=3)

    def test_registered_channel_lengths_and_device_measurements(self):
        ds = self.ds
        inputs = ds.samples("ota", topology="folded_cascode", pdk="sky130", qualified=True)
        self.assertEqual(len(inputs.inputs), 3)
        self.assertTrue(inputs.inputs.linp.eq(150).all())
        self.assertTrue(inputs.targets.gm_s.ge(1e-6).all())
        curves = ds.device_curves()
        sizing = inputs.inputs.iloc[0]
        extra = curves[(curves.pdk == "sky130") & curves["size"].eq(sizing.inp)
                       & curves.length_nm.eq(sizing.linp) & curves.copies.eq(sizing.minp)]
        self.assertEqual(len(extra), 3 * 2 * 5)
        self.assertTrue(inputs.target_mask.gain_db.all())
        self.assertTrue(inputs.target_mask.gm_span_s.equals(inputs.inputs.temperature_c.eq(25)))

    def test_screen_in_guide_counts_missing_cells_separately(self):
        guide = (ROOT / "docs/dataset.md").read_text()
        inventory = pd.read_csv(self.evidence / "coverage.csv.gz")
        cells = self.ds.cells.merge(inventory[CELL + ["measured"]], validate="one_to_one")
        for kit, group in [*cells.groupby("pdk"), ("Total", cells)]:
            missing = group[~group.measured]
            numbers = [len(missing), missing.working.sum(), missing.full_pass.sum(),
                       group.working.sum(), (~group.working).sum()]
            self.assertIn("| " + " | ".join(f"{n:,}" for n in numbers) + " |", guide, kit)
        self.assertIn(f"{self.ds.designs:,} designs", guide)
        self.assertIn(f"{self.ds.topologies.qualified.sum():,} topologies qualify", guide)

    def test_guide_lists_all_category_populations_and_qualification(self):
        guide = (ROOT / "docs/dataset.md").read_text().splitlines()
        audit = read(self.evidence / "tuning.json")
        categories = pd.DataFrame(audit["populations"]).set_index("category")
        for kind, group in self.ds.topologies.groupby("category"):
            line, = [line for line in guide if line.startswith(f"| `{kind}` |")]
            numbers = [int(n.strip().replace(",", "")) for n in line.split("|")[3:-1]]
            self.assertEqual(numbers, [group.designs.sum(), len(group), group.qualified.sum(),
                                       7 * len(group) - group.working.sum(), categories.loc[kind, "partial"]])

    def test_followup_covers_all_previous_gaps_and_partial_source_values(self):
        stats = read(self.evidence / "tuning.json")["round"]
        self.assertEqual(stats["search_cells"], 17224)
        self.assertEqual(stats["recovered"], self.ds.cells.working.sum() - 32539)
        self.assertGreater(stats["recovered"], 0)
        self.assertGreater(self.ds.topologies.qualified.sum(), 3657)
        self.assertEqual(stats["partial_source"], 331653)
        self.assertEqual(stats["source_blanks"], 95349234 - 93219436)
        self.assertGreater(stats["filled"], 0)
        self.assertGreater(stats["completed_ports"], 0)
        counts = pd.DataFrame(read(self.evidence / "tuning.json")["populations"])
        self.assertEqual(counts.partial.sum(), stats["partial_source"] + stats["partial_ports"] - stats["completed_ports"])
        self.assertEqual(counts.missing.sum(), stats["source_blanks"] + stats["port_blanks"] - stats["filled"])
        self.assertLessEqual(stats["source_designs_all"], stats["source_designs_checked"])
        self.assertLessEqual(stats["source_designs_checked"], stats["partial_source"])
        self.assertEqual(stats["source_checked"] + sum(stats["unverified"].values()), stats["source_blanks"])
        self.assertEqual(stats["newly_qualified"], self.ds.topologies.qualified.sum() - 3657)
        self.assertLessEqual(stats["finite_on_repeat"], stats["source_checked"])
        self.assertEqual(len(pd.read_csv(self.evidence / "companion/designs.csv")), 623)

    def test_companion_raw_results_replay_on_the_catalog_ids(self):
        for roster in self.evidence.glob("*/designs.csv"):
            readings = recover(roster.parent)
            for kind, group in pd.read_csv(roster).groupby("category"):
                table = pd.read_csv(self.ds.folder / "ports" / f"{kind}.csv.gz", float_precision="round_trip")
                current = table[table.design_id.isin(group.design_id)].set_index(["design_id", "temperature_c"])
                self.assertEqual(len(current), 3 * len(group))
                for name in set(self.ds.targets(kind)).intersection(readings):
                    values = readings[name].reindex(current.index).dropna()
                    if kind == "voltageamp" and name != "bw_hz":
                        continue  # Earlier AC readings stay attached to their original observations.
                    pd.testing.assert_series_equal(values, current.loc[values.index, name], check_exact=True)

    def test_simulation_and_catalog_pins(self):
        record = read(self.evidence / "tuning.json")
        self.assertEqual(record["catalog"], digest(self.ds.folder / "manifest.json"))
        for name, expected in record["sha256"].items():
            self.assertEqual(digest(self.evidence / name), expected, name)
        self.assertEqual(record["limits"], self.ds.manifest["limits"])
        self.assertEqual(record["queries"], digest(ROOT / "docs/performance/challenge/queries.json"))
        self.assertEqual(record["sources"], MANIFESTS)
        self.assertEqual(record["original_screen"], digest(self.evidence / "audit.json"))
        self.assertEqual(record["qualified"], self.ds.topologies.qualified.sum())
        self.assertEqual(sum(row["designs"] for row in record["populations"]), self.ds.designs)
        self.assertEqual(sum(row["candidates"] for row in record["populations"]), self.ds.cells.working.sum())
        self.assertEqual(record["all_seven"], self.ds.topologies.working.eq(7).sum())
        table = pd.read_csv(self.ds.folder / "coverage.csv")
        self.assertEqual(table.qualified.sum(), record["qualified"])
        self.assertEqual(table.topologies.sum(), len(self.ds.topologies))
