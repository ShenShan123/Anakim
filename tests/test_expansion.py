"""The expansion must preserve the pilot and reject invalid replays or masks."""

from collections import Counter
import csv
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

from anakim.dataset.audit import check_replays
from anakim.dataset.phase1 import check_files
from anakim.dataset.quality import connectivity, coverage, failures, table
from anakim.dataset.release import audit_point, read
from anakim.design.expansion import additions, circuit
from anakim.design.ota import geometry
from anakim.design.transient import render_dut, transient_designs
from anakim.simulation.pilot import measure
from anakim.simulation.recovery import recover_transient
from anakim.simulation.sweep import render_sweep

PILOT = read(ROOT / "configs/pilot.json")
CONFIG = read(ROOT / "configs/spaces/transient.json")
CFG = read(ROOT / "configs/spaces/expansion.json")
BASE = ROOT / "data/releases" / CFG["base"]
MODELS = read(BASE / "models.json")


class ExpansionTests(unittest.TestCase):
    def test_release_includes_pilot_once_and_keeps_all_holdouts(self) -> None:
        expanded = ROOT / "data/releases/phase1-v2"
        manifest = read(expanded / "manifest.json")
        check_files(expanded, manifest)
        check_files(ROOT, {"sha256": manifest["inputs_sha256"]})
        self.assertEqual(manifest["topologies"], CFG["topologies"])
        self.assertEqual((manifest["designs"], manifest["observations"]), (300000, 900000))
        original = {r["design_id"]: r for r in table(BASE, "splits")}
        found = Counter()
        cells = Counter()
        for row in table(expanded, "splits"):
            did = row["design_id"]
            if did in original:
                self.assertEqual(row, original[did])
                found[did] += 1
            cells[row["topology_id"], row["pdk"]] += 1
        self.assertEqual(found, Counter(original.keys()))
        self.assertEqual(len(cells), 120)
        self.assertEqual(set(cells.values()), {2500})
        report = list(table(expanded, "coverage"))
        self.assertEqual(len(report), 120)
        for cell in report:
            self.assertEqual(int(cell["functional"]) + int(cell["nonfunctional"]), 7500)
        self.assertEqual(sum(int(c["recovered_rows"]) for c in report), 60)

    def test_connectivity_not_source_names_distinguishes_twenty_circuits(self) -> None:
        signatures = set()
        for kind, names in CFG["topologies"].items():
            self.assertEqual(len(names), 4)
            for top in names:
                graph, dut, bench = circuit(ROOT, kind, top, CONFIG)
                signatures.add(connectivity(graph))
                self.assertIn(f" {top}\n", bench)
                self.assertNotIn("Vsup", graph["instances"])
                for pdk in MODELS.values():
                    netlist = render_dut(dut, graph, pdk)
                    self.assertNotIn("${", netlist)
                    for ident, device in graph["instances"].items():
                        if "model" not in device:
                            continue
                        line, = [s for s in netlist.splitlines() if s.startswith(pdk["prefix"] + ident + " ")]
                        self.assertIn(pdk["models"][device["model"]], line)
                        self.assertIn(pdk["geometry"].format(size=device["size"]), line)
                        if kind == "ota":
                            self.assertIn(f"M='{device['multiplicity']}'", line)
        self.assertEqual(len(signatures), 20)
        self.assertEqual(len(signatures)*len(MODELS)*CFG["designs_per_topology_pdk"]*3, 900000)

    def test_ota_uses_new_effective_geometry_even_when_bias_changes(self) -> None:
        graph = circuit(ROOT, "ota", "ota_5t", CONFIG)[0]
        for name in ("sky130", "asap7"):
            space = read(ROOT / f"configs/spaces/ota_5t/{name}.json")
            old = [{"parameters": {k: int(r[k]) for k in ("inp", "mir", "tail")}}
                   for r in table(BASE, "ota") if r["pdk"] == name and r["temperature_c"] == "25"]
            new = additions(ROOT, CFG, PILOT, CONFIG, graph, name, MODELS[name], old, 0.2)
            forbidden = {geometry(r["parameters"]) for r in old} | {geometry(f) for f in space["fixtures"]}
            triples = {tuple(p[k]*p["m"+k] for k in ("inp", "mir", "tail"))
                       for p in (d["parameters"] for d in new)}
            self.assertEqual(len(triples), 2244)
            self.assertFalse(triples & forbidden)
            self.assertEqual({d["split"] for d in new}, {"train"})
            self.assertTrue(all(s in space["pilot_sizes"] for d in new for s in geometry(d["parameters"])))
            with self.assertRaisesRegex(ValueError, "multiplicity"):
                additions(ROOT, dict(CFG, ota_max_size_multipliers=[1, 2]), PILOT, CONFIG,
                          graph, name, MODELS[name], old, 0.2)

    def test_transient_prefix_is_frozen_and_new_holdouts_are_disjoint(self) -> None:
        model = MODELS["asap7"]
        space = read(ROOT / "configs/spaces/ota_5t/asap7.json")
        for kind in CONFIG["classes"]:
            base, variant, *_ = CFG["topologies"][kind]
            graph = circuit(ROOT, kind, base, CONFIG)[0]
            old = transient_designs("asap7", model, graph, space, CONFIG, PILOT)
            extra = additions(ROOT, CFG, PILOT, CONFIG, graph, "asap7", model, old, 0)
            self.assertEqual(len({d["group_id"] for d in old+extra}), 2500)
            self.assertEqual({d["split"] for d in extra}, {"train"})
            graph = circuit(ROOT, kind, variant, CONFIG)[0]
            new = additions(ROOT, CFG, PILOT, CONFIG, graph, "asap7", model, [], 0)
            self.assertEqual(Counter(d["split"] for d in new), {"test": 312, "validation": 156, "train": 2032})
            self.assertEqual(len({d["group_id"] for d in new}), 2500)


class AuditTests(unittest.TestCase):
    def test_disputed_rows_require_both_orders_and_an_independent_replay(self) -> None:
        self._exercise_recovery({"opamp-batch"}, [])

    def test_repeated_order_effect_requires_a_control_pair_and_standalone_match(self) -> None:
        self._exercise_recovery({"opamp-batch", "opamp-isolated-reverse"}, [2])

    def test_control_dependent_value_requires_another_control_and_second_single(self) -> None:
        self._exercise_recovery({"opamp-batch", "opamp-isolated-reverse",
                                 "opamp-isolated-pair-2-batch"}, [2], [2])

    def test_isolated_value_different_from_both_originals_requires_confirmation(self) -> None:
        self._exercise_recovery({"opamp-batch", "opamp-reverse"}, [], [2])

    def _exercise_recovery(self, unstable: set[str], paired: list[int], confirmed: list[int] | None = None) -> None:
        graph, dut, bench = circuit(ROOT, "opamp", "miller_2stage", CONFIG)
        template = "* test\n.temp 25\n.param vd=1.0\n" + render_dut(dut, graph, MODELS["asap7"]) + bench
        point = {"condition_id": "test", "vdd_v": 1.0, "temperature_c": 25}
        rows = [{"design_id": f"d{i}", "split": "test" if i == 2 else "train",
                 "parameters": dict(inp=i, mir=2, tail=2, drive=2, sink=1, vb=0.45, ccpf=1)}
                for i in (1, 2, 3)]

        def solve(command: list[str], cwd: Path, **kwargs: object) -> None:
            with (cwd / "rows.csv").open() as stream:
                records = list(csv.DictReader(stream))
            fields = ["rid", *rows[0]["parameters"]] if len(records) > 1 else []
            header = fields + ["row_id", "before_v", "after_v", "low_v", "high_v", "i_vdd", "temper", "alter#"]
            result = ["$DATA1 VERSION='test'", ".TITLE 'test'", " ".join(header)]
            for r in records:
                rid = r["row_id"]
                prefix = [rid if f == "rid" else r[f] for f in fields]
                high = "0.9" if rid == "2" and cwd.name in unstable else "0.701"
                if rid == "2" and cwd.name == "opamp-reverse" and cwd.name in unstable:
                    high = "0.8"
                result.append(" ".join(prefix + [rid, "0.6", "0.7", "0.699", high, "-1e-5", "25", "1"]))
            (cwd / "result.mt0").write_text("\n".join(result))
            (cwd / "result.lis").write_text("job concluded")

        with tempfile.TemporaryDirectory() as tmp, patch("anakim.simulation.sweep.run_simulator", side_effect=solve):
            work = Path(tmp)
            args = (work / "runs/hspice/check", "opamp", template, rows, point, "opamp")
            with self.assertRaisesRegex(ValueError, "disagreement"):
                measure(*args)
            payload = recover_transient(*args)
            self.assertEqual(payload["rejected_row_ids"], [2])
            self.assertEqual(payload["paired_row_ids"], paired)
            self.assertEqual(payload["confirmed_row_ids"], confirmed or [])
            local = {d["design_id"]: d for d in rows}
            check_replays(work, payload, local, point, template)
            fields = ["before_v", "after_v", "low_v", "high_v", "i_vdd"]
            obs = audit_point(work, "check", point, local, payload, {}, "opamp", fields)
            self.assertEqual(obs[1]["high_v"], 0.701)
            if confirmed:
                self.assertTrue(obs[1]["artifact"].endswith("-isolated-confirm-2-batch"))
                self.assertEqual([a["row_ids"] for a in payload["attempts"][-3:]], [[3, 2], [2, 3], [2]])
            elif paired:
                self.assertTrue(obs[1]["artifact"].endswith("-isolated-pair-2-batch"))
                self.assertEqual(payload["attempts"][-1]["row_ids"], [2, 1])
            payload["attempts"].pop()
            with self.assertRaisesRegex(ValueError, "isolation evidence"):
                audit_point(work, "check", point, local, payload, {}, "opamp", fields)

    def test_every_pilot_cell_matches_the_report_and_nonfunctional_metrics_survive(self) -> None:
        with (ROOT / "docs/phase1-v1-audit.csv").open() as stream:
            expected = list(csv.DictReader(stream))
        report = coverage(BASE)
        self.assertEqual([{k: str(v) for k, v in r.items()} for r in report], expected)
        self.assertEqual(sum(r["nonfunctional"] for r in report), 8973)
        self.assertEqual(sum(r["ratio_undefined"] for r in report), 1)

    def test_wrong_power_and_fabricated_zero_are_not_measurements(self) -> None:
        row = next(r for r in table(BASE, "buck") if not r["power_ratio"])
        self.assertIn("input_power", failures("buck", row))
        with self.assertRaisesRegex(ValueError, "mask"):
            failures("buck", dict(row, power_ratio="0", power_ratio_valid="1"))
        with self.assertRaisesRegex(ValueError, "supply_power"):
            failures("buck", dict(row, supply_power_w="0.1"))

    def test_repeating_a_batch_does_not_prove_order_independence(self) -> None:
        template = "* test\n.temp 25\n.param vd=1.0\n.DATA candidates rid x\n.ENDDATA\n.end\n"
        point = {"vdd_v": 1.0, "temperature_c": 25}
        designs = {str(i): {"parameters": {"x": i}, "split": "train"} for i in [1, 2]}
        payload = {"observations": [{"design_id": k, "row_id": int(k), "artifact": "test-batch"}
                                    for k in designs], "attempts": []}
        with tempfile.TemporaryDirectory() as tmp:
            work = Path(tmp)
            for suffix, ids in (("batch", [1, 2]), ("reverse", [1, 2]), ("single-1", [1])):
                path = work / f"test-{suffix}"
                path.mkdir()
                (path / "rows.csv").write_text("row_id,design_id\n" + "".join(f"{i},{i}\n" for i in ids))
                (path / "deck.sp").write_text(render_sweep(template, {i: {"x": i} for i in ids}))
                (path / "result.lis").write_text("job concluded")
                payload["attempts"].append(dict(artifact=path.name, status="completed", warnings=[]))
            with self.assertRaisesRegex(ValueError, "reversal"):
                check_replays(work, payload, designs, point, template)
