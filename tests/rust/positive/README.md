# Rust positive and negative pairs

Run from the repository root after building asff.

```sh
python3 tests/rust-negative.py
python3 tests/rust-positive.py
```

Every file in `compile_pass/` has a counterpart at the same relative path in
`../compile_fail/`. The cases in `embedded_asm.rs` and `native.rs` use the
same case names as the corresponding analyzer fixtures one directory up.

The positive runner compiles with `-Copt-level=3 -Dwarnings`, scans the emitted
GAS assembly with asff, and reports errors separately from performance
warnings. The fixtures are never linked or run. Pass `--save` to write missing
snapshots in `.generated/`. Existing snapshots are preserved. Either script
accepts `--rustc` and `--asff` to select a toolchain and analyzer binary.

## Additional M001 pair

In `pairs/void_stack_scratch/`, the valid function returns unit. Its optimized
assembly can retain a local address in `%rax` as scratch state. The invalid
function returns a pointer to its own parameter after storing and reloading the
pointer from a stack slot. A scan should accept the valid file and report M001
on the invalid file. The runner reads `valid.abi` as the declared void-return
symbol and adds the contract to the fresh assembly before linting. The original
snapshots are kept as emitted. The runner exits with status 1 if either
expectation fails.
