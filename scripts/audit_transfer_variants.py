"""List eligible variants and training coverage for the cross-topology study."""

from collections import Counter
import os
from pathlib import Path
import sys

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.endpoints import TEST_PDKS
from anakim.dataset.focus import inventory
from anakim.dataset.joint import PROCESS


def device_counts(graph):
    """Count MOS instances once, ignoring multiplicity and attached testbenches."""
    mos = [v for v in graph["instances"].values() if v.get("model") in ("nmos", "pmos")]
    counts = Counter(v["model"] for v in mos)
    gates = {"ota": {"ip", "im"}, "opamp": {"ip", "im"}, "ldo": {"vref", "fb"}}
    inputs = gates.get(graph["class"], set())
    if graph["class"] == "ldo" and "Rref" in graph["instances"]:
        resistor = graph["instances"]["Rref"]["terminals"]
        if resistor == {"+": "vref", "-": "vscale"}:
            inputs = {"vscale", "fb"}
    direct = [v for v in mos if v["terminals"]["g"] in inputs]
    if {v["terminals"]["g"] for v in direct} != inputs:
        raise ValueError("input gate mapping changed")
    polarity = "+".join(sorted({v["model"] for v in direct}))
    return counts["nmos"], counts["pmos"], polarity


def main():
    root = Path(os.getenv("ANAKIM_WORKDIR") or REPO) / "data/releases"
    _, graphs, holdouts, sources, _ = inventory(root, axis="topology")
    cells = sources[sources.category.isin(holdouts)]
    table = cells.pivot(index=["category", "topology"], columns="pdk", values="train")
    table = table[list(PROCESS)].fillna(0).astype(int).reset_index()
    table.insert(2, "cluster", [graphs[t]["cluster"] for t in table.topology])
    table[["nmos", "pmos", "input_gates"]] = [device_counts(graphs[t]) for t in table.topology]
    kits = table[list(TEST_PDKS)]
    if not kits.nunique(axis=1).eq(1).all():
        raise ValueError("target kits no longer have matched source sizes")
    table.to_csv(sys.stdout, index=False)


if __name__ == "__main__":
    main()
