"""Offline checks for the workspace and pilot inputs. No PDK or simulator required."""

import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[1]


class WorkspaceTests(unittest.TestCase):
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
        grid_size = 1
        for values in cfg["candidate_grid"].values():
            grid_size *= len(set(values))
        self.assertTrue(0 < cfg["pilot"]["pvt_points_per_design"] <= grid_size)
