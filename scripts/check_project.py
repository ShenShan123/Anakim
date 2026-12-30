"""Check repository layout, local Markdown links and example syntax offline."""

import ast
from collections import Counter
import json
from pathlib import Path
import re
import shutil
import subprocess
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
        block = None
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


def check(root: Path):
    # Check the index as well as new files. A local PDK or run may be present but ignored.
    listing = subprocess.check_output(
        ["git", "ls-files", "-z", "--cached", "--others", "--exclude-standard"], cwd=root)
    files = {Path(name) for name in listing.decode().split("\0") if name}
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
    errors = list(check(ROOT))
    if errors:
        raise SystemExit("\n".join(errors))
    print("Repository layout, local links and example syntax passed.")
