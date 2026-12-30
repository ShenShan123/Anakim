"""Balanced populations, repeated-block bindings and the array DC transfer protocol."""

from collections import Counter
from importlib.util import find_spec
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

from anakim.dataset.phases import PHASES, Dataset
from anakim.dataset.files import original_cells
from anakim.dataset.quality import connectivity as signature
from anakim.dataset.release import read
from anakim.design.scale import circuits, roster, tier, transistor_count
from anakim.design.transient import render_dut

if find_spec("pandas"):
    import numpy as np
    import pandas as pd
    from anakim.dataset.endpoints import ALL_PORTS, TEST_PDKS, PerformanceCell, coordinates
    from anakim.dataset.performance import SLOTS
    from anakim.dataset.scale import verify_scale
    from anakim.dataset.transfer import device_inputs, device_table, connectivity
    from anakim.evaluation.performance import balanced_cell
    from anakim.performance.arrays import check_transfer, transfer
    from anakim.simulation.scale import batches, candidates

CONFIG = read(ROOT / "configs/spaces/scale.json")
RELEASES = ROOT / "data/releases"


class TopologyTests(unittest.TestCase):
    def test_boundaries(self):
        self.assertEqual([tier(i) for i in (19, 21, 100, 101, 499, 500, 501)],
                         ["simple", "medium", "medium", "large", "large", "very_large", "very_large"])
        with self.assertRaises(ValueError):
            tier(20)

    def test_family_and_scale_counts_from_flattened_templates(self):
        models = read(RELEASES / "phase1/models.json")
        generated = {}
        families = Counter()
        for top, graph, path in circuits(ROOT, CONFIG):
            count = transistor_count(graph)
            families[graph["cluster"], tier(count)] += 1
            self.assertTrue(all(p.get("multiplicity", 1) == 1 for p in graph["instances"].values()))
            for model in models.values():
                self.assertNotIn("${", render_dut(path.read_text(), graph, model))
            generated[top] = graph
        self.assertEqual(len(generated), 24)
        self.assertEqual(len({signature(g) for g in generated.values()}), 24)
        self.assertEqual(Counter(k[1] for k in families), dict(medium=8, large=8, very_large=8))
        self.assertEqual(transistor_count(generated["flash_preamp_6b"]), 1 + 63*14)
        self.assertEqual(transistor_count(generated["string_tree_7b"]), 7*2 + 127*4)
        self.assertEqual(transistor_count(generated["string_stack_6b"]), 6*2 + 63*10)
        self.assertEqual(transistor_count(read(RELEASES / "phase1/graphs.json")["cmos_driver"]), 6)
        self.assertEqual(transistor_count(read(RELEASES / "phase1/graphs.json")["dual_pnp"]), 5)


@unittest.skipUnless(find_spec("pandas"), "requires pandas")
class ArrayTests(unittest.TestCase):
    def test_signed_gain_power_unknown_and_nonfunctional(self):
        raw = pd.DataFrame(dict(vminput=[.9, .5, np.nan], vcenter=.6, vpinput=.3,
                                i_minus=-2e-6, i_center=-3e-6, i_plus=-1e-6))
        result = transfer("shunt", raw, 1.)
        self.assertEqual(list(result.functionality), ["functional", "nonfunctional", "unknown"])
        self.assertAlmostEqual(result.dc_gain[0], -1.)
        self.assertAlmostEqual(result.midpoint_error_v[0], 0.)
        self.assertTrue(result.peak_power_w.eq(3e-6).all())
        joined = raw.join(result).assign(vdd_v=1.)
        check_transfer("shunt", joined)
        with self.assertRaises(ValueError):
            check_transfer("shunt", joined.assign(dc_gain=0.))

    def test_same_geometry_across_sizes_stays_together(self):
        model = read(RELEASES / "phase1/models.json")["asap7"]
        grids = [candidates(ROOT, CONFIG, g, "asap7", model)
                 for _, g, _ in circuits(ROOT, CONFIG) if g["cluster"] == "linearizer_mirror"]
        self.assertEqual(len(grids), 3)
        self.assertEqual(pd.concat(grids).design_id.nunique(), 432)
        self.assertTrue(pd.concat(grids).groupby("group_id").split.nunique().eq(1).all())
        self.assertEqual(grids[0].split.value_counts().to_dict(), dict(train=132, validation=4, test=8))

    def test_step_limit_changes_only_selected_condition_and_preserves_every_row(self):
        designs = pd.DataFrame({"design_id": range(144)})
        tasks = [("flash_dc", ("flash_preamp_6b", "freepdk3", "TT", temp, .8), [],
                  designs, ".option itl1=120", 0, {}) for temp in (-40, 25)]
        parts = list(batches(tasks, limit_step=["flash_preamp_6b", "freepdk3", "-40"]))
        for temp, size in [(-40, 6), (25, 24)]:
            chosen = [t for t in parts if t[1][3] == temp]
            self.assertEqual([t[5] for t in chosen], list(range(0, 144, size)))
            self.assertTrue(all(("dv=0.1" in t[4]) == (temp == -40) for t in chosen))
            pd.testing.assert_frame_equal(pd.concat([t[3] for t in chosen]), designs)
        with self.assertRaises(ValueError):
            list(batches(tasks, limit_step=["bad", "freepdk3", "-40"]))

    def test_balanced_selection_and_eligibility(self):
        for phase in PHASES:
            ds = Dataset(phase, RELEASES)
            graphs = ds.load("graphs")
            graphs.update({top: g for top, g, _ in circuits(ROOT, CONFIG)
                           if CONFIG["classes"][g["class"]]["phase"] == phase})
            # The frozen six-process roster predates the training-only ICsprout55 cells.
            cells = original_cells(ds)
            self.assertEqual(cells.pdk.nunique(), 6)
            chosen = roster(phase, graphs, CONFIG, ds.manifest["holdouts"], cells)["topologies"]
            self.assertEqual(chosen, ds.roster)
            self.assertEqual(Counter(d["scale"] for d in chosen.values()),
                             dict(simple=4, medium=4, large=4, very_large=4))
            train = {s["cluster"] for s in chosen.values() if not s["holdout"]}
            held = {s["cluster"] for s in chosen.values() if s["holdout"]}
            self.assertFalse(train & held)
            if phase == "phase5":
                self.assertIn("weighted_3b", chosen)
                self.assertNotIn("r2r_3b", chosen)
            with self.assertRaises(ValueError):
                roster(phase, graphs, dict(CONFIG, holdout_families=[]), ds.manifest["holdouts"], cells)

    def test_published_coverage_and_holdouts(self):
        for phase in PHASES:
            ds = Dataset(phase, RELEASES)
            verify_scale(ROOT, ds)
            classes = {s["category"] for s in ds.roster.values()}
            all_designs = pd.concat([ds.balanced(k, ["topology", "design_id", "pdk", "split", "temperature_c"])
                                     for k in classes])
            self.assertEqual(all_designs.design_id.nunique(), 16*6*144)
            self.assertTrue(all_designs.groupby("design_id").temperature_c.nunique().eq(3).all())
            unique = all_designs.drop_duplicates("design_id")
            held = unique.topology.map(lambda t: ds.roster[t]["holdout"])
            process = unique.pdk.isin(TEST_PDKS)
            scale = unique.topology.map(lambda t: ds.roster[t]["scale"])
            for s in ("simple", "medium", "large", "very_large"):
                self.assertEqual((~held & ~process & (unique.split == "train") & (scale == s)).sum(), 3*4*132)
                self.assertEqual((held & process & (unique.split == "test") & (scale == s)).sum(), 2*8)

    def test_large_graph_curves_and_support(self):
        ds = Dataset("phase5", RELEASES)
        graph = ds.load("graphs")["flash_preamp_6b"]
        table = ds.balanced("flash")
        rows = table[(table.topology == "flash_preamp_6b") & (table.pdk == "asap7") & (table.temperature_c == 25)]
        pt = ds.load("conditions")[rows.condition_id.iloc[0]]
        model = ds.load("models")["asap7"]
        lut = device_table(ds).loc[pt["device_condition_id"]]
        feat = device_inputs(rows, graph, model, lut)
        self.assertEqual(feat.shape, (144, 1012, 8))
        self.assertTrue((feat[:, :, 2].sum(axis=1) == 883).all())
        self.assertEqual(coordinates(rows, model, pt, "flash", multi=True, balanced=True).shape, (144, 86))
        index = list(graph["instances"])
        np.testing.assert_array_equal(feat[:, index.index("Xs0.1")], feat[:, index.index("Xs62.1")])
        self.assertFalse(np.array_equal(feat[:, index.index("Xs0.1")], feat[:, index.index("Xs0.3")]))
        cell = PerformanceCell("flash", "flash_preamp_6b", "asap7", "expansion",
                               rows.design_id.to_numpy(), rows.split.to_numpy(), [], connectivity(graph, ALL_PORTS),
                               np.zeros((3, 144, 86)), np.stack([feat]*3), np.zeros((3, 144, SLOTS)), True)
        trimmed = balanced_cell(cell, {"train": 100, "test": 5, "validation": 2})
        self.assertFalse(set(trimmed.support(7)) & set(trimmed.indices("test")))
        self.assertEqual(len(trimmed.indices("test")), 5)
