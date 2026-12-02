# `asff`

> **Rust-grade static safety verifier, linter & formatter for x86_64 assembly — Ruff for Assembly, written in 100% pure x86_64 assembly (zero libc).**

- **~42 KB static ELF binary** (`ld -nostdlib -static`, built with [`asmr`](https://github.com/asmrsh/asmr))
- Powered by [`std`](https://github.com/asmrsh/std), [`clasm`](https://github.com/asmrsh/clasm), and [`toml`](https://github.com/asmrsh/toml) from [`asmr-index`](https://asmrsh.github.io/asmr-index/)
- **4-layer verification**: style & namespace hygiene (`W001–W004`, `N001`, `I001`) + static safety & ABI verifier (`S001–S012`) + Rust-grade memory safety verifier (`M001–M012`) + GNU `as --fatal-warnings` dry-run (`A001`)
- **Smart CLI & token-efficient diagnostics**: defaults to `.`, respects nested `.gitignore` (`--no-ignore` to disable), supports regex filtering (`-m/--match`, `-e/--exclude`), auto-skips non-x86_64/non-GAS dialects (RGBDS, NASM, etc.), and compresses repeated diagnostics via within-file line-range RLE (`114-117 (4x)`) and cross-file template folding
- Verified by a 94-case adversarial red-team torture suite (`./tests/adversarial.sh`)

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
asff check                          # Lint & safety-verify `.` (respects .gitignore)
asff check path/to/file.s           # Verify a specific file or directory
asff check --no-asm                 # Skip `as --fatal-warnings` dry-run pass
asff check --no-ignore              # Ignore .gitignore rules
asff check -m "src/.*\.s$"          # Only check files matching regex
asff check -e "vendor|generated"    # Exclude files/dirs matching regex
asff format                         # Format assembly files in `.` in-place
asff format --check                 # Verify formatting (CI mode, exits 1 if unformatted)
asff rule                           # List all 31 built-in safety & lint rules
```

Intentional low-level escape hatch (like Rust `#[allow(...)]`): add `# asff: allow` on the line.

## Rules (31 Built-in)

| Code | Category | Description |
| --- | --- | --- |
| `W001` | Style | Trailing whitespace on line |
| `W002` | Style | Tab character used for indentation (use 4 spaces) |
| `W003` | Style | Windows CRLF (`\r\n`) line ending |
| `W004` | Style | Missing final newline at EOF |
| `N001` | Hygiene | `.globl` symbol violates `asmr.toml` `symbol_prefix` |
| `I001` | Hygiene | `.inc` header missing `.ifndef` include guard |
| `S001` | Safety | Unbalanced stack pointer (`push`/`pop` or `sub`/`add %rsp`) at `ret` (incl. multi-exit paths) |
| `S002` | Safety | Callee-saved register (`%rbx`/`%rbp`/`%r12`–`%r15` & subregs) clobbered, unrestored, or popped out of order |
| `S003` | Safety | `_start` returns with `ret` instead of exit syscall (guaranteed `SIGSEGV`) |
| `S004` | Safety | `%rcx` or `%r11` read after `syscall` without reload (incl. `rep*`/`loop*` & memory index) |
| `S005` | Safety | Bare numeric operand missing `$` immediate prefix (dereferences absolute address) |
| `S006` | Safety | `div`/`idiv` without initializing `%rdx` (`xor`/`mov`/`cqto`/`cdq`) |
| `S007` | Safety | W^X violation: section has both writable and executable flags (`"awx"`) |
| `S008` | Safety | Dangerous, privileged, or 32-bit ABI instruction (`int $0x80`, `hlt`, `cli`, `sti`, `in`/`out`) |
| `S009` | Safety | Global function falls through into next `.globl` function without terminator |
| `S010` | Safety | Undefined local `.L*` branch target |
| `S011` | Safety | `syscall` executed without setting syscall number in `%rax` |
| `S012` | Safety | Unmatched `.if`/`.ifdef`/`.ifndef`/`.endif` or `.macro`/`.endm` directive |
| `M001` | Memory Safety | Dangling stack pointer returned in `%rax` (use-after-return) |
| `M002` | Memory Safety | Stack buffer out-of-bounds write, return-address clobber, or red-zone access |
| `M003` | Memory Safety | Write to immutable `.rodata`/`.text` memory (direct, indirect, `rep`, or `syscall`) |
| `M004` | Memory Safety | Null pointer dereference (explicit memory op, `rep` string op, or `syscall`) |
| `M005` | Memory Safety | Use-after-free or double-free (`munmap` pointer dereferenced, passed, or freed twice) |
| `M006` | Memory Safety | Unchecked syscall / `mmap` return pointer dereference (may be `-errno` / `MAP_FAILED`) |
| `M007` | Memory Safety | Read from uninitialized stack slot (allocated via `subq $N, %rsp`) |
| `M008` | Memory Safety | Direction flag (`std`) left set across `call` or `ret` (reverse memory corruption) |
| `M009` | Memory Safety | Static buffer out-of-bounds access (`.bss`/`.data`/`.rodata`, bounded ptr, `rep`, `syscall`) |
| `M010` | Memory Safety | Stack pointer escapes into global memory (lifetime violation / dangling after return) |
| `M011` | Memory Safety | 32-bit operation truncates 64-bit pointer (chops upper 32 address bits) |
| `M012` | Memory Safety | Runtime W^X violation (`mmap`/`mprotect` with `PROT_WRITE \| PROT_EXEC`) |
| `A001` | Assembler | GNU `as --fatal-warnings` syntax, operand width, or encoding verification failed |

## Build & Adversarial Tests

```sh
asmr sync
asmr build
./tests/adversarial.sh
```

## License

MIT

## Documentation

[Project documentation](https://asmrsh.github.io/asff/) is generated from the package manifest and assembly source. Run `asmr docs` to open the same reference locally.
