"""Check the Phase 5 candidate population independently of the HSPICE sample."""

from collections import Counter, defaultdict
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

from anakim.dataset import systems
from anakim.dataset.expansion import pending_rows
from anakim.dataset.quality import connectivity, table
from anakim.dataset.release import read
from anakim.design.systems import configuration, designs, system, topologies
from anakim.design.transient import render_dut
from anakim.performance.interfaces import agrees, metrics

BASE = ROOT / "data/releases/phase5-v2"
RELEASE = ROOT / "data/releases/phase5-v3"
CFG = configuration(ROOT, True, True)
MODELS = read(BASE / "models.json")


class InterfaceTests(unittest.TestCase):
    def test_physical_variants_share_each_bench_and_bind_all_six_processes(self) -> None:
        graphs = {}
        for name, (kind, _) in topologies(CFG).items():
            graph, dut, bench = system(ROOT, kind, CFG, name)
            base, _, stimulus = system(ROOT, kind, CFG)
            self.assertEqual(graph["ports"], base["ports"])
            self.assertEqual(bench, stimulus.replace(base["cluster"], name))
            for model in MODELS.values():
                self.assertNotIn("${", render_dut(dut, graph, model))
            graphs[name] = graph
        self.assertEqual(Counter(g["class"] for g in graphs.values()), dict.fromkeys(CFG["classes"], 3))
        self.assertEqual(len({connectivity(g) for g in graphs.values()}), 30)
        self.assertTrue(read(BASE / "graphs.json").items() <= graphs.items())
        self.assertEqual(graphs["t_switch_mux"]["instances"]["Xb.5"]["terminals"]["g"], "selb")
        self.assertEqual(graphs["n_latch"]["instances"]["Xregen.1"]["terminals"]["g"], "om")

    def test_hold_must_follow_input_then_isolate_both_levels(self) -> None:
        held = dict(low_v=0.25, high_v=0.74, track_v=0.75, initial_v=0.75, i_vdd=-1e-6)
        result = metrics("sampler", held, 1)
        self.assertAlmostEqual(result["droop_v"], 0.01)
        self.assertEqual(result["functionality"], "functional")
        for field in ("low_v", "track_v", "high_v", "initial_v"):
            failed = metrics("sampler", dict(held, **{field: 0.5}), 1)
            self.assertEqual(failed["functionality"], "nonfunctional")
            self.assertEqual(failed["supply_power_w"], 1e-6)
            self.assertEqual(failed["specification"], "not_run")

    def test_mux_must_return_to_the_first_channel(self) -> None:
        raw = dict(before_v=0.4, branch_v=1.6, high_v=1.6, low_v=0.4, i_vdd=-1e-6)
        self.assertAlmostEqual(metrics("mux", raw, 2)["step_gain"], 1.0)
        self.assertEqual(metrics("mux", raw, 2)["functionality"], "functional")
        self.assertEqual(metrics("mux", dict(raw, low_v=1.6), 2)["functionality"], "nonfunctional")

    def test_latch_needs_opposite_decisions_and_a_clean_reset(self) -> None:
        raw = dict(negative_v=-0.5, positive_v=0.2, reset_v=0, tail_v=0.8, i_vdd=-2e-5)
        self.assertEqual(metrics("comparator", raw, 1)["decision_margin_v"], 0.2)
        self.assertEqual(metrics("comparator", raw, 1)["functionality"], "functional")
        self.assertEqual(metrics("comparator", dict(raw, reset_v=0.1), 1)["functionality"], "nonfunctional")
        self.assertEqual(metrics("comparator", dict(raw, negative_v=0.5), 1)["functionality"], "nonfunctional")
        # A raw difference inside tolerance must still fail when the decision changes.
        self.assertFalse(agrees("comparator", 1, raw, dict(raw, positive_v=0.1999999)))

    def test_pulse_area_survives_a_missing_crossing(self) -> None:
        raw = dict(rise_mean_v=0, fall_mean_v=0, high_v=0, low_v=0, internal_v=1, i_vdd=0)
        failed = metrics("delay", raw, 1)
        self.assertEqual(failed["rise_deficit_s"], 1e-8)
        self.assertEqual(failed["functionality"], "nonfunctional")
        result = metrics("delay", dict(raw, rise_mean_v=0.9, fall_mean_v=0.15, high_v=1, internal_v=0), 1)
        self.assertEqual(result["functionality"], "functional")
        self.assertAlmostEqual(result["fall_excess_s"]*1e9, 1.5)


class PopulationTests(unittest.TestCase):
    def test_remaining_sweeps_keep_holdouts_and_a_training_control_in_every_batch(self) -> None:
        graph, _, _ = system(ROOT, "sampler", CFG)
        pdk = "ihp_sg13g2"
        seed = topologies(CFG)["tg_hold"][1] + list(MODELS).index(pdk)
        space = read(ROOT / f"configs/spaces/ota_5t/{pdk}.json")
        rows = designs("sampler", CFG, graph, pdk, MODELS[pdk], space, seed)
        frozen = {r["design_id"]: r for r in table(RELEASE, "tg_hold_candidates") if r["pdk"] == pdk}
        expected = {did for did, r in frozen.items() if r["selected"] == "0"}
        pending = pending_rows(rows, frozen, CFG["measure_per_cell"])
        self.assertFalse(frozen)
        self.assertEqual({d["design_id"] for d in pending}, expected)
        self.assertEqual(Counter(d["split"] for d in pending), {"train": 3224, "validation": 248, "test": 496})
        pending.sort(key=lambda d: d["design_id"])
        limit = systems.remaining_limit("sampler", pdk)
        for start in range(0, len(pending), limit):
            self.assertIn("train", {d["split"] for d in pending[start:start+limit]})

    def test_select_lowest_hashes_within_split_before_simulation(self) -> None:
        graph, _, _ = system(ROOT, "sampler", CFG)
        space = read(ROOT / "configs/spaces/ota_5t/asap7.json")
        rows = designs("sampler", CFG, graph, "asap7", MODELS["asap7"], space, 123)
        self.assertEqual(len({d["group_id"] for d in rows}), 4096)
        self.assertEqual(Counter(d["split"] for d in rows), {"train": 3328, "validation": 256, "test": 512})
        for split, quota in (("train", 104), ("validation", 8), ("test", 16)):
            ranked = sorted(d["design_id"] for d in rows if d["split"] == split)
            self.assertEqual([d["design_id"] for d in rows[:128] if d["split"] == split], ranked[:quota])
        for start in range(0, 128, 32):
            self.assertIn("train", {d["split"] for d in rows[start:start+32]})

    def test_expansion_is_disjoint_from_all_old_groups_and_preserves_holdouts(self) -> None:
        previous = defaultdict(list)
        for d in read(BASE / "designs.json"):
            if d["pdk"] == "sky130":
                previous[d["topology_id"]].append(d)
        space = read(ROOT / "configs/spaces/ota_5t/sky130.json")
        for graph in read(BASE / "graphs.json").values():
            kind = graph["class"]
            original = previous[graph["topology_id"]]
            seed = topologies(CFG)[graph["cluster"]][1]
            rows = designs(kind, CFG, graph, "sky130", MODELS["sky130"], space, seed, original)
            self.assertEqual(rows[:128], original)
            self.assertEqual({r["split"] for r in rows[128:]}, {"train"})
            self.assertEqual(len({tuple(r["parameters"].values()) for r in rows}), 4096)

    def test_verified_release_counts_only_selected_rows(self) -> None:
        systems.verify(ROOT, RELEASE)
        manifest = read(RELEASE / "manifest.json")
        self.assertEqual(manifest["candidates"], 30*6*4096)
        self.assertEqual(manifest["candidate_splits"], {"train": 680040, "validation": 19080, "test": 38160})
        self.assertEqual(manifest["inherited_designs"], 13824)
        self.assertEqual(manifest["designs"], 30*6*128)
        self.assertEqual(manifest["observations"], 30*6*128*3)
        self.assertEqual(manifest["splits"], {"train": 19368, "validation": 1224, "test": 2448})
        cells = list(table(RELEASE, "coverage"))
        self.assertEqual(len(cells), 180)
        self.assertEqual({int(r["functional"])+int(r["nonfunctional"]) for r in cells}, {384})
