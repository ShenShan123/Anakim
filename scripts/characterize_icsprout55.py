"""Characterize ICsprout55 SVT widths after the independent RC and OTA qualification."""

import argparse
from concurrent.futures import ThreadPoolExecutor
import os
from pathlib import Path
import re
import sys

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.files import check_files, read
from anakim.dataset.ota import condition
from anakim.dataset.qualification import CIRCUIT, snapshot
from anakim.dataset.release import write_table
from anakim.pdk.catalog import digest, inventory
from anakim.pdk.characterization import collect, decks, evidence, parallel_deck, verify_curves, verify_parallel
from anakim.simulation.qualification import passed, write_json

KIT = "icsprout55"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--qualification", required=True, help="completed scripts/qualify.py run")
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--jobs", type=int, default=3)
    parser.add_argument("--audit", action="store_true", help="audit the saved sweeps without rerunning HSPICE")
    widths_group = parser.add_mutually_exclusive_group()
    widths_group.add_argument("--infill", action="store_true", help="measure intermediate widths on the 10 nm grid")
    widths_group.add_argument("--fine", action="store_true", help="measure widths between the 10 nm steps")
    parser.add_argument("--parallel", help="compare multipliers to explicit devices and a completed gate sweep run")
    parser.add_argument("--summary", type=Path, help="with --parallel, write a record of all HSPICE jobs")
    args = parser.parse_args()
    names = (args.qualification, args.run_id, args.parallel or args.qualification)
    if args.jobs < 1 or not all(re.fullmatch("[a-zA-Z0-9_-]+", s) for s in names):
        parser.error("use a positive job count and valid run identifiers")
    if args.summary and not args.parallel:
        parser.error("--summary requires --parallel")
    work = Path(os.getenv("ANAKIM_WORKDIR") or REPO)
    prior = work / "runs/experiments" / args.qualification
    checks = read(prior / "manifest.json")
    check_files(work, checks)
    pilot = read(REPO / "configs/pilot.json")
    catalog, paths = inventory(REPO, pilot, additional=(KIT,))
    pdk = catalog[KIT]
    widths = read(REPO / f"configs/spaces/ota_5t/{KIT}.json")["pilot_sizes"]
    if args.infill:
        widths = sorted(set(range(200, 1001, 10)) - set(widths))
    if args.fine:
        widths = [w for w in range(200, 1001) if w % 10]
    bench = (REPO / CIRCUIT / "tb_dc.sp").read_text()
    points = [condition(KIT, pdk, bench, c, t)
              for c, t in pilot["ota_qualification"]["temperature_c_by_corner"].items()]
    fixture_dir = work / "data/design" / args.qualification
    fixtures = read(fixture_dir / "designs.json")
    if (pdk != read(work / "data/pdk" / args.qualification / "catalog.json")[KIT]
            or checks["run"]["pdk"] != [KIT] or not passed(read(prior / "rc.json"))
            or set(checks["checks"]) != {p["condition_id"] for p in points}
            or not all(v["passed"] for v in checks["checks"].values())):
        raise ValueError("expected passing RC, MOS and OTA checks at all three operating points")
    sources = (work / "data/sources" / args.run_id if args.audit else
               snapshot(REPO, work, args.run_id, [KIT], Path(__file__).name))
    folder = work / "runs/hspice" / args.run_id
    if args.parallel:
        tasks = [(point, parallel_deck(pdk, paths[KIT], point, widths)) for point in points]
    else:
        tasks = [(point, deck) for point in points
                 for deck in decks(sources, pdk, paths[KIT], point, widths, fixtures)]
    if not args.audit:
        with ThreadPoolExecutor(max_workers=args.jobs) as pool:
            jobs = [pool.submit(collect, folder, point, deck) for point, deck in tasks]
            for job in jobs:
                job.result()
    manifest = work / "runs/experiments" / args.run_id / "manifest.json"
    if manifest.exists():
        saved = read(manifest)
        check_files(work, saved)
        if (saved["qualification"] != args.qualification or saved["run_id"] != args.run_id
                or saved["samples"] != len(widths) * (60 if args.parallel else 30)):
            raise ValueError("changed qualification or run")
    files = [prior / "manifest.json", prior / "rc.json"]
    if args.parallel:
        original = work / "runs/experiments" / args.parallel / "manifest.json"
        check_files(work, read(original))
        if read(original)["qualification"] != args.qualification:
            raise ValueError("inconsistent qualification for reference currents")
        files.append(original)
        rows = verify_parallel(folder, tasks, pdk, work / "data/pdk" / args.parallel / "device_curves.csv")
    else:
        rows = verify_curves(folder, tasks, work / "data/performance" / args.qualification, pdk, widths)
    if not manifest.exists():
        out = work / "data/pdk" / args.run_id
        out.mkdir(parents=True)
        if args.parallel:
            write_table(out / "multiplicity.csv", rows)
        else:
            write_json(out / "models.json", {KIT: pdk})
            write_json(out / "conditions.json", {p["condition_id"]: dict(p, device_condition_id=p["condition_id"])
                                                 for p in points})
            write_table(out / "device_curves.csv", rows)
        files.extend([*out.iterdir(), *sources.rglob("*")])
        files.extend(folder / deck[0] / f for _, deck in tasks
                     for f in ("deck.sp", "rows.csv", "result.ms0", "result.lis", "attempt.json"))
        write_json(manifest, dict(qualification=args.qualification, run_id=args.run_id, samples=len(rows),
                                  sha256={str(f.relative_to(work)): digest(f) for f in files if f.is_file()}))
    if args.summary:
        runs = (args.qualification, args.parallel, args.run_id)
        write_table(args.summary, evidence(work, runs, points, width_count=len(widths)))
    print("Verified", len(tasks), "HSPICE sweeps and", len(rows),
          "multiplicity checks" if args.parallel else "independent device measurements")


if __name__ == "__main__":
    main()
