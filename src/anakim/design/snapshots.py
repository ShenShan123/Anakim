"""Download pinned public circuit sources. Never execute code from a snapshot."""

from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
import json
from pathlib import Path
import shutil
import subprocess
import tarfile
from tempfile import TemporaryDirectory
import zipfile

from anakim.pdk.catalog import digest


def tree_hash(root):
    hashes = {str(p.relative_to(root)): digest(p) for p in sorted(root.rglob("*")) if p.is_file()}
    return sha256(json.dumps(hashes, sort_keys=True).encode()).hexdigest()


def fetch(url, destination, interval=None):
    args = ["curl", "--fail", "--location", "--silent", "--show-error", "--retry", "4",
            "--proto", "=https", "--connect-timeout", "30", "--max-time", "900"]
    if interval:
        start, end = interval
        args.extend(["--range", f"{start}-{end-1}", "--max-filesize", str(end-start)])
    subprocess.run([*args, "--output", str(destination), url], check=True)
    if interval and destination.stat().st_size != end - start:
        raise ValueError(f"wrong byte range for {url}")


def copy_member(root, name, stream):
    path = root / name
    if not path.resolve().is_relative_to(root.resolve()):
        raise ValueError("unsafe archive path")
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("xb") as out:
        shutil.copyfileobj(stream, out)


def gym(root, spec):
    with TemporaryDirectory() as tmp:
        archive = Path(tmp) / "gym.tar.gz"
        fetch(spec["url"], archive)
        with tarfile.open(archive) as tar:
            for member in tar:
                if member.isfile():
                    copy_member(root, member.name.split("/", 1)[1], tar.extractfile(member))


def loadbench(root, spec):
    """Read the ZIP directory first and retrieve every circuit sidecar, omitting CSV histories."""
    def unpack(item):
        name, size = item
        url = spec["url"] + name
        with TemporaryDirectory() as tmp:
            archive, part = Path(tmp) / name, Path(tmp) / "part"
            def copy_range(start, end):
                fetch(url, part, (start, end))
                with archive.open("r+b" if archive.exists() else "wb") as out:
                    out.seek(start)
                    out.write(part.read_bytes())
            copy_range(size - 131072, size)
            ranges = []
            with zipfile.ZipFile(archive) as z:
                files = z.infolist()
                for i, f in enumerate(files):
                    if f.is_dir() or f.filename.lower().endswith((".zip", ".csv")):
                        continue
                    start = f.header_offset
                    end = files[i+1].header_offset if i+1 < len(files) else z.start_dir
                    if ranges and start - ranges[-1][1] < 512:
                        ranges[-1][1] = end
                    else:
                        ranges.append([start, end, []])
                    ranges[-1][2].append(f.filename)
            for start, end, paths in ranges:
                copy_range(start, end)
                with zipfile.ZipFile(archive) as z:
                    for path in paths:
                        with z.open(path) as stream:
                            copy_member(root, path, stream)
    with ThreadPoolExecutor(4) as pool:
        list(pool.map(unpack, spec["archives"].items()))


def acquire_files(folder, files, download):
    for name, entry in files.items():
        target = folder / name
        if not target.exists() and download:
            target.parent.mkdir(parents=True, exist_ok=True)
            with TemporaryDirectory(dir=target.parent) as tmp:
                path = Path(tmp) / "download"
                fetch(entry["url"], path)
                if digest(path) != entry["sha256"]:
                    raise ValueError(f"wrong download {name}")
                path.rename(target)
        if digest(target) != entry["sha256"]:
            raise ValueError(f"changed snapshot {name}")


def acquire(folder, pins, download):
    """Finish and verify all five downloads before accepting any selection."""
    acquire_files(folder, pins["files"], download)
    for name, subdir, action in (("analoggym", pins["analoggym"]["commit"], gym),
                                 ("loadbench", "circuits", loadbench)):
        target = folder / name / subdir
        expected = pins[name]["tree_sha256"]
        if not target.exists() and download:
            target.parent.mkdir(exist_ok=True, parents=True)
            with TemporaryDirectory(dir=target.parent) as tmp:
                path = Path(tmp) / "circuits"
                action(path, pins[name])
                if tree_hash(path) != expected:
                    raise ValueError(f"wrong {name} tree")
                path.rename(target)
        if tree_hash(target) != expected:
            raise ValueError(f"changed {name} tree")
