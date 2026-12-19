"""Fixed qualification fixtures for the five-transistor OTA, outside pilot splits."""

import hashlib
import json
from string import Template

from anakim.simulation.sweep import Row


def key(values: object) -> str:
    return hashlib.sha256(json.dumps(values, sort_keys=True, allow_nan=False).encode()).hexdigest()


def topology(dut: str) -> dict:
    """Read the flat OTA template only. No stimulus or fixture devices enter the graph."""
    instances = {}
    for line in dut.splitlines():
        if line.startswith(".subckt"):
            _, cluster, *ports = line.split()
        if line.startswith("${prefix}"):
            instance, d, g, s, b, model, size = line.split()
            instances[instance.removeprefix("${prefix}")] = {
                "terminals": {"d": d, "g": g, "s": s, "b": b},
                "model": model[2:-1], "size": size[2:-1],
            }
    if set(instances) != set("12345"):
        raise ValueError("expected five distinct MOS instances")
    return {"topology_id": key(dut), "cluster": cluster, "ports": ports, "instances": instances}


def designs(name: str, pdk: dict, space: dict, graph: dict) -> list[dict]:
    if space["size_unit"] != pdk["size_unit"]:
        raise ValueError(f"{name} size units disagree")
    bindings = {pdk["prefix"] + i: {"model": pdk["models"][v["model"]], "size": v["size"]}
                for i, v in graph["instances"].items()}
    records = []
    for fixture in space["fixtures"]:
        if (set(fixture) != {"inp", "mir", "tail", "vb"} or not 0 <= fixture["vb"] <= 1
                or any(type(fixture[k]) is not int or fixture[k] <= 0 for k in ("inp", "mir", "tail"))):
            raise ValueError(f"invalid {name} fixture {fixture}")
        record = {"topology_id": graph["topology_id"], "pdk": name, "revision": pdk["revision"],
                  "bindings": bindings, "parameters": fixture, "size_unit": space["size_unit"],
                  "length_nm": pdk["length_nm"], "vb_unit": "V/V"}
        records.append(dict(record, design_id=key(record), seed=None, space_id=key(space)))
    if len(records) < 2 or len({d["design_id"] for d in records}) != len(records):
        raise ValueError("need at least two distinct designs")
    return records


def condition(name: str, pdk: dict, bench: str, corner: str, temp: int) -> dict:
    vdd = pdk["nominal_vdd_v"]
    record = {"pdk": name, "revision": pdk["revision"], "corner": corner, "vdd_v": vdd,
              "temperature_c": temp, "testbench_rev": key(bench), "common_mode_v": 0.65 * vdd,
              "differential_v": [-0.001, 0, 0.001], "output_clamp_v": vdd / 2}
    return dict(record, condition_id=key(record))


def pilot_conditions(pilot: dict, catalog: dict, bench: str) -> list[dict]:
    settings = pilot["ota_qualification"]
    default = list(settings["temperature_c_by_corner"].items())
    result = []
    for name in pilot["ota_dc"]["pdks"]:
        pdk = catalog[name]
        choices = settings.get("overrides", {}).get(name, default)
        points = [condition(name, pdk, bench, c, t) for c, t in choices]
        if (len(set(p["condition_id"] for p in points)) != pilot["pilot"]["pvt_points_per_design"]
                or len(points) != pilot["pilot"]["pvt_points_per_design"]
                or not any(nominal_point(p) for p in points)
                or any(c not in pdk["corners"] or t not in pilot["candidate_grid"]["temperatures_c"]
                       for c, t in choices)):
            raise ValueError(f"{name}: invalid pilot conditions")
        result.extend(points)
    return result


def nominal_point(point: dict) -> bool:
    return point["corner"] == "TT" and point["temperature_c"] == 25


def point_label(point: dict) -> str:
    return f"{point['pdk']}-{point['corner']}-{point['temperature_c']}C"


def ota_template(pdk: dict, dut: str, bench: str) -> str:
    sizes = {k: pdk["geometry"].format(size=k) for k in ("inp", "mir", "tail")}
    return Template(dut).substitute(prefix=pdk["prefix"], **pdk["models"], **sizes) + bench


def device_template(pdk: dict, probe: str) -> str:
    return Template(probe).substitute(prefix=pdk["prefix"], **pdk["models"],
                                      geometry=pdk["geometry"].format(size=pdk["probe_size"]))


def rows_for(records: list[dict]) -> dict[int, Row]:
    return {rid: d["parameters"] for rid, d in enumerate(records, start=1)}
