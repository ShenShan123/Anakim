"""Reproduce the numerical proposal from complete joint-control training designs."""

import argparse
from concurrent.futures import ProcessPoolExecutor
import math
import os
from pathlib import Path
import sys

import numpy as np
import pandas as pd

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.extension import BALANCE_PARENTS
from anakim.dataset.focus import inventory
from anakim.dataset.joint import unit
from anakim.dataset.performance import FINAL_TARGETS, ONCE
from anakim.pdk.catalog import digest
from anakim.simulation import balance55, quality, references

# Declared independently of the observed pass rate. A tighter empirical floor still applies.
FLOORS = {"phase_margin_deg": 45, "gain_margin_db": 6, "psrr_1khz_db": 0, "psrr_1mhz_db": 0,
          "mean_source_a": 0, "mean_sink_a": 0}


def outward(x, lower):
    """Round to three significant figures, preserving observations on the chosen boundary."""
    if x == 0:
        return 0.
    scale = 10. ** (2 - math.floor(math.log10(abs(x))))
    bound = math.floor(x * scale) if lower else math.ceil(x * scale)
    return float(f"{bound / scale:.3g}")


def reference(ds, kind, sources):
    """Exclude both target kits, all held-out clusters and the entire subsequent sizing campaign."""
    fields = list(FINAL_TARGETS[kind])
    extension = ds.manifest["extension"]
    parent = extension.get("balance_parent")
    before = parent["manifest"] if parent else digest(ds.folder / "manifest.json")
    if before != BALANCE_PARENTS[ds.phase]:
        raise ValueError("unexpected reference population")
    names = ["topology", "pdk", "split", "design_id", "temperature_c", "vdd_v", "functionality", "status"]
    rows = ds.table(kind, [*names, *fields, "run_id"])
    train = rows.split.eq("train")
    if parent:
        for space in (balance55.SPACE, quality.SPACE, references.SPACE):
            if space in extension["campaigns"]:
                campaign = extension["campaigns"][space]
                train &= ~rows.run_id.isin([campaign["run"], *campaign["reuse"]])
    rows = rows[train].merge(sources[["topology", "pdk"]], validate="many_to_one")
    if (len(rows) != 3 * rows.design_id.nunique() or rows.duplicated(["design_id", "temperature_c"]).any()
            or not rows.temperature_c.isin([-40, 25, 125]).all()):
        raise ValueError(f"invalid reference operating points in {kind}")
    valid = np.isfinite(rows[fields])
    for name in set(fields).intersection(ONCE):
        valid[name] |= rows.temperature_c.ne(25)
    good = valid.all(axis=1) & rows.status.eq("completed") & rows.functionality.eq("functional")
    return rows[good.groupby(rows.design_id).transform("all")].sort_values(["design_id", "temperature_c"])


def propose(ds, kind, sources, directions):
    """Take one worst value per design. Reference designs can contribute to every bound in their category."""
    rows = reference(ds, kind, sources)
    if rows.empty or tuple(directions.metric) != FINAL_TARGETS[kind]:
        raise ValueError(f"empty reference or incomplete directions for {kind}")
    result = []
    for rule in directions.itertuples():
        name = rule.metric
        values = rows[name].to_numpy()
        if unit(name) == "V":
            values = values / rows.vdd_v.to_numpy()
        if rule.value == "magnitude":
            values = np.abs(values)
        values = values.reshape(-1, 3)
        lo, hi = "", ""
        tail = .0125 if pd.notna(rule.minimum) and pd.notna(rule.maximum) else .025
        if pd.notna(rule.minimum):
            lo = outward(np.quantile(np.nanmin(values, axis=1), tail), True)
            if name in FLOORS:
                lo = max(lo, FLOORS[name])
        if pd.notna(rule.maximum):
            hi = outward(np.quantile(np.nanmax(values, axis=1), 1 - tail), False)
        result.append(dict(category=kind, metric=name, unit=unit(name), pvt="nominal" if name in ONCE else "all",
                           scale="VDD" if unit(name) == "V" else "physical", value=rule.value,
                           minimum=lo, maximum=hi, reference_designs=len(values)))
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--jobs", type=int, default=5)
    parser.add_argument("--out", type=Path, required=True)
    args = parser.parse_args()
    template = REPO / "configs/performance_limits.csv"
    if args.out.resolve() == template.resolve() or args.jobs < 1:
        parser.error("use a separate report path and a positive job count")
    directions = pd.read_csv(template)
    root = Path(os.getenv("ANAKIM_WORKDIR") or REPO) / "data/releases"
    datasets, _, _, sources, _ = inventory(root, axis="joint")
    owners = {kind: ds for ds in datasets for kind in ds.categories}
    cases = [(owners[kind], kind, sources[sources.category.eq(kind)], directions[directions.category.eq(kind)])
             for kind in FINAL_TARGETS]
    with ProcessPoolExecutor(args.jobs) as pool:
        blocks = pool.map(propose, *zip(*cases))
        table = pd.DataFrame(r for block in blocks for r in block)
    args.out.parent.mkdir(exist_ok=True, parents=True)
    table.to_csv(args.out, index=False)
    print(f"Reconstructed {len(table)} limits for {table.category.nunique()} categories")


if __name__ == "__main__":
    main()
