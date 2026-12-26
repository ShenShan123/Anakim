"""Multi-block analog systems assembled from pinned CMOS cells and portable analog subcircuits."""

import json

from anakim.dataset.quality import connectivity
from anakim.dataset.release import read
from anakim.design.git_circuits import BUF, INV, NAND, Circuit, load_library
from anakim.design.scale import block, check_modules, mos, string, tier, transistor_count
from anakim.design.systems import hierarchy

SPACE = "configs/spaces/modules.json"
CANDIDATE_SPACE = "configs/spaces/module_candidates.json"
PORTS = "vin out vdd vss"
WIDTHS = ("width", "mir")
# Each row contains two large implementations, a very large one and a modular extra-large one.
# The size is the number of selected paths, thresholds or separately controlled branches.
FAMILIES = {
    "powergate": {"header": (8, 24, 48, 88), "stack": (8, 24, 48, 88)},
    "gainbank": {"open": (8, 24, 48, 80), "park": (8, 24, 48, 80)},
    "currentdac": {"steer": (8, 24, 48, 80), "gate": (8, 24, 48, 80)},
    "sensorhub": {"direct": (8, 24, 48, 96), "guard": (8, 24, 40, 64)},
    "rdac": {"matrix": (16, 40, 72, 128)},
    "flash": {"edge": (16, 32, 64, 128)},
    "linearizer": {"distributed": (32, 96, 144, 256)},
    "shunt": {"segmented": (24, 64, 112, 208)},
}

# Each additional branch count changes the electrical graph while retaining its family.
CANDIDATE_FAMILIES = {
    "linearizer": {"distributed": (64, 272)},
    "shunt": {"segmented": (48, 216)},
    "rdac": {"matrix": (24, 120)},
    "sensorhub": {"direct": (32, 104)},
}


def gate(cell, pins):
    """Use the individual SkyWater MOS terminals, with both wells connected to the corresponding rail."""
    c = Circuit("", "", "", "")
    c.cell(cell, pins, "y", WIDTHS)
    return block("hd_" + cell, pins + " y vdd vss", c.body)


def call(name, cell, *nodes):
    return " ".join(("X" + name, *nodes, "vdd", "vss", cell))


def inv(name, a, y):
    return call(name, "hd_" + INV, a, y)


def nand(name, a, b, y):
    return call(name, "hd_" + NAND, a, b, y)


def switch(name, a, b, on, off):
    return [mos(name + "n", b, on, a), mos(name + "p", b, off, a, True)]


def decoder(n, unary):
    """Split an ideal input code into row and column controls. Drive gates with physical buffers."""
    rows = n // 8
    signals, body = [], []
    code = f"min({n-1},floor({n}*v(vin,vss)/vd+0.001))"
    body += [
        f"Eword word vss vol='{code}*vd/{n}'",
        f"Erow row vss vol='floor({rows}*v(word,vss)/vd+0.001)*vd/{rows}'",
        "Ecol col vss vol='v(word,row)'",
    ]
    for r in range(rows):
        signals.append((f"r{r}", f"max(0,1-abs({rows}*v(row,vss)/vd-{r}))"))
        if unary:
            # Active-low flag for all rows preceding the partially enabled row.
            signals.append((f"nb{r}", f"max(0,min(1,{r+1}-{rows}*v(row,vss)/vd))"))
    for j in range(8):
        v = f"{n}*v(col,vss)/vd"
        value = f"max(0,min(1,{v}-{j}))" if unary else f"max(0,1-abs({v}-{j}))"
        signals.append((f"c{j}", value))
    for pin, expression in signals:
        body += [f"E{pin} u{pin} vss vol='vd*{expression}'", call(pin, "hd_" + BUF, "u" + pin, pin)]
    pins = " ".join(name for name, _ in signals)
    lines = block("predecode", "vin " + pins + " vdd vss", body)
    if unary:
        select = [nand("part", "row", "col", "half"), nand("join", "half", "nfull", "en"), inv("bar", "en", "enb")]
        lines += block("selectunit", "row col nfull en enb vdd vss", select)
    else:
        lines += block(
            "selectunit", "row col en enb vdd vss", [nand("match", "row", "col", "enb"), inv("bar", "enb", "en")]
        )
    calls = [call("decode", "predecode", "vin", pins)]
    for i in range(n):
        r, j = divmod(i, 8)
        mode = [f"nb{r}"] if unary else []
        calls += [call(f"sel{i}", "selectunit", f"r{r}", f"c{j}", *mode, f"en{i}", f"enb{i}")]
    return lines, calls


def powergate(style, n):
    # The delivered rail is a resistive distribution network with eight headers per sector.
    cell = [mos("h", "pass", "enb", "vdd", True)]
    if style == "stack":
        cell += [mos("iso", "drain", "enb", "pass", True), "Rbleed pass vdd 100meg"]
    node = "drain" if style == "stack" else "pass"
    cell += [f"Rballast {node} bus 'rk*{n}*125'"]
    defs = block("header", "enb bus vdd vss", cell)
    body = []
    for i in range(n):
        body.append(call(f"power{i}", "header", f"enb{i}", f"rail{i//8}"))
    for j in range(n // 8):
        body.append(f"Rgrid{j} rail{j} out 'rk*10'")
    return defs, body


def gainbank(style, n):
    # Programmable input conductance into a pair of locally feedback-biased CMOS amplifiers.
    cell = switch("sig", "a", "tap", "en", "enb")
    if style == "park":
        cell += switch("park", "mid", "tap", "enb", "en")
    cell += [f"Rin tap sense 'rk*{n}*10k'"]
    mid = ["mid"] if style == "park" else []
    defs = block("gainleg", " ".join(["a", *mid, "en", "enb", "sense", "vdd", "vss"]), cell)
    defs += block(
        "amplifier",
        "sense out vdd vss",
        [
            inv("front", "sense", "first"),
            "Rf first sense 'rk*10k'",
            "Ri first second 'rk*10k'",
            inv("restore", "second", "out"),
            "Rback out second 'rk*10k'",
        ],
    )
    body = ["Rhi vdd mid 'rk*100'", "Rlo mid vss 'rk*100'"] if mid else []
    body += [call(f"leg{i}", "gainleg", "a", *mid, f"en{i}", f"enb{i}", "sense") for i in range(n)]
    body += [call("read", "amplifier", "sense", "out")]
    return defs, body


def currentdac(style, n):
    defs = block(
        "reference", "bias vdd vss", [mos("ref", "bias", "bias", "vdd", True), f"Rset bias vss 'rk*{n}*500'"]
    )
    if style == "steer":
        cell = [
            mos("unit", "src", "bias", "vdd", True),
            mos("out", "out", "enb", "src", True),
            mos("dump", "dummy", "en", "src", True),
        ]
        extra = ["dummy"]
    else:
        cell = [
            *switch("bias", "bias", "gate", "en", "enb"),
            mos("off", "gate", "en", "vdd", True),
            mos("unit", "out", "gate", "vdd", True),
        ]
        extra = []
    defs += block("currentunit", " ".join(["bias", "en", "enb", "out", *extra, "vdd", "vss"]), cell)
    body = [call("ref", "reference", "bias")]
    if extra:
        body.append("Rdummy dummy vss 5k")
    body += [call(f"unit{i}", "currentunit", "bias", f"en{i}", f"enb{i}", "out", *extra) for i in range(n)]
    return defs, body


def sensorhub(style, n):
    # One bridge per address. Its active divider has a calibrated ratio, its other leg is at midrail.
    path = []
    for sign in ("p", "m"):
        start = "in" + sign
        if style == "guard":
            path += switch(sign + "a", start, sign + "mid", "en", "enb")
            path.append(mos(sign + "clamp", sign + "mid", "enb", "vss"))
            start = sign + "mid"
        path += switch(sign + "b", start, "y" + sign, "en", "enb")
    defs = block("isolate", "inp inm en enb yp ym vdd vss", path)
    defs += block(
        "instrument",
        "p m out vdd vss",
        [
            "Eread drive vss vol='min(v(vdd,vss),max(0,0.5*v(vdd,vss)+1.5*v(p,m)))'",
            "Rout drive out 'rk*100'",
            "Rlp p vss 10meg",
            "Rlm m vss 10meg",
        ],
    )
    body = []
    for i in range(n):
        body += [
            f"Rpa{i} vdd p{i} 'rk*1k*(3-2*{i}/{n})'",
            f"Rpb{i} p{i} vss 'rk*1k*(1+2*{i}/{n})'",
            f"Rma{i} vdd m{i} 'rk*2k'",
            f"Rmb{i} m{i} vss 'rk*2k'",
            call(f"route{i}", "isolate", f"p{i}", f"m{i}", f"en{i}", f"enb{i}", "p", "m"),
        ]
    return defs, [*body, call("read", "instrument", "p", "m", "out")]


def rdac(style, n):
    defs = block("contact", "ref en enb bus vdd vss", switch("tap", "ref", "bus", "en", "enb"))
    taps, body = string(n, "vss", "vdd", "'rk*1k'")
    for i, tap in enumerate(taps[:-1]):
        body.append(call(f"tap{i}", "contact", tap, f"en{i}", f"enb{i}", f"bank{i//8}"))
    for j in range(n // 8):
        body.append(f"Rroute{j} bank{j} out 'rk*100'")
    return defs, body


def distributed(kind, n):
    # Local tap circuits feed separate resistive buses, which are combined at the output.
    if kind == "linearizer":
        cell = [
            "Ri sig x 'rk*10k'",
            "Rf x y 'rk*12k'",
            "Rb x ref 'rk*20k'",
            inv("pre", "x", "y"),
            inv("buf", "y", "bit"),
            "Rsum bit bus 'rk*8k'",
        ]
        readout = ["Rhi vdd out 'rk*20k'", "Rlo out vss 'rk*20k'"]
    else:
        cell = [
            nand("sense", "sig", "ref", "gate"),
            mos("pass", "node", "gate", "bus", True),
            "Rpull node vss 'rk*1k'",
        ]
        readout = [f"Rload vdd out 'rk*1k*4/{n}'"]
    defs = block("tapcell", "sig ref bus vdd vss", cell)
    defs += block("combiner", "bus out vss", ["Rcombine bus out 'rk*100'", "Rterm bus vss 'rk*200k'"])
    taps, body = string(n + 1, "vss", "vdd", "'rk*1k'")
    for i, tap in enumerate(taps[1:-1]):
        body.append(call(f"cell{i}", "tapcell", "vin", tap, f"bus{i//8}"))
    body += [f"Xsum{i} bus{i} out vss combiner" for i in range(n // 8)]
    return defs, body + readout


def flash(n):
    # Edge encoder: switch on only at the boundary in the thermometer word.
    defs = block(
        "compare",
        "sig ref high low vdd vss",
        [
            f"Esoft x vss vol='0.5*vd*(1-tanh({4*n}*(v(sig,ref)/vd+0.5/{n})))'",
            inv("decision", "x", "high"),
            inv("bar", "high", "low"),
        ],
    )
    defs += block(
        "boundary",
        "left rightb ref out vdd vss",
        [
            nand("pair", "left", "rightb", "off"),
            inv("enable", "off", "on"),
            "Ebuffer drive vss ref vss 1",
            *switch("pick", "drive", "out", "on", "off"),
        ],
    )
    taps, body = string(n, "vss", "vdd", "'rk*1k'")
    for i in range(1, n):
        body.append(call(f"decision{i}", "compare", "vin", taps[i], f"high{i}", f"low{i}"))
    for i in range(n):
        body.append(
            call(
                f"edge{i}",
                "boundary",
                f"high{i}" if i else "vdd",
                f"low{i+1}" if i + 1 < n else "vdd",
                taps[i],
                "out",
            )
        )
    return defs, body


def netlist(kind, style, n, top):
    ports = "vin a out vdd vss" if kind == "gainbank" else PORTS
    if kind in ("linearizer", "shunt"):
        defs, body = distributed(kind, n)
    elif kind == "flash":
        defs, body = flash(n)
    else:
        defs, body = decoder(n, kind not in ("sensorhub", "rdac"))
        build = dict(powergate=powergate, gainbank=gainbank, currentdac=currentdac, sensorhub=sensorhub, rdac=rdac)
        modules, bank = build[kind](style, n)
        defs += modules
        body += bank
    lines = [*defs, *block(top, ports, body)]
    cells = [
        (src, pins)
        for src, pins in ((INV, "a"), (NAND, "a b"), (BUF, "a"))
        if any(line.endswith(" hd_" + src) for line in lines)
    ]
    header = [
        f"* Anakim {kind} {style}, {n} paths. See docs/modules.md.",
        "* Adapted SkyWater gates. Copyright 2020 The SkyWater PDK Authors, Apache-2.0.",
    ]
    dut = "\n".join([*header, *(s for src, pins in cells for s in gate(src, pins)), *lines])
    return dut, [src + ".spice" for src, _ in cells]


def system_graph(kind, top, dut, cluster):
    behavioral = []
    if kind == "flash":
        behavioral += ["Half-step voltage comparators", "Unity-gain reference buffers"]
    elif kind not in ("linearizer", "shunt"):
        behavioral.append("Normalized code to row and column controls")
    if kind == "sensorhub":
        behavioral.append("Limited differential bridge readout")
    graph = hierarchy(kind, dict(topology=top, behavioral=behavioral), dut)
    graph["cluster"] = cluster
    check_modules(graph)
    return graph


def generate(repo, work, download=False, check=False, *, candidates=False):
    load_library(repo, work, download, members=["LICENSE", *(c + ".spice" for c in (INV, NAND, BUF))])
    prefix = "bank_" if candidates else "sys_"
    prior = [
        g
        for phase in ("phase1", "phase5")
        for top, g in read(work / "data/releases" / phase / "graphs.json").items()
        if not top.startswith(prefix)
    ]
    seen = {connectivity(g) for g in prior}
    config = dict(seed=20261230, train=8, validation=2, test=2, minimum=101, circuits={})
    config["dc_controls"] = {"freepdk3": ["gainbank"]}
    families = FAMILIES
    scales = ("large", "large", "very_large", "extra_large")
    if candidates:
        config.update(seed=20261231, train=16, validation=4, test=4, extends=SPACE, dc_controls={})
        families = CANDIDATE_FAMILIES
        scales = ("large", "extra_large")

    def save(path, body):
        if check:
            if path.read_text() != body:
                raise ValueError(f"changed system input {path}")
        else:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(body)

    for kind, styles in families.items():
        for style, sizes in styles.items():
            for n, scale in zip(sizes, scales, strict=True):
                top = f"{prefix}{kind}_{style}_{n}"
                dut, sources = netlist(kind, style, n, top)
                cluster = f"sys_{kind}"
                graph = system_graph(kind, top, dut, cluster)
                count, signature = transistor_count(graph), connectivity(graph)
                if signature in seen or tier(count) != scale or not sources:
                    raise ValueError(f"duplicate, unpinned or wrong scale {top} ({count})")
                seen.add(signature)
                save(repo / "circuits" / kind / top / "dut.sp", dut)
                config["circuits"][top] = dict(
                    category=kind,
                    source="modules",
                    members=sources,
                    cluster=cluster,
                    style=style,
                    paths=n,
                    transistors=count,
                    scale=scale,
                    modules=sorted(set(graph["blocks"]) - {top}),
                )
    save(repo / (CANDIDATE_SPACE if candidates else SPACE), json.dumps(config, indent=2) + "\n")
    return config
