"""Build the Phase 1 and Phase 5 datasets from the archived source exports without changing a value."""

from concurrent.futures import ProcessPoolExecutor
import gzip
import json
from pathlib import Path
import re
import shutil

import pandas as pd

from anakim.dataset.archive import SOURCES, Archive
from anakim.dataset.endpoints import ENDPOINTS, PARAMETERS, WIDTHS
from anakim.dataset.performance import TARGETS
from anakim.dataset.phases import IDENTITY
from anakim.dataset.quality import combined_coverage
from anakim.dataset.release import read
from anakim.dataset.updates import batch_records, derive, finish, order_hash, write_table
from anakim.pdk.catalog import digest
from anakim.simulation.performance import category

# The first supplementary measurements, archived beside the source exports.
SUPPLEMENT = ("performance-v1", "b067e2a2b0aa6180a39f08005d73a68c25daeb2c0f930b12353f08aa5601bec0")
SAMPLING = ["group_id", "space_id", "stage", "seed"]
UNITS = dict(vb="VDD", ccpf="pF", rbk="kohm", kptat="1", luh="uH", cpf="pF", gainfb="1", minp="1", mmir="1", mtail="1")


def ownership(source: Archive, kind: str, graphs: dict, models: dict) -> tuple[pd.DataFrame, dict]:
    """Sampling record per design. Phase 5 bindings must follow from the graph and model catalogs."""
    if source.phase == "phase1":
        frames = [pd.read_csv(f / "splits.csv.gz") for f in source.folders]
        owners = pd.concat(frames)
        return owners[owners["class"] == kind].set_index("design_id"), {}
    records, units = [], {}
    # The netlist adds the process element prefix to the leaf of each device path.
    bindings = {(name, pdk): {re.sub(r"(\w+)$", model["prefix"] + r"\1", device): dict(
                                  model=model["models"][part["model"]], size=part["size"],
                                  multiplicity=part["multiplicity"])
                              for device, part in graph["instances"].items() if "model" in part}
                for name, graph in graphs.items() if graph["class"] == kind for pdk, model in models.items()}
    names = {g["topology_id"]: n for n, g in graphs.items()}
    with gzip.open(source.catalog / f"{kind}_designs.jsonl.gz", "rt") as stream:
        for d in map(json.loads, stream):
            model = models[d["pdk"]]
            if (d["bindings"] != bindings[names[d["topology_id"]], d["pdk"]] or d["revision"] != model["revision"]
                    or d["length_nm"] != model["length_nm"] or d["units"]["width"] != model["size_unit"]):
                raise ValueError(f"unexpected device binding for {d['design_id']}")
            units = {k: v for k, v in d["units"].items() if k != "width"}
            records.append({k: d[k] for k in ("design_id", "pdk", "topology_id", "split", *SAMPLING)} | d["parameters"])
    return pd.DataFrame.from_records(records).set_index("design_id"), units


def build_category(source: Archive, kind: str, output: Path) -> tuple[str, dict, dict]:
    graphs, models = read(source.catalog / "graphs.json"), read(source.catalog / "models.json")
    rows = pd.concat([pd.read_csv(p, float_precision="round_trip") for p in source.files(kind)], ignore_index=True)
    supplement = source.catalog.parent / SUPPLEMENT[0]
    info = read(supplement / "manifest.json")["supplements"].get(kind)
    if info:
        path = supplement / f"{kind}.csv.gz"
        extra = pd.read_csv(path, float_precision="round_trip")
        if (digest(path) != info["sha256"] or order_hash(rows) != info["order_sha256"]
                or len(rows) != len(extra) or list(extra) != info["columns"]):
            raise ValueError(f"modified or misaligned supplement for {kind}")
        rows = rows.join(extra)
    rows = derive(kind, rows)
    owners, units = ownership(source, kind, graphs, models)
    record = owners.loc[rows.design_id].reset_index(drop=True)
    model = rows.pdk.map(models.get)
    if (len(owners) != rows.design_id.nunique() or owners.index.has_duplicates or not owners.group_id.is_unique
            or not record.split.equals(rows.split) or not record.pdk.equals(rows.pdk)
            or not record.topology_id.equals(rows.topology.map(lambda t: graphs[t]["topology_id"]))
            or any(not rows[f].equals(model.map(lambda m, f=f: m[f])) for f in ("pool", "size_unit", "length_nm"))
            or any(not rows[f].eq(record[f]).all() for f in units)):
        raise ValueError(f"inconsistent design records for {kind}")
    variables = [c for c in (*PARAMETERS, *WIDTHS, "minp", "mmir", "mtail") if c in rows]
    targets = [t for t in TARGETS[kind] if t in rows]
    rows = pd.concat([rows, record[SAMPLING]], axis=1)
    rows = rows.sort_values(["topology", "pdk", "design_id", "temperature_c"], ignore_index=True)
    table = [*IDENTITY, *variables, *targets, "functionality"]
    probes = [c for c in rows if c not in {*table, *SAMPLING, "pool", "size_unit", "length_nm"}]
    write_table(rows[table], output / f"{kind}.csv.gz")
    write_table(rows[["design_id", "condition_id", *SAMPLING, *probes]], output / f"{kind}_audit.csv.gz")
    print(kind, len(rows), f"{(output / f'{kind}.csv.gz').stat().st_size / 1e6:.1f} MB", flush=True)
    return kind, {v: units.get(v, UNITS.get(v, "size_unit")) for v in variables}, order_hash(rows, variables)


def sweeps(source: Archive, kinds: tuple[str, ...]) -> pd.DataFrame:
    """One register of every simulator batch, including the supplementary benches."""
    register = [pd.read_csv(f / "attempts.csv", low_memory=False) for f in source.folders]
    extra = pd.read_csv(source.catalog.parent / SUPPLEMENT[0] / "batches.csv")
    register.append(batch_records(extra[extra.kind.map(category).isin(kinds)].to_dict("records")))
    return pd.concat(register, ignore_index=True)


def build(root: Path, phase: str, output: Path, jobs: int = 1) -> None:
    """Write one self-contained dataset folder from data/releases sources under root."""
    source = Archive(phase, root)
    manifest_path = root / SUPPLEMENT[0] / "manifest.json"
    if digest(manifest_path) != SUPPLEMENT[1]:
        raise ValueError("changed supplementary measurements")
    supplement = read(manifest_path)
    kinds = tuple(k for k in ENDPOINTS if k in source.categories)
    output.mkdir(parents=True)
    with ProcessPoolExecutor(max_workers=jobs) as pool:
        parts = list(pool.map(build_category, *zip(*((source, k, output) for k in kinds))))
    for name in ("graphs.json", "models.json", "device_curves.csv"):
        shutil.copyfile(source.catalog / name, output / name)
    points = read(source.catalog / "conditions.json")
    points = {p["condition_id"]: p for p in points} if isinstance(points, list) else points
    (output / "conditions.json").write_text(json.dumps(points, indent=1) + "\n")
    if phase == "phase5":
        shutil.copyfile(source.catalog / "corrections.csv", output / "corrections.csv")
        cells = pd.read_csv(source.catalog / "coverage.csv")
    else:
        cells = pd.DataFrame(combined_coverage(source.folders))
    cells.rename(columns={"circuit": "category"}).to_csv(output / "cells.csv", index=False)
    sweeps(source, kinds).to_csv(output / "attempts.csv", index=False)
    graphs = read(source.catalog / "graphs.json")
    finish(output, dict(
        dataset=phase, topologies={k: sorted(t for t, g in graphs.items() if g["class"] == k) for k in kinds},
        variables={k: v for k, v, _ in parts}, rows_sha256={k: h for k, _, h in parts},
        benches={p: h for p, h in supplement["inputs"].items() if p.split("/")[1] in kinds},
        origin={**SOURCES[phase], SUPPLEMENT[0]: SUPPLEMENT[1]}))


def compare(root: Path, phase: str, kind: str, folder: Path) -> int:
    """Every archived value must reappear unchanged under the same design and condition."""
    source = Archive(phase, root)
    old = pd.concat([pd.read_csv(p, float_precision="round_trip") for p in source.files(kind)], ignore_index=True)
    keys = ["design_id", "condition_id"]
    new, audit = (pd.read_csv(folder / f"{kind}{s}.csv.gz", float_precision="round_trip") for s in ("", "_audit"))
    if not new[keys].equals(audit[keys]):
        raise ValueError(f"misaligned audit table for {kind}")
    new = new.join(audit.drop(columns=keys))
    order = old[keys].reset_index().merge(new[keys].reset_index(), on=keys, validate="one_to_one")
    if len(order) != len(old) or len(new) != len(old):
        raise ValueError(f"changed observations in {kind}")
    old, new = old.loc[order.index_x].reset_index(drop=True), new.loc[order.index_y].reset_index(drop=True)
    checked = [c for c in old if c not in ("pool", "size_unit", "length_nm")]
    for name in checked:
        if old[name].dtype != new[name].dtype or not old[name].equals(new[name]):
            raise ValueError(f"changed values in {kind} {name}")
    return len(checked) * len(old)
