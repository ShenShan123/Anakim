"""Run complementary DC, transient and AC benches on the original designs and PVTs."""

from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import csv
import math
import re

import pandas as pd

from anakim.dataset.phases import Dataset, SOURCES
from anakim.dataset.release import read
from anakim.design.expansion import circuit
from anakim.design.systems import configuration, system
from anakim.design.transient import render_dut
from anakim.pdk.catalog import digest, inventory, model_lines
from anakim.simulation.qualification import write_json
from anakim.simulation.sweep import measurements, render_sweep, simulate, variants

KINDS = ("ota", "opamp", "bandgap", "ldo", "filter", "differential", "delay")
DC = ("opamp", "bandgap", "ldo", "sensor", "differential", "filter", "adc", "dac", "sampler", "mux")
ADDITIONAL = ("ota_pulse", "sensor", "sampler", "mux", *(k + "_dc" for k in DC))
TESTS = (*KINDS, *ADDITIONAL)
RAW = {"ac": "result.ma0", "tran": "result.mt0", "dc": "result.ms0"}
CROSSINGS = ("bw_hz", "unity_hz", "tplh_s", "tphl_s")
KEYS = ["topology", "pdk", "corner", "temperature_c", "vdd_v"]


def category(test):
    return test.split("_")[0]


def analysis_for(test):
    if test.endswith("_dc"):
        return "dc"
    return "tran" if test in ("delay", "ota_pulse") else "ac"


def bench(repo, test):
    suffix = {"delay": "timing", "ota_pulse": "pulse"}.get(test, analysis_for(test))
    return repo / "circuits" / category(test) / "shared" / f"tb_{suffix}.sp"


def groups(dataset, repo, kind, pdks):
    params = bench(repo, kind).read_text().split(".DATA candidates rid ")[1].splitlines()[0].split()
    fields = KEYS + params + ["design_id", "condition_id", "split"]
    frame = pd.concat([pd.read_csv(p, usecols=fields, float_precision="round_trip")
                       for p in dataset.files(category(kind))], ignore_index=True)
    for key, rows in frame[frame.pdk.isin(pdks)].groupby(KEYS):
        rows = rows.sort_values("design_id")
        if len(rows) != 4096 or not rows.design_id.is_unique or rows[fields].isna().any().any():
            raise ValueError(f"invalid source group {key}")
        yield key, params, rows


def template(repo, test, key, model, header):
    kind = category(test)
    top = key[0]
    if kind in ("ota", "opamp", "bandgap", "ldo"):
        graph, dut, _ = circuit(repo, kind, top, read(repo / "configs/spaces/transient.json"))
    else:
        graph, dut, _ = system(repo, kind, configuration(repo, True, True), top)
    return header + render_dut(dut, graph, model) + bench(repo, test).read_text().replace("$top", top)


def agrees(a, b):
    return a.keys() == b.keys() and all(math.isclose(a[k], b[k], rel_tol=1e-3,
                                                    abs_tol=1e-15 if k.endswith("_s") else 1e-6)
                                       for k in a)


def staged_deck(deck, path):
    """Resolve a prior run's SKY130 include directory only after checking every staged card."""
    match = re.search(r"^\.include '(.*/data/sources/[^/]+/sky130-[^/]+)/lod.spice'", deck, re.M)
    if not match:
        return deck
    directory = Path(match[1])
    prior = directory.parent.parent / path.parent.name / directory.name
    if directory != prior:
        for card in directory.iterdir():
            if digest(card) != digest(prior / card.name):
                raise ValueError(f"changed SKY130 card {card.name}")
    return deck.replace(str(directory), str(prior))


def replay(path, deck, batch, fields, temp, analysis, ids):
    """Validate the full ordered mapping, rendered inputs and raw output of a saved attempt."""
    attempt = read(path / "attempt.json")
    if (attempt["status"] != "completed" or attempt["analysis"] != analysis
            or attempt["engine"] != "hspice" or attempt["row_ids"] != list(batch)
            or attempt["artifact"] != "/".join(path.parts[-4:])
            or digest(path / "deck.sp") != attempt["deck_sha256"]
            or (path / "deck.sp").read_text() != staged_deck(deck, path)):
        raise ValueError(f"changed sweep at {path}")
    with (path / "rows.csv").open() as stream:
        for (i, params), row in zip(batch.items(), csv.DictReader(stream), strict=True):
            want = dict(run_id=path.parent.name, batch_id=path.name, row_id=str(i), **ids[i],
                        **{k: str(v) for k, v in params.items()})
            if row != want:
                raise ValueError(f"changed mapping at {path} row {i}")
    raw = (path / RAW[analysis]).read_text()
    results = measurements(raw, batch, fields, temp, CROSSINGS)
    if (results != {int(k): v for k, v in attempt["results"].items()}
            or f"VERSION='{attempt['version']}'" not in raw.splitlines()[0]):
        raise ValueError(f"changed results at {path}")
    return results


def collect(folder, kind, key, params, rows, deck, start, pilot, reuse=(), *, evidence=None):
    top, pdk, corner, temp, vd = key
    label = f"{top}-{pdk}-{corner}-{temp}"
    if len(rows) < 4096:
        label += f"-{start}"
    analysis = analysis_for(kind)
    if kind in ADDITIONAL:
        label += f"-{analysis}"
    fields = re.findall(rf"^\.measure {analysis} (\w+)", deck, re.M)[1:]
    if pilot:
        rows = rows[rows.split == "train"].iloc[:3]
    inputs = dict(enumerate(rows[params].to_dict("records"), 1))
    ids = dict(enumerate(rows[["design_id", "condition_id"]].to_dict("records"), 1))

    def run(tag, batch):
        path = folder / f"{label}-{tag}"
        rendered = render_sweep(deck, batch)
        for old in reuse:
            prior = folder.parent / old / path.name
            saved = prior / "attempt.json"
            if saved.is_file() and read(saved)["status"] == "completed":
                results = replay(prior, rendered, batch, fields, temp, analysis, ids)
                if evidence is not None:
                    attempt = read(saved)
                    raw = prior / RAW[analysis]
                    evidence.append(dict(kind=kind, run_id=old, batch_id=prior.name, rows=len(batch),
                                         version=attempt["version"], deck_sha256=attempt["deck_sha256"],
                                         mapping_sha256=digest(prior / "rows.csv"), raw_sha256=digest(raw)))
                return results
        if evidence is not None:
            raise ValueError(f"no completed attempt for {path.name}")
        attempt = simulate(path, "hspice", rendered, batch, fields, temp,
                           analysis, ids, CROSSINGS)
        write_json(path / "attempt.json", attempt)
        if attempt["status"] != "completed":
            raise RuntimeError(f"{path}: {attempt.get('error')}")
        return attempt["results"]

    if pilot:
        expected = {}
        for tag, subset in variants(inputs).items():
            result = run(tag, subset)
            if len(subset) == 1:
                expected.update(result)
            elif any(not agrees(expected[i], result[i]) for i in subset):
                raise ValueError(f"order dependence in {label}-{tag}")
    else:
        primary = run("batch", inputs)
        reverse = run("reverse", dict(reversed(inputs.items())))
        bad = [i for i in inputs if not agrees(primary[i], reverse[i])]
        if bad:
            raise ValueError(f"order dependence in {label} rows {bad[:10]}")
        if evidence is not None:
            return pd.DataFrame([primary[i] for i in inputs], columns=fields, index=rows.index, dtype=float)
    print(label, "passed", flush=True)


def header(name, corner, temp, vd, cards):
    return (f"* Anakim {name}-{corner}\n.temp {temp}\n.param vd={vd}\n"
            f".option icsweep=0 measdgt=10 measfail=1\n{cards}\n")


def execute(repo: Path, root: Path, version: str, pdks: list[str], kinds: list[str],
            jobs: int, pilot: bool, batch_size: int, reuse=()):
    catalog, roots = inventory(repo, read(repo / "configs/pilot.json"), spice_only=True)
    if not pdks or any(catalog[p]["status"] != "ready" for p in pdks):
        raise ValueError("all requested models must match their pins")
    folder = root / "runs/hspice" / version
    folder.mkdir(parents=True)
    sources = root / "data/sources" / version
    datasets = [Dataset(phase, root / "data/releases") for phase in SOURCES]
    headers = {}
    paths = {}
    failures = []

    def check(task):
        try:
            collect(folder, *task, pilot, reuse)
        except Exception as exc:
            print(exc, flush=True)
            failures.append(str(exc))

    warm = False
    with ThreadPoolExecutor(max_workers=jobs) as pool:
        for kind in kinds:
            ds = next(d for d in datasets if category(kind) in d.categories)
            seen = set()
            for key, params, rows in groups(ds, repo, kind, pdks):
                top, pdk, corner, temp, vd = key
                if pilot and (temp != 25 or pdk in seen):
                    continue
                seen.add(pdk)
                model = catalog[pdk]
                if key[1:] not in headers:
                    cards = model_lines(pdk, model, roots[pdk], corner, sources / f"{pdk}-{corner}-{temp}")
                    headers[key[1:]] = header(pdk, corner, temp, vd, cards)
                for path in (repo / "circuits" / category(kind) / top / "dut.sp", bench(repo, kind)):
                    paths[str(path.relative_to(repo))] = digest(path)
                deck = template(repo, kind, key, model, headers[key[1:]])
                if not pilot and pdk == "ihp_sg13g2" and not warm:
                    # Compile the Verilog-A library on a single short sweep.
                    collect(folder / "warmup", kind, key, params, rows, deck, 0, True)
                    warm = True
                size = 4096 if pilot else batch_size
                for start in range(0, 4096, size):
                    pool.submit(check, (kind, key, params, rows.iloc[start:start + size], deck, start))
            if seen != set(pdks):
                raise ValueError(f"missing PDK in {kind}")
    write_json(folder / "run.json", dict(pdks=pdks, kinds=kinds, sources=paths, releases=SOURCES,
                                        pilot=pilot, batch_size=batch_size, reuse=reuse, failures=failures))
    if failures:
        raise RuntimeError(f"{len(failures)} failed groups")
