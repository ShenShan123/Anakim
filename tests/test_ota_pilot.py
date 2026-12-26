"""Offline checks for deterministic sampling, recovery and release integrity."""

from collections import Counter
import csv
import json
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

from anakim.dataset.ota import condition, ota_template, topology
from anakim.dataset.release import audit_point, check_ids
from anakim.design.ota import budget, geometry, sample
from anakim.simulation.pilot import measure

PILOT = json.loads((ROOT / "configs/pilot.json").read_text())
DUT = (ROOT / "circuits/ota/ota_5t/dut.sp").read_text()
BENCH = (ROOT / "circuits/ota/ota_5t/tb_dc.sp").read_text()
GRAPH = topology(DUT)


class SamplingTests(unittest.TestCase):
    def test_label_changes_in_holdouts_never_change_training(self) -> None:
        for name in PILOT["ota_dc"]["pdks"]:
            with self.subTest(pdk=name):
                pdk = json.loads((ROOT / f"configs/pdks/{name}.json").read_text())
                space = json.loads((ROOT / f"configs/spaces/ota_5t/{name}.json").read_text())
                args = (name, pdk, GRAPH, space, PILOT)
                first, _ = sample(*args)
                labels = {d["design_id"]: ("functional" if d["parameters"]["vb"] > 0.2
                                           else "nonfunctional") for d in first}
                all_rows, decision = sample(*args, labels)
                for d in first:
                    if d["split"] != "train":
                        did = d["design_id"]
                        labels[did] = "nonfunctional" if labels[did] == "functional" else "functional"
                self.assertEqual((all_rows, decision), sample(*args, labels))
                self.assertEqual(decision["training_count"], 106)
                self.assertEqual(first, all_rows[:len(first)])
                self.assertEqual(Counter(d["stage"] for d in all_rows), budget(PILOT))
                self.assertEqual(Counter(d["split"] for d in all_rows),
                                 {"train": 208, "validation": 16, "test": 32})
                self.assertEqual(len({geometry(d["parameters"]) for d in all_rows}), 256)
                check_ids(all_rows, {name: first}, {name: space})
                # Moving the bias alone cannot turn a held-out geometry into a new training group.
                leaked = dict(all_rows[-1], parameters=dict(first[0]["parameters"], vb=0.94))
                with self.assertRaisesRegex(ValueError, "duplicate"):
                    check_ids(all_rows[:-1] + [leaked], {name: first}, {name: space})
                with self.assertRaisesRegex(ValueError, "holdouts"):
                    check_ids([dict(first[0], split="train")] + all_rows[1:], {name: first}, {name: space})
                with self.assertRaisesRegex(ValueError, "both functional classes"):
                    sample(*args, {k: "unknown" for k in labels})

    def test_invalid_grid_cannot_collapse_near_duplicates(self) -> None:
        space = json.loads((ROOT / "configs/spaces/ota_5t/asap7.json").read_text())
        for sizes in ([1, 1], [0, 1], [1, 1.5], [20, 21]):
            with self.subTest(sizes=sizes), self.assertRaises(ValueError):
                sample("asap7", {}, GRAPH, dict(space, pilot_sizes=sizes), PILOT)


class ReplayTests(unittest.TestCase):
    def test_truncated_batch_is_recovered_by_id_and_raw_tampering_is_rejected(self) -> None:
        pdk = json.loads((ROOT / "configs/pdks/asap7.json").read_text())
        point = condition("asap7", pdk, BENCH, "TT", 25)
        records = [{"design_id": f"id{i}", "split": "train",
                    "parameters": {"inp": i, "mir": 3, "tail": 2, "vb": 0.1 * i}} for i in (1, 2, 3)]

        def solver(command: list[str], cwd: Path, **kwargs: object) -> None:
            with (cwd / "rows.csv").open() as stream:
                rows = list(csv.DictReader(stream))
            fields = ["inp", "mir", "tail", "vb"] if len(rows) > 1 else []
            header = fields + (["rid"] if fields else []) + ["row_id", "i_lo", "i_hi", "i_vdd", "temper", "alter#"]
            raw = ["$DATA1 VERSION='test'", ".TITLE 'test'", " ".join(header)]
            for row in rows:
                rid = row["row_id"]
                values = [row[k] for k in fields] + ([rid] if fields else [])
                raw.append(" ".join(values + [rid, "0", f"{rid}e-9", "-1e-6", "25", "1"]))
            if cwd.name == "test-batch":
                raw.pop()
            (cwd / "result.ms0").write_text("\n".join(raw))
            (cwd / "result.lis").write_text("job concluded")

        with tempfile.TemporaryDirectory() as tmp, patch("anakim.simulation.sweep.run_simulator", side_effect=solver):
            work = Path(tmp)
            root = work / "runs/hspice/example"
            payload = measure(root, "test", ota_template(pdk, DUT, BENCH), records, point)
            self.assertEqual(payload["attempts"][0]["status"], "failed")
            self.assertIn("missing rows", payload["attempts"][0]["error"])
            designs = {d["design_id"]: d for d in records}
            args = (work, "example", point, designs, json.loads(json.dumps(payload)), {})
            obs = audit_point(*args)
            self.assertEqual([o["design_id"] for o in obs], list(designs))
            self.assertEqual([o["functionality"] for o in obs],
                             ["nonfunctional", "functional", "functional"])
            self.assertTrue(all(o["artifact"].endswith(("-a", "-b")) for o in obs))
            path = root / "test-reverse/result.ms0"
            path.write_text(path.read_text().replace("-1e-6", "-2e-6"))
            with self.assertRaisesRegex(ValueError, "solver result changed"):
                audit_point(*args)
