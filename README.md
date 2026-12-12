# `asff`

<!-- readmeter:views -->
![README](https://github.com/LIghtJUNction/gh-readmeter/releases/download/portfolio-readmeters/repo-1479817173.gif)![README views (estimated)](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fapi.github.com%2Frepos%2FLIghtJUNction%2Fgh-readmeter%2Freleases%2Fassets%2F872106718&query=%24.download_count&label=README%20%E6%9F%A5%E7%9C%8B%E6%AC%A1%E6%95%B0%EF%BC%88%E4%BC%B0%E7%AE%97%EF%BC%89&style=flat-square&labelColor=24292f&color=087f70)
<!-- /readmeter:views -->

> **Rust-grade static safety verifier, linter & formatter for x86_64 assembly — Ruff for Assembly, written in 100% pure x86_64 assembly (zero libc).**

- **Static ELF binary** (`ld -nostdlib -static`, built with [`asmr`](https://github.com/asmrsh/asmr))
- Powered by [`std`](https://github.com/asmrsh/std), [`clasm`](https://github.com/asmrsh/clasm), and [`toml`](https://github.com/asmrsh/toml) from [`asmr-index`](https://asmrsh.github.io/asmr-index/)
- **5-layer verification**: style & namespace hygiene (`W001–W004`, `N001`, `I001`) + static safety & ABI verifier (`S001–S012`) + Rust-grade memory safety verifier (`M001–M012`) + x86_64 performance linter (`P001–P008`) + GNU `as --fatal-warnings` dry-run (`A001`)
- **Safe auto-fix (`--fix`)**: `asff check --fix` safely fixes all 12 auto-fixable rules (`W001–W004`, `I001`, `P001–P005`, `P007–P008`) in-place with flag-liveness analysis, comment preservation, and post-fix `as --fatal-warnings` verification
- **Smart CLI & token-efficient diagnostics**: defaults to `.`, respects nested `.gitignore` (`--no-ignore` to disable), supports regex filtering (`-m/--match`, `-e/--exclude`), auto-skips non-x86_64/non-GAS dialects (RGBDS, NASM, etc.), and compresses repeated diagnostics via within-file line-range RLE (`114-117 (4x)`) and cross-file template folding
- Verified by the adversarial assembly tests and paired Rust fixtures

## Install / Run

```sh
# Run directly without installing
asmr x asff check
asmrx asff check

# Or install globally to ~/.local/bin/asff
asmr install asff
```

## Usage

```sh
asff check                          # Lint, safety & perf verify `.` (respects .gitignore)
asff check --fix                    # Auto-fix all safely fixable issues (W001-W004, I001, P001-P005, P007-P008)
asff check path/to/file.s           # Verify a specific file or directory
asff check --no-asm                 # Skip `as --fatal-warnings` dry-run pass
asff check --no-ignore              # Ignore .gitignore rules
asff check -m "src/.*\.s$"          # Only check files matching regex
asff check -e "vendor|generated"    # Exclude files/dirs matching regex
asff format                         # Format assembly files in `.` in-place
asff format --check                 # Verify formatting (CI mode, exits 1 if unformatted)
asff rule                           # List all 39 built-in safety, perf & lint rules
```

`asff check` summarizes errors and warnings separately. Both make the command exit with status 1. The stack analysis is conservative when a branch target or stack state cannot be resolved.
It models the `gas_push` and `gas_pop` macros from `gas-macros/stack.inc` in register order.
It also checks `linux_syscall0` through `linux_syscall3` and `std_exit` as their
argument moves followed by a Linux syscall.

For a repeated scan of a known file list, with Python 3.11 or later run `python3 tools/asff-incremental.py file.s another.s`.
The driver caches each file's static diagnostics and exit status. Content, analyzer binary, working
directory, and `asmr.toml` changes invalidate the relevant records. It uses the same checks as
`asff check --no-asm`. Use ordinary `asff check` for GNU assembler validation. GNU assembler
validation runs alongside the static check when process and capture setup are available.

Intentional low-level escape hatch (like Rust `#[allow(...)]`): add `# asff: allow` on the line.

For a function with a known void return ABI, write `.cfi_startproc # asff: returns-void` to tell M001 that `%rax` is scratch at return. This contract applies only within that function.

## Rules (39 Built-in)

| Code | Category | Auto-Fix | Description |
| --- | --- | --- | --- |
| `W001` | Style | `--fix` | Trailing whitespace on line |
| `W002` | Style | `--fix` | Tab character used for indentation (use 4 spaces) |
| `W003` | Style | `--fix` | Windows CRLF (`\r\n`) line ending |
| `W004` | Style | `--fix` | Missing final newline at EOF |
| `N001` | Hygiene | — | `.globl` symbol violates `asmr.toml` `symbol_prefix` |
| `I001` | Hygiene | `--fix` | `.inc` header missing `.ifndef` include guard |
| `S001` | Safety | — | Unbalanced stack pointer (`push`/`pop` or `sub`/`add %rsp`) at `ret` (incl. multi-exit paths) |
| `S002` | Safety | — | Callee-saved register (`%rbx`/`%rbp`/`%r12`–`%r15` & subregs) clobbered, unrestored, or popped out of order |
| `S003` | Safety | — | `_start` returns with `ret` instead of exit syscall (guaranteed `SIGSEGV`) |
| `S004` | Safety | — | `%rcx` or `%r11` read after `syscall` without reload (incl. `rep*`/`loop*` & memory index) |
| `S005` | Safety | — | Bare numeric operand missing `$` immediate prefix (dereferences absolute address) |
| `S006` | Safety | — | `div`/`idiv` without initializing `%rdx` (`xor`/`mov`/`cqto`/`cdq`) |
| `S007` | Safety | — | W^X violation: section has both writable and executable flags (`"awx"`) |
| `S008` | Safety | — | Dangerous, privileged, or 32-bit ABI instruction (`int $0x80`, `hlt`, `cli`, `sti`, `in`/`out`) |
| `S009` | Safety | — | Global function falls through into next `.globl` function without terminator |
| `S010` | Safety | — | Undefined local `.L*` branch target |
| `S011` | Safety | — | `syscall` executed without setting syscall number in `%rax` |
| `S012` | Safety | — | Unmatched `.if`/`.ifdef`/`.ifndef`/`.endif` or `.macro`/`.endm` directive |
| `M001` | Memory Safety | — | Dangling stack pointer returned in `%rax` (use-after-return) |
| `M002` | Memory Safety | — | Stack out-of-bounds write or invalid SysV red-zone access |
| `M003` | Memory Safety | — | Write to immutable `.rodata`/`.text` memory (direct, indirect, `rep`, or `syscall`) |
| `M004` | Memory Safety | — | Null pointer dereference (explicit memory op, `rep` string op, or `syscall`) |
| `M005` | Memory Safety | — | Use-after-free or double-free (`munmap` pointer dereferenced, passed, or freed twice) |
| `M006` | Memory Safety | — | Unchecked syscall / `mmap` return pointer dereference (may be `-errno` / `MAP_FAILED`) |
| `M007` | Memory Safety | — | Read from an uninitialized stack slot. A recognized byte copy is reported as a warning. |
| `M008` | Memory Safety | — | Direction flag (`std`) left set across `call` or `ret` (reverse memory corruption) |
| `M009` | Memory Safety | — | Static buffer out-of-bounds access (`.bss`/`.data`/`.rodata`, bounded ptr, `rep`, `syscall`) |
| `M010` | Memory Safety | — | Stack pointer escapes into global memory (lifetime violation / dangling after return) |
| `M011` | Memory Safety | — | In-place pointer truncation or use of a truncated pointer as an address |
| `M012` | Memory Safety | — | Runtime W^X violation (`mmap`/`mprotect` with `PROT_WRITE \| PROT_EXEC`) |
| `P001` | Performance | `--fix` | Immediate zero move (`movq/movl $0, %reg`) — use `xorl %r32, %r32` (flag-liveness checked) |
| `P002` | Performance | `--fix` | Compare register against `$0` (`cmp* $0, %reg`) — use `test* %reg, %reg` |
| `P003` | Performance | `--fix` | Redundant self-move (`movq %r64, %r64`) |
| `P004` | Performance | `--fix` | No-op `$0` arithmetic/shift (`addq/subq/shlq/shrq/salq/sarq $0, %r64`, flag-liveness checked) |
| `P005` | Performance | `--fix` | Power-of-two immediate multiply (`imulq/imull $2^k, %reg`) — use `shl` (flag-liveness checked) |
| `P006` | Performance | — | Slow legacy/microcoded instruction (`loop*`, `enter`, `jrcxz`/`jecxz`, or memory `xchg`) |
| `P007` | Performance | `--fix` | Zero-offset `leaq (%r64), %r64` — use `movq` (0-cycle mov-elimination) |
| `P008` | Performance | `--fix` | Redundant `jmp` to immediately following label |
| `A001` | Assembler | — | GNU `as --fatal-warnings` syntax, operand width, or encoding verification failed |

ASFF applies the same instruction checks to each destination of
`gas_clear_qwords` as to an individual `movq $0, destination`.
It also checks `gas_save_args` as a sequence of SysV argument register copies
in the order the macro executes them.
It follows both jumps and the fallthrough of `gas_space_tab_branch` and checks
the compared operand.
Both spellings of the gas-macros COMDAT helpers track the generated text or
read-only section for instruction and memory diagnostics.
`gas_tail` is checked as a new text section, a label and a direct jump,
including local target validation.

## Build & Adversarial Tests

```sh
asmr sync
asmr build
./tests/adversarial.sh
python3 tests/rust-negative.py
```

The Rust suite uses `rustc` with the `x86_64-unknown-linux-gnu` target.

- `tests/rust/compile_fail/` checks each rejected Rust program against its expected compiler diagnostic and checks that assembly emission failed.
- `tests/rust/.generated/` holds optimized GAS assembly from the ordinary Rust and `global_asm!` fixtures. The runner verifies both freshly emitted assembly and stored fixtures, including diagnostic severity and clean controls.
- `tests/rust/.asm-input/` holds the literal assembly input from cases rejected by rustc's integrated assembler. The runner checks the same input with `asff`.

To regenerate the stored fixtures, run `python3 tests/rust-negative.py --refresh`. To scan only the stored assembly, run `build/asff check tests/rust/.generated`. The fixture runner never links or executes the test programs.

## License

MIT

## Documentation

[Project documentation](https://asmrsh.github.io/asff/) is generated from the package manifest and assembly source. Run `asmr docs` to open the same reference locally.
