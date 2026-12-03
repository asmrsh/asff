#!/usr/bin/env python3
"""Compile and lint valid counterparts of the Rust negative fixtures."""

import argparse
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile


ROOT = Path(__file__).resolve().parents[1]
RUST = ROOT / "tests" / "rust"
POSITIVE = RUST / "positive"
SNAPSHOTS = POSITIVE / ".generated"
RULE = re.compile(r": \x1b\[(31|33)m([A-Z]\d{3})\x1b\[0m")
ANSI = re.compile(r"\x1b\[[0-9;]*m")


def paired_cases():
    negative = {
        path.relative_to(RUST / "compile_fail")
        for path in (RUST / "compile_fail").glob("*/*.rs")
    }
    positive = {
        path.relative_to(POSITIVE / "compile_pass")
        for path in (POSITIVE / "compile_pass").glob("*/*.rs")
    }
    if positive != negative:
        raise ValueError(
            f"unpaired Rust files: missing {sorted(negative - positive)}, "
            f"extra {sorted(positive - negative)}"
        )

    expected_assembly_pairs = set()
    assembly_pairs = {}
    for file in ("embedded_asm.rs", "native.rs"):
        expected_assembly_pairs.update(
            re.findall(
                r"(?m)^// case: (\w+) (?!clean$)\w+(?:-warning)?$",
                (RUST / file).read_text(),
            )
        )
        source = POSITIVE / file
        for name in re.findall(r"(?m)^// pair: (\w+)$", source.read_text()):
            if name in assembly_pairs:
                raise ValueError(f"duplicate assembly counterpart: {name}")
            assembly_pairs[name] = source
    if assembly_pairs.keys() != expected_assembly_pairs:
        raise ValueError(
            f"unpaired assembly cases: missing {sorted(expected_assembly_pairs - assembly_pairs.keys())}, "
            f"extra {sorted(assembly_pairs.keys() - expected_assembly_pairs)}"
        )

    cases = [
        (POSITIVE / "compile_pass" / path, path.stem, None) for path in sorted(positive)
    ]
    cases.extend(
        (source, name, name) for name, source in sorted(assembly_pairs.items())
    )
    if len({name for _, name, _ in cases}) != len(cases):
        raise ValueError("duplicate case output name")
    return cases


def run(args, cwd):
    return subprocess.run(args, text=True, capture_output=True, cwd=cwd, check=False)


def compile_assembly(rustc, source, name, cfg, output):
    options = [
        "--edition=2024",
        "--crate-type=lib",
        "--target=x86_64-unknown-linux-gnu",
        "--emit=asm",
        "-Copt-level=3",
        "-Dwarnings",
        "--crate-name",
        name,
    ]
    if cfg:
        options.extend(["--cfg", cfg])
    result = run([rustc, *options, str(source), "-o", str(output)], ROOT)
    if result.returncode != 0:
        raise ValueError(result.stderr)
    assembly = re.sub(r"(?m)^\t+", lambda m: "    " * len(m[0]), output.read_text())
    # Drop LLVM-only alignment hints while keeping the requested alignment.
    assembly = re.sub(
        r"(?m)^( +)\.prefalign[ \t]+(\d+)(?:,.*)?$", r"\1.p2align \2", assembly
    )
    output.write_text(assembly)


def apply_return_contract(source, output):
    contract = source.with_suffix(".abi")
    if not contract.is_file():
        return
    symbol = contract.read_text().strip()
    if not re.fullmatch(r"[A-Za-z_][A-Za-z0-9_]*", symbol):
        raise ValueError(f"invalid void function symbol in {contract}")
    assembly, count = re.subn(
        rf"(?m)^({re.escape(symbol)}:\n[ \t]+\.cfi_startproc)[ \t]*$",
        r"\1 # asff: returns-void",
        output.read_text(),
    )
    if count != 1:
        raise ValueError(f"expected exactly one CFI start for {symbol}")
    output.write_text(assembly)


def lint(asff, output, directory):
    # These Rust crates are independent of asff's own namespace configuration.
    result = run([asff, "check", str(output)], directory)
    diagnostics = result.stdout + result.stderr
    matches = RULE.findall(diagnostics)
    if result.returncode not in (0, 1) or (result.returncode == 1 and not matches):
        raise ValueError(diagnostics or f"asff exit status {result.returncode}")
    return (
        {code for color, code in matches if color == "31"},
        {code for color, code in matches if color == "33"},
        ANSI.sub("", diagnostics),
    )


def save_missing_snapshot(output):
    snapshot = SNAPSHOTS / output.name
    assembly = output.read_text()
    try:
        with snapshot.open("x") as handle:
            handle.write(assembly)
    except FileExistsError:
        pass


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--asff", type=Path, default=ROOT / "build" / "asff")
    parser.add_argument("--rustc", default=os.environ.get("RUSTC", "rustc"))
    parser.add_argument(
        "--save", action="store_true", help="save missing assembly snapshots"
    )
    args = parser.parse_args()
    asff = str(args.asff.resolve())
    if not args.asff.is_file() or not shutil.which(args.rustc):
        parser.error("build asff and install rustc before running the fixtures")
    cases = paired_cases()
    if args.save:
        SNAPSHOTS.mkdir(exist_ok=True)

    probes = []
    for pair in sorted((POSITIVE / "pairs").glob("*")):
        valid = pair / "valid.rs"
        invalid = pair / "invalid.rs"
        if not valid.is_file() or not invalid.is_file():
            parser.error(f"missing source in {pair}")
        marker = re.fullmatch(
            r"// expect-asff: ([A-Z]\d{3})", invalid.read_text().partition("\n")[0]
        )
        if not marker:
            parser.error(f"invalid pair in {pair}")
        cases.append((valid, f"{pair.name}_valid", None))
        probes.append((invalid, f"{pair.name}_invalid", marker[1]))

    compiled = failures = reported = warned = clean = missed = 0
    with tempfile.TemporaryDirectory(prefix="asff-rust-positive-") as scratch:
        directory = Path(scratch)
        for source, name, cfg in cases:
            output = directory / f"{name}.s"
            try:
                compile_assembly(args.rustc, source, name, cfg, output)
                compiled += 1
                if args.save:
                    save_missing_snapshot(output)
                apply_return_contract(source, output)
                errors, warnings, diagnostics = lint(asff, output, directory)
            except ValueError as exc:
                print(f"FAIL {name}\n{exc}")
                failures += 1
                continue
            if errors:
                print(f"ERROR {name}\n{diagnostics}", end="")
                reported += 1
            elif warnings:
                print(f"WARNING {name} ({', '.join(sorted(warnings))})")
                warned += 1
            else:
                clean += 1

        for source, name, expected in probes:
            output = directory / f"{name}.s"
            try:
                compile_assembly(args.rustc, source, name, None, output)
                errors, _, diagnostics = lint(asff, output, directory)
                if args.save:
                    save_missing_snapshot(output)
            except ValueError as exc:
                print(f"FAIL {name}\n{exc}")
                failures += 1
                continue
            if expected not in errors:
                print(f"MISS {name} (expected {expected})\n{diagnostics}", end="")
                missed += 1
            else:
                print(f"PASS {name} ({expected})")

    print(f"rustc accepted {compiled}/{len(cases)} valid cases")
    print(
        f"asff: {clean} with no diagnostics, "
        f"{warned} with warnings only, {reported} with errors"
    )
    print(f"asff additional negative pairs: {missed} missed out of {len(probes)}")
    return int(bool(failures or reported or missed))


if __name__ == "__main__":
    raise SystemExit(main())
