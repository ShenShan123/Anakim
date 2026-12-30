"""Control the original regulator sizing while keeping the new training inputs and load step fixed."""

import argparse
from concurrent.futures import ThreadPoolExecutor
import os
from pathlib import Path
import random
import re
import sys
from string import Template

import pandas as pd

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.files import read
from anakim.dataset.ota import key
from anakim.design.transient import measure_names
from anakim.pdk.catalog import digest
from anakim.performance.transient import agrees, metrics
from anakim.simulation.benchmarks import prepare
from anakim.simulation.functional import SPACE
from anakim.simulation.performance import clean, raised_gmin, replay
from anakim.simulation.qualification import write_json
from anakim.simulation.sweep import render_sweep, simulate

EXTRA = ["wnm", "wup", "wdrv", "wsink", "wref", "pairm", "biasm", "loadm"]


def control_deck(top, model):
    """Untie the bias mirror, gate source follower and sink. Keep the original compensation."""
    root = REPO / "circuits/ldo"
    original = (root / top / "dut.sp").read_text()
    lines = []
    independent = {9: "wup", 11: "wdrv", 23: "wsink", 24: "wref", **dict.fromkeys(range(14, 23), "wnm")}
    ratios = {5: "pairm", **dict.fromkeys(range(15, 21), "biasm"), 21: "loadm", 22: "loadm"}
    for line in original.splitlines():
        if line.startswith("${prefix}"):
            number = int(line.split("}")[1].split()[0])
            if number in independent:
                line = re.sub(r"\$\{(tail|mir)\}$", "${" + independent[number] + "}", line)
            if number in ratios:
                line += " M='" + ratios[number] + "'"
        lines.append(line)
    dut = "\n".join(lines) + "\n"
    geometry = {p: model["geometry"].format(size=p) for p in ["inp", "mir", "tail", "drive", *EXTRA[:5]]}
    rendered = Template(dut).substitute(prefix=model["prefix"], **model["models"], **geometry)
    bench = (root / "pmos_feedback/tb_tran.sp").read_text().replace("pmos_feedback", top)
    return rendered + bench.replace(" vb ccpf\n", " vb ccpf " + " ".join(EXTRA) + "\n")


def check(folder, task, config, model, verify):
    _, (name, kit, _, _, vd), params, rows, deck, _, _ = task
    top = config["circuits"][name]["source"]
    start = deck.split("* Adapted from AnalogGym", 1)[0]
    control = control_deck(top, model)
    source = start + control
    sizes = read(REPO / f"configs/spaces/ota_5t/{kit}.json")["pilot_sizes"]
    rng = random.Random(key([config["seed"], kit, "independent"]))
    batch, ids, records = {}, {}, []
    for row in rows.to_dict("records"):
        tied = [row["tail"], row["tail"], row["mir"], row["tail"], row["tail"]]
        separate = [rng.choice(grid) for grid in (sizes, sizes[:4], sizes[4:], sizes[4:], sizes[:4])]
        for mode, values in (("tied", [*tied, 1, 1, 1]), ("ratio", [*tied, 2, 4, 8]),
                             ("independent", [*separate, 2, 4, 8])):
            i = len(batch) + 1
            batch[i] = {k: row[k] for k in params} | dict(zip(EXTRA, values, strict=True))
            ids[i] = dict(design_id=key([top, model["revision"], batch[i]]),
                          condition_id=key([kit, top, vd, 25, "TT", control]))
            records.append(dict(pdk=kit, topology=top, row_id=i, mode=mode, matched_design_id=row["design_id"],
                                **ids[i], **batch[i]))
    readings = {}
    for tag, order in [("batch", batch), ("reverse", dict(reversed(batch.items()))),
                       *((f"single-{i}", {i: batch[i]}) for i in (1, 2, 3))]:
        path = folder / f"{top}-{kit}-{tag}"
        rendered = render_sweep(source, order)
        args = (rendered, order, measure_names(source), 25, "tran", ids)
        if not verify:
            write_json(path / "attempt.json", simulate(path, "hspice", *args))
        raw = replay(path, *args, ())
        if raised_gmin(path) or set(order) != clean(path, order):
            raise ValueError(f"invalid solver history at {path}")
        for i, value in raw.items():
            if not agrees("ldo", vd, readings.setdefault(i, value), value):
                raise ValueError(f"order-dependent regulation at {path}/{i}")
    proof = key({str(p.relative_to(folder)): digest(p) for p in folder.glob(f"{top}-{kit}-*/*")
                 if p.name in ("deck.sp", "rows.csv", "result.mt0", "result.lis")})
    return pd.DataFrame([dict(r, **metrics("ldo", readings[r["row_id"]], vd), evidence_sha256=proof)
                         for r in records])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--jobs", type=int, default=4)
    parser.add_argument("--verify", action="store_true")
    args = parser.parse_args()
    if args.jobs < 1 or not re.fullmatch(r"[\w-]+", args.run_id):
        parser.error("use a plain run ID and positive job count")
    root = Path(os.getenv("ANAKIM_WORKDIR") or REPO).resolve()
    config = read(REPO / SPACE)
    models = read(root / "data/releases/phase1/models.json")
    folder, tasks, _, _ = prepare(REPO, root, args.run_id, True, replay=args.verify, space=SPACE)
    cases = [t for t in tasks if t[0] == "ldo_functional" and t[1][0] != "pmos_input"]
    with ThreadPoolExecutor(args.jobs) as pool:
        frames = pool.map(lambda t: check(folder, t, config, models[t[1][1]], args.verify), cases)
        report = pd.concat(frames, ignore_index=True)
    path = folder / "sizing.csv"
    if not args.verify:
        report.to_csv(path, index=False)
    pd.testing.assert_frame_equal(pd.read_csv(path, float_precision="round_trip"), report, check_exact=True)
    print(report.groupby(["pdk", "mode"]).functionality.apply(lambda y: y.eq("functional").sum()).unstack())


if __name__ == "__main__":
    main()
