"""Freeze the scale study before running paired HSPICE sweeps or replaying their evidence."""

from concurrent.futures import ThreadPoolExecutor
from itertools import product
from pathlib import Path
from shutil import copyfile
from tempfile import TemporaryDirectory

import pandas as pd

from anakim.dataset.ota import key
from anakim.dataset.release import read
from anakim.design.scale import circuits
from anakim.design.transient import render_dut
from anakim.pdk.catalog import digest, inventory, model_lines
from anakim.simulation.performance import collect, header
from anakim.simulation.qualification import write_json

PARAMS = ["width", "mir", "rk"]


def snapshot(repo, work, run, inputs):
    """Keep the exact portable inputs with the staged process cards."""
    for name, expected in inputs.items():
        target = work / "data/sources" / run / name
        if not target.exists():
            target.parent.mkdir(parents=True, exist_ok=True)
            copyfile(repo / name, target)
        if digest(target) != expected:
            raise ValueError(f"changed input snapshot {target}")


def candidates(repo, config, graph, pdk, model):
    space = read(repo / f"configs/spaces/ota_5t/{pdk}.json")
    sizes = space["pilot_sizes"]
    if space["size_unit"] != model["size_unit"] or not all(type(s) is int and s > 0 for s in sizes):
        raise ValueError(f"invalid characterized widths for {pdk}")
    split = [s for s in ("train", "validation", "test") for _ in range(config[s])]
    grid = list(product(sizes, sizes, config["rk_kohm"]))
    if len(set(grid)) != len(grid) or len(grid) < len(split) or min(config["rk_kohm"]) <= 0:
        raise ValueError("invalid design space")
    # A cluster shares its draw and partition across all array sizes.
    space_id = key([config, space, graph["cluster"], pdk])
    grid.sort(key=lambda v: key([space_id, v]))
    records = []
    for s, v in zip(split, grid):
        group = key([graph["cluster"], pdk, v])
        records.append(dict(zip(PARAMS, v), design_id=key([graph["topology_id"], model["revision"], group]),
                            group_id=group, space_id=space_id, split=s, seed=config["seed"]))
    return pd.DataFrame(records)


def prepare(repo, work, run, *, generate=False, replay=False):
    config = read(repo / "configs/spaces/scale.json")
    models, roots = inventory(repo, read(repo / "configs/pilot.json"), spice_only=True)
    base = work / "data/releases/phase1"
    points = {p["device_condition_id"]: p for p in read(base / "conditions.json").values()}
    prior = read(base / "models.json")
    folder = work / "runs/hspice" / run
    if not replay:
        folder.mkdir(parents=True)
    headers = {}
    for cid, p in points.items():
        pdk, corner, temp, vd = (p[k] for k in ("pdk", "corner", "temperature_c", "vdd_v"))
        model = models[pdk]
        if model["status"] != "ready" or any(model[k] != prior[pdk][k] for k in
                                              ("revision", "geometry", "models", "length_nm", "size_unit")):
            raise ValueError(f"unexpected model {pdk}")
        staging = work / "data/sources" / run / f"{pdk}-{corner}-{temp}"
        with TemporaryDirectory() as tmp:
            path = Path(tmp) / "cards" if replay else staging
            cards = model_lines(pdk, model, roots[pdk], corner, path)
            if replay and path.exists():
                for card in path.iterdir():
                    if digest(card) != digest(staging / card.name):
                        raise ValueError(f"changed card {card}")
                cards = cards.replace(str(path), str(staging))
        headers[cid] = header(pdk, corner, temp, vd, cards)
    sources = [repo / "configs/spaces/scale.json", *(repo / "configs/spaces/ota_5t").glob("*.json")]
    tasks, frozen = [], {}
    for top, graph, path in circuits(repo, config, generate=generate):
        kind = graph["class"]
        bench = repo / "circuits" / kind / "shared/tb_dc.sp"
        sources.extend([path, bench])
        for pdk, model in models.items():
            rows = candidates(repo, config, graph, pdk, model)
            frozen[top, pdk] = key(rows.to_dict("records"))
            body = render_dut(path.read_text(), graph, model) + bench.read_text().replace("$top", top)
            for cid, p in points.items():
                if p["pdk"] != pdk:
                    continue
                point = {k: p[k] for k in ("pdk", "corner", "temperature_c", "vdd_v", "revision")}
                point.update(circuit_class=kind, analysis="dc", device_condition_id=cid,
                             testbench_rev=digest(bench), topology=top)
                point["condition_id"] = key(point)
                cell = rows.assign(topology=top, **{k: point[k] for k in
                                   ("condition_id", "pdk", "corner", "temperature_c", "vdd_v")})
                group = (top, pdk, p["corner"], p["temperature_c"], p["vdd_v"])
                tasks.append((kind + "_dc", group, PARAMS, cell, headers[cid] + body, 0, point))
    if len(tasks) != len(frozen) * 3:
        raise ValueError("expected three conditions per cell")
    pins = dict(inputs={str(p.relative_to(repo)): digest(p) for p in sorted(set(sources))},
                models={p: m["sha256"] for p, m in models.items()},
                candidates={f"{t}/{p}": h for (t, p), h in frozen.items()})
    if not replay:
        snapshot(repo, work, run, pins["inputs"])
    elif any(digest(work / "data/sources" / run / name) != h for name, h in pins["inputs"].items()):
        raise ValueError(f"changed input snapshot for {run}")
    return folder, tasks, pins


def batches(tasks, size=24, limit_step=None):
    matched = 0
    for kind, group, params, rows, deck, _, point in tasks:
        chunk = size
        if limit_step == [group[0], group[1], str(group[3])]:
            if deck.count("itl1=120") != 1:
                raise ValueError("unrecognized DC solver settings")
            deck = deck.replace("itl1=120", "itl1=500 dv=0.1")
            chunk = 6
            matched += 1
        for start in range(0, len(rows), chunk):
            yield kind, group, params, rows.iloc[start:start+chunk], deck, start, point
    if limit_step and matched != 1:
        raise ValueError(f"expected one condition for step limit, found {matched}")


def run_sweeps(repo, work, run, jobs, pilot, reuse, generate, limit_step=None):
    folder, tasks, pins = prepare(repo, work, run, generate=generate)
    if pilot:
        tasks = [task for task in tasks if task[1][3] == 25]
    else:
        tasks = sorted(batches(tasks, limit_step=limit_step), key=lambda t: ("dv=0.1" not in t[4],
                       t[1][1] != "ihp_sg13g2", -len(t[4])))
    record = dict(**pins, pilot=pilot, reuse=reuse, limit_step=limit_step, complete=False)
    write_json(folder / "run.json", record)

    def execute(task):
        try:
            collect(folder, *task[:-1], pilot, reuse)
        except (OSError, RuntimeError, ValueError) as e:
            print(task[1], e, flush=True)
            return str(e)

    with ThreadPoolExecutor(jobs) as pool:
        errors = [e for e in pool.map(execute, tasks) if e]
    write_json(folder / "run.json", dict(record, complete=not errors, errors=errors))
    if errors:
        raise RuntimeError(f"{len(errors)} failed condition sweeps")
