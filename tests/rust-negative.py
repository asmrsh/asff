#!/usr/bin/env python3
"""Check independent rustc rejections and scan optimized assembly fixtures."""

import argparse
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile


ROOT = Path(__file__).resolve().parents[1]
FIXTURES = ROOT / "tests" / "rust"
GOLDEN = FIXTURES / ".generated"
REJECTED = FIXTURES / ".asm-input"
TARGET = "x86_64-unknown-linux-gnu"
ANSI = re.compile(r"\x1b\[[0-9;]*m")
RULE = re.compile(r": \x1b\[(31|33)m([A-Z]\d{3})\x1b\[0m")


def invoke(args):
    return subprocess.run(args, text=True, capture_output=True, cwd=ROOT, check=False)


def verify_compile_error(rustc, source, output):
    prefix, expected = source.read_text().splitlines()[0].split(": ", 1)
    if prefix != "// expect" or not expected:
        raise ValueError(f"invalid expected diagnostic in {source}")
    name = source.stem
    result = invoke(
        [
            rustc,
            "--edition=2024",
            "--crate-type=lib",
            "--target",
            TARGET,
            "--error-format=json",
            "--emit=asm",
            "-Copt-level=3",
            "--crate-name",
            name,
            str(source),
            "-o",
            str(output),
        ]
    )
    errors = []
    for line in result.stderr.splitlines():
        try:
            item = json.loads(line)
        except json.JSONDecodeError:
            continue
        if item.get("level") == "error":
            errors.append(item)
    if re.fullmatch(r"E\d{4}", expected):
        matched = any(
            (item.get("code") or {}).get("code") == expected for item in errors
        )
    else:
        matched = any(
            expected in item["message"]
            or (item.get("code") or {}).get("code") == expected
            for item in errors
        )
    if result.returncode != 1 or not matched or output.exists():
        rendered = "".join(item.get("rendered") or "" for item in errors)
        raise ValueError(
            rendered or result.stderr or "expected rustc rejection without assembly"
        )


def normalized_assembly(raw):
    # rustc uses tabs to indent GAS directives and instructions.
    assembly = re.sub(r"(?m)^\t+", lambda match: "    " * len(match[0]), raw)
    # GNU as understands the alignment, while the remaining LLVM operands are hints.
    return re.sub(
        r"(?m)^( +)\.prefalign[ \t]+(\d+)(?:,.*)?$", r"\1.p2align \2", assembly
    )


def scan(asff, path, expected):
    result = invoke([asff, "check", str(path)])
    diagnostics = result.stdout + result.stderr
    output = ANSI.sub("", diagnostics)
    rules = {
        f"{code}-{'warning' if color == '33' else 'error'}"
        for color, code in RULE.findall(diagnostics)
    }
    if expected == "clean":
        if result.returncode != 0 or rules:
            raise ValueError(
                output or f"unexpected asff exit status {result.returncode}"
            )
    else:
        expected = expected if expected.endswith("-warning") else f"{expected}-error"
        if result.returncode != 1 or expected not in rules:
            raise ValueError(
                f"expected {expected}, exit status {result.returncode}\n{output}"
            )
    return rules


def scan_with_snapshot(asff, path, snapshot, expected, refresh):
    rules = scan(asff, path, expected)
    if refresh:
        snapshot.write_text(path.read_text())
    snapshot_rules = scan(asff, snapshot, expected)
    if rules != snapshot_rules:
        raise ValueError(
            f"diagnostic drift, regenerated {sorted(rules)}, stored {sorted(snapshot_rules)}"
        )
    return ", ".join(sorted(rules)) or "clean"


def check_rejected_assembly(asff, source, directory, refresh):
    body = source.read_text()
    marker = re.search(r"(?m)^// asff: ([A-Z]\d{3})$", body)
    if not marker:
        return None
    payload = re.search(r'global_asm!\(\s*r#"\n(.*?)"#,', body, re.DOTALL)
    if not payload:
        raise ValueError("expected exactly one raw global_asm input")
    path = directory / f"{source.stem}.s"
    path.write_text(payload[1])
    return scan_with_snapshot(asff, path, REJECTED / path.name, marker[1], refresh)


def check_assembly(rustc, asff, source, name, expected, directory, refresh):
    output = directory / f"{name}.s"
    result = invoke(
        [
            rustc,
            "--edition=2024",
            "--crate-type=lib",
            "--target",
            TARGET,
            "--crate-name",
            name,
            "--cfg",
            name,
            "--emit=asm",
            "-Copt-level=3",
            str(source),
            "-o",
            str(output),
        ]
    )
    if result.returncode != 0:
        raise ValueError(result.stderr)
    assembly = normalized_assembly(output.read_text())
    output.write_text(assembly)
    return scan_with_snapshot(asff, output, GOLDEN / output.name, expected, refresh)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--asff", type=Path, default=ROOT / "build" / "asff")
    parser.add_argument("--rustc", default=os.environ.get("RUSTC", "rustc"))
    parser.add_argument(
        "--refresh", action="store_true", help="update checked-in assembly snapshots"
    )
    args = parser.parse_args()
    asff = str(args.asff.resolve())
    sources = sorted((FIXTURES / "compile_fail").glob("*/*.rs"))
    assembly_cases = [
        (path, name, expected)
        for path in sorted(FIXTURES.glob("*.rs"))
        for name, expected in re.findall(
            r"(?m)^// case: (\w+) (\w+(?:-warning)?)$", path.read_text()
        )
    ]
    if not sources or not assembly_cases:
        parser.error("no fixtures found")
    if len({name for _, name, _ in assembly_cases}) != len(assembly_cases):
        parser.error("duplicate assembly case name")
    if not args.asff.is_file():
        parser.error(f"asff binary missing: {args.asff} (run asmr build)")
    if not shutil.which(args.rustc):
        parser.error(f"rustc executable missing: {args.rustc}")
    if args.refresh:
        GOLDEN.mkdir(exist_ok=True)
        REJECTED.mkdir(exist_ok=True)

    rust_pass = asm_pass = rejected_pass = 0
    rejected_total = sum("// asff:" in source.read_text() for source in sources)
    with tempfile.TemporaryDirectory(prefix="asff-rust-negative-") as scratch:
        directory = Path(scratch)
        for index, source in enumerate(sources):
            try:
                verify_compile_error(
                    args.rustc, source, directory / f"rejected_{index}.s"
                )
            except ValueError as error:
                print(f"FAIL rustc {source.relative_to(FIXTURES)}\n{error}")
            else:
                rust_pass += 1
                try:
                    found = check_rejected_assembly(
                        asff, source, directory, args.refresh
                    )
                except (ValueError, FileNotFoundError) as error:
                    print(f"FAIL asff rejected input {source.stem}\n{error}")
                else:
                    if found is not None:
                        print(f"PASS asff rejected input {source.stem} ({found})")
                        rejected_pass += 1
        for source, name, expected in assembly_cases:
            try:
                found = check_assembly(
                    args.rustc, asff, source, name, expected, directory, args.refresh
                )
            except (ValueError, FileNotFoundError) as error:
                print(f"FAIL asff {name} ({expected})\n{error}")
            else:
                print(f"PASS asff {name} ({found})")
                asm_pass += 1

    print(f"rustc compile-fail: {rust_pass}/{len(sources)}")
    print(f"asff generated assembly: {asm_pass}/{len(assembly_cases)}")
    print(f"asff rejected assembly input: {rejected_pass}/{rejected_total}")
    return int(
        rust_pass != len(sources)
        or asm_pass != len(assembly_cases)
        or rejected_pass != rejected_total
    )


if __name__ == "__main__":
    raise SystemExit(main())
