"""Run complementary DC, transient and AC benches on the original designs and PVTs."""

from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import csv
import math
import re

import pandas as pd

from anakim.dataset.phases import PHASES, Dataset
from anakim.dataset.release import read
from anakim.design.expansion import circuit
from anakim.design.systems import configuration, system
from anakim.design.transient import render_dut
from anakim.performance import radio
from anakim.performance.arrays import SPAN
from anakim.performance.benchmarks import RESPONSE, response
from anakim.pdk.catalog import digest, inventory, model_lines
from anakim.simulation.qualification import write_json
from anakim.simulation.sweep import measurements, render_sweep, simulate, variants

KINDS = ("ota", "opamp", "bandgap", "ldo", "filter", "differential", "delay")
DC = ("ota", "opamp", "bandgap", "ldo", "sensor", "differential", "filter", "adc", "dac", "sampler", "mux")
ADDITIONAL = ("ota_pulse", "sensor", "sampler", "mux", *(k + "_dc" for k in DC))
TESTS = (*KINDS, *ADDITIONAL)
# The remaining benches live in tb_<name>.sp for the test <category>_<name>.
ANALYSES = {
    "ac": ("ota_open", "opamp_open", "bandgap_noise", "ldo_loop", "ldo_noise", "sensor_band",
           "differential_noise", "filter_shape", "sampler_band", "mux_band"),
    "dc": ("ota_static", "opamp_range", "bandgap_temp", "bandgap_supply", "ldo_supply", "sensor_line",
           "differential_range", "mux_switch", "delay_leak"),
    "tran": ("opamp_step", "bandgap_start", "ldo_load", "buck_load", "sensor_settle", "differential_tone",
             "filter_step", "adc_ramp", "adc_tone", "dac_tone", "converter_load", "sampler_tone", "mux_tone",
             "comparator_edges", "delay_edges"),
}
FULL_TESTS = tuple(sorted(t for tests in ANALYSES.values() for t in tests))
NOMINAL = ("bandgap_temp",)  # These benches sweep temperature themselves.
RAW = {"ac": "result.ma0", "tran": "result.mt0", "dc": "result.ms0"}
CROSSINGS = ("bw_hz", "unity_hz", "tplh_s", "tphl_s")
KEYS = ["topology", "pdk", "corner", "temperature_c", "vdd_v"]


def category(test):
    return test.split("_")[0]


def analysis_for(test):
    if test.endswith("_rfac"):
        return "ac"
    if test.endswith("_functional"):
        return "tran"
    for analysis, tests in ANALYSES.items():
        if test in tests:
            return analysis
    if test.endswith("_dc"):
        return "dc"
    return "tran" if test in ("delay", "ota_pulse") else "ac"


# Benches behind the dataset's re-measured columns. The transients tb_pulse and tb_timing keep their stored values.
SOURCED = (*FULL_TESTS, *(t for t in TESTS if analysis_for(t) != "tran"))


def bench(repo, test):
    if test in FULL_TESTS or test.endswith("_rfac"):
        kind, name = test.split("_", 1)
        return repo / "circuits" / kind / "shared" / f"tb_{name}.sp"
    suffix = {"delay": "timing", "ota_pulse": "pulse"}.get(test, analysis_for(test))
    return repo / "circuits" / category(test) / "shared" / f"tb_{suffix}.sp"


def groups(dataset, repo, kind, pdks):
    params = bench(repo, kind).read_text().split(".DATA candidates rid ")[1].splitlines()[0].split()
    fields = KEYS + params + ["design_id", "condition_id", "split"]
    frame = dataset.table(category(kind), fields)
    # The historical 4,096-design protocol has separate decks and correction registers.
    imports = dataset.manifest.get("benchmarks", {}).get("topologies", {})
    frame = frame[~frame.topology.isin(imports)]
    for key, rows in frame[frame.pdk.isin(pdks)].groupby(KEYS):
        rows = rows.sort_values("design_id")
        if len(rows) != 4096 or not rows.design_id.is_unique or rows[fields].isna().any().any():
            raise ValueError(f"invalid source group {key}")
        yield key, params, rows


def template(repo, test, key, model, header):
    kind = category(test)
    top = key[0]
    if kind in ("ota", "opamp", "bandgap", "ldo", "buck"):
        graph, dut, _ = circuit(repo, kind, top, read(repo / "configs/spaces/transient.json"))
    else:
        graph, dut, _ = system(repo, kind, configuration(repo, True, True), top)
    if test == "ldo_loop":
        dut = break_loop(dut)
    return header + render_dut(dut, graph, model) + bench(repo, test).read_text().replace("$top", top)


def break_loop(dut):
    """Probe the passive divider input or the active network's feedback gate."""
    if "\n.subckt ag_active " in dut:
        gate = r"^(\$\{prefix\}\d+ \w+) fb (\w+ \w+ \$\{nmos\} \$\{inp\})$"
        dut, count = re.subn(gate, r"\1 sense \2", dut, flags=re.MULTILINE)
        if count != 1:
            raise ValueError("unexpected active feedback network")
        return dut.replace("\n.ends", "\nVloop fb sense 0\n.ends")
    dut, count = re.subn(r"^(Rtop|Clead) out fb ", r"\1 sense fb ", dut, flags=re.MULTILINE)
    if count != 1 + ("Clead" in dut) or " sense" in dut.split("\n", 2)[1]:
        raise ValueError("unexpected regulator feedback network")
    return dut.replace("\n.ends", "\nVloop out sense 0\n.ends")


def finer(deck):
    """Halve any explicit step limit and select the tightest HSPICE error control."""
    deck = re.sub(r"delmax=([\d.]+)", lambda m: f"delmax={float(m[1]) / 2:g}", re.sub(r"runlvl=5", "runlvl=6", deck))
    return deck


def balanced(deck):
    """Check current balance at every node and iterate until voltages settle to 0.1 nV.

    A deck that already does so gets a 0.1 V limit on each Newton step, which changes the path and not the solution."""
    option = "dv=0.1" if "kcltest=1" in deck else "kcltest=1 itl1=5000 absvdc=1e-10 relvdc=1e-9"
    return deck.replace(".ENDDATA\n", f".ENDDATA\n.option {option}\n", 1)


def raised_gmin(path):
    """HSPICE keeps a conductance it raised for one hard row in every later row of the sweep.

    Sweep reversal cannot expose rows between two hard ones, so the log decides."""
    return b"it did converge to a gmindc" in (path / "result.lis").read_bytes()


def clean(path, order):
    """Rows certainly solved before HSPICE rebuilt its matrix with another pivot order.

    Round-off after a rebuild moves weakly biased AC rows by up to 1% and depends on the rows before them. The log names
    the row before or after the message, so exclude both. DC benches iterate until the voltages settle to 0.1 nV, so
    the pivot order cannot move them."""
    order, log = list(order), (path / "result.lis").read_bytes()
    rebuild = re.search(rb"rebuilding matrix with(?:out)? pivot option", log)
    if rebuild is None or len(order) == 1 or (path / RAW["dc"]).exists():
        return set(order)
    marks = re.findall(rb"data name = candidates\s*, index =\s*(\d+)", log[:rebuild.start()])
    return set(order[:int(marks[-1]) - 1] if marks else ())


def optional(deck):
    """Threshold crossings can be absent. Every other measurement must return a number."""
    return tuple(re.findall(r"^\.measure \w+ (\w+) (?:find .+ )?(?:when|trig) ", deck, re.MULTILINE))


def windowed_slew(path, results):
    """Keep follower slew measurements only when both crossings belong to the same input step.

    The .mt0 file gives a difference. A short interval can still end after the input reverses.
    Check its absolute endpoints in HSPICE's listing against the raw row and elapsed time.
    """
    return slew_endpoints((path / "result.lis").read_text(errors="replace"), results, path)


def slew_endpoints(log, results, path):
    """Apply the same timing windows to a full listing or a single .ALTER section."""
    scales = dict(k=1e3, m=1e-3, u=1e-6, n=1e-9, p=1e-12, f=1e-15, a=1e-18)

    def number(s):
        return float(s[:-1]) * scales[s[-1]] if s[-1] in scales else float(s)

    records = re.split(r"(?m)^ +row_id= +(\S+)", log)[1:]
    checked = {}
    for rid, body in zip(records[::2], records[1::2], strict=True):
        i = round(number(rid))
        if i not in results or i in checked or not math.isclose(number(rid), i):
            raise ValueError(f"wrong listing row {rid} at {path}")
        row = checked[i] = results[i].copy()
        for signal, start, end in (("rise_s", 15e-6, 20e-6), ("fall_s", 20e-6, 25e-6)):
            if signal not in row:
                continue
            match = re.search(rf"(?m)^ +{signal}= *(\S+) +targ= +(\S+) +trig= +(\S+)", body)
            if not match:
                raise ValueError(f"missing {signal} endpoints at {path} row {i}")
            elapsed, target, trigger = map(number, match.groups())
            # INGOLD=2 prints 10 fractional digits. At 15–25 us each endpoint is
            # rounded to 1 fs. Check the duration against their joint rounding interval.
            rounding = sum(0.5 * 10 ** (int(m[1]) - 10) for token in match.groups()
                           if (m := re.fullmatch(r"-?\d\.\d{10}e([+-]\d+)", token)))
            if (not math.isclose(elapsed, row[signal], rel_tol=1e-8, abs_tol=1e-16)
                    or not math.isclose(target - trigger, elapsed, abs_tol=max(2e-16, rounding))):
                raise ValueError(f"inconsistent {signal} endpoints at {path} row {i}")
            if not start <= trigger < target <= end:
                del row[signal]
    if checked.keys() != results.keys():
        raise ValueError(f"missing listing rows at {path}")
    return checked


def floor(name, kind=None):
    """Absolute replay tolerance in the unit of a raw measurement."""
    if name == "half_power":
        return 1e-3
    if name.startswith("cycles_") and name.endswith("_s"):
        return 1e-15
    if kind and kind.endswith("_functional"):
        return 1e-11 if name.startswith(("i_", "p_")) else 1e-6
    if kind in ("adc_tone", "dac_tone") and re.fullmatch(r"s\d+", name):
        return 1e-4  # about 0.1% of a 3-bit step, for samples whose ideal value is zero
    if name.startswith("noise"):
        return 1e-12
    if name == "power":
        return 1e-16
    if name.startswith("i_"):
        return 1e-12
    if name == "start_deg":  # only tells a start near 180 degrees from one near -180
        return 1.
    if name.endswith(("_s", "_at", "_lo", "_hi")) or name in ("below", "above") or re.fullmatch(r"t\d", name):
        return 1e-15
    return 1e-6


def disputed(a, b, floors=None):
    """Names of the readings that differ between two sweeps. A band is one reading with two edges."""
    names = {k for k in a.keys() | b.keys() if k not in a or k not in b or not math.isclose(
        a[k], b[k], rel_tol=1e-3, abs_tol=floors[k] if floors else 1e-15 if k.endswith("_s") else 1e-6)}
    for band in (("below", "above"), ("start_lo", "start_hi"), ("step_lo", "step_hi")):
        if names & set(band):
            names |= set(band)
    return names


def agrees(a, b, floors=None):
    return not disputed(a, b, floors)


def check_response_labels(test, vd, first, second):
    """Even a numerically small difference must not move a design across a functional threshold."""
    kind = category(test)
    if test.endswith("_functional") and kind in {*DC, "buck", "delay", "converter", "comparator"}:
        from anakim.performance.interfaces import metrics
        for i, other in second.items():
            if other is not None and metrics(kind, first[i], vd)["functionality"] != metrics(kind, other, vd)["functionality"]:
                raise ValueError(f"order-dependent {kind} functionality in row {i}")
        return
    if test == "ota_dc":
        from anakim.performance.ota import ota_metrics
        for i, other in second.items():
            if other is not None and ota_metrics(first[i], vd)["functionality"] != ota_metrics(other, vd)["functionality"]:
                raise ValueError(f"order-dependent OTA functionality in row {i}")
        return
    if kind not in RESPONSE and (kind not in radio.METRICS or not test.endswith("_functional")):
        return
    changed = [i for i, r in second.items() if r is not None and first[i] != r]
    if changed:
        pairs = pd.DataFrame([s[i] for i in changed for s in (first, second)])
        if kind in radio.METRICS:
            for name in radio.CYCLES.split():
                if name not in pairs:
                    pairs[name] = float("nan")
            status = radio.functioning(kind, pairs, vd)
        else:
            status = response(kind, pairs, vd).functionality
        labels = status.to_numpy().reshape(-1, 2)
        if (labels[:, 0] != labels[:, 1]).any():
            raise ValueError(f"order-dependent {kind} functionality in rows {changed}")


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


def verify_inputs(path, deck, batch, analysis, ids, attempt):
    if (attempt["analysis"] != analysis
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


def replay(path, deck, batch, fields, temp, analysis, ids, absent=CROSSINGS, *, attempt=None):
    """Validate the full ordered mapping, rendered inputs and raw output of a saved attempt."""
    if attempt is None:
        attempt = read(path / "attempt.json")
    if attempt["status"] != "completed":
        raise ValueError(f"uncompleted sweep at {path}")
    verify_inputs(path, deck, batch, analysis, ids, attempt)
    raw = (path / RAW[analysis]).read_text()
    results = measurements(raw, batch, fields, temp, absent)
    if (results != {int(k): v for k, v in attempt["results"].items()}
            or f"VERSION='{attempt['version']}'" not in raw.splitlines()[0]):
        raise ValueError(f"changed results at {path}")
    return results


def isolate(tag, rows, run, used):
    """Measure rows in short sweeps that start again after every matrix rebuild. Rows next to a rebuild run alone."""
    found, left, count = {}, list(rows), 0

    def sweep(order):
        nonlocal count
        count += 1
        name = f"{tag}-{count}"
        result = run(name, {i: rows[i] for i in order})
        return {i: result[i] for i in clean(used[name], order)}

    while left:
        part = left[:64]
        found.update(sweep(part))
        for i in [i for i in part if i not in found][:2]:
            found.update(sweep([i]))
        left = [i for i in left if i not in found]
    return found


def settle(bad, inputs, deck, run, floors):
    """Re-measure rows whose paired sweeps disagree, with their neighbours, on a finer deck in both orders."""
    precise = finer(deck)
    if precise == deck and "kcltest" not in deck:
        precise = balanced(deck)
    if precise == deck:
        return None
    near = {i: row for i, row in inputs.items() if any(abs(i - b) <= 1 for b in bad)}
    return run("finer-batch", near, precise), run("finer-reverse", dict(reversed(near.items())), precise)


def resolve(inputs, deck, run, used, prefix, floors):
    """Return one reading per row, a confirming reading where one exists, and both original sweeps.

    A reading counts only if it precedes any matrix rebuild in its sweep. Readings that depend on sweep order at the
    finest setting are not properties of the design and stay blank."""
    backward = dict(reversed(inputs.items()))
    sweeps = [run(f"{prefix}{tag}", rows, deck) for tag, rows in (("batch", inputs), ("reverse", backward))]
    if any(s is None for s in sweeps):
        return None
    if any(raised_gmin(used[f"{prefix}{tag}"]) for tag in ("batch", "reverse")):
        return None
    valid = [clean(used[f"{prefix}{tag}"], rows) for tag, rows in (("batch", inputs), ("reverse", backward))]
    pairs = {i: [s[i] if i in v else None for s, v in zip(sweeps, valid)] for i in inputs}
    left = {i: inputs[i] for i in inputs if pairs[i] == [None, None]}
    if left:
        again = [isolate(tag, rows, lambda name, batch: run(name, batch, deck), used)
                 for tag, rows in (("isolated", left), ("isolated-reverse", dict(reversed(left.items()))))]
        pairs.update({i: [r[i] for r in again] for i in left})
    bad = [i for i, (a, b) in pairs.items() if a is not None and b is not None and not agrees(a, b, floors)]
    if bad:
        finest = settle(bad, inputs, deck, run, floors)
        if finest:
            pairs.update({i: [r[i] for r in finest] for i in bad})
    if any(raised_gmin(path) for tag, path in used.items() if tag.startswith(("isolated", "finer"))):
        raise ValueError(f"raised GMINDC while repeating rows of {used[f'{prefix}batch'].name}")
    blank = {i: names for i in bad if (names := disputed(*pairs[i], floors))}
    if len(blank) > len(inputs) / 10:
        raise ValueError(f"unresolved order dependence in {len(blank)} of {len(inputs)} rows of "
                         f"{used[f'{prefix}batch'].name}")
    final = {i: a if a is not None else b for i, (a, b) in pairs.items()}
    for i, names in blank.items():
        final[i] = {k: v for k, v in final[i].items() if k not in names}
    return final, {i: b if a is not None else None for i, (a, b) in pairs.items()}, sweeps, bad, blank


def swing_only(deck):
    """Remove the follower when its operating point fails. Preserve the open-loop inputs."""
    if deck.count("Xfollow ") != 1 or not ("Xfree ip im free" in deck or
                                            ("Xneg lo hi neg" in deck and "Xpos hi lo pos" in deck)):
        raise ValueError("unexpected range fixture")
    deck = re.sub(r"^(?:Ein vin |Xfollow |\.measure dc s\d+ ).*\n", "", deck, flags=re.M)
    return deck.replace(".dc Vs 0 1 0.05 ", ".dc Vs 0 1 1 ")


def ramp_limits(deck):
    """Trace both open-loop limits from zero supply to the specified PVT, using two unloaded copies."""
    top = re.search(r"^Xfree ip im free bias vdd 0 (\w+)$", deck, re.M)[1]
    head = deck[:deck.index("Vsup vdd 0 'vd'")]
    table = deck[deck.index(".DATA candidates"):deck.index(".option kcltest")]
    return head + f"""Es vdd 0 s 0 'vd'
Eb bias 0 vdd 0 'vb'
Vs s 0 0
Ecm cm 0 vdd 0 0.65
Ep ip cm vol='0.1*v(vdd)*0.5'
Em im cm vol='-0.1*v(vdd)*0.5'
Xpos ip im pos bias vdd 0 {top}
Xneg im ip neg bias vdd 0 {top}
{table}.option kcltest=1 itl1=1000 itl2=150 absvdc=1e-10 relvdc=1e-9 dv=0.05
.dc Vs 0 1 0.01 SWEEP DATA=candidates
.measure dc row_id param='rid'
.measure dc v_neg find v(neg) at=1
.measure dc v_pos find v(pos) at=1
.end
"""


def collect(folder, kind, key, params, rows, deck, start, pilot, reuse=(), *, evidence=None, corrections=None,
            timeout=None, recover_swing=False):
    top, pdk, corner, temp, vd = key
    label = f"{top}-{pdk}-{corner}-{temp}"
    if len(rows) < 4096:
        label += f"-{start}"
    analysis = analysis_for(kind)
    if kind.endswith("_functional"):
        label += "-functional"
    elif kind.endswith("_rfac"):
        label += "-rfac"
    elif kind.endswith("_port"):
        label += "-port"
    elif kind in ADDITIONAL:
        label += f"-{analysis}"
    elif kind in FULL_TESTS:
        label += f"-{kind.split('_', 1)[1]}"
    fields = re.findall(rf"^\.measure {analysis} (\w+)", deck, re.M)[1:]
    requested = fields
    absent = optional(deck)
    explicit = kind.endswith(("_functional", "_rfac")) or kind in (*FULL_TESTS, "ota_dc") or category(kind) in SPAN
    floors = {f: floor(f, kind) for f in fields} if explicit else None
    if kind in NOMINAL:
        temp = None  # HSPICE reports no fixed temperature when the bench sweeps it.
    if pilot:
        rows = rows[rows.split == "train"].iloc[:3]
    inputs = dict(enumerate(rows[params].to_dict("records"), 1))
    ids = dict(enumerate(rows[["design_id", "condition_id"]].to_dict("records"), 1))

    used, name = {}, label
    single_range = recover_swing and kind == "opamp_range" and len(inputs) == 1 and not pilot

    def rejected_dc(path, tag, attempt):
        # A failed singleton can lack an .ms0 file. Only the explicit DC convergence failure
        # authorizes a separate swing measurement. Never infer this from a timeout.
        if (not single_range or tag not in ("batch", "reverse", "swing-batch", "swing-reverse")
                or attempt["status"] != "failed"):
            return None
        listing = path / "result.lis"
        if not listing.is_file():
            return None
        log = listing.read_text(errors="replace")
        if "**error** no convergence in dc sweep curves" in log and "job aborted" in log:
            return re.search(r"HSPICE -- (\S+ \S+) ", log)[1]

    def run(tag, batch, source=deck):
        path = folder / f"{label}-{tag}"
        rendered = render_sweep(source, batch)
        for old in reuse:
            prior = folder.parent / old / path.name
            saved = prior / "attempt.json"
            if not saved.is_file():
                continue
            attempt = read(saved)
            version = rejected_dc(prior, tag, attempt)
            if version and (prior / "deck.sp").read_text() == staged_deck(rendered, prior):
                verify_inputs(prior, rendered, batch, analysis, ids, attempt)
                used[tag] = prior
                if evidence is not None:
                    evidence.append(dict(kind=kind, run_id=old, batch_id=prior.name, rows=1, version=version,
                                         deck_sha256=attempt["deck_sha256"], mapping_sha256=digest(prior / "rows.csv"),
                                         raw_sha256=digest(prior / "result.lis"), status="rejected"))
                return None
            if (attempt["status"] == "completed"
                    and (prior / "deck.sp").read_text() == staged_deck(rendered, prior)):
                used[tag] = prior
                results = replay(prior, rendered, batch, fields, temp, analysis, ids, absent, attempt=attempt)
                if evidence is not None:
                    raw = prior / RAW[analysis]
                    evidence.append(dict(kind=kind, run_id=old, batch_id=prior.name, rows=len(batch),
                                         version=attempt["version"], deck_sha256=attempt["deck_sha256"],
                                         mapping_sha256=digest(prior / "rows.csv"), raw_sha256=digest(raw)))
                    if kind == "opamp_step":
                        evidence[-1]["listing_sha256"] = digest(prior / "result.lis")
                return windowed_slew(prior, results) if kind == "opamp_step" else results
        if evidence is not None:
            raise ValueError(f"no completed attempt for {path.name}")
        used[tag] = path
        attempt = simulate(path, "hspice", rendered, batch, fields, temp,
                           analysis, ids, absent, timeout=timeout)
        write_json(path / "attempt.json", attempt)
        if rejected_dc(path, tag, attempt):
            return None
        if attempt["status"] != "completed":
            raise RuntimeError(f"{path}: {attempt.get('error')}")
        return windowed_slew(path, attempt["results"]) if kind == "opamp_step" else attempt["results"]

    if pilot:
        expected = {}
        for tag, subset in variants(inputs).items():
            result = run(tag, subset)
            if raised_gmin(used[tag]):
                raise ValueError(f"raised GMINDC during qualification in {used[tag].name}")
            if len(subset) == 1:
                expected.update(result)
            elif any(not agrees(expected[i], result[i], floors) for i in subset):
                raise ValueError(f"order dependence in {label}-{tag}")
            else:
                check_response_labels(kind, vd, expected, result)
    else:
        outcome = resolve(inputs, deck, run, used, "", floors)
        if outcome is None:
            for record in evidence or ():
                if record["batch_id"] in (f"{label}-batch", f"{label}-reverse") and record["kind"] == kind:
                    record["status"] = "rejected"
            if single_range:
                # Reject the entire affected sweep. The open-loop limits have an independent
                # stimulus and can be measured without the follower that failed to converge.
                deck = swing_only(deck)
                fields = ["v_neg", "v_pos"]
                prefix = "swing"
            else:
                deck, prefix = balanced(deck), "balanced"
            name = f"{label}-{prefix}"
            outcome = resolve(inputs, deck, run, used, prefix + "-", floors)
            if outcome is None and prefix == "swing" and "Xfree ip im free" in deck:
                for record in evidence or ():
                    if record["batch_id"] in (name + "-batch", name + "-reverse"):
                        record["status"] = "rejected"
                deck, prefix, name = ramp_limits(deck), "ramp", label + "-ramp"
                outcome = resolve(inputs, deck, run, used, "ramp-", floors)
            if outcome is None:
                raise ValueError(f"operating point needs a raised GMINDC in {label}")
            result = "measured swing only" if single_range else "measured with checked current balance"
            print(label, result, flush=True)
        final, confirming, sweeps, bad, blank = outcome
        check_response_labels(kind, vd, final, confirming)
        if evidence is not None:
            for i in inputs:
                first, second = (s[i] for s in sweeps)
                for signal in sorted(disputed(first, second, floors) | disputed(first, final[i], floors)):
                    reads = [r.get(signal) for r in (first, second, confirming[i] or {}, final[i])]
                    if len({reads[0], reads[1], reads[3]}) > 1:
                        corrections.append(dict(ids[i], topology=top, batch=name, row_id=i, signal=signal, reads=reads))
            return pd.DataFrame([final[i] for i in inputs], columns=requested, index=rows.index, dtype=float)
        if bad:
            print(label, "settled rows", bad, "blank", sorted(blank), flush=True)
    print(label, "passed", flush=True)


def header(name, corner, temp, vd, cards):
    return (f"* Anakim {name}-{corner}\n.temp {temp}\n.param vd={vd}\n"
            f".option icsweep=0 measdgt=10 measfail=1\n{cards}\n")


def execute(repo: Path, root: Path, version: str, pdks: list[str], kinds: list[str],
            jobs: int, pilot: bool, batch_size: int, reuse=(), designs=None, refine=False):
    catalog, roots = inventory(repo, read(repo / "configs/pilot.json"), spice_only=True)
    if not pdks or any(catalog[p]["status"] != "ready" for p in pdks):
        raise ValueError("all requested models must match their pins")
    folder = root / "runs/hspice" / version
    folder.mkdir(parents=True)
    sources = root / "data/sources" / version
    datasets = [Dataset(phase, root / "data/releases") for phase in PHASES]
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
                if kind in NOMINAL and temp != 25:
                    continue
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
                if refine:
                    deck = finer(deck)
                if designs:
                    rows = rows[rows.split == "train"].iloc[:designs]
                size = 4096 if pilot else batch_size
                for start in range(0, len(rows), size):
                    pool.submit(check, (kind, key, params, rows.iloc[start:start + size], deck, start))
            if seen != set(pdks):
                raise ValueError(f"missing PDK in {kind}")
    write_json(folder / "run.json", dict(pdks=pdks, kinds=kinds, sources=paths, datasets={d.phase: d.manifest["rows_sha256"] for d in datasets},
                                        pilot=pilot, batch_size=batch_size, reuse=reuse, failures=failures,
                                        designs=designs, refine=refine))
    if failures:
        raise RuntimeError(f"{len(failures)} failed groups")
