"""Count values and production failures by category and PDK for one import campaign."""

import argparse
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
import sys

import pandas as pd

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.performance import ONCE
from anakim.dataset.phases import Dataset, PHASES
from anakim.design.git_circuits import SPACE


def report(ds, kind, names, failures):
    targets = ds.targets(kind)
    rows = ds.table(kind, ["topology", "pdk", "temperature_c", "design_id", "functionality", *targets])
    imported = rows[rows.topology.isin(names)]
    if set(imported.topology) != names or not imported[list(targets)].notna().any(axis=1).all():
        raise ValueError(f"incomplete import in {kind}")
    result = []
    for pdk, part in imported.groupby("pdk"):
        eligible = len(targets)*len(part) - len(set(targets) & set(ONCE))*part.temperature_c.ne(25).sum()
        measured = part[list(targets)].count().sum()
        result.append(dict(phase=ds.phase, category=kind, pdk=pdk, designs=part.design_id.nunique(),
                           observations=len(part), topologies=part.topology.nunique(), eligible=eligible,
                           measured=measured, missing=eligible-measured,
                           nonfunctional=part.functionality.eq("nonfunctional").sum(),
                           rejected_attempts=failures.loc[(kind, pdk)]))
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--git", action="store_true", help="Select the all-category Git adaptations")
    parser.add_argument("--jobs", type=int, default=5)
    args = parser.parse_args()
    with ProcessPoolExecutor(args.jobs) as pool:
        jobs = []
        for ds in map(Dataset, PHASES):
            selected = {t: s for t, s in ds.imported.items() if (s["space"] == SPACE) == args.git}
            cells = pd.read_csv(ds.folder / "cells.csv")
            failures = cells[cells.topology.isin(selected)].groupby(["category", "pdk"]).failed_attempts.sum()
            for kind in ds.categories:
                names = {t for t, s in selected.items() if s["category"] == kind}
                if names:
                    jobs.append(pool.submit(report, ds, kind, names, failures))
        pd.DataFrame([row for job in jobs for row in job.result()]).to_csv(sys.stdout, index=False)


if __name__ == "__main__":
    main()
