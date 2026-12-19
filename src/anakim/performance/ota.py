"""Extract clamped OTA metrics and compare replays to the independent reference."""

import math

from anakim.simulation.sweep import Row


def ota_metrics(row: Row, vdd: float) -> dict:
    gm = (row["i_hi"] - row["i_lo"]) / 0.002
    return {"gm_s": gm, "idd_a": -row["i_vdd"], "supply_power_w": -row["i_vdd"] * vdd,
            "functionality": "functional" if gm >= 1e-6 else "nonfunctional",
            "specification": "not_run"}


def compare_ota(actual: Row, expected: Row) -> bool:
    a, b = ota_metrics(actual, 1), ota_metrics(expected, 1)
    return (a["functionality"] == b["functionality"]
            and math.isclose(a["gm_s"], b["gm_s"], rel_tol=1e-3, abs_tol=1e-9)
            and all(math.isclose(actual[k], expected[k], rel_tol=1e-3, abs_tol=1e-11)
                    for k in expected))


def observations(ids: dict[int, dict], attempts: list[dict], vdd: float) -> list[dict]:
    """Only independent HSPICE results supply measurements. Keep missing outcomes unknown."""
    singles = {a["row_ids"][0]: a for a in attempts
               if a["engine"] == "hspice" and len(a["row_ids"]) == 1}
    records = []
    for rid, pair in ids.items():
        obs = dict(pair, row_id=rid, status="not_run", functionality="unknown",
                   specification="not_run", gm_s=None, idd_a=None, supply_power_w=None)
        if rid in singles:
            single = singles[rid]
            obs.update(status=single["status"], artifact=single["artifact"])
            if single["status"] == "completed":
                obs.update(ota_metrics(single["results"][rid], vdd))
        records.append(obs)
    return records
