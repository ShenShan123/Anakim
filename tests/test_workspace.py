"""Offline checks for the workspace and pilot inputs. No PDK or simulator required."""

import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
from check_project import absolute_paths, check, layout, markdown


class WorkspaceTests(unittest.TestCase):
    @unittest.skipUnless((ROOT / ".git").exists(), "layout checks need the Git file list")
    def test_repository_layout_and_examples(self):
        self.assertEqual(list(check(ROOT)), [])

    def test_local_evidence_and_misplaced_benches(self):
        dut = Path("circuits/ota/toy/dut.sp")
        for bench in ("circuits/ota/toy/tb_dc.sp", "circuits/ota/shared/tb_dc.sp"):
            self.assertEqual(list(layout({dut, Path(bench)})), [])
        for name in ("runs/x.csv", "configs/local/path.json", "pdks/kit/models.lib",
                     "circuits/ota/tb_dc.sp", "circuits/ota/missing/tb_dc.sp", str(dut)):
            with self.subTest(path=name):
                self.assertTrue(list(layout({Path(name)})))
        self.assertEqual(list(absolute_paths({"a": ["relative/file", "/machine/kit"]})), ["/machine/kit"])

    def test_broken_guidance_is_actionable(self):
        with tempfile.TemporaryDirectory() as tmp:
            page = Path("guide.md")
            (Path(tmp) / page).write_text(
                "# A heading\n[ok](#a-heading) [broken](#gone) [missing](nowhere.md)\n"
                "```python\nif )\n```\n")
            errors = list(markdown(Path(tmp), [page]))
            self.assertEqual(len(errors), 3)
            for target in ("#gone", "nowhere.md", "guide.md:4"):
                self.assertIn(target, "\n".join(errors))

    def test_repeated_setup_preserves_run_evidence(self):
        with tempfile.TemporaryDirectory(prefix="anakim test ") as tmp:
            root = Path(tmp) / "workspace"
            def initialize():
                subprocess.run(
                    [sys.executable, str(ROOT / "scripts/init_workspace.py")],
                    cwd=tmp,
                    env=dict(os.environ, ANAKIM_WORKDIR=str(root)),
                    check=True,
                    capture_output=True,
                )

            initialize()
            for domain in ("topology", "design", "pdk", "performance", "sources", "releases"):
                self.assertTrue((root / "data" / domain).is_dir())
            self.assertTrue((root / "runs/experiments").is_dir())
            evidence = root / "runs/hspice/pilot.log"
            evidence.write_text("keep")
            initialize()
            self.assertEqual(evidence.read_text(), "keep")

    def test_pilot_inputs(self):
        cfg = json.loads((ROOT / "configs/pilot.json").read_text())
        for family in cfg["circuit_classes"]:
            self.assertTrue((ROOT / "circuits" / family).is_dir(), family)
        self.assertTrue((ROOT / "circuits/smoke/rc_sweep.sp").is_file())
        pdks = [pdk for pool in cfg["pdk_pools"].values() for pdk in pool]
        self.assertEqual(len(set(pdks)), len(pdks))
        for pdk in pdks:
            self.assertTrue((ROOT / "pdks" / pdk).is_dir(), pdk)
        fractions = cfg["sampling_fractions"].values()
        self.assertTrue(all(0 <= f <= 1 for f in fractions))
        self.assertAlmostEqual(sum(fractions), 1)
        self.assertEqual(cfg["candidate_grid"], {
            "corners": ["SS", "FF", "TT", "SF", "FS"],
            "vdd_ratios": [.9, 1., 1.1],
            "temperatures_c": [-40, 0, 25, 75, 125],
        })
        self.assertEqual(cfg["pilot"]["pvt_points_per_design"], 3)
