"""Masks, physical targets, and the fixed support/query boundary."""

from importlib.util import find_spec
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

from anakim.simulation.sweep import measurements

DATA = find_spec("pandas") is not None
MODEL = DATA and find_spec("torch") is not None
if DATA:
    import numpy as np
    import pandas as pd
    from anakim.dataset.endpoints import ALL_PORTS, ENDPOINTS, FEATURES, PerformanceCell
    from anakim.dataset.performance import ONCE, SLOTS, TARGETS, performance
    from anakim.dataset.phases import PHASES, Dataset
    from anakim.dataset.updates import (check_sweeps, correction_records, coverage, derive, finish, order_hash,
                                        qualified, supplement, write_table)
    from anakim.dataset.transfer import connectivity
    from anakim.pdk.catalog import digest
    from anakim.performance.metrics import loop
    from anakim.performance.arrays import SPAN
    from anakim.simulation.qualification import write_json
    from anakim.evaluation.performance import performance_scores, support_mean, fixed_topology
    from anakim.simulation.performance import (FULL_TESTS, TESTS, analysis_for, bench, category, collect, disputed,
                                               resolve, windowed_slew)
if MODEL:
    import torch
    from anakim.models.circuit import support_stats
    from anakim.training.transfer import Grid, Fold, fit, performance_loss


class Crossings(unittest.TestCase):
    def test_only_optional_failed_measurements_are_masked(self):
        raw = "$DATA1\ntitle\nrow_id gain bw_hz temper alter#\n1 0 failed 25 1"
        args = ({1: {}}, ["gain", "bw_hz"], 25)
        self.assertEqual(measurements(raw, *args, ("bw_hz",)), {1: {"gain": 0.}})
        for changed in (raw.replace("1 0", "1 failed"), raw.replace("1 0", "2 0"),
                        raw.replace("failed", "nan"), raw.replace("25", "40")):
            with self.assertRaises(ValueError):
                measurements(changed, *args, ("bw_hz",))
        with self.assertRaises(ValueError):
            measurements(raw, *args)


@unittest.skipUnless(DATA, "install pandas")
class PhysicalTargets(unittest.TestCase):
    def test_slew_crossings_use_absolute_times_and_logged_row_ids(self):
        with TemporaryDirectory() as tmp:
            path = Path(tmp)
            log = path / "result.lis"
            log.write_text(" row_id= 1.024k\n"
                           " rise_s= 4.9u  targ= 20.1u  trig= 15.2u\n"
                           " fall_s= 90n  targ= 20.19u  trig= 20.1u\n"
                           " row_id= 2.0\n"
                           " rise_s= 1u  targ= 16.5u  trig= 15.5u\n"
                           " fall_s=-200n  targ= 20.2u  trig= 20.4u\n")
            rows = {2: dict(rise_s=1e-6, fall_s=-200e-9), 1024: dict(rise_s=4.9e-6, fall_s=90e-9)}
            self.assertEqual(windowed_slew(path, rows), {2: dict(rise_s=1e-6), 1024: dict(fall_s=90e-9)})
            with self.assertRaisesRegex(ValueError, "wrong listing row"):
                windowed_slew(path, {2: rows[2]})
            rows[2]["rise_s"] = 2e-6
            with self.assertRaisesRegex(ValueError, "inconsistent"):
                windowed_slew(path, rows)

    def test_selective_refresh_requires_all_processes_and_pinned_bench(self):
        with TemporaryDirectory() as tmp:
            folder = Path(tmp)
            source = "circuits/adc/shared/tb_tone.sp"
            dut = "circuits/adc/flash_3b/dut.sp"
            hashes = {p: digest(ROOT / p) for p in (source, dut)}
            ds = unittest.mock.Mock(phase="phase5", manifest=dict(origin={}, rows_sha256={"adc": "x"},
                                    topologies={"adc": ["flash_3b"]}, benches={dut: hashes[dut]}))
            info = dict(failures=[], pilot=False, datasets={"phase5": {"adc": "x"}}, sources=hashes,
                        kinds=["adc_tone", "adc_ramp"], pdks=["sky130"])
            path = folder / "runs/hspice/sweep/run.json"
            path.parent.mkdir(parents=True)
            write_json(path, info)
            args = ROOT, folder, ["sweep"], [ds]
            runs, sources = qualified(*args, ["sky130"], ["adc_tone"])
            self.assertEqual(list(runs), [("sky130", "adc_tone")])
            self.assertEqual(sources, hashes)
            with self.assertRaisesRegex(ValueError, "incomplete performance grid"):
                qualified(*args, ["sky130", "asap7"], ["adc_tone"])
            hashes[source] = "changed"
            write_json(path, info)
            with self.assertRaisesRegex(ValueError, "changed source"):
                qualified(*args, ["sky130"], ["adc_tone"])

    def test_published_benches_and_batch_pairs(self):
        for phase in PHASES:
            dataset = Dataset(phase, ROOT / "data/releases")
            self.assertEqual(dataset.manifest["targets"], {k: list(TARGETS[k]) for k in dataset.categories})
            for path, expected in dataset.manifest["benches"].items():
                self.assertEqual(digest(ROOT / path), expected, path)
            check_sweeps(dataset)

    def test_replay_rejects_missing_and_overlapping_batches(self):
        with TemporaryDirectory() as tmp:
            folder = Path(tmp)
            dataset = unittest.mock.Mock(folder=folder, manifest={"topologies": {"buck": ["pwm"]}})
            dataset.load.return_value = {"cid": dict(pdk="asap7", corner="FF", temperature_c=-40)}
            pairs = pd.DataFrame([
                dict(run_id="sweep", batch_id=f"pwm-asap7-FF--40-{start}-load-{order}", topology="pwm",
                     engine="hspice", analysis="tran", version="v", status="completed", rows=2048,
                     deck_sha256="d", rows_sha256="m", raw_sha256="r", bench="buck_load")
                for start in (0, 2048) for order in ("batch", "reverse")])
            path = folder / "attempts.csv"
            pairs.to_csv(path, index=False)
            check_sweeps(dataset)
            pairs.iloc[:-1].to_csv(path, index=False)
            with self.assertRaisesRegex(ValueError, "replay"):
                check_sweeps(dataset)
            pairs.batch_id = pairs.batch_id.str.replace("2048", "2047")
            pairs.to_csv(path, index=False)
            with self.assertRaisesRegex(ValueError, "overlapping"):
                check_sweeps(dataset)

    def sweeps(self, deck, count, reading, triggers=()):
        """Resolve rows against a simulator that logs like HSPICE. Return the outcome and the sweeps it ran."""
        calls = []
        with TemporaryDirectory() as tmp:
            used = {}

            def run(tag, batch, source):
                calls.append((tag, list(batch), source))
                used[tag] = Path(tmp) / tag
                used[tag].mkdir()
                log, results, rebuilt = [], {}, False
                for position, i in enumerate(batch, 1):
                    if i in triggers and not rebuilt:
                        log.append("**info** rebuilding matrix with pivot option")
                        rebuilt = True
                    log.append(f"*** data name = candidates , index = {position} ***")
                    results[i] = reading(tag, i, rebuilt)
                (used[tag] / "result.lis").write_text("\n".join(log))
                return results

            inputs = {i: dict(w=i) for i in range(1, count + 1)}
            return resolve(inputs, deck, run, used, "", dict(t_s=1e-15, v=1e-6)), calls

    def test_disputed_rows_take_a_reading_that_ignores_sweep_order(self):
        deck = ".option runlvl=5\n.DATA candidates rid w\n.ENDDATA\n.tran 1n 1u SWEEP DATA=candidates\n"

        def reading(unsettled):
            return lambda tag, i, _: dict(v=1., t_s=1e-9 * (1 + (i == 4) * (
                0.01 * (tag == "reverse") + unsettled * (tag == "finer-reverse"))))

        (final, _, _, bad, blank), calls = self.sweeps(deck, 20, reading(1e-4))
        self.assertEqual((final[4], bad, blank), (dict(v=1., t_s=1e-9), [4], {}))
        self.assertEqual([c[:2] for c in calls[2:]], [("finer-batch", [3, 4, 5]), ("finer-reverse", [5, 4, 3])])
        self.assertTrue(all("runlvl=6" in c[2] for c in calls[2:]))
        (final, _, _, bad, blank), _ = self.sweeps(deck, 20, reading(0.01))
        self.assertEqual((final[4], blank), (dict(v=1.), {4: {"t_s"}}))
        finest = deck.replace("runlvl=5", "runlvl=6 kcltest=1")
        (final, *_), calls = self.sweeps(finest, 20, reading(0))
        self.assertEqual((final[4], len(calls)), (dict(v=1.), 2))
        with self.assertRaisesRegex(ValueError, "unresolved"):
            self.sweeps(finest, 9, reading(0))
        ids = dict(design_id="aa", condition_id="bb", topology="t", batch="cell", row_id=4, signal="t_s")
        record = correction_records([dict(ids, reads=[1., None, 2., 3.])],
                                    [dict(batch_id="cell-batch", run_id="r")]).iloc[0]
        self.assertEqual((record.run_id, record.original, record.comparison, record.corrected), ("r", 1., 2., 3.))
        self.assertTrue(pd.isna(record.check))

    def test_a_disputed_band_loses_both_edges(self):
        self.assertEqual(disputed(dict(below=1., above=2.), dict(below=1.5, above=2.)), {"below", "above"})

    def test_only_rows_before_a_matrix_rebuild_count(self):
        """Rows between two rebuilds agree in both orders on a wrong value."""
        deck = ".option kcltest=1\n.DATA candidates rid w\n.ENDDATA\n.ac dec 1 1 10 SWEEP DATA=candidates\n"
        for triggers in ((), (7,), (3, 12), (1, 20), (6, 7, 8)):
            (final, _, _, bad, blank), calls = self.sweeps(
                deck, 20, lambda tag, i, rebuilt: dict(v=i + 0.5 * (rebuilt and i not in triggers)), triggers)
            self.assertEqual(final, {i: dict(v=float(i)) for i in range(1, 21)}, triggers)
            self.assertEqual((bad, blank), ([], {}))
            self.assertEqual(len(calls) == 2, not triggers)

    def test_sweeps_that_keep_a_raised_conductance_are_measured_again(self):
        """Both orders can agree on wrong values between two hard rows, so agreement is not enough."""
        deck = ("* test\n.DATA candidates rid w\n.ENDDATA\n.dc x 0 1 1 SWEEP DATA=candidates\n"
                ".measure dc row_id param='rid'\n.measure dc offset_v find v(out) at=1\n.end\n")
        rows = pd.DataFrame(dict(design_id=list("abc"), condition_id="d", split="train", w=[1, 2, 3]))
        key = ("t", "sky130", "TT", 25, 1.8)

        strict = deck.replace(".dc", ".option kcltest=1\n.dc")

        def simulator(cure):
            def simulate(path, engine, text, batch, *_, timeout=None):
                path.mkdir(parents=True)
                hard = cure not in text
                (path / "result.lis").write_text("it did converge to a gmindc=1e-11" if hard else "")
                return dict(status="completed", results={i: dict(offset_v=float(not hard)) for i in batch})
            return simulate

        for source, cure, cured in ((deck, "kcltest=1", True), (strict, "dv=0.1", True), (deck, "dv=0.1", False),
                                    (strict, "never", False)):
            with TemporaryDirectory() as tmp, patch("anakim.simulation.performance.simulate", simulator(cure)):
                args = (Path(tmp), "ota_static", key, ["w"], rows, source, 0, False)
                if cured:
                    collect(*args)
                    self.assertEqual({p.name.split("static-")[1] for p in Path(tmp).iterdir()},
                                     {"batch", "reverse", "balanced-batch", "balanced-reverse"})
                else:
                    with self.assertRaisesRegex(ValueError, "raised GMINDC"):
                        collect(*args)

    def test_dataset_rejects_changed_tables_and_joins_audit_columns_by_identity(self):
        rows = pd.DataFrame([dict(topology=t, pdk="sky130", design_id=f"a{4096 * i + d:063x}", condition_id=f"b{c:063x}",
                                  split="train", corner="TT", temperature_c=temp, vdd_v=1.8, rk=1.5, tplh_s=1e-9,
                                  functionality="functional")
                             for i, t in enumerate(("delay_four", "delay_six")) for d in range(4096)
                             for c, temp in enumerate((-40, 25, 125))])
        with TemporaryDirectory() as tmp:
            folder = Path(tmp) / "phase5"
            folder.mkdir()
            write_table(rows, folder / "delay.csv.gz")
            audit = rows[["design_id", "condition_id"]].assign(probe_v=range(len(rows)), group_id=rows.design_id)
            write_table(audit, folder / "delay_audit.csv.gz")
            cells = pd.DataFrame([dict(category="delay", topology=t, pdk="sky130", train=4096, validation=0, test=0,
                                       functional=3 * 4096, nonfunctional=0) for t in ("delay_four", "delay_six")])
            cells.to_csv(folder / "cells.csv", index=False)
            write_json(folder / "conditions.json", {f"b{c:063x}": dict(pdk="sky130", corner="TT",
                       vdd_v=1.8, temperature_c=temp) for c, temp in enumerate((-40, 25, 125))})
            info = dict(dataset="phase5", topologies=dict(delay=["delay_four", "delay_six"]),
                        variables=dict(delay=dict(rk="kohm")), rows_sha256=dict(delay=order_hash(rows, ["rk"])))
            finish(folder, info, jobs=1)
            dataset = Dataset("phase5", Path(tmp))
            self.assertEqual((dataset.designs, dataset.targets("delay")), (8192, ("tplh_s",)))
            joined = dataset.table("delay", ["probe_v", "rk"])
            self.assertEqual((list(joined), joined.probe_v.iloc[-1]), (["probe_v", "rk"], len(rows) - 1))
            with self.assertRaisesRegex(ValueError, "schema"):
                performance(dataset, "delay")
            with self.assertRaisesRegex(ValueError, "changed designs"):
                finish(folder, dict(info, rows_sha256=dict(delay="0")), jobs=1)
            cells.assign(functional=1).to_csv(folder / "cells.csv", index=False)
            with self.assertRaisesRegex(ValueError, "cells.csv"):
                finish(folder, info, jobs=1)
            write_table(rows.iloc[::-1], folder / "delay.csv.gz")
            with self.assertRaisesRegex(ValueError, "checksum"):
                Dataset("phase5", Path(tmp))

    def test_coverage(self):
        from anakim.performance.benchmarks import METRICS
        self.assertEqual(TARGETS.keys(), ENDPOINTS.keys() | SPAN.keys() | METRICS.keys())
        self.assertEqual((sum(map(len, TARGETS.values())), SLOTS), (598, 24))
        self.assertEqual({category(t) for t in FULL_TESTS}, set(ENDPOINTS))
        for kind in SPAN:
            self.assertIn(".measure dc row_id", bench(ROOT, kind + "_dc").read_text())
        for test in (*TESTS, *FULL_TESTS):
            text = bench(ROOT, test).read_text()
            self.assertIn("$top", text)
            self.assertIn(f".measure {analysis_for(test)} row_id", text)
            self.assertIn(category(test), TARGETS)
        forbidden = {"i_vdd", "idd_a", "preamp_v", "tail_v", "internal_v", "branch_v",
                     "functionality", "stage_v", "low_v", "high_v", "before_v", "after_v"}
        for metrics in TARGETS.values():
            self.assertGreaterEqual(len(metrics), 7)
            self.assertEqual(len(metrics), len(set(metrics)))
            self.assertFalse(forbidden.intersection(metrics))

    def test_physical_units_and_pvt_spans(self):
        ac = pd.DataFrame(dict(gain_db=[20.] * 3, gain1k=18., rail1k=-21.,
                               bw_hz=[3e6, np.nan, 5e6], unity_hz=1e7))
        rows = supplement("ota", ac, 1.).assign(design_id="aa", condition_id=["01", "02", "03"],
            gm_s=[1e-6, -1e-6, 0], temperature_c=[25, -40, 125], supply_power_w=0., pulse_swing_v=0.)
        self.assertNotEqual(order_hash(rows), order_hash(rows.iloc[::-1]))
        y = derive("ota", rows)
        self.assertEqual(y.gbw_hz[0], 30e6)
        self.assertTrue(np.isnan(y.gbw_hz[1]))
        self.assertEqual(y.psrr_1khz_db[1], 39)
        self.assertEqual(y.gm_span_s.dropna().tolist(), [2e-6])
        self.assertEqual(y.functionality.tolist(), ["functional", "nonfunctional", "nonfunctional"])
        self.assertEqual(y.supply_power_w.tolist(), [0.] * 3)

    def test_transient_errors_use_the_original_voltage_windows(self):
        inputs = pd.DataFrame(dict(after_v=[1.35, .7], vdd_v=[2., 1.], output_error_v=[0., 1.],
                                   high_v=[1.4, .7], low_v=[1.35, .7]))
        result = derive("ldo", inputs)
        np.testing.assert_allclose(result.transient_error_v, [-.05, 0.])
        self.assertEqual(result.output_error_v.tolist(), [0., 1.])
        for kind in ("adc", "dac"):
            codes = pd.DataFrame({f"d{i}_v": [i/8, i/4] for i in range(8)}).assign(vdd_v=[1., 2.])
            codes.loc[1, "d3_v"] += .25
            np.testing.assert_allclose(derive(kind, codes).rms_error_lsb, [0., 1/np.sqrt(8)])
            codes.loc[1, "d7_v"] = np.nan
            self.assertTrue(np.isnan(derive(kind, codes).rms_error_lsb.iloc[1]))

    def test_temperature_spreads_are_counted_once(self):
        names = [n for n in TARGETS["bandgap"] if n not in ONCE]
        rows = pd.DataFrame({n: np.ones(3) for n in names}).assign(
            design_id="aa", condition_id=["01", "02", "03"], temperature_c=[25, -40, 125], topology="dual_pnp",
            pdk="sky130", split="train", ref_span_v=[0., np.nan, np.nan], tempco_ppm_c=[9., np.nan, np.nan])
        counts = {r["metric"]: (r["eligible"], r["measured"]) for r in coverage("bandgap", rows)}
        self.assertEqual({counts[n] for n in ONCE if n in counts}, {(1, 1)})
        self.assertEqual(counts["min_supply_v"], (3, 3))
        with self.assertRaises(ValueError):
            coverage("bandgap", rows.assign(tempco_ppm_c=9.))

    def test_every_target_has_a_regression_unit(self):
        from anakim.dataset.joint import unit as physical_unit
        self.assertEqual(physical_unit("tuning_slope_hz_per_v"), "Hz/V")
        self.assertEqual(physical_unit("current_gain"), "A/A")
        self.assertEqual(physical_unit("transducer_gain"), "1")
        self.assertEqual(physical_unit("reflection_magnitude"), "1")
        self.assertEqual(physical_unit("gain_10ghz"), "V/V")
        for kind in TARGETS:
            cell = PerformanceCell(kind, "t", "asap7", "expansion", np.array(["a"]), np.array(["train"]),
                                   [dict(vdd_v=.7, temperature_c=25)], None, None, None, None)
            for metric, unit in zip(cell.metrics, cell.unit):
                self.assertTrue(physical_unit(metric))
                dimensionless = metric in ("efficiency", "ratio", "line_regulation", "reflection_magnitude") or "gain" in metric
                self.assertTrue(unit != 1 or dimensionless, f"{kind} {metric}")

    def test_margins_keep_the_sign_of_loop_stability(self):
        """Ordinary, unstable, leading at 1 Hz, beyond one turn, unstable inner loop, and no unity crossing."""
        raw = pd.DataFrame(dict(start_deg=[179.9, 179.9, -179.9, 179.9, 179.9, 179.9],
                                phase=[60., -67., -300., -309., 254., np.nan],
                                cross_db=[-12., 14., 3., 92., np.nan, -40.], wrap_db=[-80., np.nan, -9., 20., np.nan, np.nan]))
        margins = loop(raw)
        np.testing.assert_equal(margins["phase_margin_deg"].to_numpy(), [60, -67, 60, -309, -106, np.nan])
        np.testing.assert_equal(margins["gain_margin_db"].to_numpy(), [12, -14, 9, -92, np.nan, 40])

    def test_zero_rail_response_is_not_finite_psrr(self):
        raw = pd.DataFrame(dict(rail1k=[-560., 0.], rail1m=[-20., -560.]))
        labels = supplement("bandgap", raw, 1.8)
        np.testing.assert_equal(labels.to_numpy(), [[np.nan, 20.], [0., np.nan]])

    def test_dc_and_timing(self):
        codes = pd.DataFrame([np.arange(8) * 0.1])
        np.testing.assert_allclose(supplement("dac_dc", codes, .8), 0., atol=1e-12)
        clamped = supplement("ota_dc", pd.DataFrame(dict(i_lo=[-3e-6], i_hi=[1e-6], i_vdd=[-2e-6])), .8)
        self.assertAlmostEqual(clamped.gm_s[0], 2e-3)
        self.assertAlmostEqual(clamped.supply_power_w[0], 1.6e-6)
        line = pd.DataFrame(dict(vnom=[.55], vlo=[.549]))
        self.assertAlmostEqual(supplement("ldo_dc", line, 2.).line_regulation[0], .05)
        edges = pd.DataFrame(dict(tplh_s=[1e-10, 11e-9], tphl_s=[2e-9, np.nan]))
        self.assertEqual(supplement("delay", edges, 1.).count().tolist(), [1, 1])


@unittest.skipUnless(MODEL, "install PyTorch and pandas")
class PhysicalModel(unittest.TestCase):
    def test_masked_loss_and_no_support(self):
        support = torch.tensor([[[0., float("nan")], [2., float("nan")]]])
        mean, scale = support_stats(support)
        self.assertEqual(mean.tolist(), [[[1., 0.]]])
        self.assertEqual(scale[0, 0, 1].item(), 1.)
        self.assertTrue((support_stats(support[:, :0])[1] == 1.).all())
        truth = torch.ones(2, 3, SLOTS)
        truth[0, :, 6] = torch.nan
        truth[1] = torch.nan
        pred = torch.zeros_like(truth, requires_grad=True)
        performance_loss(pred, truth, truth[:, :0]).backward()
        self.assertTrue(torch.equal(pred.grad != 0, torch.isfinite(truth)))

    def test_joint_predictions_and_scoring(self):
        graph = Dataset("phase5", ROOT / "data/releases").load("graphs")["delay_four"]
        rng = np.random.default_rng(7)
        y = np.full((3, 125, SLOTS), np.nan)
        y[..., :3] = rng.random((3, 125, 3)) * [1e-9, 1e-9, 1e-4]
        y[0, :, 0] = np.nan
        cell = PerformanceCell("delay", "delay_four", "asap7", "expansion",
            np.array([f"{i:064x}" for i in range(125)]), np.array(["train"] * 120 + ["test"] * 5),
            [dict(vdd_v=.7, temperature_c=t) for t in (-40, 25, 125)], connectivity(graph, ALL_PORTS),
            rng.random((3, 125, FEATURES), dtype=np.float32),
            rng.random((3, 125, len(graph["instances"]), 8), dtype=np.float32), y)
        grid = Grid([cell], "cpu", relative=True)
        model, _ = fit(grid, Fold("", ""), 6, 17, 16, 1, 4, 8)
        for k in (0, 10):
            pred = grid.evaluate(model, 0, k, "test", 17)
            grid.y[:, :, 120:] = -99 if k else torch.nan
            np.testing.assert_array_equal(pred, grid.evaluate(model, 0, k, "test", 17))
            scores = list(performance_scores(cell, pred * cell.unit, "anakim", k))
            self.assertEqual({r["metric"] for r in scores}, set(TARGETS["delay"]))
            self.assertEqual(sum(r["scored"] for r in scores), 40)
        if find_spec("sklearn"):
            gp = fixed_topology(cell, 10, 17, "gp")
            self.assertTrue(np.isfinite(gp[..., :3]).all())
        before = support_mean(cell, 10, 17)
        cell.y[:, 120:] = -999.
        np.testing.assert_array_equal(support_mean(cell, 10, 17), before)
        if find_spec("sklearn"):
            np.testing.assert_array_equal(fixed_topology(cell, 10, 17, "gp"), gp)
