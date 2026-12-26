"""Guard the four disputed training observations and the complete system release."""

from collections import Counter
import csv
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

from anakim.dataset import systems
from anakim.dataset.quality import table
from anakim.dataset.release import read
from anakim.dataset.system_completion import checked_refinement
from anakim.simulation.pilot import measure
from anakim.simulation.refinement import refine

BASE = ROOT / "data/releases/phase5-v3"
RELEASE = ROOT / "data/releases/phase5-v4"


class RefinementTests(unittest.TestCase):
    def test_replace_disputed_control_only_after_reversal_single_and_step_checks(self) -> None:
        self.exercise(unstable=False)

    def test_same_label_does_not_excuse_nonconvergent_current(self) -> None:
        self.exercise(unstable=True)

    def exercise(self, unstable: bool) -> None:
        bench = (ROOT / "circuits/mux/tg_mux/tb_tran.sp").read_text()
        template = "* test\n.temp 25\n.param vd=1.0\n" + bench
        point = dict(condition_id="test", device_condition_id="curve", pdk="demo", revision="1",
                     corner="TT", temperature_c=25, vdd_v=1.0, stimulus="step", load="50f")
        rows = [dict(design_id=f"d{i}", split="train", pdk="demo", length_nm=500,
                     parameters=dict(width=600*i, rsk=1, rlk=20, cpf=1)) for i in (1, 2, 3)]

        def solve(command: list[str], cwd: Path, **kwargs: object) -> None:
            with (cwd / "rows.csv").open() as stream:
                records = list(csv.DictReader(stream))
            params = ["rid", *rows[0]["parameters"]] if len(records) > 1 else []
            header = params + ["row_id", "before_v", "branch_v", "high_v", "low_v", "i_vdd", "temper", "alter#"]
            output = ["$DATA1 VERSION='test'", ".TITLE 'test'", " ".join(header)]
            for r in records:
                rid = r["row_id"]
                current = "-1e-6"
                if cwd.name == "mux-single-1":
                    current = "-2e-6"
                elif r["design_id"] == "d1" and "fine" in cwd.name:
                    current = "-1.6e-6" if unstable and "fine128" in cwd.name else "-1.5e-6"
                prefix = [rid if f == "rid" else r[f] for f in params]
                output.append(" ".join(prefix+[rid, "0.2", "0.8", "0.8", "0.2", current, "25", "1"]))
            (cwd / "result.mt0").write_text("\n".join(output))
            (cwd / "result.lis").write_text("job concluded")

        with TemporaryDirectory() as tmp, patch("anakim.simulation.sweep.run_simulator", side_effect=solve):
            work = Path(tmp)
            root = work / "runs/hspice/check"
            with self.assertRaisesRegex(ValueError, "disagreement"):
                measure(root, "mux", template, rows, point, "mux")
            if unstable:
                with self.assertRaisesRegex(ValueError, "timestep disagreement"):
                    refine(root, "mux", template, bench, rows, point, "mux")
                return
            payload = refine(root, "mux", template, bench, rows, point, "mux")
            task = dict(label="mux", top="tg_mux", start=0, stop=3)
            attempts, extra, repairs = [], {}, []
            args = (work, "check", task, point, "mux", template, bench, rows,
                    dict(pool="core", size_unit="nm"), attempts, payload, extra, repairs)
            result = checked_refinement(*args)
            self.assertEqual([r["design_id"] for r in result], ["d1", "d2", "d3"])
            self.assertEqual([r["i_vdd"] for r in result], [-1.5e-6, -1e-6, -1e-6])
            self.assertEqual([r["superseded_row_ids"] for r in attempts[:4]], ["1", "1", "1", ""])
            self.assertEqual(repairs[0]["control_design_id"], "d2")
            self.assertEqual(len(extra), 2)
            self.assertEqual(result[0]["condition_id"], repairs[0]["condition_id"])
            self.assertEqual(extra[result[0]["condition_id"]]["device_condition_id"], "curve")
            payload["attempts"].pop()
            with self.assertRaisesRegex(ValueError, "independent check"):
                checked_refinement(*args)


class ReleaseTests(unittest.TestCase):
    def test_all_conditions_count_once_including_the_refined_replacements(self) -> None:
        systems.verify(ROOT, RELEASE)
        manifest = read(RELEASE / "manifest.json")
        grid = read(BASE / "manifest.json")
        self.assertEqual(manifest["designs"], 30*6*4096)
        self.assertEqual(manifest["observations"], 3*manifest["designs"])
        self.assertEqual(manifest["splits"], grid["candidate_splits"])
        cells = list(table(RELEASE, "coverage"))
        self.assertEqual(len(cells), 180)
        self.assertEqual({int(r["functional"])+int(r["nonfunctional"]) for r in cells}, {3*4096})
        fixes = list(table(RELEASE, "corrections"))
        self.assertEqual(Counter(r["topology"] for r in fixes), {"tg_mux": 1, "n_latch": 2, "r2r_3b": 1})
        self.assertEqual(Counter(r["signal"] for r in fixes), {"i_vdd": 3, "reset_v": 1})
