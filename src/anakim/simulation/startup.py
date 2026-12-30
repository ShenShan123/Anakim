"""Compare nominal current_sum DC sweeps with independent supply startups."""

from concurrent.futures import ThreadPoolExecutor

import numpy as np
import pandas as pd

from anakim.dataset.files import read
from anakim.dataset.ota import key
from anakim.simulation import analog_extension, functional
from anakim.simulation.analog_extension import RAMP_COLUMNS, TEMPERATURES, _temperature_ramps, disputed_temperature
from anakim.simulation.benchmarks import prepare, solver_deck
from anakim.simulation.performance import collect
from anakim.simulation.qualification import write_json


def statistics(levels):
    ramp = levels[RAMP_COLUMNS].to_numpy()
    return levels.assign(ramp_min=ramp.min(axis=1), ramp_max=ramp.max(axis=1),
                         ramp_mean=np.trapezoid(ramp, dx=1, axis=1) / (len(TEMPERATURES) - 1))


def ramps(repo, work, run, jobs, verify):
    """Recheck all newly drawn references, including designs whose transient test fails."""
    folder, tasks, pins, _ = prepare(repo, work, run, True, replay=verify, space=functional.SPACE)
    starts = [t for t in tasks if t[0] == "bandgap_start"]
    if {t[1][1] for t in starts} != pins["models"].keys() or len(starts) != len(pins["models"]):
        raise ValueError("missing startup process")
    with ThreadPoolExecutor(jobs) as pool:
        levels = pd.concat(pool.map(lambda t: _temperature_ramps(folder, t, verify), starts), ignore_index=True)
    record = dict(pins, temperatures=list(TEMPERATURES), evidence=key(levels.to_dict("records")))
    if not verify:
        write_json(folder / "run.json", record)
    if read(folder / "run.json") != record:
        raise ValueError("changed startup inputs or results")
    return statistics(levels)


def review_disputes(repo, work, run, jobs, verify):
    """Retest the original masked designs at a finer time step and with a conducting DC initial guess."""
    folder, tasks, pins, _ = prepare(repo, work, run, True, replay=verify, space=analog_extension.SPACE)
    old = pd.read_csv(work / "data/releases/phase1/temperature_checks.csv", float_precision="round_trip")
    disputed = old.loc[disputed_temperature(old) & old.ramp_run.eq("analog-ramps")]
    ids = ["design_id", "condition_id", "pdk"]

    def check(kit):
        cases = {t[0]: t for t in tasks if t[1][:2] == ("current_sum", kit)}
        _, group, params, rows, deck, start, point = cases["bandgap_start"]
        selected = rows[rows.design_id.isin(disputed.design_id)].reset_index(drop=True)
        if selected.empty or selected.split.iloc[0] != "train":
            raise ValueError(f"missing disputed designs on {kit}")
        fine = (deck.replace("runlvl=5", "runlvl=6 delmax=1n").replace("5n 10u", "5n 20u")
                .replace("from=9u to=10u", "from=19u to=20u"))
        task = ("bandgap_start", group, params, selected, fine, start, point)
        levels = statistics(_temperature_ramps(folder, task, verify))
        dc = solver_deck("bandgap_temp", cases["bandgap_temp"][4], "startup")
        attempts = []
        for pilot in (True, False):
            path = folder if pilot else folder.parent / (run + "-dc")
            args = (path, "bandgap_temp", group, params, selected, dc, start, pilot)
            if not verify:
                collect(*args)
            data = collect(*args, [path.name], evidence=attempts, corrections=[])
        baseline = disputed[disputed.pdk.eq(kit)].reset_index(drop=True)
        if not baseline[ids].equals(levels[ids]):
            raise ValueError("misaligned disputed temperature rows")
        delta = np.abs(levels[RAMP_COLUMNS].to_numpy() - baseline[RAMP_COLUMNS].to_numpy())
        report = levels.join(data)
        report["disputed"] = disputed_temperature(report)
        report["max_startup_change_v"] = delta.max(axis=1)
        report["dc_evidence_sha256"] = key(attempts)
        return report

    with ThreadPoolExecutor(jobs) as pool:
        return pd.concat(pool.map(check, disputed.pdk.unique()), ignore_index=True)
