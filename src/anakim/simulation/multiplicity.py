"""Check that each HSPICE model and wrapper honors the OTA parallel-device count."""

from concurrent.futures import ThreadPoolExecutor
import math
from pathlib import Path

from anakim.dataset.ota import device_template, point_label
from anakim.dataset.quality import table
from anakim.dataset.release import read
from anakim.simulation.qualification import write_json
from anakim.simulation.sweep import measurements, render_sweep, simulate


def check_multipliers(work: Path, version: str, jobs: int, verify: bool = False) -> list[dict]:
    sources = work / "data/sources" / version
    spaces = sources / "configs/spaces"
    cfg = read(spaces / ("collection.json" if (spaces / "collection.json").exists() else "expansion.json"))
    base = work / "data/releases" / cfg["base"]
    headers = read(sources / "headers.json")
    catalog = read(work / "data/pdk" / version / "catalog.json")
    points = [pt for pt in read(base / "conditions.json") if pt["condition_id"] == pt["device_condition_id"]]
    probe = (sources / "circuits/smoke/mos_dc.sp").read_text()
    probe = probe.replace(".param rid=1", ".DATA candidates rid multest\n.ENDDATA")
    probe = probe.replace("${geometry}", "${geometry} M='multest'")
    probe = probe.replace(".dc Vstep 0 1 0.25", ".dc Vstep 0 1 0.25 SWEEP DATA=candidates")
    rows = {i: {"multest": m} for i, m in enumerate([1, *cfg["ota_max_size_multipliers"]], 1)}
    fields = [f"{kind}{i}" for kind in "np" for i in range(5)]
    currents = {(r["condition_id"], r["model"], int(r["size"]), float(r["abs_vgs_v"])): float(r["id_a"])
                for r in table(base, "device_curves")}

    def check(pt: dict) -> dict:
        name, label = pt["pdk"], point_label(pt)
        size = read(sources / f"configs/spaces/ota_5t/{name}.json")["pilot_sizes"][-1]
        model = dict(catalog[name], probe_size=size)
        deck = headers[label] + render_sweep(device_template(model, probe), rows)
        path = work / "runs/hspice" / version / f"multiplicity-{label}"
        if verify:
            attempt = read(path / "attempt.json")
            raw = measurements((path / "result.ms0").read_text(), rows, fields, pt["temperature_c"])
            if (deck != (path / "deck.sp").read_text()
                    or raw != {int(i): r for i, r in attempt["results"].items()}):
                raise ValueError(f"multiplier evidence changed at {path}")
        else:
            attempt = simulate(path, "hspice", deck, rows, fields, pt["temperature_c"], "dc", {})
            write_json(path / "attempt.json", attempt)
            raw = attempt.get("results", {})
        if attempt["status"] != "completed":
            raise RuntimeError(f"failed multiplier check in {path}")
        for kind, device in model["models"].items():
            polarity = kind[0]
            for rid, row in rows.items():
                for i in range(5):
                    current = currents[pt["condition_id"], device, size, pt["vdd_v"]*i/4]
                    actual = raw[rid][f"{polarity}{i}"]
                    if not math.isclose(actual, current * row["multest"], abs_tol=1e-11, rel_tol=1e-3):
                        raise ValueError(f"{label} {polarity} multiplier {row} failed at bias {i}")
        return dict(condition_id=pt["condition_id"], attempt=attempt)

    with ThreadPoolExecutor(max_workers=jobs) as pool:
        results = list(pool.map(check, points))
    report = work / "runs/experiments" / version / "multiplicity.json"
    if verify:
        if results != read(report):
            raise ValueError("multiplier report changed")
    else:
        write_json(report, results)
    return results
