"""Resolve and verify only the model cards used for Phase 1 qualification."""

import hashlib
import json
from pathlib import Path
import re


def digest(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def verify_simulation_pins(pins, models):
    """Compare the simulation inputs to the release. SKY130 node metadata is optional for SPICE."""
    if set(pins) != set(models):
        raise ValueError("incomplete simulation model inventory")
    for kit, model in models.items():
        files = dict(pins[kit])
        if kit == "sky130" and files.get(".config/nodeinfo.json") is None:
            files[".config/nodeinfo.json"] = model["sha256"][".config/nodeinfo.json"]
        if files != model["sha256"]:
            raise ValueError(f"unmatched simulation model files for {kit}")


def inventory(repo: Path, pilot: dict, *, spice_only: bool = False, additional=()) -> tuple[dict, dict[str, Path]]:
    local = repo / "configs/local/pdks.json"
    paths = json.loads(local.read_text()) if local.exists() else {}
    catalog, roots = {}, {}
    pins = json.loads((repo / "configs/pdks/checksums.json").read_text())
    # Preserve the six-kit pilot and its published checksums for historical replay.
    if set(additional) - {"icsprout55"}:
        raise ValueError("unknown additional PDK")
    for pool, names in (*pilot["pdk_pools"].items(), ("core", additional)):
        for name in names:
            config = repo / f"configs/pdks/{name}.json"
            if not config.is_file():
                catalog[name] = {"pool": pool, "status": "unmapped"}
                continue
            pdk = json.loads(config.read_text())
            root = Path(paths.get(name, repo / "pdks" / name / pdk["revision"]))
            if not root.is_absolute():
                raise ValueError(f"{name} requires an absolute model root")
            roots[name] = root
            inputs = pdk["files"] + pdk.get("reference_files", [])
            files = {f.format(corner=c) for f in inputs for c in pdk["corners"].values()}
            hashes = {f: digest(root / f) if (root / f).is_file() else None for f in sorted(files)}
            # An open_pdks source build can supply just the pinned SPICE library,
            # without the full installation's digital, layout and tool inventory.
            if (spice_only and name == "sky130" and hashes.get(".config/nodeinfo.json") is None
                    and hashes == {**pins[name], ".config/nodeinfo.json": None}):
                pdk["spice_only"] = True
                status = "ready"
            elif None in hashes.values():
                status = "missing"
            elif hashes != pins.get(name, pdk.get("sha256")):
                status = "changed"
            else:
                status = "unsupported" if "unsupported" in pdk else "ready"
            catalog[name] = dict(pdk, pool=pool, sha256=hashes, status=status)
    return catalog, roots


def sky_card(source: str) -> str:
    """Translate only the pinned, deterministic SKY130 1.8 V model expressions."""
    source = source.replace("MC_MM_SWITCH*AGAUSS(0,1.0,1)", "0")
    if "agauss(" in source.lower():
        raise ValueError("unexpected SKY130 random expression")
    return source.replace("{", "'").replace("}", "'")


def ihp_cards(paths: list[Path], section: str) -> str:
    """Inline the two quasi-static PSP103VA cards for pre-layout devices with one gate."""
    corners = paths[0].read_text()
    params = corners.split(f".LIB {section}\n")[1].split(".include")[0]
    cards = re.findall(r"^\.model sg13g2_lv_([np])mos_psp (psp103va[^\n]*(?:\n\+[^\n]*)*)",
                       paths[2].read_text(), re.MULTILINE)
    if [kind for kind, _ in cards] != ["n", "p"]:
        raise ValueError("expected two SG13G2 low-voltage PSP models")
    lines = [f".hdl '{paths[3]}'", ".param swsoa=0 pre_layout=1 ng=1 rfmode=0", params]
    for kind, card in cards:
        # sg13g2_moslv_mod.lib, rfmode=0, ng=1 and no extracted junction areas.
        lines.extend([f".subckt sg13_lv_{kind}mos d g s b w=1u l=0.5u",
                      f"Xcore d g s b {card}",
                      "+ w='w' l='l' nf=1 mult=1 as='w*0.34u' ad='w*0.34u'",
                      "+ ps='2*(w+0.34u)' pd='2*(w+0.34u)' ngcon=2 delvto=0 factuo=1",
                      ".ends"])
    return "\n".join(lines)


def model_lines(name: str, pdk: dict, root: Path, corner: str, staging: Path) -> str:
    if pdk["status"] != "ready":
        raise ValueError(f"{name}: {pdk['status']}")
    section = pdk["corners"][corner]
    paths = [root / f.format(corner=section) for f in pdk["files"]]
    if name == "freepdk3":
        return "\n".join(f".lib '{paths[0]}' {part}" for part in section)
    if name == "icsprout55":
        return f".lib '{paths[0]}' {section}\n.lib '{paths[0]}' pre_layout"
    if name == "ihp_sg13g2":
        return ihp_cards(paths, section)
    if name == "gf180mcu":
        return (f".include '{paths[0]}'\n.param sw_stat_global=0 sw_stat_mismatch=0\n"
                f".lib '{paths[1]}' {section}")
    if name == "sky130":
        staging.mkdir(parents=True, exist_ok=False)
        # The PFET corner file includes its sibling PM3 card by basename.
        for path in paths:
            (staging / path.name).write_text(sky_card(path.read_text()))
        lines = [".option scale=1u tnom=27", ".param mc_mm_switch=0 mc_pr_switch=0"]
        lines.extend(f".include '{staging / path.name}'" for path in paths[:-1])
        return "\n".join(lines)
    return "\n".join(f".include '{path}'" for path in paths)
