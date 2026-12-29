"""Sizing controls must not depend on outcomes, ordering or repeated PVTs."""

from importlib.util import find_spec
from pathlib import Path
import sys
import unittest

REPO = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(REPO / "src"), str(REPO / "scripts")]
AVAILABLE = all(find_spec(p) for p in ("numpy", "pandas"))
if AVAILABLE:
    import numpy as np
    import pandas as pd

    from anakim.dataset.endpoints import COORDINATES
    from anakim.dataset.files import read
    from anakim.dataset.performance import FINAL_TARGETS
    from anakim.dataset.ranges import far_designs
    from audit_design_ranges import SPACES, check_grid, count_designs


@unittest.skipUnless(AVAILABLE, "install training dependencies")
class DesignRangesTests(unittest.TestCase):
    def setUp(self):
        self.sizes = read(SPACES / "ota_5t/sky130.json")["pilot_sizes"]
        self.configs = (read(SPACES / "transient.json"), read(SPACES / "collection.json"), {"classes": {}})

    def test_report_matches_each_source_pool(self):
        root = REPO / "docs/performance"
        reference = pd.concat([pd.read_csv(root / "critical/coverage.csv").assign(axis="joint"),
                               pd.read_csv(root / "axes/coverage.csv")])
        audit = pd.read_csv(root / "transfer_study/ranges.csv")
        keys = ["axis", "category", "pdk"]
        fields = ["designs", "pvts", "measured", "missing", "nonfunctional", "from_nonfunctional"]
        expected = reference[reference.split.eq("train")].set_index(keys)[fields].sort_index()
        pd.testing.assert_frame_equal(expected, audit.set_index(keys)[fields].sort_index())
        self.assertEqual(audit.off_grid.sum(), 0)

    def test_far_designs_ties_constant_and_order(self):
        x = np.ones((20, COORDINATES), np.float32)
        self.assertFalse(far_designs(x).any())
        x[0, 1] += 1e-5
        self.assertFalse(far_designs(x).any())
        x[:, 2] = np.arange(len(x))
        np.testing.assert_array_equal(np.flatnonzero(far_designs(x)), [0, 19])
        order = np.random.default_rng(17).permutation(len(x))
        np.testing.assert_array_equal(far_designs(x[order]), far_designs(x)[order])
        # A discrete upper tail can exceed 10% when the boundary is tied.
        x[:4, 2] = 70
        np.testing.assert_array_equal(np.flatnonzero(far_designs(x)), np.arange(4))
        with self.assertRaises(ValueError):
            far_designs(np.ones((20, 109)))
        x[1, 0] = np.nan
        with self.assertRaises(ValueError):
            far_designs(x)

    def test_characterized_width_is_separate_from_multiplicity(self):
        ota = pd.DataFrame(dict(inp=[3000, 3000, 2300, 650, 600], minp=[2, 7, 2, 1, 1],
                                tail=600, mtail=1, mir=600, mmir=1, vb=[0., .2, .4, .6, 1.1]))
        off_grid, wide, _ = check_grid(ota, "ota", "sky130", self.sizes, *self.configs)
        np.testing.assert_array_equal(off_grid, [False, True, True, True, True])
        np.testing.assert_array_equal(wide, [True, True, False, False, False])

    def test_measurements_do_not_select_designs(self):
        variables = ["biasw", "branch", "rbk", "kptat"]
        rows = pd.DataFrame(dict(topology="a", pdk="sky130", design_id=np.repeat(range(10), 3),
                                 temperature_c=np.tile([-40, 25, 125], 10), corner="TT", vdd_v=1.8,
                                 biasw=600, branch=750, rbk=50, kptat=np.repeat([8] * 9 + [200], 3),
                                 functionality="functional"))
        rows[list(FINAL_TARGETS["bandgap"])] = np.nan

        def counts(frame):
            return count_designs(frame, "bandgap", variables, dict(size_unit="nm", length_nm=500),
                                 self.sizes, self.configs).iloc[0]

        original = counts(rows)
        rows.loc[rows.design_id.eq(9), ["functionality", "ref_v"]] = ["nonfunctional", 0.]
        changed = counts(rows.sample(frac=1, random_state=1))
        self.assertEqual((changed.designs, changed.pvts, changed.off_grid), (10, 30, 0))
        self.assertEqual((original.far_designs, changed.far_designs, changed.expanded_kptat), (1, 1, 1))
        self.assertEqual((original.far_measured, changed.far_measured, changed.far_nonfunctional), (0, 3, 3))
        # Two metrics are nominal only, and three measured zeros count as valid.
        self.assertEqual(changed.far_missing, 3 * len(FINAL_TARGETS["bandgap"]) - 4 - 3)
        with self.assertRaises(ValueError):
            counts(rows.iloc[1:])
