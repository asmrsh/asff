# `asff`

> **An extremely fast assembly linter and code formatter — Ruff for Assembly, written in 100% pure x86_64 assembly (zero libc).**

- **~18 KB static ELF binary** (`ld -nostdlib -static`, built with [`asmr`](https://github.com/asmrsh/asmr))
- Powered by [`asmr-std`](https://github.com/asmrsh/asmr-std), [`clasm`](https://github.com/asmrsh/clasm), and [`asm-toml`](https://github.com/asmrsh/asm-toml) from [`asmr-index`](https://asmrsh.github.io/asmr-index/)
- Reads `asmr.toml` automatically to enforce `symbol_prefix` hygiene across `.globl` exports

## Usage

```sh
asff check                   # Lint src/ and include/
asff check path/to/file.s    # Lint a specific file or directory
asff format                  # Format assembly files in-place
asff format --check          # Verify formatting (CI mode, exits 1 if unformatted)
asff rule                    # List built-in lint rules
```

## Rules

| Code | Description |
| --- | --- |
| `W001` | Trailing whitespace on line |
| `W002` | Tab character used for indentation (use 4 spaces) |
| `W003` | Windows CRLF (`\r\n`) line ending |
| `W004` | Missing final newline at EOF |
| `N001` | `.globl` symbol violates `asmr.toml` `symbol_prefix` |
| `I001` | `.inc` header missing `.ifndef` include guard |

## Build with `asmr`

```sh
asmr sync
asmr build
.asmr/build/asff --version
```

## License

MIT
