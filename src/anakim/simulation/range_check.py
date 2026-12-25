"""Test for missing DC crossings up to the input rails at fixed common mode."""

from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path
import re
from tempfile import TemporaryDirectory

import pandas as pd

from anakim.dataset.phases import Dataset
from anakim.dataset.release import read
from anakim.pdk.catalog import digest, inventory, model_lines
from anakim.performance.dc_range import resolve
from anakim.simulation.performance import bench, groups, header, raised_gmin, replay, template
from anakim.simulation.qualification import write_json
from anakim.simulation.sweep import render_sweep, simulate

BENCHES = {"ota": ("phase1", "ota_static", "tb_clamp_range.sp"),
           "differential": ("phase5", "differential_range", "tb_extended_range.sp")}
KEYS = ["design_id", "condition_id"]


def cards_for(kit, corner, models, roots, staging, verify):
    if kit == "sky130" and (verify or staging.exists()):
        with TemporaryDirectory() as tmp:
            fresh = Path(tmp) / "cards"
            lines = model_lines(kit, models[kit], roots[kit], corner, fresh)
            for path in fresh.iterdir():
                if digest(path) != digest(staging / path.name):
                    raise ValueError(f"changed card {path.name}")
            return lines.replace(str(fresh), str(staging))
    return model_lines(kit, models[kit], roots[kit], corner, staging)


def cases(repo, work, ds, kind, run_id, models, roots, *, verify, pilot=False):
    _, test, name = BENCHES[kind]
    original = bench(repo, test)
    extended = original.with_name(name).read_text()
    wanted = set().union(*targets(ds, kind).values())
    cards = {}
    seen = set()
    for key, params, rows in groups(ds, repo, test, models):
        top, pdk, corner, temp, vd = key
        if pilot and (temp != 25 or pdk in seen):
            continue
        mask = rows.index.isin(wanted)
        hits = rows[mask]
        if hits.empty:
            continue
        if pilot:
            hits = hits[hits.split.eq("train")]
            if len(hits) < 2:
                continue
            seen.add(pdk)
            hits = pd.concat([hits.iloc[:2], rows[~mask & rows.split.eq("train")].iloc[:1]])
        if key[1:] not in cards:
            path = work / "data/sources" / run_id / f"{kind}-{pdk}-{corner}-{temp}"
            lines = cards_for(pdk, corner, models, roots, path, verify)
            cards[key[1:]] = header(pdk, corner, temp, vd, lines)
        deck = template(repo, test, key, models[pdk], cards[key[1:]])
        deck = deck.removesuffix(original.read_text().replace("$top", top)) + extended.replace("$top", top)
        for start in range(0, len(hits), 512):
            selected = hits.iloc[start:start+512]
            count = len(selected)
            if count == 1:
                selected = pd.concat([selected, rows[~rows.index.isin(selected.index)].iloc[:1]])
            tag = f"{kind}-{top}-{pdk}-{corner}-{temp}-{start}"
            yield tag, params, selected, count, deck, temp, vd


def run_batch(folder, name, source, batch, params, temp, *, verify=False):
    path = folder / name
    inputs = batch[params].to_dict("index")
    ids = batch[KEYS].to_dict("index")
    deck = render_sweep(source, inputs)
    fields = re.findall(r"^\.measure dc (\w+)", deck, re.M)[1:]
    if not verify and not (path / "attempt.json").exists():
        attempt = simulate(path, "hspice", deck, inputs, fields, temp, "dc", ids)
        write_json(path / "attempt.json", attempt)
    attempt = read(path / "attempt.json")
    if attempt["status"] != "completed":
        raise RuntimeError(f"{path} {attempt.get('error')}")
    values = replay(path, deck, inputs, fields, temp, "dc", ids, (), attempt=attempt)
    if raised_gmin(path):
        raise ValueError(f"raised GMINDC in {path}")
    return values


def screen(folder, case, *, pilot=False, verify=False):
    tag, params, rows, count, deck, temp, vd = case
    batch = rows.reset_index(drop=True)
    batch.index += 1
    result = run_batch(folder, tag + "-scan", deck, batch, params, temp, verify=verify)
    if pilot:
        from anakim.simulation.performance import agrees
        orders = {"reverse": batch.iloc[::-1], **{f"single-{i}": batch.loc[[i]] for i in batch.index}}
        for order, subset in orders.items():
            fresh = run_batch(folder, tag + "-" + order, deck, subset, params, temp, verify=verify)
            for i, values in fresh.items():
                if not agrees(result[i], values, {k: 1e-12 if tag.startswith("ota-") else 1e-6 for k in values}):
                    raise ValueError(f"{tag} row {i} changed")
    return result


def execute(repo, work, run_id, jobs, pilot=False, refine=False, tighten=False):
    folder = work / "runs/hspice" / run_id
    folder.mkdir(parents=True, exist_ok=True)
    models, roots = inventory(repo, read(repo / "configs/pilot.json"), spice_only=True)
    with ThreadPoolExecutor(jobs) as pool:
        pending = {}
        for kind, (phase, _, _) in BENCHES.items():
            ds = Dataset(phase, work / "data/releases")
            wanted = targets(ds, kind) if refine else None
            for case in cases(repo, work, ds, kind, run_id, models, roots, verify=refine, pilot=pilot and not refine):
                if refine:
                    if pilot and not (case[0].endswith("-TT-25-0") and
                                      case[0].startswith(("ota-diode_load-", "differential-cascode_chain-"))):
                        continue
                    job = pool.submit(detail, folder, case, wanted, pilot=pilot, tighten=tighten)
                else:
                    job = pool.submit(screen, folder, case, pilot=pilot)
                pending[job] = case[0]
        errors = []
        for task in as_completed(pending):
            if task.exception():
                print(task.exception(), flush=True)
                errors.append(pending[task])
            else:
                print(pending[task], len(task.result()[0] if refine else task.result()), flush=True)
        if errors:
            raise ValueError(f"{len(errors)} failed batches")


def bracket(raw, metric, ota):
    """The first additional crossing, starting at the edge of the original DC sweep."""
    if metric == "offset_v":
        for sign, indices in (("neg", range(700, 200, -100)), ("pos", range(200, 700, 100))):
            for i in indices:
                lo = i - 100 if sign == "neg" else i
                if raw[f"{sign}{lo}"] * raw[f"{sign}{lo+100}"] <= 0:
                    return lo if sign == "pos" else -lo
    else:
        def gain(i):
            v = (raw[f"pos{i}"] - raw[f"neg{i}"]) / 2 if ota else raw[f"pos{i}"]
            return v / i
        limit = gain(2 if ota else 1) * 10 ** (-1/20)
        if limit > 0:
            for lo in range(200 if ota else 400, 700 if ota else 600, 100):
                if gain(lo) > limit >= gain(lo+100):
                    return lo
    return None


def focused(deck, ota, reverse=False, parts=20):
    """Map the sweep to the small-signal reference and a row-specific interval of 0.1 VDD."""
    small = 0.002 if ota else 0.001
    step = 0.1 / parts
    # For s=1, x=small. For s=2..parts+2, x=spanlo+(s-2)*step. Mirror for s<0.
    drive = ("Ek k 0 vol='min(1,max(-1,v(s)))'\n"
             f"Ex x 0 vol='{step:g}*v(s)+({small-step:g})*v(k)"
             f"+(spanlo-{small+step:g})*min(1,max(-1,v(s)-v(k)))'\n"
             "Ep ip cm x 0 '0.5*vd'\nEm im cm 0 x '0.5*vd'\n")
    start = deck.split(".dc Vs POI ")[0]
    start = re.sub(r"^Ep ip cm s 0 .*\nEm im cm 0 s .*\n", drive, start, flags=re.M)
    start = start.replace("\n.ENDDATA", " spanlo\n.ENDDATA")
    if reverse:
        start = start.replace("dv=0.1\n", "dv=0.05\n")
    points = list(range(1, parts + 3))
    if ota:
        points = [-i for i in reversed(points)] + points
    result = start + f".dc Vs POI {len(points)} " + " ".join(map(str, points)) + " SWEEP DATA=candidates\n"
    result += ".measure dc row_id param='rid'\n"
    signal = "i(Vout)" if ota else "v(op,om)"
    for i in points:
        name = "pos" if i > 0 else "neg"
        result += f".measure dc {name}{abs(i)} find {signal} at={i}\n"
    return result + ".end\n"


def targets(ds, kind):
    if ds.manifest.get("dc_range_run"):
        fields = ["p1db_v"] + (["offset_v"] if kind == "ota" else [])
        table = ds.table(kind, [f"range_{metric}_outcome" for metric in fields])
        return {m: set(table.index[table[f"range_{m}_outcome"].notna()]) for m in fields}
    fields = ["p1db_v_reason"] + (["offset_v"] if kind == "ota" else [])
    table = ds.table(kind, fields)
    sought = {"p1db_v": set(table.index[table.p1db_v_reason.eq("no_1db_compression")])}
    if kind == "ota":
        sought["offset_v"] = set(table.index[table.offset_v.isna()])
    return sought


def candidates(case, found, sought):
    tag, params, rows, count, deck, temp, vd = case
    use = []
    for i, idx in enumerate(rows.index[:count], 1):
        for metric, wanted in sought.items():
            if idx in wanted:
                lo = bracket(found[i], metric, tag.startswith("ota-"))
                if lo is not None:
                    use.append((idx, metric, lo, i))
    return use


def detail(folder, case, wanted, *, verify=False, pilot=False, tighten=False):
    tag, params, rows, count, deck, temp, vd = case
    found = screen(folder, case, verify=True)
    use = candidates(case, found, wanted)
    if not use:
        return use, found, {}
    if pilot:
        tag += "-pilot"
        use = [u for u in use if rows.at[u[0], "split"] == "train"][:3]
        if not use:
            return use, found, {}
    if tighten:
        if not verify and not (folder / f"{tag}-reverse/attempt.json").exists():
            raise ValueError(f"missing paired checks for {tag}")
        _, _, samples = detail(folder, case, wanted, verify=True)
        use = [u for i, u in enumerate(use, 1)
               if evaluate(u, i, tag, vd, found, samples)[0] == "dc_grid_disagreement"]
        tag += "-tight"
        if not use:
            return use, found, {}
    batch = rows.loc[[idx for idx, *_ in use]].reset_index(drop=True)
    batch["spanlo"] = [abs(u[2])/1000 for u in use]
    if len(batch) == 1:
        control = rows[~rows.design_id.eq(batch.design_id.iloc[0])].iloc[:1]
        batch = pd.concat([batch, control.assign(spanlo=batch.spanlo.iloc[0])], ignore_index=True)
    batch.index += 1
    inputs = [*params, "spanlo"]
    samples = {}
    for order, subset in (("batch", batch), ("reverse", batch.iloc[::-1])):
        source = focused(deck, tag.startswith("ota-"), order == "reverse", 80 if tighten else 20)
        samples[order] = run_batch(folder, tag + "-" + order, source, subset, inputs, temp, verify=verify)
    if pilot:
        for i in batch.index:
            source = focused(deck, tag.startswith("ota-"))
            samples[f"single-{i}"] = run_batch(folder, tag + f"-single-{i}", source, batch.loc[[i]], inputs, temp, verify=verify)
            if i <= len(use):
                outcome = evaluate(use[i-1], i, tag, vd, found, samples)[0]
                if outcome == "solver_disagreement":
                    raise ValueError(f"pilot mismatch in {tag} row {i}")
    return use, found, samples


def evaluate(target, i, tag, vd, found, samples, parts=20):
    _, metric, lo, original_id = target
    values = [v[i] for v in samples.values() if i in v]
    return resolve(metric, lo, tag.startswith("ota-"), vd, found[original_id], values, parts)
