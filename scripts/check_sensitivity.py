"""Probe pilot extremes as independent HSPICE jobs. Never substitute diagnostic labels."""

import argparse
from concurrent.futures import ThreadPoolExecutor
import os
from pathlib import Path
import re
import sys

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.quality import table
from anakim.dataset.release import read, write_table
from anakim.design.transient import measure_names
from anakim.performance.ota import compare_ota, ota_metrics
from anakim.performance.transient import agrees, metrics
from anakim.simulation.qualification import write_json
from anakim.simulation.sensitivity import compare, diagnostic_option, probe
from anakim.simulation.sweep import render_sweep, simulate


def select(base: Path) -> list[tuple[str, dict]]:
    cases = []
    for kind in ("ota", "opamp", "ldo"):
        rows = list(table(base, kind))
        for pdk in read(base / "manifest.json")["pdks"]:
            local = [r for r in rows if r["pdk"] == pdk]
            if kind == "ota":
                worst = min(local, key=lambda r: float(r["gm_s"]))
                if float(worst["gm_s"]) >= 0:
                    continue
            elif kind == "opamp":
                worst = max(local, key=lambda r: max(-float(r["low_v"]), float(r["high_v"])-float(r["vdd_v"]))
                            / float(r["vdd_v"]))
            else:
                worst = max(local, key=lambda r: (float(r["high_v"])-float(r["low_v"]))/float(r["vdd_v"]))
            cases.append((kind, worst))
    cases.extend(("bandgap", r) for r in table(base, "bandgap") if r["functionality"] != "functional")
    buck = list(table(base, "buck"))
    cases.extend(("buck", r) for r in buck if not r["power_ratio"])
    for label in ("functional", "nonfunctional"):
        cases.append(("buck", max((r for r in buck if r["functionality"] == label),
                                   key=lambda r: float(r["power_ratio"] or 0))))
    return cases


def check(work: Path, run: str, kind: str, row: dict) -> list[dict]:
    source = work / "runs/hspice" / row["run_id"] / row["batch_id"]
    template = (source / "deck.sp").read_text()
    rid = int(row["row_id"])
    reference = read(source / "attempt.json")["results"][str(rid)]
    names = template.split(".DATA candidates rid ")[1].splitlines()[0].split()
    params = {rid: {k: float(row[k]) for k in names}}
    ids = {rid: {k: row[k] for k in ("design_id", "condition_id")}}
    single = render_sweep(template, params)
    dc = kind == "ota"
    fields = ["i_lo", "i_hi", "i_vdd"] if dc else measure_names(single)
    vd = float(row["vdd_v"])
    options = {"original": ""}
    if dc:
        options["tight"] = diagnostic_option(kind)
    else:
        options["fine"] = diagnostic_option(kind)
        options["gear"] = diagnostic_option(kind) + " method=gear"
    records = []
    for variant, option in options.items():
        path = work / "runs/hspice" / run / f"{row['batch_id']}-{rid}-{variant}"
        deck = single.replace(".option icsweep", f".option {option}\n.option icsweep") if option else single
        result = simulate(path, "hspice", deck, params, fields, int(row["temperature_c"]),
                          "dc" if dc else "tran", ids)
        write_json(path / "attempt.json", result)
        if result["status"] != "completed":
            raise RuntimeError(f"check failed at {path}")
        raw = result["results"][rid]
        consistent = compare_ota(raw, reference) if dc else agrees(kind, vd, raw, reference)
        if variant == "original" and not consistent:
            raise ValueError(f"independent replay mismatch at {path}")
        values = ota_metrics(raw, vd) if dc else metrics(kind, raw, vd)
        records.append(dict(circuit=kind, pdk=row["pdk"], batch_id=row["batch_id"], row_id=rid,
                            variant=variant, within_pilot_tolerance=int(consistent),
                            label=values["functionality"], gm_s=values.get("gm_s"),
                            low_v=values.get("low_v"), high_v=values.get("high_v"), ref_v=values.get("ref_v"),
                            supply_power_w=values["supply_power_w"], power_ratio=values.get("power_ratio")))
    return records


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--jobs", type=int, default=1)
    parser.add_argument("--expansion", help="Check a training sample from an expansion or system run")
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--filter-leakage", action="store_true", help="Probe 1 Gohm paths in the Phase 5 filter")
    mode.add_argument("--batch-control", action="store_true", help="Repeat the reduced sample at original settings")
    args = parser.parse_args()
    if not re.fullmatch(r"[a-zA-Z0-9_-]+", args.run_id) or args.jobs < 1:
        parser.error("invalid run ID or job count")
    work = Path(os.environ.get("ANAKIM_WORKDIR") or REPO).expanduser()
    if args.expansion:
        if not re.fullmatch(r"[a-zA-Z0-9_-]+", args.expansion):
            parser.error("invalid expansion run ID")
        probe(work, args.expansion, args.run_id, args.jobs, args.filter_leakage, args.batch_control)
        compare(work, args.expansion, args.run_id, args.filter_leakage)
        return
    if args.filter_leakage or args.batch_control:
        parser.error("--filter-leakage and --batch-control require --expansion")
    report = work / "runs/experiments" / args.run_id
    report.mkdir(parents=True)
    cases = select(work / "data/releases" / read(REPO / "configs/spaces/expansion.json")["base"])
    with ThreadPoolExecutor(max_workers=args.jobs) as pool:
        futures = [pool.submit(check, work, args.run_id, kind, row) for kind, row in cases]
        records = [r for f in futures for r in f.result()]
    write_table(report / "comparison.csv", records)
    print(f"{len(cases)} independent replays and {len(records)-len(cases)} sensitivity probes")


if __name__ == "__main__":
    main()
