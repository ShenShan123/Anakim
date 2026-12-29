"""Audit the local PDK inventory or run the Phase 1 device and OTA checks."""

import argparse
import json
import os
from pathlib import Path
import re
import sys

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.qualification import qualify
from anakim.pdk.catalog import inventory


def main() -> None:
    pilot = json.loads((REPO / "configs/pilot.json").read_text())
    corners = pilot["ota_qualification"]["temperature_c_by_corner"]
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", help="New qualification ID. Omit for inventory only.")
    parser.add_argument("--pdk", nargs="+", default=[])
    parser.add_argument("--corners", nargs="+", choices=corners, default=["TT"])
    parser.add_argument("--finesim", action="store_true", help="Also compare FineSim SPICE")
    parser.add_argument("--jobs", type=int, default=1, help="Concurrent condition checks")
    parser.add_argument("--spice-only", action="store_true", help="Allow SKY130 without nodeinfo metadata")
    args = parser.parse_args()
    extra = ("icsprout55",) if not args.run_id or "icsprout55" in args.pdk else ()
    catalog, roots = inventory(REPO, pilot, spice_only=args.spice_only, additional=extra)
    for name, pdk in catalog.items():
        print(name, pdk["status"], pdk.get("unsupported", ""))
    if any(catalog.get(n, {}).get("status") != "ready" for n in args.pdk):
        parser.error("every selected PDK must match its model checksums and have a runner")
    if not args.run_id:
        return
    version = args.run_id
    if not re.fullmatch(r"[a-zA-Z0-9_-]+", version) or args.jobs < 1:
        parser.error("use an alphanumeric run ID with underscores or hyphens and positive jobs")
    if any(len(set(items)) != len(items) for items in (args.pdk, args.corners)):
        parser.error("repeated PDK or corner")
    work = Path(os.environ.get("ANAKIM_WORKDIR") or REPO).expanduser()
    if not work.is_absolute():
        parser.error("ANAKIM_WORKDIR must be an absolute path")
    try:
        ok = qualify(REPO, work, version, catalog, roots, args.pdk, args.corners,
                     args.finesim, args.jobs)
    except (OSError, ValueError, RuntimeError) as exc:
        raise SystemExit(str(exc)) from exc
    if not ok:
        raise SystemExit("Qualification failed. See the recorded attempts.")


if __name__ == "__main__":
    main()
