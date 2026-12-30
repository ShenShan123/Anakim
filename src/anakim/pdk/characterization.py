"""Gate sweeps and clamped OTA traces for a newly qualified source process."""

import csv
import math
from pathlib import Path
import re

from anakim.dataset.files import read
from anakim.dataset.ota import device_template, key, ota_template, rows_for
from anakim.dataset.qualification import CIRCUIT
from anakim.pdk.catalog import digest, model_lines
from anakim.performance.ota import compare_ota
from anakim.simulation.qualification import write_json
from anakim.simulation.sweep import measurements, render_sweep, simulate, variants


def decks(sources: Path, pdk, root, point, widths, fixtures):
    """Make independent, forward and reversed device sweeps, then replay the OTA."""
    name, corner = point["pdk"], point["corner"]
    cards = model_lines(name, pdk, root, corner, None)
    header = (f"* {name} {corner} gate sweep and OTA check\n"
              f".temp {point['temperature_c']}\n.param vd={point['vdd_v']}\n"
              f".option icsweep=0 measdgt=10 measfail=1 ingold=2 numdgt=10 warnlimit=100\n{cards}\n"
              "Vrow row 0 'rid'\n")
    probe = (sources / "circuits/smoke/mos_dc.sp").read_text()
    probe = device_template(dict(pdk, probe_size="sz"), probe)
    probe = probe.replace(".param rid=1", ".DATA candidates rid sz\n.ENDDATA")
    probe = probe.replace(".dc Vstep 0 1 0.25", ".dc Vstep 0 1 0.25 SWEEP DATA=candidates")
    probe = probe.replace(".end", ".print dc v(row) i(Vdn) i(Vdp)\n.end")
    cid = point["condition_id"]
    sizes = {i: dict(sz=w) for i, w in enumerate(widths, 1)}
    keys = [f"{kind}{i}" for kind in "np" for i in range(5)]
    identity = {i: dict(condition_id=cid, design_id=key([name, pdk["revision"], row]))
                for i, row in sizes.items()}
    for label, rows in variants(sizes).items():
        yield f"{corner}-{label}", header + render_sweep(probe, rows), rows, keys, identity
    dut, bench = ((sources / CIRCUIT / f).read_text() for f in ("dut.sp", "tb_dc.sp"))
    bench = bench.replace(".end", ".print dc v(row) i(Vout) i(Vsup)\n.end")
    rows = rows_for(fixtures)
    identity = {i: dict(condition_id=cid, design_id=d["design_id"]) for i, d in enumerate(fixtures, 1)}
    yield (f"{corner}-ota", header + render_sweep(ota_template(pdk, dut, bench), rows),
           rows, ["i_lo", "i_hi", "i_vdd"], identity)


def collect(directory, point, deck):
    label, source, rows, fields, identity = deck
    path = directory / label
    attempt = simulate(path, "hspice", source, rows, fields, point["temperature_c"], "dc", identity)
    write_json(path / "attempt.json", attempt)
    if attempt["status"] != "completed":
        raise RuntimeError(f"failed characterization in {path}")


def parallel_deck(pdk, root, point, widths):
    """Compare M on the 4-pin subcircuit to explicit copies under the same sweep."""
    name, corner = point["pdk"], point["corner"]
    lines = [f"* {name} {corner} parallel devices", f".temp {point['temperature_c']}",
             f".param vd={point['vdd_v']}", ".option icsweep=0 measdgt=10 measfail=1 ingold=2 numdgt=10",
             model_lines(name, pdk, root, corner, None), "Vrow row 0 'rid'", "Rrow row 0 1meg",
             "Vstep step 0 0", "Eng ng 0 step 0 'vd'", "Epg pg 0 step 0 '-vd'",
             ".DATA candidates rid sz", ".ENDDATA", ".dc Vstep 0 1 0.25 SWEEP DATA=candidates",
             ".measure dc row_id param='rid'"]
    fields = []
    for kind, model in pdk["models"].items():
        polarity = kind[0]
        for count in (2, 8):
            tag = f"{polarity}{count}"
            lines.append(f".print dc v(row) i(V{tag}m) i(V{tag}p)")
            for case in ("m", "p"):
                node = tag + case
                nodes = f"0 {node}" if polarity == "n" else f"{node} 0"
                lines.append(f"V{node} {nodes} '-vd/2'")
                for i in range(1 if case == "m" else count):
                    geometry = pdk["geometry"].format(size="sz")
                    suffix = f" M={count}" if case == "m" else ""
                    lines.append(f"X{node}{i} {node} {polarity}g 0 0 {model} {geometry}{suffix}")
                for j in range(5):
                    fields.append(f"{node}{j}")
                    lines.append(f".measure dc {node}{j} find i(V{node}) at={j / 4}")
    rows = {i: dict(sz=w) for i, w in enumerate(widths, 1)}
    identities = {i: dict(condition_id=point["condition_id"], design_id=key([name, pdk["revision"], row]))
                  for i, row in rows.items()}
    source = render_sweep("\n".join([*lines, ".end", ""]), rows)
    return f"{corner}-parallel", source, rows, fields, identities


def check_trace(log, values, *, ota=False, pair=None):
    """Match unscaled .print samples to the .measure record by the Vrow marker."""
    columns = r"vout +vsup" if ota else r"vdn +vdp"
    keys = "np"
    if pair:
        columns = rf"v{pair}m +v{pair}p"
        keys = (pair + "m", pair + "p")
    blocks = re.findall(rf"^ +row +{columns} *\n(.*?)^y *$", log, re.M | re.S)
    steps = [-.001, 0., .001] if ota else [0., .25, .5, .75, 1.]
    seen = set()
    for block in blocks:
        points = [[float(s) for s in row.split()] for row in block.strip().splitlines()]
        if (any(len(row) != 4 or not all(map(math.isfinite, row)) for row in points)
                or [row[0] for row in points] != steps):
            raise ValueError("invalid DC waveform")
        rid = int(points[0][1])
        if rid in seen or rid not in values or any(row[1] != rid for row in points):
            raise ValueError("unmatched waveform row")
        seen.add(rid)
        sample = (dict(i_lo=points[0][2], i_hi=points[2][2], i_vdd=points[1][3]) if ota else
                  {f"{kind}{i}": row[col] for i, row in enumerate(points) for col, kind in enumerate(keys, 2)})
        if any(not math.isclose(x, values[rid][k], rel_tol=1e-8, abs_tol=1e-18) for k, x in sample.items()):
            raise ValueError("DC trace disagrees with measurement")
    if seen != values.keys():
        raise ValueError("missing waveform")


def verify_deck(directory, point, deck):
    label, source, rows, fields, identities = deck
    path = directory / label
    attempt = read(path / "attempt.json")
    raw = (path / "result.ms0").read_text()
    log = (path / "result.lis").read_text(errors="replace")
    with (path / "rows.csv").open() as table:
        mapping = list(csv.DictReader(table))
    expected = [dict(run_id=directory.name, batch_id=label, row_id=str(i), **identities[i],
                     **{k: str(v) for k, v in row.items()}) for i, row in rows.items()]
    if (mapping != expected or (path / "deck.sp").read_text() != source
            or attempt["engine"] != "hspice" or attempt["status"] != "completed"
            or attempt["row_ids"] != list(rows) or attempt["deck_sha256"] != digest(path / "deck.sp")
            or attempt["artifact"] != "/".join(path.parts[-4:]) or f"VERSION='{attempt['version']}'" not in raw
            or "job concluded" not in log or "**error**" in log):
        raise ValueError(f"invalid deck, row map or simulator evidence in {path}")
    values = measurements(raw, rows, fields, point["temperature_c"])
    if {str(i): v for i, v in values.items()} != attempt["results"]:
        raise ValueError(f"stale measurements in {path}")
    return values


def verify_curves(directory, tasks, qualification, pdk, widths):
    """Keep a device value only after three runs and their printed waveforms agree."""
    records, reference = [], {}
    for point, deck in tasks:
        label, _, rows, _, _ = deck
        cid = point["condition_id"]
        raw = verify_deck(directory, point, deck)
        ota = label.endswith("-ota")
        check_trace((directory / label / "result.lis").read_text(errors="replace"), raw, ota=ota)
        if ota:
            attempts = read(qualification / f"{cid}.json")["attempts"]
            for a in attempts:
                if any(not compare_ota(raw[int(i)], values) for i, values in a["results"].items()):
                    raise ValueError(f"OTA replay differs in {label}")
            continue
        for i, values in raw.items():
            ref = reference.setdefault((cid, i), values)
            if any(not math.isclose(v, ref[k], rel_tol=1e-6, abs_tol=1e-16) for k, v in values.items()):
                raise ValueError(f"unmatched device readings in {label} row {i}")
            if not label.endswith("-batch"):
                continue
            for kind, model in pdk["models"].items():
                current = [values[f"{kind[0]}{step}"] for step in range(5)]
                if current[-1] <= 0 or any(a >= b for a, b in zip(current, current[1:])):
                    raise ValueError(f"invalid gate response in {label} row {i}")
                for step, value in enumerate(current):
                    records.append(dict(pdk=point["pdk"], condition_id=cid, model=model, size=rows[i]["sz"],
                                        size_unit=pdk["size_unit"], length_nm=pdk["length_nm"],
                                        abs_vgs_v=point["vdd_v"] * step / 4, abs_vds_v=point["vdd_v"] / 2,
                                        vbs_v=0, id_a=value))
    if len(records) != 3 * len(widths) * 2 * 5 or len(tasks) != 3 * (len(widths) + 3):
        raise ValueError("incomplete device grid")
    return records


def verify_parallel(directory, tasks, pdk, curves):
    """Compare each subcircuit multiplier to both explicit copies and single-device currents."""
    with curves.open() as stream:
        reference = {(r["condition_id"], r["model"], int(r["size"]), float(r["abs_vgs_v"])): float(r["id_a"])
                     for r in csv.DictReader(stream)}
    comparisons = []
    for point, deck in tasks:
        label, _, rows, _, _ = deck
        raw = verify_deck(directory, point, deck)
        log = (directory / label / "result.lis").read_text(errors="replace")
        for kind, model in pdk["models"].items():
            for count in (2, 8):
                tag = f"{kind[0]}{count}"
                check_trace(log, raw, pair=tag)
                for i, values in raw.items():
                    for j in range(5):
                        gate = point["vdd_v"] * j / 4
                        cid, size = point["condition_id"], rows[i]["sz"]
                        single = reference[cid, model, size, gate]
                        scaled, copies = values[f"{tag}m{j}"], values[f"{tag}p{j}"]
                        if not all(math.isclose(scaled, x, rel_tol=1e-6, abs_tol=1e-16)
                                   for x in (copies, single * count)):
                            raise ValueError(f"parallel mismatch in {label} row {i} {tag} gate {gate}")
                        comparisons.append(dict(condition_id=cid, model=model, size_nm=size, abs_vgs_v=gate,
                                                multiplier=count, single_a=single, scaled_a=scaled, parallel_a=copies))
    if len(comparisons) != 60 * len(tasks[0][1][2]) or len(reference) != len(comparisons) // 2:
        raise ValueError("incomplete multiplicity check")
    return comparisons


def evidence(work, runs, points, *, width_count=8):
    """Reconcile the original RC and qualification results and record all raw hashes."""
    records = []
    for run, jobs in zip(runs, (23, 3 * (width_count + 3), 3), strict=True):
        attempts = sorted((work / "runs/hspice" / run).glob("*/attempt.json"))
        if len(attempts) != jobs:
            raise ValueError(f"incomplete HSPICE checks in {run}")
        for path in attempts:
            batch, attempt = path.parent.name, read(path)
            point = next((p for p in points if p["corner"] in batch), None)
            temp = point["temperature_c"] if point else 25
            folder = path.parent
            log = (folder / "result.lis").read_text(errors="replace")
            raw = folder / ("result.ms0" if point else "result.ma0")
            with (folder / "rows.csv").open() as table:
                rows = {}
                for row in csv.DictReader(table):
                    if (row.pop("run_id"), row.pop("batch_id")) != (run, batch):
                        raise ValueError("invalid sweep identity")
                    rid = int(row.pop("row_id"))
                    del row["design_id"], row["condition_id"]
                    rows[rid] = {k: float(v) for k, v in row.items()}
            names = list(next(iter(attempt["results"].values())))
            actual = measurements(raw.read_text(), rows, names, temp)
            if (attempt["status"] != "completed" or attempt["row_ids"] != list(rows)
                    or attempt["deck_sha256"] != digest(folder / "deck.sp")
                    or {str(i): v for i, v in actual.items()} != attempt["results"]
                    or "job concluded" not in log or "**error**" in log):
                raise ValueError(f"invalid HSPICE evidence in {folder}")
            if not point:
                for i, row in rows.items():
                    target = 1 / math.hypot(1, 2 * math.pi * 1e8 * row["rval"] * row["cval"])
                    if abs(actual[i]["mag100"] - target) > 1e-6:
                        raise ValueError(f"RC magnitude outside tolerance in {folder}")
            records.append(dict(run_id=run, batch_id=batch, use="research", version=attempt["version"],
                                status=attempt["status"], corner=point["corner"] if point else "",
                                temperature_c=temp, vdd_v=point["vdd_v"] if point else "",
                                rows=len(rows), printed_traces=log.count("\nx\n"),
                                warnings=len(attempt["warnings"]), elapsed_s=attempt["elapsed_s"],
                                deck_sha256=attempt["deck_sha256"], rows_sha256=digest(folder / "rows.csv"),
                                raw_sha256=digest(raw), log_sha256=digest(folder / "result.lis")))
    return records
