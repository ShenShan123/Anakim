"""Check repository layout, local Markdown links and example syntax offline."""

import argparse
import ast
import csv
from collections import Counter
import json
from pathlib import Path
import re
import shutil
import subprocess
import sys
from urllib.parse import unquote, urlsplit

ROOT = Path(__file__).resolve().parents[1]
LINK = re.compile(r'\]\(([^)\s]+)\)|<(?:img|a)\b[^>]*?\b(?:src|href)="([^"]+)"')
FENCE = re.compile(r"^```(\w*)\s*$")


def layout(files: set[Path]):
    benches = {p.parent for p in files if p.match("circuits/*/*/tb_*.sp")}
    for path in sorted(files):
        if path.is_relative_to("runs") or path.is_relative_to("configs/local"):
            yield f"{path}: keep local files out of Git"
        if path.is_relative_to("pdks") and path.name not in {".gitkeep", "README.md"}:
            yield f"{path}: keep process libraries local"
        if path.is_relative_to("circuits") and path.suffix == ".sp":
            folder = path.parent
            if folder == Path("circuits/smoke"):
                continue
            if path.match("circuits/*/*/dut.sp"):
                if folder not in benches and folder.parent / "shared" not in benches:
                    yield f"{path}: missing local or shared bench"
            elif not (path.match("circuits/*/*/tb_*.sp") and
                      (folder.name == "shared" or folder / "dut.sp" in files)):
                yield f"{path}: expected a DUT or a bench beside its DUT or under shared/"


def absolute_paths(value):
    if isinstance(value, (dict, list)):
        for child in value.values() if isinstance(value, dict) else value:
            yield from absolute_paths(child)
    elif isinstance(value, str) and Path(value).is_absolute():
        yield value


def markdown(root: Path, paths: list[Path]):
    anchors, links = {}, []
    for path in paths:
        ids = anchors[path] = set()
        counts = Counter()
        block, lang, start = None, "", 0
        for number, line in enumerate((root / path).read_text().splitlines(), 1):
            fence = FENCE.match(line)
            if block is not None:
                if not fence:
                    block.append(line)
                    continue
                source = "\n".join(block)
                if lang == "python":
                    try:
                        ast.parse(source)
                    except SyntaxError as exc:
                        yield f"{path}:{start + exc.lineno}: {exc.msg}"
                if lang in {"sh", "bash"} and shutil.which("bash"):
                    check = subprocess.run(["bash", "-n"], input=source, text=True, capture_output=True)
                    if check.returncode:
                        yield f"{path}:{start}: {check.stderr.strip()}"
                block = None
            elif fence:
                lang, start, block = fence[1], number, []
            else:
                if heading := re.match(r"^#{1,6} +(.+)", line):
                    slug = re.sub(r"[^\w -]", "", heading[1].lower()).replace(" ", "-")
                    ids.add(f"{slug}-{counts[slug]}" if counts[slug] else slug)
                    counts[slug] += 1
                for href, html in LINK.findall(re.sub(r"`[^`]*`", "", line)):
                    links.append((path, number, href or html))
        if block is not None:
            yield f"{path}:{start}: unclosed code example"

    for path, number, target in links:
        url = urlsplit(target)
        if url.scheme or url.netloc:
            continue
        dest = root / path.parent / unquote(url.path) if url.path else root / path
        if not dest.resolve().is_relative_to(root) or not dest.exists():
            yield f"{path}:{number}: missing local target {target}"
        elif url.fragment and dest.suffix == ".md":
            if unquote(url.fragment) not in anchors.get(dest.resolve().relative_to(root), set()):
                yield f"{path}:{number}: missing section {target}"


def tracked(root: Path):
    # Check the index as well as new files. A local PDK or run may be present but ignored.
    listing = subprocess.check_output(
        ["git", "ls-files", "-z", "--cached", "--others", "--exclude-standard"], cwd=root)
    return {Path(name) for name in listing.decode().split("\0") if name and (root / name).is_file()}


def inventory(root, files):
    """Inventory project documentation and guidance, including evidence and nested skills."""
    for p in sorted(files):
        if p.name == "SKILL.md":
            kind = "skill"
        elif p.name in {"AGENTS.md", "CLAUDE.md", ".cursorrules", ".gitignore", ".gitattributes",
                        "copilot-instructions.md"} or p.suffix in {".mdc", ".rules"}:
            kind = "rule"
        elif p.name in {"NOTICE", "LICENSE"} or p.is_relative_to("docs/licenses"):
            kind = "notice"
        elif p.suffix.lower() in {".md", ".mdx", ".rst", ".txt"}:
            kind = "document"
        elif p.is_relative_to("docs"):
            kind = "asset" if p.is_relative_to("docs/assets") else "evidence"
        else:
            continue
        yield p, (root / p).stat().st_size, kind


def changed_guides(paths):
    """Check the guides once per project change, including newly created data files."""
    if not paths:
        return
    required = {"docs/plan.md", "docs/CHANGELOG.md"}
    if any(p.startswith(("data/releases/", "configs/spaces/", "src/anakim/dataset/", "docs/dataset/"))
           or p == "configs/performance_limits.csv" for p in paths):
        required.add("docs/dataset.md")
    for name in sorted(required - paths):
        yield f"{name}: missing update for this change"


def check(root: Path, base=None):
    files = tracked(root)
    if base:
        diff = subprocess.check_output(["git", "diff", "--name-only", "-z", "--no-renames", base, "--"], cwd=root)
        new = subprocess.check_output(["git", "ls-files", "-zo", "--exclude-standard"], cwd=root)
        yield from changed_guides(set((diff + new).decode().split("\0")) - {""})
    yield from layout(files)
    docs = []
    for path in sorted(files):
        if path.suffix in {".md", ".mdc"} or path.name == ".cursorrules":
            docs.append(path)
        if path.is_relative_to("configs") and path.suffix == ".json":
            for machine_path in absolute_paths(json.loads((root / path).read_text())):
                yield f"{path}: move {machine_path} to configs/local/"
    yield from markdown(root, docs)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--base", help="check guide updates relative to a commit, e.g. HEAD before commit")
    parser.add_argument("--inventory", action="store_true", help="write the document inventory to stdout as CSV")
    args = parser.parse_args()
    errors = list(check(ROOT, args.base))
    if errors:
        raise SystemExit("\n".join(errors))
    if args.inventory:
        writer = csv.writer(sys.stdout, lineterminator="\n")
        writer.writerow(("path", "bytes", "kind"))
        writer.writerows(inventory(ROOT, tracked(ROOT)))
    else:
        print("Repository layout, local links and example syntax passed.")
