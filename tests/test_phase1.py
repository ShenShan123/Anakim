"""Offline checks for the five-class dataset and the new simulator bindings."""

from collections import Counter
import csv
import json
import math
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

from anakim.dataset.ota import nominal_point, pilot_conditions
from anakim.dataset.phase1 import check_files, verify
from anakim.design.transient import load_circuit, measure_names, render_dut, transient_designs
from anakim.performance.transient import agrees, metrics
from anakim.simulation.sweep import render_sweep

PILOT = json.loads((ROOT / "configs/pilot.json").read_text())
CONFIG = json.loads((ROOT / "configs/spaces/transient.json").read_text())
MODELS = {n: json.loads((ROOT / f"configs/pdks/{n}.json").read_text()) for n in PILOT["ota_dc"]["pdks"]}
RELEASE = ROOT / "data/releases/phase1-v1"


class PhaseOneTests(unittest.TestCase):
    def test_typical_only_pdk_never_claims_fast_or_slow_corner(self) -> None:
        points = pilot_conditions(PILOT, MODELS, "test")
        self.assertEqual(len({p["condition_id"] for p in points}), 18)
        typical = [p for p in points if p["pdk"] == "freepdk3"]
        self.assertEqual({p["corner"] for p in typical}, {"TT"})
        self.assertEqual({p["temperature_c"] for p in typical}, {-40, 25, 125})
        self.assertEqual(sum(map(nominal_point, typical)), 1)
        with self.assertRaises(ValueError):
            pilot_conditions(dict(PILOT, ota_qualification=dict(PILOT["ota_qualification"], overrides={})),
                             MODELS, "test")

    def test_geometry_and_graph_bindings_for_every_transient_family(self) -> None:
        for kind in CONFIG["classes"]:
            graph, dut, bench = load_circuit(ROOT, kind, CONFIG)
            self.assertNotIn("Vsup", graph["instances"])
            self.assertIn("i_vdd", measure_names(bench))
            for name, pdk in MODELS.items():
                with self.subTest(kind=kind, pdk=name):
                    space = json.loads((ROOT / f"configs/spaces/ota_5t/{name}.json").read_text())
                    records = transient_designs(name, pdk, graph, space, CONFIG, PILOT)
                    self.assertEqual(len({r["group_id"] for r in records}), 256)
                    self.assertEqual(Counter(d["split"] for d in records),
                                     {"train": 208, "validation": 16, "test": 32})
                    netlist = render_dut(dut, graph, pdk)
                    self.assertNotIn("${", netlist)
                    for ident, binding in records[0]["bindings"].items():
                        line = next(line for line in netlist.splitlines() if line.startswith(ident + " "))
                        self.assertIn(binding["model"], line)
                        self.assertIn(pdk["geometry"].format(size=binding["size"]), line)
                    single = render_sweep(netlist + bench, {1: records[0]["parameters"]})
                    self.assertNotIn("SWEEP", single)
                    self.assertIn(".tran ", single)

    def test_unstable_or_railed_outputs_do_not_pass_on_mean_alone(self) -> None:
        row = dict(i_vdd=-1e-6, before_v=0.6, after_v=0.7, high_v=0.71, low_v=0.7)
        self.assertEqual(metrics("opamp", row, 1)["functionality"], "functional")
        unstable = dict(row, high_v=0.9)
        self.assertFalse(agrees("opamp", 1, row, unstable))
        self.assertEqual(metrics("opamp", unstable, 1)["functionality"], "nonfunctional")
        bg = dict(i_vdd=-1e-6, vbe1_v=0.55, vbe8_v=0.50, ref_v=0.999, high_v=0.999, low_v=0.999)
        self.assertEqual(metrics("bandgap", bg, 1)["functionality"], "nonfunctional")
        ldo = dict(row, before_v=0.7, dip_v=0.6)
        self.assertAlmostEqual(metrics("ldo", ldo, 1)["droop_v"], 0.1)
        self.assertEqual(metrics("ldo", row | {"dip_v": 0.6}, 1)["functionality"], "nonfunctional")

    def test_buck_requires_every_cycle_and_masks_undefined_power_ratio(self) -> None:
        row = dict(i_vdd=-0.001, rms_v=0.5, high_v=0.55, low_v=0.45, sw_lo=0.0, sw_hi=1.0,
                   **{f"cy{i}_v": 0.5 for i in range(1, 6)})
        self.assertEqual(metrics("buck", row, 1)["functionality"], "functional")
        self.assertAlmostEqual(metrics("buck", row, 1)["power_ratio"], 0.125)
        self.assertEqual(metrics("buck", dict(row, cy4_v=0.65), 1)["functionality"], "nonfunctional")
        self.assertIsNone(metrics("buck", dict(row, i_vdd=0.0), 1)["power_ratio"])

    def test_shipped_tables_join_to_device_curves_and_replays(self) -> None:
        manifest = verify(RELEASE)
        check_files(ROOT, {"sha256": manifest["inputs_sha256"]})
        self.assertEqual((manifest["designs"], manifest["observations"]), (7680, 23040))
        self.assertEqual(manifest["splits"], {"train": 6240, "validation": 480, "test": 960})
        self.assertEqual(set(manifest["classes"]), set(PILOT["circuit_classes"]))
        self.assertEqual(set(manifest["pdks"]), set(MODELS))
        points = {p["condition_id"]: p for p in json.loads((RELEASE / "conditions.json").read_text())}
        graphs = json.loads((RELEASE / "graphs.json").read_text())
        with (RELEASE / "attempts.csv").open() as stream:
            attempts = {(a["run_id"], a["batch_id"]): a for a in csv.DictReader(stream)}
        with (RELEASE / "device_curves.csv").open() as stream:
            curves = Counter((r["condition_id"], r["model"], r["size"]) for r in csv.DictReader(stream))
        self.assertEqual(sum(curves.values()), 1440)
        for kind in manifest["classes"]:
            with (RELEASE / f"{kind}.csv").open() as stream:
                rows = list(csv.DictReader(stream))
            self.assertEqual(Counter(r["pdk"] for r in rows), {name: 768 for name in MODELS})
            for row in rows:
                cid = row["condition_id"]
                a = attempts[row["run_id"], row["batch_id"]]
                self.assertEqual((a["condition_id"], a["engine"], a["status"]), (cid, "hspice", "completed"))
                self.assertEqual(row["specification"], "not_run")
                self.assertTrue(math.isfinite(float(row["idd_a"])))
                self.assertEqual(float(row["supply_power_w"]), float(row["idd_a"])*float(row["vdd_v"]))
                pdk = MODELS[row["pdk"]]
                for instance in graphs[kind]["instances"].values():
                    if "model" in instance:
                        model = pdk["models"][instance["model"]]
                        size = row[instance["size"]]
                        self.assertEqual(curves[points[cid]["device_condition_id"], model, size], 5)
