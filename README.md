# `asff`

> **Rust-grade static safety verifier, linter & formatter for x86_64 assembly — Ruff for Assembly, written in 100% pure x86_64 assembly (zero libc).**

- **~31 KB static ELF binary** (`ld -nostdlib -static`, built with [`asmr`](https://github.com/asmrsh/asmr))
- Powered by [`std`](https://github.com/asmrsh/std), [`clasm`](https://github.com/asmrsh/clasm), and [`toml`](https://github.com/asmrsh/toml) from [`asmr-index`](https://asmrsh.github.io/asmr-index/)
- **3-layer verification**: style & namespace hygiene (`W001–W004`, `N001`, `I001`) + static safety & ABI verifier (`S001–S012`) + GNU `as --fatal-warnings` dry-run (`A001`)
- Verified by a 38-case adversarial red-team torture suite (`./tests/adversarial.sh`)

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
asff check                   # Lint & safety-verify src/ and include/
asff check path/to/file.s    # Verify a specific file or directory
asff check --no-asm file.s   # Skip `as --fatal-warnings` dry-run pass
asff format                  # Format assembly files in-place
asff format --check          # Verify formatting (CI mode, exits 1 if unformatted)
asff rule                    # List all 19 built-in safety & lint rules
```

Intentional low-level escape hatch (like Rust `#[allow(...)]`): add `# asff: allow` on the line.

## Rules (19 Built-in)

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
