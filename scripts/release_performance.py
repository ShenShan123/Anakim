"""Reparse raw HSPICE evidence or verify the portable multi-metric release."""

import argparse
import os
from pathlib import Path
import sys
from tempfile import TemporaryDirectory

import pandas as pd

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.endpoints import ENDPOINTS, TEST_PDKS
from anakim.dataset.performance import RELEASE, TARGETS, performance
from anakim.dataset.performance_release import export
from anakim.dataset.phases import Dataset, SOURCES
from anakim.dataset.release import read
from anakim.pdk.catalog import digest


def verify(root):
    path = root / RELEASE
    manifest = read(path / "manifest.json")
    for file, expected in manifest["audit"].items():
        if digest(path / file) != expected:
            raise ValueError(f"changed {file}")
    keys = ["category", "pdk", "metric"]
    coverage = pd.read_csv(path / "coverage.csv").set_index(keys, verify_integrity=True)
    if (manifest["test_pdks"] != list(TEST_PDKS)
            or manifest["holdouts"] != {k: v[0] for k, v in ENDPOINTS.items()}):
        raise ValueError("changed test split")
    actual = []
    for phase in SOURCES:
        dataset = Dataset(phase, root)
        for kind in dataset.categories:
            data = performance(dataset, kind)
            for pdk, values in data.groupby("pdk"):
                test = values.split.eq("test") & values.topology.eq(ENDPOINTS[kind][0]) & (pdk in TEST_PDKS)
                for metric in TARGETS[kind]:
                    span = metric in ("gm_span_s", "ref_span_v")
                    eligible = values.temperature_c.eq(25) if span else values.design_id.notna()
                    measured = values[metric].notna()
                    if (measured & ~eligible).any():
                        raise ValueError(f"invalid PVT mask for {kind}/{pdk}/{metric}")
                    actual.append(dict(category=kind, pdk=pdk, metric=metric, eligible=eligible.sum(),
                                       test_eligible=(eligible & test).sum(), test_measured=(measured & test).sum(),
                                       measured=measured.sum(), missing=(eligible & ~measured).sum()))
    pd.testing.assert_frame_equal(coverage.sort_index(), pd.DataFrame(actual).set_index(keys).sort_index())
    print(f"Verified {coverage.measured.sum():,} physical targets including "
          f"{coverage.test_measured.sum():,} held-out test values")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--runs", nargs="+", help="Successful collection IDs. Omit to verify offline.")
    parser.add_argument("--jobs", type=int, default=1, help="Parallel category audits during export")
    args = parser.parse_args()
    work = Path(os.getenv("ANAKIM_WORKDIR") or REPO).resolve()
    releases = work / "data/releases"
    if args.runs:
        destination = releases / RELEASE
        if destination.exists():
            parser.error(f"refusing to overwrite {destination}")
        with TemporaryDirectory(dir=releases) as staging:
            staged = Path(staging) / RELEASE
            export(REPO, work, args.runs, staged, args.jobs)
            staged.rename(destination)
    verify(releases)
