"""Portable transistor arrays. Each repeated cell has a distinct electrical tap or signal path."""

from pathlib import Path

from anakim.dataset.quality import connectivity
from anakim.design.systems import hierarchy


def tier(count):
    """Count band only. Extra-large circuits must also pass the module check."""
    if count < 1 or count == 20:
        raise ValueError(f"unassigned transistor count: {count}")
    for limit, name in ((20, "simple"), (101, "medium"), (500, "large"), (1000, "very_large")):
        if count < limit:
            return name
    return "extra_large"


def check_modules(graph):
    """Require distinct functional blocks in addition to nested gate-level circuitry."""
    children = {device["block"] for block in graph.get("blocks", {}).values()
                for device in block["instances"].values() if "block" in device}
    # Ignore library gates and count repeated copies of the same module once.
    stages = {connectivity(graph["blocks"][name]) for name in children if not name.startswith("hd_")}
    if len(stages) < 2 or not any(path.count(".") >= 2 for path in graph["instances"]):
        raise ValueError(f"missing functional hierarchy in {graph['topology_id']}")


def transistor_count(graph):
    return sum("model" in part or name.split(".")[-1].startswith("Q")
               for name, part in graph["instances"].items())


def size_band(count):
    """Four user-facing sizes. Preserve the historical boundary at exactly 20."""
    if count == 20:
        return "unassigned_20"
    name = tier(count)
    return {"simple": "small", "very_large": "large"}.get(name, name)


def mos(index, drain, gate, source, p=False):
    body, model, size = ("vdd", "pmos", "mir") if p else ("vss", "nmos", "width")
    return f"${{prefix}}{index} {drain} {gate} {source} {body} ${{{model}}} ${{{size}}}"


def block(name, pins, lines):
    return [f".subckt {name} {pins}", *lines, f".ends {name}", ""]


def string(n, bottom, top, unit):
    taps = [bottom, *(f"ref{i}" for i in range(1, n)), top]
    return taps, [f"Rtap{i} {a} {b} {unit}" for i, (a, b) in enumerate(zip(taps, taps[1:]))]


def pairs(kind, style, count):
    # Left drain falls with input. The active mirror therefore raises the right drain.
    flash = kind == "flash"
    n = 2**count - 1 if flash else count
    cell = [mos(1, "left", "sig", "s1"), mos(2, "right", "ref", "s2"),
            mos(3, "left", "left", "vdd", True), mos(4, "right", "left", "vdd", True),
            mos(5, "tail", "bias", "vss")]
    if style == "degenerated":
        cell += ["Rd1 s1 tail 'rk*1k'", "Rd2 s2 tail 'rk*1k'"]
    else:
        cell[:2] = [mos(1, "left", "sig", "tail"), mos(2, "right", "ref", "tail")]
    node = "right"
    if flash:
        if style == "preamp":
            # A second differential pair compares the mirror drain to its diode-connected leg.
            cell += [mos(6, "p", "right", "src"), mos(7, "q", "left", "src"),
                     mos(8, "src", "bias", "vss"), mos(9, "p", "p", "vdd", True),
                     mos(14, "q", "p", "vdd", True)]
            node = "q"
        cell += [mos(10, "z", node, "vss"), mos(11, "z", node, "vdd", True),
                 mos(12, "bit", "z", "vss"), mos(13, "bit", "z", "vdd", True)]
        node = "bit"
    cell += [f"Rsum {node} out 'rk*10k'"]
    defs = block("slice", "sig ref bias out vdd vss", cell)
    taps, body = string(n+1, "vss" if flash else "lo", "vdd" if flash else "hi", "'rk*1k'")
    if not flash:
        # The central segment spans 0.50 to 0.80 VDD.
        body += [f"Rlo lo vss 'rk*1k*{n+1}*5/3'", f"Rhi vdd hi 'rk*1k*{n+1}*2/3'"]
    body += ["Rbias vdd bias 'rk*10k'", mos(1, "bias", "bias", "vss")]
    body += [f"Xs{i} vin {ref} bias out vdd vss slice" for i, ref in enumerate(taps[1:-1])]
    if flash:
        body += ["Rzero out vss 'rk*10k'"]
    return defs, body


def shunt(style, n):
    # A voltage-dependent shunt load. Each gate sees a different fraction of the control voltage.
    if style == "series":
        cell = [mos(1, "out", "bias", "mid"), mos(2, "mid", "tap", "src"),
                mos(3, "src", "src", "vss"), "Rdeg src vss 'rk*1k'"]
    else:
        # Local inverter drives a PMOS series switch. Pull-down tracks the same tap.
        cell = [mos(1, "gate", "tap", "vss"), mos(2, "gate", "tap", "vdd", True),
                mos(3, "mid", "gate", "out", True), mos(4, "mid", "tap", "vss"),
                "Rbleed mid vss 10meg"]
    bias = "bias " if style == "series" else ""
    defs = block("limiter", f"tap {bias}out vdd vss", cell)
    taps, body = string(n+1, "vss", "vin", "'rk*1k'")
    body += [mos(1, "out", "out", "vdd", True), "Rload vdd out 'rk*1k'"]
    if bias:
        body += [mos(2, "bias", "bias", "vdd", True), "Rref bias vss 'rk*10k'"]
    body += [f"Xl{i} {ref} {bias}out vdd vss limiter" for i, ref in enumerate(taps[1:-1])]
    return defs, body


def rdac(style, bits):
    # A complementary switch tree selects one of 2**bits string taps.
    cell = []
    for pin, on, off in (("a", "sb", "s"), ("b", "s", "sb")):
        start = pin
        for end in ([pin+"mid", "y"] if style == "stacked" else ["y"]):
            cell += [mos(len(cell)+1, end, on, start), mos(len(cell)+2, end, off, start, True)]
            start = end
        if style == "stacked":
            # Ground the midpoint of the off branch to suppress feedthrough and avoid a floating node.
            cell.append(mos(len(cell)+1, pin+"mid", off, "vss"))
    defs = block("select_tap", "a b s sb y vdd vss", cell)
    taps, body = string(2**bits, "vss", "vdd", "'rk*1k'")
    level = taps[:-1]
    for j in range(bits):
        # Ideal code interface only. The complement, switches and string are physical.
        f = 2**(bits-j)
        body += [f"Ebit{j} b{j} vss vol='vd*(floor({f}*v(vin)/vd+0.001)-2*floor({f//2}*v(vin)/vd+0.001))'",
                 mos(2*j+1, f"nb{j}", f"b{j}", "vss"), mos(2*j+2, f"nb{j}", f"b{j}", "vdd", True)]
        next_level = []
        for i, (a, b) in enumerate(zip(level[::2], level[1::2])):
            y = "out" if len(level) == 2 else f"tap{j}_{i}"
            body.append(f"Xm{j}_{i} {a} {b} b{j} nb{j} {y} vdd vss select_tap")
            next_level.append(y)
        level = next_level
    return defs, body


def netlist(kind, top, style, count):
    if kind in ("linearizer", "flash"):
        defs, body = pairs(kind, style, count)
    elif kind == "shunt":
        defs, body = shunt(style, count)
    elif kind == "rdac":
        defs, body = rdac(style, count)
    else:
        raise ValueError(kind)
    return "\n".join([f"* Anakim {kind} {style}, generated by anakim.design.scale",
                      *defs, *block(top, "vin out vdd vss", body)])


def circuits(repo: Path, config, *, generate=False):
    for kind, spec in config["classes"].items():
        for top, (style, count) in spec["variants"].items():
            path = repo / "circuits" / kind / top / "dut.sp"
            dut = netlist(kind, top, style, count)
            if generate:
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_text(dut)
            if path.read_text() != dut:
                raise ValueError(f"template disagrees with generator: {top}")
            ideal = ["Normalized code to binary control voltages"] if kind == "rdac" else []
            graph = hierarchy(kind, dict(topology=top, behavioral=ideal), dut)
            graph["cluster"] = f"{kind}_{style}"
            yield top, graph, path


def roster(phase, graphs, config, holdouts, cells):
    """Reserve entire related families. The old test intersections remain frozen."""
    from collections import Counter

    limits = {s: config[s] for s in ("train", "validation", "test")}
    # Some pilot schematics have just four frozen tests. Use a same-class source with
    # adequate coverage, never move a design between partitions or consult labels.
    counts = cells.groupby("topology")[list(limits)].min()
    eligible = set(counts.index[counts.ge(limits).all(axis=1)])
    simple = []
    for name in config["simple"][phase]:
        if name not in eligible:
            options = sorted(t for t in eligible if graphs[t]["class"] == graphs[name]["class"]
                             and t not in holdouts.values())
            if not options or name in holdouts.values():
                raise ValueError(f"insufficient frozen designs for {name}")
            name = options[0]
        simple.append(name)
    names = simple + [
        t for spec in config["classes"].values() if spec["phase"] == phase for t in spec["variants"]]
    selected = {}
    for top in names:
        graph = graphs[top]
        count = transistor_count(graph)
        held = top in holdouts.values() or graph["cluster"] in config["holdout_families"]
        selected[top] = dict(category=graph["class"], cluster=graph["cluster"], transistors=count,
                             scale=tier(count), holdout=held)
    histogram = Counter((s["scale"], s["holdout"]) for s in selected.values())
    expected = {(scale, test): 1 if test else 3 for scale in ("simple", "medium", "large", "very_large")
                for test in (False, True)}
    if histogram != expected or len(names) != len(selected):
        raise ValueError(f"unbalanced topology selection for {phase}: {histogram}")
    return dict(topologies=selected, per_split=limits)
