"""Offline checks for first-pass OTA qualification. No model card or license needed."""

import csv
import json
import os
from pathlib import Path
import signal
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

from anakim.dataset.ota import condition, designs, ota_template, rows_for, topology
from anakim.dataset.qualification import qualify
from anakim.pdk.catalog import digest, inventory, sky_card
from anakim.performance.ota import compare_ota, observations, ota_metrics
from anakim.simulation.qualification import passed
from anakim.simulation.sweep import measurements, render_sweep, run_simulator, simulate, variants


DUT = (ROOT / "circuits/ota/ota_5t/dut.sp").read_text()
BENCH = (ROOT / "circuits/ota/ota_5t/tb_dc.sp").read_text()


class InputTests(unittest.TestCase):
    def test_inventory_distinguishes_absent_changed_and_unsupported(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            repo = Path(tmp)
            configs = repo / "configs/pdks"
            configs.mkdir(parents=True)
            card = repo / "pdks/example/v1/tt.inc"
            card.parent.mkdir(parents=True)
            card.write_text("original")
            pins = {"example": {"tt.inc": digest(card)}}
            (configs / "checksums.json").write_text(json.dumps(pins))
            config = {"revision": "v1", "corners": {"TT": "tt"}, "files": ["{corner}.inc"]}
            mapping = configs / "example.json"
            mapping.write_text(json.dumps(config))
            pilot = {"pdk_pools": {"core": ["example", "other"]}}

            def status() -> str:
                catalog, _ = inventory(repo, pilot)
                self.assertEqual(catalog["other"]["status"], "unmapped")
                return catalog["example"]["status"]

            self.assertEqual(status(), "ready")
            mapping.write_text(json.dumps(dict(config, unsupported="no simulator binding")))
            self.assertEqual(status(), "unsupported")
            card.write_text("changed")
            self.assertEqual(status(), "changed")
            card.unlink()
            self.assertEqual(status(), "missing")

    def test_sky_conversion_rejects_unknown_random_terms(self) -> None:
        self.assertEqual(sky_card("v={1+MC_MM_SWITCH*AGAUSS(0,1.0,1)*2}"), "v='1+0*2'")
        with self.assertRaises(ValueError):
            sky_card("v={AGAUSS(0,3,1)}")

    def test_matching_units_and_condition_identity(self) -> None:
        graph = topology(DUT)
        self.assertEqual(graph["ports"], ["ip", "im", "out", "bias", "vdd", "vss"])
        self.assertEqual(graph["instances"]["3"]["terminals"],
                         {"d": "ref", "g": "ref", "s": "vdd", "b": "vdd"})
        for name in ("sky130", "gf180mcu", "freepdk45", "asap7"):
            with self.subTest(pdk=name):
                pdk = json.loads((ROOT / f"configs/pdks/{name}.json").read_text())
                space = json.loads((ROOT / f"configs/spaces/ota_5t/{name}.json").read_text())
                records = designs(name, pdk, space, graph)
                self.assertEqual(len({r["design_id"] for r in records}), 3)
                deck = ota_template(pdk, DUT, BENCH)
                for i, size in enumerate(("inp", "inp", "mir", "mir", "tail"), 1):
                    inst = pdk["prefix"] + str(i)
                    model = pdk["models"]["pmos" if i in (3, 4) else "nmos"]
                    self.assertEqual(records[0]["bindings"][inst], {"model": model, "size": size})
                    line = next(line for line in deck.splitlines() if line.startswith(inst + " "))
                    self.assertIn(model, line)
                    if name == "asap7":
                        self.assertIn(f"NFIN='{size}'", line)
                    else:
                        factor = "0.001" if name == "sky130" else "1e-9"
                        self.assertIn(f"W='{size}*{factor}'", line)
                nominal = condition(name, pdk, BENCH, "TT", 25)
                self.assertNotIn("corner", records[0])
                for point in (condition(name, pdk, BENCH, "SS", 125),
                              condition(name, pdk, BENCH + "* changed load", "TT", 25)):
                    self.assertNotEqual(nominal["condition_id"], point["condition_id"])
                rows = variants(rows_for(records))
                single = render_sweep(deck, rows["single-2"])
                self.assertNotIn("SWEEP", single)
                self.assertIn(".PARAM rid=2", single)
                self.assertIn("vb=", single)
                self.assertIn("mir tail vb\n3 ", render_sweep(deck, rows["reverse"]))
                with self.assertRaises(ValueError):
                    designs(name, pdk, dict(space, size_unit="V"), graph)
                space["fixtures"][0]["inp"] = 0.5
                with self.assertRaises(ValueError):
                    designs(name, pdk, space, graph)


class MeasurementTests(unittest.TestCase):
    @unittest.skipUnless(os.name == "posix", "process groups require POSIX")
    def test_timeout_closes_the_simulator_and_its_launcher(self):
        with patch("subprocess.Popen") as launch, patch("os.killpg") as terminate:
            job = launch.return_value.__enter__.return_value
            job.wait.side_effect = subprocess.TimeoutExpired("hspice", 5)
            with self.assertRaises(subprocess.TimeoutExpired):
                run_simulator(["hspice"], cwd=ROOT, stdout=subprocess.DEVNULL, timeout=5)
            self.assertTrue(launch.call_args.kwargs["start_new_session"])
            terminate.assert_called_once_with(job.pid, signal.SIGKILL)

    rows = {1: {"vb": 0.0}, 2: {"vb": 0.4}}
    header = "$DATA1\n.TITLE 'sweep'\n index rid vb\n row_id i_lo temper alter#\n"
    raw = "1 2 0.4\n2 1.2e-5 25 1\n2 1 0\n1 0 25 1\n"

    def test_reversed_wrapped_rows_preserve_measured_zero(self) -> None:
        result = measurements(self.header + self.raw, self.rows, ["i_lo"], 25)
        self.assertEqual(result, {1: {"i_lo": 0}, 2: {"i_lo": 1.2e-5}})

    def test_never_align_by_position_or_silently_accept_corruption(self) -> None:
        for bad in (self.raw[:self.raw.index("2 1 0")], self.raw + self.raw,
                    self.raw.replace("0.4", "0.7"), self.raw.replace("25", "-40"),
                    self.raw.replace("1.2e-5", "failed"), self.raw.replace("1.2e-5", "nan"),
                    self.raw.replace("2 1.2", "2.5 1.2"), self.raw.rstrip()[:-1]):
            with self.subTest(raw=bad), self.assertRaises(ValueError):
                measurements(self.header + bad, self.rows, ["i_lo"], 25)

    def test_timeout_preserves_inputs_and_blocks_qualification(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "runs/hspice/check/batch"
            error = subprocess.TimeoutExpired("hspice", 1)
            with patch("anakim.simulation.sweep.run_simulator", side_effect=error):
                attempt = simulate(path, "hspice", "deck", self.rows, ["i_lo"], 25, "dc", {})
            self.assertEqual(attempt["status"], "timeout")
            self.assertFalse(passed([attempt]))
            self.assertNotIn("results", attempt)
            ids = {i: {"design_id": f"d{i}", "condition_id": "tt"} for i in self.rows}
            failed = dict(attempt, row_ids=[1])
            accelerated = dict(failed, engine="finesim", status="completed")
            first, second = observations(ids, [failed, accelerated], 1.8)
            self.assertEqual((first["status"], first["functionality"]), ("timeout", "unknown"))
            self.assertIsNone(first["gm_s"])
            self.assertEqual(second["status"], "not_run")
            self.assertEqual((path / "deck.sp").read_text(), "deck")
            with (path / "rows.csv").open() as stream:
                row = next(csv.DictReader(stream))
            self.assertEqual((row["run_id"], row["batch_id"], row["row_id"]), ("check", "batch", "1"))
            with self.assertRaises(FileExistsError):
                simulate(path, "hspice", "replacement", self.rows, [], 25, "dc", {})

    def test_retain_nonfunctional_metrics_and_reject_threshold_crossings(self) -> None:
        row = {"i_hi": -2e-9, "i_lo": 0.0, "i_vdd": -1e-5}
        result = ota_metrics(row, 1.8)
        self.assertAlmostEqual(result["gm_s"], -1e-6)
        self.assertAlmostEqual(result["supply_power_w"], 18e-6)
        self.assertEqual(result["functionality"], "nonfunctional")
        self.assertEqual(result["specification"], "not_run")
        self.assertFalse(compare_ota(dict(row, i_hi=1.9999e-9), dict(row, i_hi=2.0001e-9)))


class SnapshotTests(unittest.TestCase):
    def test_three_conditions_share_designs_and_preserve_failed_probes(self) -> None:
        pdk = json.loads((ROOT / "configs/pdks/asap7.json").read_text())
        catalog = {"asap7": dict(pdk, status="ready")}
        with tempfile.TemporaryDirectory(prefix="anakim snapshot ") as tmp:
            work = Path(tmp)
            args = (ROOT, work, "test", catalog, {"asap7": work}, ["asap7"],
                    ["TT", "SS", "FF"], False, 1)
            module = "anakim.dataset.qualification."
            with patch("builtins.print"), patch(module + "check_rc", return_value=[{"status": "completed"}]), \
                    patch(module + "check_devices", return_value=[{"status": "timeout"}]), \
                    patch(module + "check_sweep") as sweep:
                self.assertFalse(qualify(*args))
                sweep.assert_not_called()
            manifest = json.loads((work / "runs/experiments/test/manifest.json").read_text())
            self.assertEqual(manifest["purpose"], "qualification_only")
            for name, checksum in manifest["sha256"].items():
                self.assertEqual(digest(work / name), checksum)
            folder = work / "data/performance/test"
            points = json.loads((folder / "conditions.json").read_text())
            self.assertEqual({p["temperature_c"] for p in points}, {-40, 25, 125})
            records = json.loads((work / "data/design/test/designs.json").read_text())
            self.assertEqual(len(records), 3)
            for p in points:
                payload = json.loads((folder / (p["condition_id"] + ".json")).read_text())
                obs = payload["observations"]
                self.assertEqual({o["design_id"] for o in obs}, {r["design_id"] for r in records})
                self.assertTrue(all(o["status"] == "not_run" and o["gm_s"] is None for o in obs))
            with self.assertRaises(FileExistsError):
                qualify(*args)
