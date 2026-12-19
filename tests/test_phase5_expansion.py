"""Verify topology changes, held-out design identities and the full measurement budget."""

from collections import Counter, defaultdict
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

from anakim.dataset import systems
from anakim.dataset.quality import connectivity, table
from anakim.dataset.release import read
from anakim.design.systems import configuration, designs, system, topologies
from anakim.design.transient import measure_names, render_dut

BASE = ROOT / "data/releases/phase5-v1"
RELEASE = ROOT / "data/releases/phase5-v2"
CFG = configuration(ROOT, True)
MODELS = read(BASE / "models.json")


class VariantTests(unittest.TestCase):
    def test_each_category_has_three_physical_graphs_and_one_measurement_protocol(self) -> None:
        graphs = {}
        for top, (kind, _) in topologies(CFG).items():
            graph, dut, bench = system(ROOT, kind, CFG, top)
            original, _, baseline = system(ROOT, kind, CFG)
            self.assertEqual(graph["ports"], original["ports"])
            self.assertEqual(bench, baseline.replace(original["cluster"], top))
            self.assertEqual(measure_names(bench), measure_names(baseline))
            self.assertGreaterEqual(len(graph["blocks"]), 2)
            self.assertEqual(graph["blocks"][top]["ports"], graph["ports"])
            for model in MODELS.values():
                self.assertNotIn("${", render_dut(dut, graph, model))
            graphs[top] = graph
        self.assertEqual(Counter(g["class"] for g in graphs.values()), dict.fromkeys(CFG["classes"], 3))
        self.assertEqual(len({connectivity(g) for g in graphs.values()}), 18)
        self.assertTrue(read(BASE / "graphs.json").items() <= graphs.items())

    def test_block_roles_distinguish_architectures_even_with_the_same_ports(self) -> None:
        subrange = system(ROOT, "adc", CFG, "subranging_3b")[0]["instances"]
        self.assertIn("t4", subrange["Eres"]["control_nets"])
        for i in range(1, 4):
            self.assertIn("residue", subrange[f"Xc{i}.Ecomp"]["control_nets"])
        converter = system(ROOT, "converter", CFG, "interleaved_2to1")[0]["instances"]
        self.assertEqual(converter["Xhi.1"]["terminals"]["g"], "a")
        self.assertEqual(converter["Xhi2.1"]["terminals"]["g"], "b")
        self.assertNotEqual(converter["Cf"]["terminals"], converter["Cf2"]["terminals"])

    def test_all_parent_assignments_are_the_unchanged_sobol_prefix(self) -> None:
        originals = defaultdict(list)
        for row in read(BASE / "designs.json"):
            originals[row["topology_id"], row["pdk"]].append(row)
        groups = set()
        for top, (kind, seed) in topologies(CFG).items():
            graph = system(ROOT, kind, CFG, top)[0]
            for i, (pdk, model) in enumerate(MODELS.items()):
                space = read(ROOT / f"configs/spaces/ota_5t/{pdk}.json")
                rows = designs(kind, CFG, graph, pdk, model, space, seed+i)
                old = originals.pop((graph["topology_id"], pdk), [])
                self.assertEqual(rows[:len(old)], old)
                counts = Counter(d["split"] for d in rows)
                self.assertEqual(counts, {"train": 122, "validation": 2, "test": 4} if old else
                                 {"train": 104, "validation": 8, "test": 16})
                groups.update(r["group_id"] for r in rows)
        self.assertFalse(originals)
        self.assertEqual(len(groups), 18*6*128)

    def test_accepted_system_rows_and_costs_cover_all_variants(self) -> None:
        systems.verify(ROOT, RELEASE)
        manifest = read(RELEASE / "manifest.json")
        self.assertEqual(manifest["designs"], 13824)
        self.assertEqual(manifest["observations"], 41472)
        self.assertEqual(manifest["splits"], {"train": 11880, "validation": 648, "test": 1296})
        summary = list(table(RELEASE, "coverage"))
        self.assertEqual(len({(r["topology"], r["pdk"]) for r in summary}), 108)
        for row in summary:
            self.assertEqual(int(row["functional"])+int(row["nonfunctional"]), 384)
            self.assertGreater(float(row["job_seconds"]), 0)
