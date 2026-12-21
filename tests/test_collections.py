"""Guard frozen holdouts, physical bindings and the boundaries of the system checks."""

from collections import Counter
import csv
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

from anakim.dataset import systems
from anakim.dataset.phase1 import check_files
from anakim.dataset.quality import check_candidates, connectivity, table
from anakim.dataset.release import read
from anakim.design.expansion import candidates, circuit
from anakim.design.systems import hierarchy, system
from anakim.design.transient import render_dut
from anakim.performance.benches import agrees, metrics

BASE = ROOT / "data/releases/phase1-v2"
SUPPLEMENT = ROOT / "data/releases/phase1-v3"
SYSTEMS = ROOT / "data/releases/phase5-v1"
CONFIG = read(ROOT / "configs/spaces/collection.json")
PHASE5 = read(ROOT / "configs/spaces/phase5.json")
MODELS = read(BASE / "models.json")


class CollectionTests(unittest.TestCase):
    def test_new_variants_change_connectivity_and_trace_to_pinned_sources(self) -> None:
        old = read(BASE / "graphs.json")
        graphs = read(SUPPLEMENT / "graphs.json")
        config = read(ROOT / "configs/spaces/transient.json")
        self.assertEqual(len({connectivity(g) for g in graphs.values()}), 30)
        self.assertTrue(old.items() <= graphs.items())
        for kind, tops in CONFIG["topologies"].items():
            self.assertEqual(len(set(tops)-old.keys()), 2)
            for top in tops:
                graph, dut, bench = circuit(ROOT, kind, top, config)
                self.assertEqual(graph, graphs[top])
                self.assertIn(f" {top}\n", bench)
                for model in MODELS.values():
                    self.assertNotIn("${", render_dut(dut, graph, model))
        with (ROOT / "docs/circuit-sources.csv").open() as stream:
            sources = list(csv.DictReader(stream))
        new = (graphs.keys()-old.keys()) | {s["topology"] for s in PHASE5["classes"].values()}
        interfaces = read(ROOT / "configs/spaces/phase5-v3.json")
        for kind, spec in interfaces["classes"].items():
            new.update([spec["topology"], *interfaces["variants"][kind]])
        self.assertEqual({r["topology"] for r in sources}, new)
        for r in sources:
            self.assertRegex(r["source"], r"/blob/[0-9a-f]{40}/|zenodo.org/records/21759759/")
            self.assertRegex(r["source_sha256"], r"^[0-9a-f]{64}$")
            self.assertTrue(r["upstream_license"])

    def test_additions_preserve_parent_groups_and_only_count_selected_measurements(self) -> None:
        manifest = read(SUPPLEMENT / "manifest.json")
        check_files(SUPPLEMENT, manifest)
        check_files(ROOT, {"sha256": manifest["inputs_sha256"]})
        check_candidates(SUPPLEMENT)
        self.assertEqual(manifest["candidates_including_base"], 30*6*4096)
        self.assertEqual(manifest["added_candidates"], 30*6*4096-300000)
        self.assertEqual(manifest["observations"], 30*6*128*3)
        self.assertEqual(manifest["splits"], {"train": 21600, "test": 960, "validation": 480})
        coverage = list(table(SUPPLEMENT, "coverage"))
        self.assertEqual(len(coverage), 180)
        for cell in coverage:
            self.assertEqual(int(cell["functional"])+int(cell["nonfunctional"]), 384)

    def test_full_ota_grid_keeps_multiplicity_inside_group_identity(self) -> None:
        graph = read(SUPPLEMENT / "graphs.json")["telescopic"]
        pilot = read(ROOT / "configs/pilot.json")
        space = read(ROOT / "configs/spaces/transient.json")
        rows = candidates(ROOT, CONFIG, pilot, space, graph, "asap7", MODELS["asap7"], [], 0.4)
        self.assertEqual(Counter(d["split"] for d in rows[:128]), {"train": 104, "test": 16, "validation": 8})
        self.assertEqual(Counter(d["split"] for d in rows), {"train": 3328, "test": 512, "validation": 256})
        triples = {tuple(p[f]*p["m"+f] for f in ("inp", "mir", "tail")) for p in (r["parameters"] for r in rows)}
        self.assertEqual(len(triples), 4096)


class SystemTests(unittest.TestCase):
    def test_repeated_children_share_sizing_but_keep_internal_nets_private(self) -> None:
        graph, dut, _ = system(ROOT, "adc", PHASE5)
        self.assertEqual(len(graph["blocks"]), 3)
        leaves = graph["instances"]
        for n in range(1, 8):
            prefix = f"Xc{n}."
            self.assertEqual(leaves[prefix+"Xbuf.1"]["terminals"]["g"], prefix+"raw")
            self.assertEqual(leaves[prefix+"Xbuf.2"]["terminals"]["d"], f"t{n}")
            self.assertEqual(leaves[prefix+"Ecomp"]["control_nets"], [f"r{n}", "vdd", "vin"])
        self.assertNotIn("Vin", leaves)
        with self.assertRaisesRegex(ValueError, "pin mismatch"):
            hierarchy("adc", PHASE5["classes"]["adc"], dut.replace("Xc1 vin", "Xc1"))

    def test_converter_keeps_finite_values_when_the_output_has_not_settled(self) -> None:
        raw = dict(early_v=0.49, avg_v=0.5, high_v=0.52, low_v=0.48, fly_v=0.5, i_vdd=-1e-4)
        result = metrics("converter", raw, 1)
        self.assertEqual(result["functionality"], "functional")
        failure = metrics("converter", dict(raw, early_v=0.3), 1)
        self.assertEqual(failure["functionality"], "nonfunctional")
        self.assertEqual(failure["ratio"], 0.5)
        self.assertEqual(failure["specification"], "not_run")
        self.assertFalse(agrees("converter", 1, raw, dict(raw, i_vdd=-2e-4)))

    def test_every_code_must_pass_including_the_midscale_carry(self) -> None:
        raw = {f"d{i}_v": i/8 for i in range(8)} | {"mid_v": 1.0}
        for kind in ("adc", "dac"):
            self.assertEqual(metrics(kind, raw, 1)["max_error_lsb"], 0)
            stuck = metrics(kind, dict(raw, d4_v=3/8), 1)
            self.assertEqual(stuck["functionality"], "nonfunctional")
            self.assertEqual(stuck["min_step_lsb"], 0)

    def test_two_tone_response_and_signed_gain(self) -> None:
        tone = dict(pass_v=0.035, stop_v=0.003, band_v=0.01)
        self.assertEqual(metrics("filter", tone, 1)["functionality"], "functional")
        self.assertEqual(metrics("filter", dict(tone, stop_v=0.035), 1)["functionality"], "nonfunctional")
        bridge = dict(bridge_v=0.01, preamp_v=0.02, before_v=0.4, after_v=0.6)
        self.assertAlmostEqual(metrics("sensor", bridge, 1)["step_gain"], 10)
        self.assertEqual(metrics("sensor", dict(bridge, after_v=0.3), 1)["functionality"], "nonfunctional")
        diff = dict(stage_v=0.01, before_v=-0.05, after_v=0.05, pos_v=0.55, neg_v=0.5)
        self.assertAlmostEqual(metrics("differential", diff, 1)["common_mode_v"], 0.525)
        self.assertEqual(metrics("differential", dict(diff, stage_v=-0.01), 1)["functionality"], "nonfunctional")

    def test_every_system_measurement_has_a_matching_design_pvt_and_device_curve(self) -> None:
        systems.verify(ROOT, SYSTEMS)
        self.assertEqual(len(list(table(SYSTEMS, "coverage"))), 36)
        self.assertEqual(read(SYSTEMS / "manifest.json")["observations"], 6*6*32*3)
