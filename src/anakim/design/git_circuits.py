"""Compose flat, portable circuits from pinned Git netlists and the published class interfaces."""

import json
import re
from urllib.request import urlopen

from anakim.dataset.quality import connectivity
from anakim.dataset.release import read
from anakim.design.scale import tier, transistor_count
from anakim.design.transient import graph_for
from anakim.pdk.catalog import digest
from anakim.performance.benchmarks import RESPONSE

SPACE = "configs/spaces/git_circuits.json"
PINS = "configs/git_sources.json"
DELAY, BUF, INV, NAND, SELECT = "clkdlybuf4s25_1", "buf_1", "inv_1", "nand2_1", "mux2i_1"


def graph_for_git(kind, top, dut, cluster):
    description = dut.splitlines()[0].removeprefix("* ")
    graph = graph_for(kind, dict(topology=top, behavioral=[description]), dut)
    graph["cluster"] = cluster
    for part in graph["instances"].values():
        line = part.get("definition", "")
        if "v(" in line:
            part["control_nets"] = sorted(
                {n for pair in re.findall(r"v\(([^)]+)\)", line) for n in pair.split(",")}
            )
        if kind == "ota" and "size" in part:
            part["multiplicity"] = "m" + part["size"]
    return graph


def device(name, nets, model, size):
    return f"${{prefix}}{name} {nets} ${{{model}}} ${{{size}}}"


class Circuit:
    def __init__(self, kind, name, ports, description, cluster=None):
        self.kind, self.name = kind, "git_" + name
        self.ports, self.description = ports, description
        self.cluster = cluster or self.name
        self.sources, self.body = set(), []

    def cell(self, source, inputs, out, widths=("width", "width")):
        """Copy each four-terminal MOS, rename internal nets and replace model and dimensions."""
        self.sources.add(source + ".spice")
        ports, devices = self.library[source]
        bound = dict(zip(ports, [*inputs.split(), "vss", "vss", "vdd", "vdd", out], strict=True))
        start = len(self.body)
        for i, (pins, model) in enumerate(devices):
            nets = " ".join(bound.setdefault(pin, f"h{start}_{len(bound)}") for pin in pins)
            self.body.append(device(f"h{start}_{i}", nets, model, widths[model == "pmos"]))

    def clock(self, source, direct, inverse, widths=("width", "width")):
        self.cell(DELAY, source, direct, widths)
        self.cell(INV, direct, inverse, widths)

    def switch(self, name, a, b, on, off, widths=("width", "width")):
        self.body.extend(
            [
                device(name + "n", f"{a} {on} {b} vss", "nmos", widths[0]),
                device(name + "p", f"{a} {off} {b} vdd", "pmos", widths[1]),
            ]
        )

    def core(self, name, **bindings):
        spec = self.gym[name]
        path = f"circuits/{spec['category']}/{name}/dut.sp"
        self.sources.add(path)
        for line in (self.repo / path).read_text().splitlines()[2:-1]:
            self.body.append(re.sub(r"\b\w+\b", lambda m: bindings.get(m[0], m[0]), line))

    def text(self):
        lines = [
            f"* {self.description}",
            "* Adapted from pinned Git sources. See docs/git-circuits.md.",
            f".subckt {self.name} {self.ports}",
            *self.body,
            f".ends {self.name}",
        ]
        return "\n".join(lines) + "\n"


def references(folder):
    # A complete self-biased reference. The external branch supplies startup current.
    for kind in ("biasref", "bandgap"):
        hybrid = kind == "bandgap"
        c = Circuit(
            kind,
            "tobi_ptat" if hybrid else "tobi_start",
            "out vdd vss",
            "AnalogToBi 950 with resistive startup" + (" and a weighted 1:8 PNP pair" if hybrid else ""),
        )
        c.sources.add("950.cir")
        for line in (folder / "950.cir").read_text().splitlines():
            name, pins, model = re.fullmatch(r"(\w+) \(([^)]+)\) (\w+)", line).groups()
            nets = pins.lower().replace("vref1", "ref" if hybrid else "out")
            if model in ("nmos4", "pmos4"):
                size = "biasw" if hybrid else ("mir" if model == "pmos4" else "width")
                c.body.append(device(name[1:], nets, model[:-1], size))
            elif model == "resistor":
                c.body.append(f"{name} {nets} 10k")
            elif model == "diode":
                c.body.append(f"{name} {nets} refd")
            else:
                raise ValueError(line)
        c.body += [".model refd D is=1e-14 n=1 rs=1", "Rstart net16 vss 300k"]
        if hybrid:
            c.body += [
                "Rbias vdd gate 'rbk*1k'",
                device("sink", "gate ref vss vss", "nmos", "biasw"),
                device("e1", "e1 gate vdd vdd", "pmos", "branch"),
                device("e8", "e8 gate vdd vdd", "pmos", "branch"),
                "Qsmall vss vss e1 external_pnp 1",
                "Qlarge vss vss e8 external_pnp 8",
                ".model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3",
                "Esum sum vss vol='min(v(vdd),max(0,0.40*(v(e1)+kptat*(v(e1)-v(e8)))))'",
                "Rout sum out 10k",
                "Cout out vss 2p",
            ]
        else:
            c.body += ["Gtrim vdd out cur='vb*1u*v(vdd,vss)/vd'"]
        yield c


def amplifiers():
    for amp in ("ag_fan_smc", "ag_alfio_raffc"):
        name = amp[3:]
        c = Circuit(
            "opamp",
            name + "_null",
            "ip im out bias vdd vss",
            "AnalogGym amplifier with a series nulling resistor",
            "compensated",
        )
        c.core(amp)
        index = next(i for i, line in enumerate(c.body) if line.startswith("C") and " out " in line)
        c.body[index] = c.body[index].replace(" out ", " nullnode ")
        c.body += ["Rnull nullnode out 15k"]
        yield c
        c = Circuit(
            "ota",
            name + "_deg",
            "ip im out bias vdd vss",
            "AnalogGym output transconductor with source degeneration",
            "gym_degenerated",
        )
        c.core(amp, drive="mir", sink="tail", ccpf="1")
        c.body = [
            line.replace(" vss vss ${nmos}", " deg vss ${nmos}") if " out " in line else line
            for line in c.body
            if not line.startswith("C")
        ]
        c.body += ["Rdeg deg vss 2k"]
        yield c
    for kind in ("gainstage", "currentstage", "lcstage", "slicer"):
        ports = {
            "gainstage": "vin out bias vdd vss",
            "currentstage": "vin out bias vdd vss",
            "lcstage": "sel out bias vdd vss",
            "slicer": "vin vref out bias vdd vss",
        }
        c = Circuit(
            kind,
            "fan_" + kind,
            ports[kind],
            "AnalogGym Fan SMC with "
            + {
                "gainstage": "resistive voltage feedback",
                "currentstage": "a source-degenerated current output",
                "lcstage": "an LC section inside the feedback loop",
                "slicer": "a buffered open-loop decision",
            }[kind],
        )
        c.core(
            "ag_fan_smc",
            inp="mir",
            tail="width",
            drive="mir",
            sink="width",
            ccpf="1",
            ip="sel" if kind == "lcstage" else "vin",
            im="vref" if kind == "slicer" else "sense",
            out="drive",
        )
        if kind == "slicer":
            c.cell(DELAY, "drive", "out", ("width", "mir"))
        elif kind == "currentstage":
            c.body += [device("load", "vdd drive sense vss", "nmos", "width"), "Rset sense out 5k"]
        elif kind == "lcstage":
            c.body += ["Lout drive damp 1u", "Rd damp out 100", "Cout out vss 5p", "Rfb out sense 10k"]
        else:
            c.body += ["Rout drive out 500", "Rfb out sense 10k", "Rsh sense vss 100k"]
        yield c
    for kind in ("ldo", "passbank"):
        c = Circuit(
            kind,
            "lead_" + kind,
            "vref out bias vdd vss",
            "AnalogGym LDO with lead compensation",
            "ag_basic" if kind == "ldo" else None,
        )
        c.core("ag_basic", **({} if kind == "ldo" else dict(inp="mir", tail="width", drive="mir", ccpf="1")))
        c.body += ["Clead out fb 'ccpf*1p'" if kind == "ldo" else "Clead out fb 1p"]
        if kind == "passbank":
            c.body += ["Rzero n14 isol 1k", "Czero isol out 0.5p"]
        yield c
    c = Circuit(
        "chargepump",
        "pump_buffer",
        "ip im a b out vdd vss",
        "AnalogGym PLL charge pump with matched control buffers",
        "ag_quench",
    )
    c.core("ag_quench", ip="up", im="dn", a="ub", b="db")
    for pin, internal in zip(("ip", "im", "a", "b"), ("up", "dn", "ub", "db")):
        c.cell(BUF, pin, internal, ("inp", "mir"))
    yield c


def continuous():
    # Resistive feedback around each physical inverter sets a local analog bias.
    for kind in ("sensor", "filter", "differential"):
        ports = "strain out vdd vss" if kind == "sensor" else "ip im op om vdd vss"
        c = Circuit(
            kind,
            "hd_" + kind,
            ports,
            "Resistively biased CMOS differential chain with "
            + {
                "sensor": "a full bridge and limited readout",
                "filter": "a differential gm-C biquad",
                "differential": "distributed capacitive loads",
            }[kind],
        )
        if kind == "sensor":
            c.body += [
                "Rp1 vdd ip R='10k*(1-v(strain))'",
                "Rp2 ip vss R='10k*(1+v(strain))'",
                "Rm1 vdd im R='10k*(1+v(strain))'",
                "Rm2 im vss R='10k*(1-v(strain))'",
                "Eread buf vss vol='min(v(vdd),max(0,0.5*v(vdd)+av*v(op,om)))'",
                "Rout buf out 1k",
            ]
        if kind == "filter":
            c.body += ["Ecm cm vss vol='v(vdd)*0.5'"]
        for side in ("p", "m"):
            signal = "i" + side
            for i in range(6):
                gate, output = f"g{side}{i}", f"s{side}{i}"
                if i == 1 and kind == "differential":
                    output = "a" if side == "p" else "b"
                if i == 5 and kind != "filter":
                    output = "o" + side
                ri, rf = ("20k", "24k") if kind == "filter" else ("'rtk*1k'", "'rlk*1k'")
                c.body += [
                    f"Ri{side}{i} {signal} {gate} {ri}",
                    f"Rf{side}{i} {gate} {output} {rf}",
                    f"Co{side}{i} {output} vss 50f",
                ]
                c.cell(INV, gate, output)
                signal = output
            if kind == "filter":
                bp, lp = "b" + side, "o" + side
                c.body += [
                    f"Gs{side} cm {bp} cur='gmu*1u*(v({signal},cm)-damp*v({bp},cm)-v({lp},cm))'",
                    f"Gi{side} cm {lp} cur='gmu*1u*v({bp},cm)'",
                    f"Cb{side} {bp} cm 'cpf*1p'",
                    f"Cl{side} {lp} cm 'cpf*1p'",
                ]
        yield c
    for kind in ("linearizer", "shunt", "flash"):
        for count in (7, 31):
            c = Circuit(
                kind,
                f"hd_{kind}_{count}",
                "vin out vdd vss",
                "SkyWater gate bank with a resistor ladder and summed output",
                "hd_" + kind,
            )
            widths = ("width", "mir")
            for i in range(1, count + 1):
                ref, x = f"ref{i}", f"x{i}"
                c.body.append(f"Rt{i} {ref} " + (f"ref{i-1}" if i > 1 else "vss") + " 'rk*1k'")
                if kind == "flash":
                    c.body.append(f"Ecmp{i} {x} vss vol='0.5*v(vdd)*(1-tanh(20*v(vin,{ref})/vd))'")
                    c.cell(INV, x, f"raw{i}", widths)
                    c.cell(BUF, f"raw{i}", f"z{i}", widths)
                elif kind == "linearizer":
                    c.body += [f"Ri{i} vin {x} 'rk*10k'", f"Rf{i} {x} y{i} 'rk*15k'", f"Rb{i} {x} {ref} 'rk*30k'"]
                    c.cell(INV, x, f"y{i}", widths)
                    c.cell(INV, f"y{i}", f"z{i}", widths)
                else:
                    c.cell(NAND, f"vin {ref}", f"z{i}", widths)
                c.body.append(f"Rs{i} z{i} out 'rk*10k'")
            c.body += [f"Rtop ref{count} vdd 'rk*1k'"]
            yield c
    c = Circuit("rdac", "hd_r2r_6b", "vin out vdd vss", "Six-bit R-2R network with buffered normalized code")
    for i in range(6):
        n = 2 ** (i + 1)
        c.body += [f"Ebit{i} b{i} vss vol='vd*(floor({n}*v(vin)/vd+0.001)-2*floor({n//2}*v(vin)/vd+0.001))'"]
        c.cell(BUF, f"b{i}", f"y{i}", ("width", "mir"))
        tap = "out" if i == 0 else f"tap{i}"
        c.body.append(f"Rbit{i} {tap} y{i} 'rk*2k'")
        if i < 5:
            c.body.append(f"Rseg{i} {tap} tap{i+1} 'rk*1k'")
    c.body.append("Rterm tap5 vss 'rk*2k'")
    yield c


def switched():
    c = Circuit(
        "buck", "hd_pwm", "out vdd vss", "Voltage-mode PWM with complementary delay chains and rail clamps"
    )
    c.sources.add("circuits/buck/synchronous_pwm/dut.sp")
    base = (c.repo / "circuits/buck/synchronous_pwm/dut.sp").read_text().splitlines()[2:-1]
    c.body += [line.replace(" gp ", " hp ").replace(" gn ", " ln ") for line in base[:4]]
    for pin, gate in (("hp", "gp"), ("ln", "gn")):
        c.cell(DELAY, pin, pin + "d", ("loww", "highw"))
        c.cell(BUF, pin + "d", gate, ("loww", "highw"))
    c.body += base[4:]
    yield c
    for kind in ("sampler", "mux", "samplebank", "clockbank", "converter"):
        ports = {
            "sampler": "vin track out",
            "mux": "a b sel out",
            "samplebank": "vin track out",
            "clockbank": "track bias out",
            "converter": "a b out",
        }
        c = Circuit(
            kind,
            "hd_" + kind,
            ports[kind] + " vdd vss",
            "Complementary CMOS control with "
            + {
                "sampler": "two series sampling gates",
                "mux": "T switches with grounded off-state internal nodes",
                "samplebank": "two storage nodes and a common sampling clock",
                "clockbank": "bottom-plate charge injection",
                "converter": "a two-phase flying capacitor divider",
            }[kind],
        )
        widths = ("width", "mir" if kind in RESPONSE else "width")
        if kind == "converter":
            for pin in ("a", "b"):
                c.clock(pin, pin + "d", pin + "b")
            for i, (a, b, state) in enumerate(
                [("vdd", "top", "a"), ("bot", "out", "a"), ("top", "out", "b"), ("bot", "vss", "b")]
            ):
                c.switch(f"t{i}", a, b, state + "d", state + "b")
            c.body += ["Cf top bot 'flypf*1p'", "Co out vss 'outpf*1p'"]
        else:
            pin = "sel" if kind == "mux" else "track"
            c.cell(INV, pin, "bar", widths)
            c.cell(DELAY, pin, "en", widths)
            c.cell(DELAY, "bar", "enb", widths)
            if kind == "mux":
                for side, on, off in (("a", "enb", "en"), ("b", "en", "enb")):
                    c.body += [
                        f"R{side} {side} s{side} 'rsk*1k'",
                        device(side, f"m{side} {off} vss vss", "nmos", "width"),
                    ]
                    c.switch(side + "in", "s" + side, "m" + side, on, off)
                    c.switch(side + "out", "m" + side, "out", on, off)
                c.body += ["Rl out vss 'rlk*1k'", "Co out vss 'cpf*1p'"]
            else:
                start, end = ("bias" if kind == "clockbank" else "vin"), ("mem" if kind == "sampler" else "out")
                c.body += [f"Rs {start} src " + ("'rsk*1k'" if kind == "sampler" else "1k")]
                c.switch("s", "src", "mid", "en", "enb", widths)
                c.switch("t", "mid", end, "en", "enb", widths)
                c.body += ["Rbleed mid vss 1g"]
                if kind == "sampler":
                    c.body += [
                        "Chold mem vss 'cpf*1p'",
                        "Rleak mem vss 'leakmeg*1meg'",
                        "Eread buf vss vol='v(mem,vss)'",
                        "Rout buf out 200",
                    ]
                else:
                    c.body += [
                        "Chold out vss 1p",
                        "Cmid mid " + ("enb" if kind == "clockbank" else "vss") + " 50f",
                    ]
        yield c
    c = Circuit(
        "comparator",
        "hd_latch",
        "ip im rst op om vdd vss",
        "PMOS input latch with buffered reset and two output buffers",
    )
    c.cell(DELAY, "rst", "clk")
    c.body += ["Rt vdd bias 'rtk*1k'", device(1, "tail clk bias vdd", "pmos", "width") + " M=4"]
    for side, other in (("p", "m"), ("m", "p")):
        c.body += [
            device(side + "in", f"q{side} i{other} tail vdd", "pmos", "width") + " M=2",
            device(side + "pull", f"q{side} q{other} vss vss", "nmos", "width"),
            device(side + "reset", f"q{side} clk vss vss", "nmos", "width") + " M=2",
            f"R{side} q{side} vss 'rlk*1k'",
            f"C{side} q{side} vss 'cff*1f'",
        ]
        c.cell(BUF, "q" + side, "o" + side)
    yield c
    c = Circuit("delay", "hd_tapped", "vin out vdd vss", "Two delay cells with an RC-loaded inverting tap")
    c.cell(DELAY, "vin", "lead")
    c.cell(INV, "lead", "drive")
    c.body += ["Rdelay drive tap 'rk*1k'", "Cdelay tap vss 'cff*1f'", "Cout out vss 'outff*1f'"]
    c.cell(INV, "tap", "restore")
    c.cell(DELAY, "restore", "last")
    c.cell(BUF, "last", "out")
    yield c
    c = Circuit("tuning", "hd_ring", "sel out vdd vss", "Selectable ring with fast and slow return paths")
    widths = ("width", "mir")
    c.cell(DELAY, "out", "fast", widths)
    c.cell(DELAY, "fast", "slow", widths)
    c.cell(SELECT, "fast slow sel", "out", widths)
    c.body += ["Cl slow vss 100f", "Cf fast vss 100f", "Ckick sel fast 5f"]
    yield c
    c = Circuit("adc", "hd_flash", "vin out vdd vss", "Buffered smooth three-bit thermometer ADC")
    for i in range(1, 9):
        c.body += [f"R{i} " + ("vss" if i == 1 else f"r{i-1}") + " " + ("vdd" if i == 8 else f"r{i}") + " 'rk*1k'"]
        if i < 8:
            c.body += [f"E{i} x{i} vss vol='0.5*v(vdd)*(1+tanh(slope*v(vin,r{i})/vd))'", f"C{i} t{i} vss 100f"]
            c.cell(DELAY, f"x{i}", f"t{i}")
    c.body.append("Ecode out vss vol='(v(t1)+v(t2)+v(t3)+v(t4)+v(t5)+v(t6)+v(t7))/8'")
    yield c
    c = Circuit("dac", "hd_ladder", "b2 b1 b0 out vdd vss", "R-2R converter with delayed inverting drivers")
    for i in range(3):
        c.cell(DELAY, f"b{i}", f"x{i}")
        c.cell(INV, f"x{i}", f"d{i}")
    c.body += [
        "R2 out d2 '2*rk*1k'",
        "Ra out a 'rk*1k'",
        "R1 a d1 '2*rk*1k'",
        "Rb a b 'rk*1k'",
        "R0 b d0 '2*rk*1k'",
        "Rt b vss '2*rk*1k'",
        "Cout out vss 'cpf*1p'",
    ]
    yield c


def load_library(repo, work, download=False, *, members=None):
    source = work / "data/sources/git-circuits"
    source.mkdir(parents=True, exist_ok=True)
    Circuit.repo = repo
    Circuit.library = {}
    pins = read(repo / PINS)
    for name in pins if members is None else members:
        pin = pins[name]
        path = source / name
        if not path.exists() and download:
            with urlopen(pin["url"], timeout=90) as stream:
                path.write_bytes(stream.read())
        if digest(path) != pin["sha256"]:
            raise ValueError(f"unexpected source {name}")
        if name.endswith(".spice"):
            lines = path.read_text().splitlines()
            ports = next(s for s in lines if s.startswith(".subckt")).split()[2:]
            devices = []
            for line in lines:
                if line.startswith("X"):
                    _, d, g, s, b, model, *_ = line.split()
                    mos = {"sky130_fd_pr__nfet_01v8": "nmos", "sky130_fd_pr__pfet_01v8_hvt": "pmos"}[model]
                    devices.append(((d, g, s, b), mos))
            Circuit.library[path.stem] = ports, devices
    return source


def generate(repo, work, download=False, check=False):
    source = load_library(repo, work, download)
    Circuit.gym = read(repo / "configs/spaces/benchmarks.json")["circuits"]
    config = dict(seed=20261229, train=8, validation=2, test=2, minimum=21, circuits={})
    # The 34 Git adaptations cover the categories available before the two
    # hierarchical campaigns. Check collisions against every later addition too.
    previous = {
        name: g
        for phase in ("phase1", "phase5")
        for name, g in read(work / "data/releases" / phase / "graphs.json").items()
        if not name.startswith("git_")
    }
    seen = {connectivity(g) for g in previous.values()}

    def save(path, body):
        if check:
            if path.read_text() != body:
                raise ValueError(f"changed adaptation {path}")
        else:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(body)

    for c in (*references(source), *amplifiers(), *continuous(), *switched()):
        dut = c.text()
        g = graph_for_git(c.kind, c.name, dut, c.cluster)
        count = transistor_count(g)
        signature = connectivity(g)
        if signature in seen or count < config["minimum"] or not c.sources:
            raise ValueError(f"duplicate, undersized or unpinned circuit {c.name}")
        seen.add(signature)
        save(repo / f"circuits/{c.kind}/{c.name}/dut.sp", dut)
        config["circuits"][c.name] = dict(
            category=c.kind,
            source="git",
            members=sorted(c.sources),
            cluster=c.cluster,
            transistors=count,
            scale=tier(count),
            startup=c.kind == "tuning",
        )
    original = {g["class"] for t, g in previous.items() if not t.startswith(("sys_", "bank_", "blk_"))}
    if original != {s["category"] for s in config["circuits"].values()}:
        raise ValueError("incomplete category roster")
    save(repo / SPACE, json.dumps(config, indent=2) + "\n")
    return config
