#!/usr/bin/env python3
"""Reuse asff static diagnostics for an explicit list of assembly files."""

import argparse
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

ASMF = {".s", ".asm", ".inc"}
SCHEMA = 1


def digest(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def stamp(path):
    info = path.stat()
    return [info.st_dev, info.st_ino, info.st_size, info.st_mtime_ns, info.st_ctime_ns]


def read_entry(path):
    try:
        entry = json.loads(path.read_text())
        if (
            isinstance(entry.get("stamp"), list)
            and isinstance(entry.get("digest"), str)
            and entry.get("status") in (0, 1)
            and isinstance(entry.get("stdout"), str)
            and isinstance(entry.get("stderr"), str)
        ):
            return entry
    except (OSError, ValueError, AttributeError):
        pass
    return None


def save_entry(path, entry):
    path.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(
        mode="w", encoding="utf-8", dir=path.parent, delete=False
    ) as stream:
        temporary = Path(stream.name)
        try:
            json.dump(entry, stream, ensure_ascii=True)
            stream.close()
            os.replace(temporary, path)
        finally:
            temporary.unlink(missing_ok=True)


def context(executable):
    config = Path("asmr.toml")
    return [
        SCHEMA,
        str(Path.cwd()),
        digest(executable),
        digest(config) if config.is_file() else None,
    ]


def check_file(source, executable, cache, options):
    identity = json.dumps([options, str(source)]).encode()
    record = cache / (hashlib.sha256(identity).hexdigest() + ".json")
    entry = read_entry(record)
    for _ in range(2):
        previous = stamp(source)
        if entry and entry["stamp"] == previous:
            if context(executable) != options:
                raise RuntimeError("asff or asmr.toml changed during the scan")
            if stamp(source) != previous:
                continue
            return entry, True
        fingerprint = digest(source)
        if entry and entry["digest"] == fingerprint:
            result = dict(entry, stamp=previous)
            hit = True
        else:
            completed = subprocess.run(
                [executable, "check", "--no-asm", str(source)],
                capture_output=True,
                check=False,
            )
            stdout = completed.stdout.decode("utf-8", "surrogateescape")
            stderr = completed.stderr.decode("utf-8", "surrogateescape")
            if completed.returncode not in (0, 1):
                raise RuntimeError(
                    f"asff exited with status {completed.returncode} on {source}\n"
                    f"{stdout}{stderr}"
                )
            if "1 file(s)" not in stderr + stdout:
                raise RuntimeError(f"asff did not report a completed scan for {source}")
            result = {
                "stamp": previous,
                "digest": fingerprint,
                "status": completed.returncode,
                "stdout": stdout,
                "stderr": stderr,
            }
            hit = False
        if stamp(source) != previous:
            continue
        if context(executable) != options:
            raise RuntimeError("asff or asmr.toml changed during the scan")
        save_entry(record, result)
        return result, hit
    raise RuntimeError(f"{source} changed repeatedly during the scan")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--asff", default="asff", help="path or name of the analyzer")
    default_cache = Path(os.environ.get("XDG_CACHE_HOME") or Path.home() / ".cache")
    parser.add_argument(
        "--cache-dir", type=Path, default=default_cache / "asff" / "static"
    )
    parser.add_argument("files", type=Path, nargs="+")
    args = parser.parse_args()
    selected = shutil.which(args.asff)
    if not selected:
        parser.error(f"analyzer executable not found: {args.asff}")
    executable = Path(selected).absolute()
    paths = list(dict.fromkeys(path.absolute() for path in args.files))
    for path in paths:
        if path.suffix not in ASMF or not path.is_file():
            parser.error(f"expected a regular .s, .asm or .inc file: {path}")

    hits = 0
    status = 0
    try:
        options = context(executable)
        for path in paths:
            entry, hit = check_file(path, executable, args.cache_dir, options)
            sys.stdout.buffer.write(entry["stdout"].encode("utf-8", "surrogateescape"))
            sys.stdout.buffer.flush()
            sys.stderr.buffer.write(entry["stderr"].encode("utf-8", "surrogateescape"))
            sys.stderr.buffer.flush()
            status |= entry["status"]
            hits += hit
    except (OSError, RuntimeError) as exc:
        print(f"asff-incremental: {exc}", file=sys.stderr)
        return 2
    print(
        f"asff-incremental: {hits} reused, {len(paths) - hits} checked", file=sys.stderr
    )
    return status


if __name__ == "__main__":
    raise SystemExit(main())
