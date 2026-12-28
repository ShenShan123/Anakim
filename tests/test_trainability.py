"""Offline regressions for release auditing and evidence-backed corrections."""

from importlib.util import find_spec
import json
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "src"))

if find_spec("pandas"):
    import numpy as np
    import pandas as pd
    from anakim.dataset.repair import apply_points, confirmed_values
    from anakim.dataset.recovery import offset_values
    from anakim.dataset.trainability import (check_designs, check_partitions, check_probes, correction_counts,
                                             partition_index)
    from anakim.performance.metrics import convert, lowest_supply
    from anakim.simulation.offsets import CURRENTS, population, resolve


@unittest.skipUnless(find_spec("pandas"), "install pandas")
class SupplyTests(unittest.TestCase):
    def test_dropout_ignores_a_rise_and_interpolates_signed_voltage(self):
        # A rise through the upper edge precedes the actual 2% drop.
        v = pd.DataFrame([[0, .25, .49, .74, .70], [.69, .71, .72, .73, .70]],
                         columns=[f"s{i}" for i in range(5)])
        got = convert("ldo_supply", v.assign(i_in=1e-4), 1., None)
        level = .98 * .70
        expected = .5 + .25 * (level - .49) / (.74 - .49) - level
        self.assertAlmostEqual(got.dropout_v[0], expected)
        self.assertTrue(np.isnan(got.dropout_v[1]))

    def test_reference_uses_either_edge_and_never_folds_a_segment(self):
        v = np.array([[0, .5, .71, .7], [0, .8, .69, .7], [0, np.nan, .7, .7]])
        got = lowest_supply(v, 3., .05)
        self.assertAlmostEqual(got[0], 1 + (.665 - .5) / .21)
        self.assertAlmostEqual(got[1], 1 + (.8 - .735) / .11)
        self.assertTrue(np.isnan(got[2]))


@unittest.skipUnless(find_spec("pandas"), "install pandas")
class TrainingAuditTests(unittest.TestCase):
    def setUp(self):
        self.rows = pd.DataFrame(dict(design_id="d", topology="t", pdk="freepdk3", group_id="g",
                                      split="train", temperature_c=[-40, 25, 125], vb=0., inp=5, status="completed",
                                      specification="not_run", gm_s=[0., -1e-9, 1e-6], offset_v=np.nan))

    def test_preserve_zeros_partial_rows_and_nonfunctional_observations(self):
        check_designs(self.rows, ["vb", "inp"], ["gm_s", "offset_v"])
        check_probes("ota", self.rows.assign(vdd_v=.8, idd_a=1e-6, supply_power_w=.8e-6,
                                             functionality=["nonfunctional", "nonfunctional", "functional"]))

    def test_weak_offset_requires_one_stable_crossing_and_signed_current_above_resolution(self):
        a = dict.fromkeys(CURRENTS, -2e-12)
        a.update(first_null=.65, last_null=.65, pos7=2e-12)
        self.assertAlmostEqual(resolve([a]*4, 1.8), 1.17)
        for difference in (dict(last_null=.66), dict(first_null=.64, last_null=.64),
                           dict(pos7=1e-12), dict(neg2=1e-11), dict(first_null=np.nan)):
            self.assertIsNone(resolve([a, a, a, {**a, **difference}], 1.8))
        with self.assertRaises(ValueError):
            resolve([a, a, a], 1.8)

    def test_offset_review_excludes_target_processes_and_related_schematics(self):
        from anakim.dataset.phases import TRANSFER_HOLDOUTS
        graphs = {t: dict(cluster=k) for k, t in TRANSFER_HOLDOUTS.items()}
        graphs.update(t=dict(cluster="source"), sibling=dict(cluster="ota"))
        cases = pd.DataFrame(dict(topology=["t", "t", "t", "sibling", "t", "t"],
                                  split=["train"]*4 + ["validation", "test"],
                                  pdk=["sky130", "asap7", "freepdk3", "sky130", "sky130", "sky130"],
                                  range_offset_v_outcome="below_dc_resolution"))
        chosen = population(cases, cases, graphs, ("asap7", "freepdk3"))
        self.assertEqual(chosen.tolist(), [True, False, False, False, False, False])

    def test_offset_evidence_requires_aligned_singles_and_reversed_batches(self):
        from anakim.dataset.phases import TRANSFER_HOLDOUTS
        rows = pd.DataFrame(dict(design_id=["case", "control"], condition_id="point", pdk="gf180mcu",
                                 split="train", topology="t", temperature_c=25, corner="TT", vdd_v=3.3,
                                 range_offset_v_outcome=["below_dc_resolution", None]))
        graphs = {t: dict(cluster=k) for k, t in TRANSFER_HOLDOUTS.items()}
        graphs["t"] = dict(cluster="source")
        models = dict(gf180mcu=dict(sha256=dict(model="a"*64)))
        manifest = dict(offset_review=dict(run="r", models={"gf180mcu": models["gf180mcu"]["sha256"]}),
                        test_pdks=["asap7", "freepdk3"])
        checks, records = [], []
        probe = dict.fromkeys(CURRENTS, -2e-12)
        probe.update(first_null=.65, last_null=.65, pos7=2e-12)
        for level in ("base", "fine"):
            for order, ids in (("batch", [1, 2]), ("reverse", [2, 1]), ("single", [1])):
                batch = f"t-gf180mcu-TT-25-{level}-{order}"
                checks.append(dict(run_id="r", batch_id=batch, rows=len(ids), engine="hspice", version="v",
                                   deck_sha256="1"*64, rows_sha256="2"*64, raw_sha256="3"*64, listing_sha256="4"*64))
                for i in ids:
                    records.append(dict(batch_id=batch, row_id=i, design_id=rows.design_id.iloc[i-1],
                                        condition_id="point", **probe))
        with TemporaryDirectory() as directory:
            folder = Path(directory)
            (folder / "graphs.json").write_text(json.dumps(graphs))
            (folder / "models.json").write_text(json.dumps(models))
            pd.DataFrame(checks).to_csv(folder / "offset_checks.csv", index=False)
            data = pd.DataFrame(records)
            path = folder / "offset_samples.csv.gz"
            data.to_csv(path, index=False)
            args = folder, manifest, rows, rows
            self.assertEqual(offset_values(*args).to_dict(), {0: 2.145})
            for i, column, value in ((2, "design_id", "case"), (4, "condition_id", "other")):
                changed = data.copy()
                changed.loc[i, column] = value
                changed.to_csv(path, index=False)
                with self.assertRaisesRegex(ValueError, "misaligned"):
                    offset_values(*args)

    def test_reject_corrupt_variables_partitions_and_empty_masks(self):
        for field, value in (("vb", np.nan), ("inp", 0), ("inp", 6), ("split", "test"),
                             ("temperature_c", 25), ("gm_s", np.nan), ("gm_s", np.inf)):
            rows = self.rows.copy()
            rows.loc[0, field] = value
            with self.subTest(field=field), self.assertRaises(ValueError):
                check_designs(rows, ["vb", "inp"], ["gm_s", "offset_v"])

    def test_geometry_and_family_ids_cannot_hide_split_overlap(self):
        graphs = {"t": {"cluster": "pair"}, "u": {"cluster": "pair"}}
        variables = ("vb", "inp", "minp")

        def index(rows):
            return partition_index(rows, check_designs(rows, variables, ["gm_s"]), variables, graphs)

        first = self.rows.assign(minp=2, family_group_id="family")
        other = first.assign(topology="u", inp=10, minp=1, vb=.3, design_id="e", group_id="h")
        self.assertEqual(check_partitions([index(first), index(other)]), (2, 1))
        with self.assertRaisesRegex(ValueError, "family crosses"):
            check_partitions([index(first), index(other.assign(split="test"))])
        with self.assertRaisesRegex(ValueError, "related geometries"):
            index(pd.concat([first, other.assign(split="test", family_group_id="invented")], ignore_index=True))
        with self.assertRaisesRegex(ValueError, "duplicate geometry"):
            index(pd.concat([first, other.assign(topology="t")], ignore_index=True))
        with self.assertRaisesRegex(ValueError, "assignment changes"):
            index(first.assign(family_group_id=["family", "family", "other"]))
        for field in ("design_id", "group_id"):
            with self.assertRaisesRegex(ValueError, "ID reused"):
                check_partitions([index(first), index(other.assign(**{field: first[field]}))])

    def test_count_overlapping_repairs_once_per_row_and_skip_unchanged_rechecks(self):
        rows = self.rows.assign(condition_id=["cold", "nom", "hot"], original_dropout_v=[.2, np.nan, np.nan])
        points = pd.DataFrame(dict(design_id="d", condition_id=["cold", "hot", "nom", "nom"],
                                   field=["gain", "gain", "functionality", "i_vdd"],
                                   original=["1", "0.0", "nonfunctional", ".1"],
                                   confirmed=["2", "0", "functional", ".2"]))
        values, flips = correction_counts(rows, ["dropout_v", "gain"], points)
        self.assertEqual(values.tolist(), [2, 0, 0])
        self.assertEqual(flips.tolist(), [False, True, False])

    def test_confirmation_requires_order_setting_and_isolated_agreement(self):
        signals = {k: dict(vlo=-.008, vhi=.008) for k in
                   ("tight-batch", "tight-reverse", "fine-batch", "fine-reverse", "single")}
        self.assertEqual(confirmed_values("differential_dc", .8, signals), {"dc_gain": 1.})
        signals["single"]["vhi"] = .007
        with self.assertRaisesRegex(ValueError, "disputed"):
            confirmed_values("differential_dc", .8, signals)
        del signals["single"]
        with self.assertRaisesRegex(ValueError, "incomplete"):
            confirmed_values("differential_dc", .8, signals)

    def test_reject_amplified_error_even_if_endpoints_look_close(self):
        signals = {k: dict(vlo=.55, vnom=.5501) for k in
                   ("tight-batch", "tight-reverse", "fine-batch", "fine-reverse", "single")}
        signals["tight-batch"]["vnom"] += 1e-5
        with self.assertRaisesRegex(ValueError, "disputed"):
            confirmed_values("ldo_dc", .8, signals)

    def test_repair_does_not_transfer_between_designs_or_pvts(self):
        ids = dict(design_id="d", condition_id="tt")
        rows = pd.DataFrame([dict(ids, pdk="freepdk3", dc_gain=12., step_gain=1.)])
        audit = pd.DataFrame([ids])
        change = ("differential_dc", 0, "group", 1, ids, dict(dc_gain=1.))
        with self.assertRaisesRegex(ValueError, "wrong observation"):
            apply_points("differential", rows, audit.assign(condition_id="ff"), [change])
        records = apply_points("differential", rows, audit, [change])
        self.assertEqual((records[0]["original"], rows.dc_gain[0], rows.step_gain[0]), (12., 1., 1.))
