# src/main.s — asff v0.1.0 (Ruff for Assembly: fast linter & formatter in pure x86_64 GAS)
# Powered by: std, clasm, toml

.include "std/syscall.inc"
.include "std/mem.inc"
.include "std/io.inc"
.include "clasm/args.inc"
.include "clasm/ansi.inc"

.section .rodata
str_ver:        .asciz "asff 0.5.0 (x86_64-linux, pure x86_64 assembly, zero libc)\n"
str_help:
    .ascii "asff 0.5.0 — Rust-grade static memory safety verifier, linter & formatter for x86_64 assembly\n"
    .ascii "Powered by std, clasm, toml (100% pure x86_64 assembly, zero libc)\n\n"
    .ascii "USAGE:\n"
    .ascii "  asff check [opts] [path]     Lint & safety-verify .s/.inc/.asm files (default: .)\n"
    .ascii "  asff format [opts] [path]    Format assembly files (default: .)\n"
    .ascii "  asff rule                    List all 31 built-in safety & lint rules\n"
    .ascii "  asff --version | --help      Show version or help\n\n"
    .ascii "OPTIONS:\n"
    .ascii "  --check                      Verify formatting without modifying files (format)\n"
    .ascii "  --no-asm                     Skip GNU `as --fatal-warnings` check (check)\n"
    .ascii "  --no-ignore                  Do not respect .gitignore rules\n"
    .ascii "  -m, --match <regex>          Only process files whose path matches <regex>\n"
    .asciz "  -e, --exclude <regex>        Skip files/dirs whose path matches <regex>\n"

str_rules:
    .ascii "Built-in asff rules (31 total — inline suppress with `# asff: allow`):\n"
    .ascii "  [Style & Hygiene]\n"
    .ascii "  W001  Trailing whitespace on line\n"
    .ascii "  W002  Tab character used for indentation (use 4 spaces)\n"
    .ascii "  W003  Windows CRLF (\\r\\n) line ending\n"
    .ascii "  W004  Missing final newline at EOF\n"
    .ascii "  N001  .globl symbol violates asmr.toml symbol_prefix\n"
    .ascii "  I001  .inc header missing .ifndef include guard\n"
    .ascii "  [Static Safety & ABI Verifier]\n"
    .ascii "  S001  Unbalanced stack pointer (push/pop or sub/add %rsp) at ret\n"
    .ascii "  S002  Callee-saved register clobbered without save/restore or mismatched pop order\n"
    .ascii "  S003  _start returns with `ret` instead of exit syscall (guaranteed SIGSEGV)\n"
    .ascii "  S004  %rcx or %r11 read after `syscall` without reload (kernel clobbers both)\n"
    .ascii "  S005  Bare numeric operand missing `$` prefix (dereferences absolute address)\n"
    .ascii "  S006  div/idiv without initializing %rdx (SIGFPE / silent garbage)\n"
    .ascii "  S007  W^X violation: section has both writable and executable flags (\"awx\")\n"
    .ascii "  S008  Dangerous/privileged or 32-bit ABI instruction (int $0x80, hlt, cli, sti, in/out)\n"
    .ascii "  S009  Global function falls through into next global function without terminator\n"
    .ascii "  S010  Undefined local .L* branch target\n"
    .ascii "  S011  syscall executed without setting syscall number in %rax\n"
    .ascii "  S012  Unmatched .if/.ifdef/.ifndef/.endif or .macro/.endm directive\n"
    .ascii "  [Memory Safety Verifier (Rust-grade)]\n"
    .ascii "  M001  Dangling stack pointer returned in %rax (use-after-return)\n"
    .ascii "  M002  Stack buffer out-of-bounds write, return-address clobber, or red-zone access\n"
    .ascii "  M003  Write to immutable .rodata/.text memory (direct, indirect, rep, or syscall)\n"
    .ascii "  M004  Null pointer dereference (explicit memory op, rep string op, or syscall)\n"
    .ascii "  M005  Use-after-free or double-free (munmap pointer dereferenced, passed, or freed twice)\n"
    .ascii "  M006  Unchecked syscall / mmap return pointer dereference (may be -errno / MAP_FAILED)\n"
    .ascii "  M007  Read from uninitialized stack slot (allocated via subq $N, %rsp)\n"
    .ascii "  M008  Direction flag (`std`) left set across `call` or `ret` (reverse memory corruption)\n"
    .ascii "  M009  Static buffer out-of-bounds access (.bss/.data/.rodata, bounded ptr, rep, syscall)\n"
    .ascii "  M010  Stack pointer escapes into global memory (lifetime violation / dangling after return)\n"
    .ascii "  M011  32-bit operation truncates 64-bit pointer (chops upper 32 address bits)\n"
    .ascii "  M012  Runtime W^X violation (`mmap`/`mprotect` with `PROT_WRITE | PROT_EXEC`)\n"
    .ascii "  [Assembler Verification]\n"
    .asciz "  A001  GNU `as --fatal-warnings` syntax/operand/encoding verification failed\n"

cmd_check:      .asciz "check"
cmd_format:     .asciz "format"
cmd_rule:       .asciz "rule"
cmd_v1:         .asciz "--version"
cmd_v2:         .asciz "-V"
cmd_h1:         .asciz "--help"
cmd_h2:         .asciz "-h"
str_bad_cmd:    .asciz "unknown command (run `asff --help`)"

.section .bss
.globl asff_g_argc
asff_g_argc:    .space 8
.globl asff_g_argv
asff_g_argv:    .space 8
.globl asff_g_envp
asff_g_envp:    .space 8

.text
.globl _start
_start:
    clasm_parse_argc_argv
    movq  %rdi, asff_g_argc(%rip)
    movq  %rsi, asff_g_argv(%rip)
    movq  %rdx, asff_g_envp(%rip)

    cmpq  $2, %rdi
    jl    .Lhelp

    movq  8(%rsi), %r12

    movq  %r12, %rdi
    leaq  cmd_v1(%rip), %rsi
    call  clasm_streq
    testl %eax, %eax
    jnz   .Lver

    movq  %r12, %rdi
    leaq  cmd_v2(%rip), %rsi
    call  clasm_streq
    testl %eax, %eax
    jnz   .Lver

    movq  %r12, %rdi
    leaq  cmd_h1(%rip), %rsi
    call  clasm_streq
    testl %eax, %eax
    jnz   .Lhelp

    movq  %r12, %rdi
    leaq  cmd_h2(%rip), %rsi
    call  clasm_streq
    testl %eax, %eax
    jnz   .Lhelp

    movq  %r12, %rdi
    leaq  cmd_rule(%rip), %rsi
    call  clasm_streq
    testl %eax, %eax
    jnz   .Lrule

    movq  %r12, %rdi
    leaq  cmd_check(%rip), %rsi
    call  clasm_streq
    testl %eax, %eax
    jnz   .Lcheck

    movq  %r12, %rdi
    leaq  cmd_format(%rip), %rsi
    call  clasm_streq
    testl %eax, %eax
    jnz   .Lformat

    leaq  str_bad_cmd(%rip), %rdi
    call  clasm_print_err
    std_exit $2

.Lver:
    leaq  str_ver(%rip), %rdi
    call  std_print
    std_exit $0

.Lhelp:
    leaq  str_help(%rip), %rdi
    call  std_print
    std_exit $0

.Lrule:
    leaq  str_rules(%rip), %rdi
    call  std_print
    std_exit $0

.Lcheck:
    call  asff_run_check
    movq  %rax, %rdi
    movq  $STD_SYS_EXIT, %rax
    syscall

.Lformat:
    call  asff_run_format
    movq  %rax, %rdi
    movq  $STD_SYS_EXIT, %rax
    syscall
