"""Training geometry, technology totals and audit boundaries for the 55 nm additions."""

from copy import deepcopy
from importlib.util import find_spec
import json
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT / "src"), str(ROOT / "scripts")]
AVAILABLE = all(find_spec(p) for p in ("numpy", "pandas"))

if AVAILABLE:
    import pandas as pd
    from anakim.dataset.extension import campaign_tables, interrupted_sweeps
    from anakim.dataset.files import read
    from anakim.dataset.phases import PHASES
    from anakim.pdk.catalog import digest
    from anakim.simulation import balance55
    from anakim.simulation.performance import check_response_labels
    from anakim.simulation.icsprout55 import KIT


@unittest.skipUnless(AVAILABLE, "install the data dependencies")
class ProcessBalanceTests(unittest.TestCase):
    def test_interrupted_launch_needs_the_same_deck_and_ordered_mapping(self):
        with TemporaryDirectory() as folder:
            work = Path(folder)
            for run in ("partial", "retry"):
                path = work / "runs/hspice" / run / "sample-batch"
                path.mkdir(parents=True)
                (path / "deck.sp").write_text("test\n.end\n")
                (path / "rows.csv").write_text(f"run_id,row_id,design_id\n{run},1,a\n{run},2,b\n")
            campaign = dict(reuse=["partial"])
            history = pd.DataFrame([dict(run_id="retry", batch_id=path.name, status="completed",
                                         deck_sha256=digest(path / "deck.sp"))])
            event, = interrupted_sweeps(work, campaign, history)
            self.assertEqual((event["run"], event["replacement"]), ("partial", "retry"))
            partial = work / "runs/hspice/partial/sample-batch"
            (partial / "result.lis").write_text("Unable to checkout (hspice)")
            (partial / "attempt.json").write_text(json.dumps(dict(
                status="failed", deck_sha256=digest(partial / "deck.sp"), elapsed_s=127.1)))
            retry, = interrupted_sweeps(work, campaign, history)
            self.assertEqual(retry["reason"], "license_checkout")
            self.assertEqual(retry["listing_sha256"], digest(partial / "result.lis"))
            with self.assertRaises(ValueError):
                interrupted_sweeps(work, campaign, history.assign(status="failed"))
            with self.assertRaises(ValueError):
                interrupted_sweeps(work, campaign, history.assign(deck_sha256="x"))
            (path / "rows.csv").write_text("run_id,row_id,design_id\nretry,1,b\nretry,2,a\n")
            with self.assertRaises(ValueError):
                interrupted_sweeps(work, campaign, history)

    def test_category_specific_append_boundaries(self):
        manifest = {"extension": {
            "functional_parent": {"tables": {"a": 1, "b": 2, "c": 3}},
            "reliability_parent": {"tables": {"a": 4}},
            "switch_parent": {"tables": {"a": 5, "c": 6}},
            "balance_parent": {"tables": {"a": 7, "b": 8, "c": 9}},
        }}
        start, stop = campaign_tables(manifest, "functional_parent")
        self.assertEqual(start, {"a": 1, "b": 2, "c": 3})
        self.assertEqual(stop, {"a": 4, "b": 8, "c": 6})
        self.assertEqual(campaign_tables(manifest, "switch_parent")[1]["c"], 9)
        self.assertEqual(campaign_tables(manifest, "balance_parent")[1], {})

    def test_ota_label_threshold_survives_reordering(self):
        reading = {"i_hi": 2.000001e-9, "i_lo": 0., "i_vdd": -1e-6}
        with self.assertRaisesRegex(ValueError, "order-dependent"):
            check_response_labels("ota_dc", 1.2, {1: reading}, {1: dict(reading, i_hi=1.999999e-9)})

    def test_repeatable_draw_excludes_pilot_widths_and_rejects_unbound_sizes(self):
        config = read(ROOT / balance55.SPACE)
        graph = read(ROOT / "data/releases/phase5/graphs.json")["delay_four"]
        model = read(ROOT / "configs/pdks/icsprout55.json")
        def draw(plan):
            return balance55.draw(ROOT, plan, "delay_four", graph, KIT, model, ["width", "rk", "cff", "outff"])
        rows = draw(config)
        pd.testing.assert_frame_equal(rows, draw(config))
        self.assertTrue(rows.group_id.is_unique and rows.design_id.is_unique and rows.split.eq("train").all())
        self.assertFalse(rows.width.isin(read(ROOT / "configs/spaces/ota_5t/icsprout55.json")["pilot_sizes"]).any())
        for bad in ({"levels": {"cff": [2]}}, {"widths": {"tail": [300, 500]}}, {"widths": {"width": [1, 2]}}):
            plan = deepcopy(config)
            plan["circuits"]["delay_four"].update(bad)
            with self.assertRaises(ValueError):
                draw(plan)

    def test_technology_median_and_holdout_counts(self):
        cells = pd.concat([pd.read_csv(ROOT / "data/releases" / phase / "cells.csv") for phase in PHASES])
        growth = pd.read_csv(ROOT / "docs/performance/pretraining/quality.csv")
        self.assertEqual((len(growth), growth.designs.sum()), (108, 461068))
        # The median matched immediately before the later quality and reference campaigns.
        cells = cells.merge(growth[["topology", "pdk", "designs"]], how="left", validate="one_to_one")
        cells["train"] -= cells.designs.fillna(0).astype(int)
        self.assertFalse(cells.train.lt(0).any())
        sizes = cells.groupby("pdk")[["train", "test", "validation"]].sum()
        totals = sizes.sum(axis=1)
        self.assertEqual(totals[KIT], totals.drop([KIT, "sky130"]).median())
        self.assertEqual(totals["sky130"], 334844)
        self.assertEqual(sizes.loc[KIT].tolist(), [252004, 264, 184])
        by_category = cells.groupby(["category", "pdk"])[["train", "test", "validation"]].sum().sum(axis=1).unstack()
        plan = pd.DataFrame(read(ROOT / balance55.SPACE)["circuits"]).T
        added = plan.groupby("category").train.sum().astype(int)
        self.assertEqual((len(plan), len(added), added.sum()), (60, 23, 201797))
        before = by_category[KIT] - added.reindex(by_category.index, fill_value=0)
        reference = by_category.drop(columns=[KIT, "sky130"]).fillna(0).median(axis=1)
        self.assertEqual(set(added.index), set(before[before.lt(reference)].index))
        self.assertTrue(by_category.loc[added.index, KIT].le(reference.loc[added.index]).all())
