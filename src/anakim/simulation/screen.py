"""Engineering-only sizing sweeps. No rows from these runs enter either transfer study."""

from functools import lru_cache
from itertools import product
import random
import re
from pathlib import Path
from tempfile import TemporaryDirectory

import pandas as pd

from anakim.dataset.files import read
from anakim.dataset.ota import key
from anakim.dataset.operation import operating
from anakim.design import interfaces
from anakim.design.systems import configuration
from anakim.performance import arrays, benchmarks, radio
from anakim.performance.interfaces import metrics
from anakim.performance.ota import ota_metrics
from anakim.pdk.catalog import digest, inventory, model_lines
from anakim.simulation.benchmarks import bind_bench, inputs, GIT_SPACE, PAIRED
from anakim.simulation.git_circuits import primary
from anakim.simulation.performance import RAW, analysis_for, clean, header, optional, raised_gmin, replay
from anakim.simulation.qualification import write_json
from anakim.simulation.sweep import render_sweep, simulate

TEMPS = (-40, 25, 125)
MODES = ("ports", "gaps", "refine", "stability", "order", "isolate", "filter")


def selection(folder, mode):
    """Keep a diagnostic example when all settings fail. Qualification still needs three points."""
    if mode == "baseline":
        data = pd.read_csv(folder / "baseline.csv")
        return data[data.working].copy()
    if mode not in MODES:
        raise ValueError("unknown screen")
    data = pd.read_csv(folder / f"{mode}.csv.gz")
    pair = ["topology", "pdk"]
    return data.sort_values(["working", "original_working", "stable", "row"],
                            ascending=[False, False, False, True]).drop_duplicates(pair).sort_values(pair)


@lru_cache(maxsize=None)
def config(repo, space):
    return read(repo / space)


@lru_cache(maxsize=None)
def classes(repo):
    return configuration(repo, True, True)["classes"]


def grids(repo, kind, kit, params):
    """Return the original legal discrete choices and bias interval."""
    root = repo / "configs/spaces"
    widths = config(root, f"ota_5t/{kit}.json")
    transient = config(root, "transient.json")
    spec = transient["classes"].get(kind) or classes(repo).get(kind, {})
    levels = dict(spec.get("grid", {}))
    levels.setdefault("rk", config(root, "scale.json")["rk_kohm"])
    bias = config(root, "icsprout55.json")["bias_vdd"] if kit == "icsprout55" else transient["bias_vdd"][kit]
    grid = {}
    for p in params:
        if p == "vb":
            continue
        if p in ("minp", "mmir", "mtail"):
            grid[p] = [1]
            continue
        if p in ("inp", "mir", "tail", "sink", "drive", "width", "branch", "biasw", "highw", "loww"):
            grid[p] = widths["pilot_sizes"]
        else:
            grid[p] = levels[p]
    return grid, bias


def check_sizes(repo, kind, kit, fields, rows):
    """Reject off-grid, partially specified or repeated trial settings before simulation."""
    grid, bias = grids(repo, kind, kit, fields)
    seen = set()
    for values in rows:
        if (values.keys() != set(fields) or any(values[p] not in levels for p, levels in grid.items())
                or "vb" in fields and not bias[0] <= values["vb"] <= bias[1]):
            raise ValueError(f"invalid {kind} sizing on {kit}")
        seen.add(tuple(values[p] for p in fields))
    if len(seen) != len(rows) or not rows:
        raise ValueError("empty or duplicate sizing trial")


def draw(repo, kind, top, kit, params, count, seed):
    """Sample legal combinations, with edge biases and the two extremes of device sizing."""
    grid, bias = grids(repo, kind, kit, params)
    rng = random.Random(key([top, kit, seed]))
    result = []
    seen = set()
    if count >= 64 and set(grid) == {"width", "mir"}:
        options = list(product(*grid.values()))
        rng.shuffle(options)
    else:
        options = []
    for i in range(20 * count):
        if len(result) == count:
            break
        if i < len(options):
            values = dict(zip(grid, options[i]))
        elif i < 2:
            values = {p: levels[-1 if i == 0 or p != "mir" else 0] for p, levels in grid.items()}
        else:
            values = {p: rng.choice(levels) for p, levels in grid.items()}
        if "vb" in params:
            values["vb"] = bias[i % 2] if i % 4 < 2 else round(rng.uniform(*bias), 6)
        ident = tuple(values.items())
        if ident not in seen:
            seen.add(ident)
            result.append(values)
    if len(result) != count:
        raise ValueError(f"cannot draw {count} distinct designs for {top}")
    return result


class Fixtures:
    def __init__(self, repo, *, sky_run=None):
        self.repo = repo
        models, roots = inventory(repo, read(repo / "configs/pilot.json"), spice_only=True, additional=("icsprout55",))
        releases = [repo / "data/releases" / phase for phase in ("phase1", "phase5")]
        self.graphs = {t: g for path in releases for t, g in read(path / "graphs.json").items()}
        self.imports = {t: s["space"] for path in releases
                        for t, s in read(path / "manifest.json")["benchmarks"]["topologies"].items()}
        self.models = read(releases[0] / "models.json")
        self.headers = {}
        for point in read(releases[0] / "conditions.json").values():
            kit, temp = point["pdk"], point["temperature_c"]
            if (kit == "sky130" and not sky_run) or (kit, temp) in self.headers:
                continue
            model = models[kit]
            if model["status"] != "ready" or any(model[k] != self.models[kit][k] for k in
                    ("revision", "geometry", "size_unit", "length_nm", "models")):
                raise ValueError(f"unqualified process {kit}")
            corner, vdd = point["corner"], point["vdd_v"]
            if kit == "sky130":
                stage = repo / "data/sources" / sky_run / f"sky130-{corner}-{temp}"
                with TemporaryDirectory() as tmp:
                    path = Path(tmp) / "cards" if stage.exists() else stage
                    cards = model_lines(kit, model, roots[kit], corner, path)
                    if any(digest(p) != digest(stage / p.name) for p in path.iterdir()):
                        raise ValueError("changed SKY130 card")
                    cards = cards.replace(str(path), str(stage))
            else:
                cards = model_lines(kit, model, roots[kit], corner, None)
            self.headers[kit, temp] = header(kit, corner, temp, vdd, cards), corner, vdd

    @lru_cache(maxsize=None)
    def deck(self, top, kit, test=None):
        graph = self.graphs[top]
        kind = graph["class"]
        test = test or primary(kind)
        file = (self.repo / "circuits" / kind / "shared/tb_port.sp"
                if test == kind + "_port" else inputs(self.repo, kind)[test])
        dut = (self.repo / "circuits" / kind / top / "dut.sp").read_text()
        if graph["topology_id"] != key(dut):
            raise ValueError(f"changed DUT {top}")
        source = self.imports.get(top)
        spec = config(self.repo, source)["circuits"][top] if source else {"category": kind}
        if not source and kind in (*benchmarks.RESPONSE, "rfstage"):
            spec = dict(config(self.repo, "configs/spaces/reliability.json")["circuits"][top],
                        ports={p: "supply_pos" if p == "vdd" else "" for p in graph["ports"]})
            if kind == "rfstage":
                source = interfaces.SPACE
        params = file.read_text().split(".DATA candidates rid ")[1].splitlines()[0].split()
        loaded = top in config(self.repo, PAIRED)["loaded_fixtures"].get(kit, [])
        if kit == "icsprout55":
            loaded = top in config(self.repo, "configs/spaces/icsprout55.json")["loaded_fixtures"]
        deck = bind_bench(file, test, params, top, spec, source, dut, graph, self.models[kit],
                          loaded=loaded, git=source == GIT_SPACE)
        if kind in ("opamp", "ldo") and test == primary(kind):
            deck = deck.replace(".tran ", ".option runlvl=6 delmax=0.5n\n.tran ")
        if "$connections" in deck or "$top" in deck:
            raise ValueError(f"unresolved fixture {top}")
        return deck, params, analysis_for(test)


class SolveError(ValueError):
    """A simulation needs an isolated retry. Input and replay errors remain fatal."""


def measure(path, deck, rows, temp, analysis, top, kit, *, verify=False, timeout=None):
    """Preserve each attempt. Recheck the input map, log, raw measurements and row order."""
    deck = render_sweep(deck, rows)
    fields = re.findall(rf"(?im)^\.measure {analysis} (\w+)", deck)
    if fields[0] != "row_id":
        raise ValueError("missing measurement ID")
    ids = {i: dict(design_id=key([top, kit, row]), condition_id=key([top, kit, temp])) for i, row in rows.items()}
    for index in range(3):
        directory = path if not index else path.with_name(f"{path.name}-retry{index}")
        record = directory / "attempt.json"
        if not record.exists() and not verify:
            attempt = simulate(directory, "hspice", deck, rows, fields[1:], temp, analysis, ids, optional(deck),
                               timeout=timeout)
            write_json(record, attempt)
        attempt = read(record)
        listing = directory / "result.lis"
        log = listing.read_text(errors="replace") if listing.exists() else ""
        if attempt["status"] == "completed" or "Unable to checkout" not in log:
            break
    if attempt["status"] != "completed" or "job concluded" not in log or "**error**" in log or raised_gmin(directory):
        raise SolveError(f"failed solve or raised conductance at {directory}")
    raw = replay(directory, deck, rows, fields[1:], temp, analysis, ids, optional(deck), attempt=attempt)
    evidence = dict(batch=directory.name, log=digest(listing), raw=digest(directory / RAW[analysis]),
                    deck=attempt["deck_sha256"], seconds=attempt["elapsed_s"], warnings=len(attempt["warnings"]))
    return raw, clean(directory, rows), evidence


def evaluate(kind, raw, vd):
    """Reapply the release's original and basic checks on the primary bench only."""
    if kind in arrays.SPAN:
        frame = arrays.transfer(kind, raw, vd)
    elif kind in radio.AMPLIFIERS:
        frame = pd.DataFrame(index=raw.index)
        frame["functionality"] = radio.functioning(kind, raw, vd).map({True: "functional", False: "nonfunctional"})
    elif kind in benchmarks.METRICS:
        if kind in radio.OSCILLATORS:
            for name in radio.CYCLES.split():
                if name not in raw:
                    raw[name] = float("nan")
        frame = benchmarks.response(kind, raw, vd)
    else:
        def convert(row):
            return ota_metrics(row, vd) if kind == "ota" else metrics(kind, row, vd)
        frame = pd.DataFrame([convert(r) for r in raw.to_dict("records")], index=raw.index)
        if kind in ("ldo", "opamp", "bandgap"):
            frame["late_span_v"] = frame.high_v - frame.low_v
        if kind == "converter":
            frame["settling_shift_v"] = frame.early_v - frame.avg_v
    frame["vdd_v"] = vd
    frame["working"] = operating(kind, frame)
    frame["original_working"] = frame.functionality.eq("functional")
    return frame
