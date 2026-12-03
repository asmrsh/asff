# src/engine.s — Pure x86_64 assembly linter & formatter engine for asff
# Rules: W001, W002, W003, W004, N001, I001

.include "std/syscall.inc"
.include "std/mem.inc"
.include "std/io.inc"
.include "std/proc.inc"
.include "clasm/args.inc"
.include "clasm/ansi.inc"
.include "toml/toml.inc"

.section .rodata
fn_toml:         .asciz "asmr.toml"
sec_pkg:         .asciz "package"
key_pfx:         .asciz "symbol_prefix"
key_kind:        .asciz "kind"
val_bin:         .asciz "bin"
dir_dot:         .asciz "."
dir_build:       .asciz "build"
str_slash:       .asciz "/"
str_colon:       .asciz ":"
str_comma:       .asciz ","
str_dash:        .asciz "-"
str_lparen:      .asciz " ("
str_rparen:      .asciz "x)"
str_more_a:      .asciz " (+"
str_more_b:      .asciz " more)"
str_sum_a:       .asciz "  ... and "
str_sum_b:       .asciz " more file(s) ("
str_nl:          .asciz "\n"
str_flag_chk:    .asciz "--check"
str_flag_fix:    .asciz "--fix"
str_flag_noasm:  .asciz "--no-asm"
str_flag_noign:  .asciz "--no-ignore"
str_flag_match:  .asciz "--match"
str_flag_m:      .asciz "-m"
str_flag_excl:   .asciz "--exclude"
str_flag_e:      .asciz "-e"
str_note_dial_a: .asciz "  note: skipped "
str_note_dial_b: .asciz " non-x86_64/non-GAS file(s) (unsupported dialect)\n"
path_as:         .asciz "/usr/bin/as"
as_log_name:     .asciz "asff assembler diagnostics"
arg_fatal:       .asciz "--fatal-warnings"
arg_dash_I:      .asciz "-I"
arg_inc_dir:     .asciz ".asmr/include"
arg_dash_o:      .asciz "-o"
arg_devnull:     .asciz "/dev/null"
msg_fix_write:   .asciz ": could not write automatic fixes\n"
msg_a001:        .asciz ": \033[31mA001\033[0m assembler verification failed (`as --fatal-warnings`)\n"

str_globl:       .asciz ".globl"
str_global:      .asciz ".global"
str_ifndef:      .asciz ".ifndef"
str_start:       .asciz "_start"

msg_w001:        .asciz ": \033[33mW001\033[0m trailing whitespace\n"
msg_w002:        .asciz ": \033[33mW002\033[0m tab character in indentation (use 4 spaces)\n"
msg_w003:        .asciz ": \033[33mW003\033[0m Windows CRLF line ending\n"
msg_w004:        .asciz ": \033[33mW004\033[0m missing final newline at EOF\n"
msg_n001_a:      .asciz ": \033[31mN001\033[0m global symbol `"
msg_n001_b:      .asciz "` does not match symbol_prefix `"
msg_n001_c:      .asciz "`\n"
msg_i001:        .asciz ": \033[33mI001\033[0m .inc header missing .ifndef include guard\n"

msg_all_ok:      .asciz "All checks passed! ("
msg_files_end:   .asciz " file(s) checked)"
msg_found_a:     .asciz "Found "
msg_found_b:     .asciz " error(s), "
msg_found_warn:  .asciz " warning(s) in "
msg_warn_prefix: .asciz "\033[33m!\033[0m "
msg_check_nl:    .asciz "\n"
msg_found_c:     .asciz " file(s)"

msg_fmt_clean:   .asciz "All files already formatted ("
msg_fmt_done:    .asciz "Formatted "
msg_fmt_need:    .asciz "Would reformat: "
msg_fmt_of:      .asciz " file(s) reformatted"
msg_fix_a:       .asciz "Fixed "
msg_fix_b:       .asciz " issue(s) in "
msg_fix_c:       .asciz " file(s)"

.section .bss
eng_toml_buf:    .space 65536
eng_file_buf:    .space 262144
eng_out_buf:     .space 262144
eng_stat_buf:    .space 144
eng_cur_buf:     .space 8
eng_cur_cap:     .space 8
eng_out_ptr:     .space 8
eng_out_cap:     .space 8
eng_prefix:      .space 64
eng_is_bin:      .space 8
eng_mode:        .space 8     # 0=check, 1=format, 2=format --check
eng_fix:         .space 8
eng_fixed_cnt:   .space 8
eng_fixed_files: .space 8
eng_no_asm:      .space 8
eng_no_ignore:   .space 8
eng_match_rx:    .space 8
eng_exclude_rx:  .space 8
eng_skipped_dial:.space 8
eng_files:       .space 8
.globl asff_eng_errors
asff_eng_errors:
eng_errors:      .space 8
eng_warnings:    .space 8
eng_reformatted: .space 8
eng_num_buf:     .space 32
eng_sym_buf:     .space 128
eng_msg_buf:     .space 512
eng_as_argv:     .space 80
eng_as_log_buf:  .space 4096
eng_dent_buf:    .space 8192
eng_path_stack:  .space 8192  # up to 8 nested dirs * 1024

# Diagnostic template-grouping + line-range RLE engine
# Per-file slot (128B each, 64 slots = 8192B):
#   +0: msg_ptr (8B), +8: total_cnt (8B), +16: range_cnt (8B, max 5),
#   +24: overflow_cnt (8B), +32..111: 5 * (start:8B, end:8B)
diag_path:       .space 8
diag_slot_cnt:   .space 8
diag_slots:      .space 8192

# Cross-file global template summary (32B each, 64 slots = 2048B):
#   +0: msg_ptr (8B), +8: file_cnt (8B), +16: supp_files (8B), +24: supp_hits (8B)
diag_glob_cnt:   .space 8
diag_glob_tbl:   .space 2048

.text

# Load symbol_prefix & kind from asmr.toml if present
asff_load_config:
    movb  $0, eng_prefix(%rip)
    movq  $0, eng_is_bin(%rip)

    leaq  fn_toml(%rip), %rdi
    leaq  eng_toml_buf(%rip), %rsi
    movq  $65536, %rdx
    call  std_read_file
    testq %rax, %rax
    jl    1f

    leaq  eng_toml_buf(%rip), %rdi
    leaq  sec_pkg(%rip), %rsi
    leaq  key_pfx(%rip), %rdx
    leaq  eng_prefix(%rip), %rcx
    movq  $64, %r8
    call  toml_get

    leaq  eng_toml_buf(%rip), %rdi
    leaq  sec_pkg(%rip), %rsi
    leaq  key_kind(%rip), %rdx
    leaq  eng_sym_buf(%rip), %rcx
    movq  $32, %r8
    call  toml_get
    testl %eax, %eax
    jz    1f
    leaq  eng_sym_buf(%rip), %rdi
    leaq  val_bin(%rip), %rsi
    call  std_streq
    movq  %rax, eng_is_bin(%rip)
1:
    ret

# Check if filename (rdi) ends with .s, .inc, or .asm -> rax = 1/0 (2 if .inc)
asff_is_asm_file:
    pushq %rbx
    movq  %rdi, %rbx
    leaq  asff_ext_s(%rip), %rsi
    call  mem_ends_with
    testl %eax, %eax
    jnz   .Liaf_one
    movq  %rbx, %rdi
    leaq  asff_ext_inc(%rip), %rsi
    call  mem_ends_with
    testl %eax, %eax
    jnz   .Liaf_two
    movq  %rbx, %rdi
    leaq  asff_ext_asm(%rip), %rsi
    call  mem_ends_with
    testl %eax, %eax
    jnz   .Liaf_one
    xorl  %eax, %eax
    popq  %rbx
    ret
.Liaf_one:
    movl  $1, %eax
    popq  %rbx
    ret
.Liaf_two:
    movl  $2, %eax
    popq  %rbx
    ret
.section .rodata
asff_ext_s:   .asciz ".s"
asff_ext_inc: .asciz ".inc"
asff_ext_asm: .asciz ".asm"
.text

# Print u64 in %rdi as decimal
asff_print_u64:
    leaq  eng_num_buf(%rip), %rsi
    call  std_u64_to_dec
    leaq  eng_num_buf(%rip), %rdi
    jmp   std_print

# Print "<path>:<line>" helper (rdi=path, rsi=line)
.globl asff_print_loc
asff_print_loc:
    pushq %rsi
    call  std_print
    leaq  str_colon(%rip), %rdi
    call  std_print
    popq  %rdi
    jmp   asff_print_u64

# Reset cross-file template summary table (called once per `asff check` run)
asff_diag_init_run:
    movq  $0, diag_glob_cnt(%rip)
    movq  $0, diag_slot_cnt(%rip)
    ret

# Reset per-file template table: rdi = path
asff_diag_reset:
    movq  %rdi, diag_path(%rip)
    movq  $0, diag_slot_cnt(%rip)
    ret

# Record one diagnostic with automatic template grouping & line-range RLE:
#   rdi = lineno, rsi = static msg_ptr
.globl asff_diag_warn
asff_diag_warn:
    incq  eng_warnings(%rip)
    jmp   .Ldiag_group

.globl asff_diag_emit
asff_diag_emit:
    incq  eng_errors(%rip)
.Ldiag_group:
    leaq  diag_slots(%rip), %r8
    movq  diag_slot_cnt(%rip), %rcx
    xorq  %r9, %r9
1:
    cmpq  %rcx, %r9
    jge   2f
    cmpq  %rsi, 0(%r8)
    je    3f
    addq  $128, %r8
    incq  %r9
    jmp   1b
2:
    # New template slot
    cmpq  $64, %rcx
    jge   .Lde_fallback
    movq  %rsi, 0(%r8)
    movq  $1, 8(%r8)
    movq  $1, 16(%r8)
    movq  $0, 24(%r8)
    movq  %rdi, 32(%r8)
    movq  %rdi, 40(%r8)
    incq  diag_slot_cnt(%rip)
    ret
3:
    # Existing template slot in %r8
    incq  8(%r8)
    movq  16(%r8), %rcx
    decq  %rcx
    shlq  $4, %rcx
    movq  40(%r8,%rcx,1), %rax
    cmpq  %rax, %rdi
    je    .Lde_done
    leaq  1(%rax), %rdx
    cmpq  %rdx, %rdi
    jne   4f
    movq  %rdi, 40(%r8,%rcx,1)
    ret
4:
    movq  16(%r8), %rcx
    cmpq  $5, %rcx
    jge   5f
    movq  %rcx, %rdx
    shlq  $4, %rdx
    movq  %rdi, 32(%r8,%rdx,1)
    movq  %rdi, 40(%r8,%rdx,1)
    incq  16(%r8)
    ret
5:
    incq  24(%r8)
.Lde_done:
    ret
.Lde_fallback:
    pushq %rsi
    movq  %rdi, %rsi
    movq  diag_path(%rip), %rdi
    call  asff_print_loc
    popq  %rdi
    jmp   std_print

# Flush compressed diagnostics for the current file (and fold cross-file repeats)
asff_diag_flush:
    pushq %rbx
    pushq %r12
    pushq %r13
    pushq %r14
    pushq %r15

    leaq  diag_slots(%rip), %r12
    movq  diag_slot_cnt(%rip), %r13
    xorq  %r14, %r14

.Ldf_loop:
    cmpq  %r13, %r14
    jge   .Ldf_done

    # Register/update template in cross-file global table
    movq  0(%r12), %rsi
    leaq  diag_glob_tbl(%rip), %rbx
    movq  diag_glob_cnt(%rip), %rcx
    xorq  %rdx, %rdx
1:
    cmpq  %rcx, %rdx
    jge   2f
    cmpq  %rsi, 0(%rbx)
    je    3f
    addq  $32, %rbx
    incq  %rdx
    jmp   1b
2:
    cmpq  $64, %rcx
    jge   .Ldf_print
    movq  %rsi, 0(%rbx)
    movq  $0, 8(%rbx)
    movq  $0, 16(%rbx)
    movq  $0, 24(%rbx)
    incq  diag_glob_cnt(%rip)
3:
    incq  8(%rbx)
    cmpq  $5, 8(%rbx)
    jle   .Ldf_print
    incq  16(%rbx)
    movq  8(%r12), %rax
    addq  %rax, 24(%rbx)
    jmp   .Ldf_next

.Ldf_print:
    movq  diag_path(%rip), %rdi
    call  std_print
    leaq  str_colon(%rip), %rdi
    call  std_print

    xorq  %r15, %r15
.Ldf_rloop:
    cmpq  16(%r12), %r15
    jge   .Ldf_rafter
    testq %r15, %r15
    jz    1f
    leaq  str_comma(%rip), %rdi
    call  std_print
1:
    movq  %r15, %rax
    shlq  $4, %rax
    movq  32(%r12,%rax,1), %rdi
    movq  40(%r12,%rax,1), %rbx
    call  asff_print_u64
    movq  %r15, %rax
    shlq  $4, %rax
    cmpq  32(%r12,%rax,1), %rbx
    jle   2f
    leaq  str_dash(%rip), %rdi
    call  std_print
    movq  %rbx, %rdi
    call  asff_print_u64
2:
    incq  %r15
    jmp   .Ldf_rloop

.Ldf_rafter:
    cmpq  $0, 24(%r12)
    jle   1f
    leaq  str_more_a(%rip), %rdi
    call  std_print
    movq  24(%r12), %rdi
    call  asff_print_u64
    leaq  str_more_b(%rip), %rdi
    call  std_print
    jmp   2f
1:
    cmpq  $1, 8(%r12)
    jle   2f
    leaq  str_lparen(%rip), %rdi
    call  std_print
    movq  8(%r12), %rdi
    call  asff_print_u64
    leaq  str_rparen(%rip), %rdi
    call  std_print
2:
    movq  0(%r12), %rdi
    call  std_print

.Ldf_next:
    addq  $128, %r12
    incq  %r14
    jmp   .Ldf_loop

.Ldf_done:
    movq  $0, diag_slot_cnt(%rip)
    popq  %r15
    popq  %r14
    popq  %r13
    popq  %r12
    popq  %rbx
    ret

# Print cross-file suppressed template summaries at end of `asff check`
asff_diag_flush_summary:
    pushq %r12
    pushq %r13
    pushq %r14

    leaq  diag_glob_tbl(%rip), %r12
    movq  diag_glob_cnt(%rip), %r13
    xorq  %r14, %r14
1:
    cmpq  %r13, %r14
    jge   3f
    cmpq  $0, 16(%r12)
    jle   2f
    leaq  str_sum_a(%rip), %rdi
    call  std_print
    movq  16(%r12), %rdi
    call  asff_print_u64
    leaq  str_sum_b(%rip), %rdi
    call  std_print
    movq  24(%r12), %rdi
    call  asff_print_u64
    leaq  str_rparen(%rip), %rdi
    call  std_print
    movq  0(%r12), %rdi
    call  std_print
2:
    addq  $32, %r12
    incq  %r14
    jmp   1b
3:
    popq  %r14
    popq  %r13
    popq  %r12
    ret

# Detect non-x86_64 / non-GAS assembly dialect (RGBDS, NASM, Z80, ARM, etc.)
#   rdi = buf, rsi = len -> rax = 1 (unsupported non-GAS) / 0 (GAS x86_64)
asff_detect_non_gas:
    pushq %rbp
    pushq %rbx
    pushq %r12
    pushq %r13
    pushq %r14
    pushq %r15

    movq  %rdi, %r12           # cursor
    # Cap scan to first 8192 bytes for O(1) speed
    cmpq  $8192, %rsi
    jle   1f
    movq  $8192, %rsi
1:
    leaq  (%rdi,%rsi,1), %r13  # end
    xorq  %r14, %r14           # gas_score
    xorq  %r15, %r15           # foreign_score

.Ldng_line:
    cmpq  %r13, %r12
    jge   .Ldng_done

    # Find end of line -> %rbx
    movq  %r12, %rbx
2:
    cmpq  %r13, %rbx
    jge   3f
    cmpb  $'\n', (%rbx)
    je    3f
    incq  %rbx
    jmp   2b
3:
    # Skip leading whitespace -> %rbp
    movq  %r12, %rbp
4:
    cmpq  %rbx, %rbp
    jge   .Ldng_next
    movzbl (%rbp), %eax
    cmpl  $' ', %eax
    je    41f
    cmpl  $'\t', %eax
    jne   5f
41:
    incq  %rbp
    jmp   4b
5:
    # Leading ';' comment -> strong non-GAS signal
    cmpb  $';', (%rbp)
    jne   6f
    addq  $2, %r15
    jmp   .Ldng_next
6:
    # Leading '#' comment -> neutral/GAS
    cmpb  $'#', (%rbp)
    je    .Ldng_next

    # Leading '.' -> check GAS directives
    cmpb  $'.', (%rbp)
    jne   7f
    movq  %rbp, %rdi
    leaq  dng_gas_tbl(%rip), %rsi
    call  asff_match_prefix_tbl
    testl %eax, %eax
    jz    7f
    addq  $2, %r14
    jmp   .Ldng_scan_chars
7:
    # Check RGBDS / Intel / Z80 keywords at start of line
    movq  %rbp, %rdi
    leaq  dng_for_tbl(%rip), %rsi
    call  asff_match_prefix_tbl
    testl %eax, %eax
    jz    .Ldng_scan_chars
    addq  $2, %r15

.Ldng_scan_chars:
    # Scan line tokens for AT&T '%r'/'%e'/'%x' regs vs RGBDS '::' / inline ';'
    movq  %rbp, %rcx
8:
    cmpq  %rbx, %rcx
    jge   .Ldng_next
    movzbl (%rcx), %eax
    cmpl  $'#', %eax
    je    .Ldng_next
    cmpl  $'%', %eax
    jne   81f
    leaq  1(%rcx), %rdx
    cmpq  %rbx, %rdx
    jge   82f
    movzbl (%rdx), %edx
    cmpl  $'r', %edx
    je    80f
    cmpl  $'e', %edx
    je    80f
    cmpl  $'x', %edx
    jne   82f
80:
    addq  $2, %r14
    jmp   82f
81:
    cmpl  $':', %eax
    jne   82f
    leaq  1(%rcx), %rdx
    cmpq  %rbx, %rdx
    jge   82f
    cmpb  $':', (%rdx)
    jne   82f
    addq  $2, %r15
82:
    incq  %rcx
    jmp   8b

.Ldng_next:
    movq  %rbx, %r12
    cmpq  %r13, %r12
    jge   .Ldng_done
    incq  %r12
    jmp   .Ldng_line

.Ldng_done:
    xorq  %rax, %rax
    cmpq  %r14, %r15
    jle   9f
    movq  $1, %rax
9:
    popq  %r15
    popq  %r14
    popq  %r13
    popq  %r12
    popq  %rbx
    popq  %rbp
    ret

# Helper: check if string %rdi starts with any NUL-separated prefix in %rsi (double-NUL terminated)
asff_match_prefix_tbl:
    pushq %r12
    pushq %r13
    movq  %rdi, %r12
    movq  %rsi, %r13
1:
    cmpb  $0, (%r13)
    je    2f
    movq  %r12, %rdi
    movq  %r13, %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   3f
    movq  %r13, %rdi
    call  std_strlen
    leaq  1(%r13,%rax,1), %r13
    jmp   1b
2:
    xorl  %eax, %eax
3:
    popq  %r13
    popq  %r12
    ret

.section .rodata
dng_gas_tbl:
    .asciz ".text"
    .asciz ".data"
    .asciz ".bss"
    .asciz ".rodata"
    .asciz ".section"
    .asciz ".globl"
    .asciz ".global"
    .asciz ".extern"
    .asciz ".include"
    .asciz ".ifndef"
    .asciz ".endif"
    .asciz ".equ"
    .asciz ".macro"
    .asciz ".endm"
    .asciz ".asciz"
    .asciz ".ascii"
    .asciz ".space"
    .asciz ".quad"
    .asciz ".long"
    .asciz ".byte"
    .asciz ".word"
    .asciz ".align"
    .asciz ".p2align"
    .byte  0

dng_for_tbl:
    .asciz "SECTION "
    .asciz "section "
    .asciz "INCLUDE "
    .asciz "include "
    .asciz "INCBIN "
    .asciz "EXPORT "
    .asciz "DEF "
    .asciz "def "
    .asciz "EQU "
    .asciz "MACRO"
    .asciz "ENDM"
    .asciz "ENDC"
    .asciz "IF "
    .asciz "if !def("
    .asciz "if def("
    .asciz "ASSERT "
    .asciz "CHARMAP "
    .asciz "db "
    .asciz "dw "
    .asciz "dl "
    .asciz "ds "
    .asciz "ld "
    .asciz "ldh "
    .asciz "jr "
    .asciz "jp "
    .asciz "cp "
    .asciz "rst "
    .asciz "reti"
    .asciz "global "
    .asciz "extern "
    .asciz "bits "
    .byte  0

.text

# Load full file into eng_cur_buf (static eng_file_buf if <= 256KB, else mmap).
# rdi = path -> rax = bytes read (or <0 on error)
eng_load_file:
    pushq %r12
    pushq %r13
    movq  %rdi, %r12
    leaq  eng_file_buf(%rip), %rax
    movq  %rax, eng_cur_buf(%rip)
    movq  $0, eng_cur_cap(%rip)
    movq  $262144, %r13

    # stat(path, &eng_stat_buf) — st_size at offset 48
    movq  $STD_SYS_STAT, %rax
    movq  %r12, %rdi
    leaq  eng_stat_buf(%rip), %rsi
    syscall
    testq %rax, %rax
    js    .Lelf_read
    movq  eng_stat_buf+48(%rip), %rax
    cmpq  $262140, %rax
    jle   .Lelf_read

    # Large file: allocate (st_size + 4096) via std_alloc (mmap)
    addq  $4096, %rax
    movq  %rax, %r13
    movq  %r13, %rdi
    call  std_alloc
    testq %rax, %rax
    jz    .Lelf_fail
    movq  %rax, eng_cur_buf(%rip)
    movq  %r13, eng_cur_cap(%rip)

.Lelf_read:
    movq  %r12, %rdi
    movq  eng_cur_buf(%rip), %rsi
    movq  %r13, %rdx
    call  std_read_file
    popq  %r13
    popq  %r12
    ret
.Lelf_fail:
    movq  $-1, %rax
    popq  %r13
    popq  %r12
    ret

eng_free_file:
    movq  eng_cur_cap(%rip), %rsi
    testq %rsi, %rsi
    jz    1f
    movq  $STD_SYS_MUNMAP, %rax
    movq  eng_cur_buf(%rip), %rdi
    syscall
    movq  $0, eng_cur_cap(%rip)
1:
    ret

# Start GNU as with its stderr captured. Return pid in rax and capture fd
# in rdx, or a negative value if the caller must use the serial path.
.equ ASFF_SYS_MEMFD_CREATE, 319
.equ ASFF_MFD_CLOEXEC, 1
asff_as_start:
    pushq %rbx
    leaq  as_log_name(%rip), %rdi
    movl  $ASFF_MFD_CLOEXEC, %esi
    movl  $ASFF_SYS_MEMFD_CREATE, %eax
    syscall
    testq %rax, %rax
    js    .Las_start_done
    movq  %rax, %rbx
    cmpq  $3, %rbx
    jb    .Las_start_close
    movl  $STD_SYS_FORK, %eax
    syscall
    testq %rax, %rax
    js    .Las_start_close
    jnz   .Las_start_parent
    movq  %rbx, %rdi
    movl  $STD_STDERR, %esi
    movl  $STD_SYS_DUP2, %eax
    syscall
    testq %rax, %rax
    js    .Las_start_exit
    leaq  path_as(%rip), %rdi
    leaq  eng_as_argv(%rip), %rsi
    movq  asff_g_envp(%rip), %rdx
    movl  $STD_SYS_EXECVE, %eax
    syscall
.Las_start_exit:
    movl  $127, %edi
    movl  $STD_SYS_EXIT, %eax
    syscall
.Las_start_parent:
    movq  %rbx, %rdx
    jmp   .Las_start_done
.Las_start_close:
    movq  %rbx, %rdi
    movl  $STD_SYS_CLOSE, %eax
    syscall
    movq  $-1, %rax
.Las_start_done:
    popq  %rbx
    ret

# Wait for the child and replay stderr at the normal assembler diagnostic
# position. rdi = pid, rsi = fd. Return zero only for a successful child.
asff_as_finish:
    pushq %rbx
    pushq %r12
    pushq %r13
    subq  $16, %rsp
    movq  %rdi, %r12
    movq  %rsi, %r13
.Las_wait:
    movq  %r12, %rdi
    movq  %rsp, %rsi
    xorl  %edx, %edx
    xorl  %r10d, %r10d
    movl  $STD_SYS_WAIT4, %eax
    syscall
    cmpq  $-LINUX_EINTR, %rax
    je    .Las_wait
    movl  $1, %ebx
    testq %rax, %rax
    js    .Las_rewind
    cmpl  $0, (%rsp)
    setne %bl
.Las_rewind:
    movq  %r13, %rdi
    xorl  %esi, %esi
    xorl  %edx, %edx
    movl  $LINUX_LSEEK, %eax
    syscall
    testq %rax, %rax
    js    .Las_finish_close
.Las_read:
    movq  %r13, %rdi
    leaq  eng_as_log_buf(%rip), %rsi
    movl  $4096, %edx
    movl  $STD_SYS_READ, %eax
    syscall
    cmpq  $-LINUX_EINTR, %rax
    je    .Las_read
    testq %rax, %rax
    jle   .Las_finish_close
    movq  %rax, %rdx
    leaq  eng_as_log_buf(%rip), %rsi
.Las_write:
    movl  $STD_STDERR, %edi
    movl  $STD_SYS_WRITE, %eax
    syscall
    cmpq  $-LINUX_EINTR, %rax
    je    .Las_write
    testq %rax, %rax
    jle   .Las_finish_close
    addq  %rax, %rsi
    subq  %rax, %rdx
    jnz   .Las_write
    jmp   .Las_read
.Las_finish_close:
    movq  %r13, %rdi
    movl  $STD_SYS_CLOSE, %eax
    syscall
    movl  %ebx, %eax
    addq  $16, %rsp
    popq  %r13
    popq  %r12
    popq  %rbx
    ret

# Lint one file: rdi = path, rsi = file_type (1=.s/.asm, 2=.inc)
asff_check_file:
    pushq %rbp
    pushq %rbx
    pushq %r12
    pushq %r13
    pushq %r14
    pushq %r15
    subq  $24, %rsp
    movq  %rdi, %r12          # path
    movq  %rsi, 0(%rsp)       # file_type
    movq  $0, 8(%rsp)         # saw_ifndef
    movq  $0, 16(%rsp)        # is_non_gas

    movq  %r12, %rdi
    call  eng_load_file
    testq %rax, %rax
    jl    .Lchk_done
    incq  eng_files(%rip)
    movq  %rax, %r13          # file len
    testq %r13, %r13
    jz    .Lchk_done

    movq  eng_cur_buf(%rip), %rdi
    movq  %r13, %rsi
    call  asff_detect_non_gas
    movq  %rax, 16(%rsp)

    # Apply safe auto-fixes when `--fix` is enabled
    cmpq  $0, eng_fix(%rip)
    je    .Lchk_after_fix
    # Each input character can expand to at most four characters (tabs).
    # Allow additional space for a generated include guard and final newline.
    movq  %r13, %rdi
    shlq  $1, %rdi
    jc    .Lchk_after_fix
    shlq  $1, %rdi
    jc    .Lchk_after_fix
    addq  $4096, %rdi
    jc    .Lchk_after_fix
    leaq  eng_out_buf(%rip), %rax
    movq  %rax, eng_out_ptr(%rip)
    movq  $0, eng_out_cap(%rip)
    movq  $262144, %r10
    cmpq  %r10, %rdi
    jbe   .Lchk_run_fix
    movq  %rdi, eng_out_cap(%rip)
    call  std_alloc
    testq %rax, %rax
    jz    .Lchk_after_fix
    movq  %rax, eng_out_ptr(%rip)
    movq  eng_out_cap(%rip), %r10
.Lchk_run_fix:
    movq  %r12, %rdi
    movq  eng_cur_buf(%rip), %rsi
    movq  %r13, %rdx
    movq  eng_out_ptr(%rip), %rcx
    movq  0(%rsp), %r8
    movq  16(%rsp), %r9
    call  asff_fix_file_with_capacity
    testq %rdx, %rdx
    jz    .Lchk_fix_cleanup
    movq  %rax, %r14
    movq  %rdx, %r15
    movq  %r12, %rdi
    movq  eng_out_ptr(%rip), %rsi
    movq  %r14, %rdx
    call  std_write_file
    testq %rax, %rax
    js    .Lchk_fix_write_error
    addq  %r15, eng_fixed_cnt(%rip)
    incq  eng_fixed_files(%rip)
    movq  %r14, %r13

    # Verify the output directly: it can be larger than the input buffer.
    call  eng_free_file
    movq  eng_out_ptr(%rip), %rax
    movq  %rax, eng_cur_buf(%rip)
    movq  eng_out_cap(%rip), %rax
    movq  %rax, eng_cur_cap(%rip)
    movq  $0, eng_out_cap(%rip)
    jmp   .Lchk_fix_done
.Lchk_fix_write_error:
    incq  eng_errors(%rip)
    movq  %r12, %rdi
    call  std_eprint
    leaq  msg_fix_write(%rip), %rdi
    call  std_eprint
.Lchk_fix_cleanup:
    movq  eng_out_cap(%rip), %rsi
    testq %rsi, %rsi
    jz    .Lchk_fix_done
    movq  $STD_SYS_MUNMAP, %rax
    movq  eng_out_ptr(%rip), %rdi
    syscall
    movq  $0, eng_out_cap(%rip)
.Lchk_fix_done:
    testq %r13, %r13
    jz    .Lchk_done
.Lchk_after_fix:

    movq  %r12, %rdi
    call  asff_diag_reset

    # W004: check final newline
    movq  eng_cur_buf(%rip), %rbx
    cmpb  $'\n', -1(%rbx,%r13,1)
    je    1f
    movq  $1, %rdi
    leaq  msg_w004(%rip), %rsi
    call  asff_diag_warn
1:
    # Line-by-line scan
    movq  eng_cur_buf(%rip), %r14   # line start
    leaq  (%r14,%r13,1), %r15        # file end
    movq  $1, %rbp                   # line number

.Lline_loop:
    cmpq  %r15, %r14
    jge   .Lchk_eof

    # Find end of line (%rbx)
    movq  %r14, %rbx
2:
    cmpq  %r15, %rbx
    jge   3f
    cmpb  $'\n', (%rbx)
    je    3f
    incq  %rbx
    jmp   2b
3:
    # Line is [r14 .. rbx). Check W003 (CRLF)
    movq  %rbx, %rcx
    cmpq  %r14, %rcx
    jle   4f
    cmpb  $'\r', -1(%rcx)
    jne   4f
    decq  %rcx
    pushq %rcx
    movq  %rbp, %rdi
    leaq  msg_w003(%rip), %rsi
    call  asff_diag_warn
    popq  %rcx
4:
    # W001: trailing space or tab before newline
    cmpq  %r14, %rcx
    jle   5f
    movzbl -1(%rcx), %eax
    cmpl  $' ', %eax
    je    41f
    cmpl  $'\t', %eax
    jne   5f
41:
    pushq %rcx
    movq  %rbp, %rdi
    leaq  msg_w001(%rip), %rsi
    call  asff_diag_warn
    popq  %rcx
5:
    # W002: leading tab
    movq  %r14, %rdi
51:
    cmpq  %rcx, %rdi
    jge   6f
    movzbl (%rdi), %eax
    cmpl  $' ', %eax
    je    52f
    cmpl  $'\t', %eax
    jne   6f
    pushq %rcx
    movq  %rbp, %rdi
    leaq  msg_w002(%rip), %rsi
    call  asff_diag_warn
    popq  %rcx
    jmp   6f
52:
    incq  %rdi
    jmp   51b
6:
    # Skip leading whitespace -> %rdi = first non-ws token
    movq  %r14, %rdi
61:
    cmpq  %rcx, %rdi
    jge   .Lnext_line
    movzbl (%rdi), %eax
    cmpl  $' ', %eax
    je    62f
    cmpl  $'\t', %eax
    jne   63f
62:
    incq  %rdi
    jmp   61b
63:
    # Check .ifndef (for I001)
    pushq %rdi
    pushq %rcx
    leaq  str_ifndef(%rip), %rsi
    call  std_starts_with
    popq  %rcx
    popq  %rdi
    testl %eax, %eax
    jz    7f
    movq  $1, 8(%rsp)
    jmp   .Lnext_line
7:
    # Check N001: .globl <sym> when eng_prefix[0] != 0
    cmpb  $0, eng_prefix(%rip)
    je    .Lnext_line

    pushq %rdi
    pushq %rcx
    leaq  str_globl(%rip), %rsi
    call  std_starts_with
    popq  %rcx
    popq  %rdi
    testl %eax, %eax
    jz    .Lnext_line
    addq  $6, %rdi
    # Must be followed by space/tab
    cmpq  %rcx, %rdi
    jge   .Lnext_line
    movzbl (%rdi), %eax
    cmpl  $' ', %eax
    je    71f
    cmpl  $'\t', %eax
    jne   .Lnext_line
71:
    cmpq  %rcx, %rdi
    jge   .Lnext_line
    movzbl (%rdi), %eax
    cmpl  $' ', %eax
    je    711f
    cmpl  $'\t', %eax
    jne   72f
711:
    incq  %rdi
    jmp   71b
72:
    # Copy symbol into eng_sym_buf
    xorq  %rdx, %rdx
    leaq  eng_sym_buf(%rip), %rsi
721:
    cmpq  %rcx, %rdi
    jge   722f
    movzbl (%rdi), %eax
    cmpl  $' ', %eax
    je    722f
    cmpl  $'\t', %eax
    je    722f
    cmpl  $'#', %eax
    je    722f
    cmpl  $126, %edx
    jge   722f
    movb  %al, (%rsi,%rdx,1)
    incq  %rdx
    incq  %rdi
    jmp   721b
722:
    movb  $0, (%rsi,%rdx,1)
    testq %rdx, %rdx
    jz    .Lnext_line

    # Allow _start when kind == "bin"
    cmpq  $0, eng_is_bin(%rip)
    je    73f
    leaq  eng_sym_buf(%rip), %rdi
    leaq  str_start(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   .Lnext_line
73:
    leaq  eng_sym_buf(%rip), %rdi
    leaq  eng_prefix(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   .Lnext_line

    # Report N001
    incq  eng_errors(%rip)
    movq  %r12, %rdi
    movq  %rbp, %rsi
    call  asff_print_loc
    leaq  msg_n001_a(%rip), %rdi
    call  std_print
    leaq  eng_sym_buf(%rip), %rdi
    call  std_print
    leaq  msg_n001_b(%rip), %rdi
    call  std_print
    leaq  eng_prefix(%rip), %rdi
    call  std_print
    leaq  msg_n001_c(%rip), %rdi
    call  std_print

.Lnext_line:
    movq  %rbx, %r14
    cmpq  %r15, %r14
    jge   .Lchk_eof
    incq  %r14             # skip '\n'
    incq  %rbp
    jmp   .Lline_loop

.Lchk_eof:
    # Skip x86-64 GAS-specific rules (I001, S001-S012, M001-M012, A001) on unsupported dialects
    cmpq  $0, 16(%rsp)
    je    1f
    incq  eng_skipped_dial(%rip)
    jmp   .Lchk_flush
1:
    # I001: .inc header missing .ifndef guard
    cmpq  $2, 0(%rsp)
    jne   .Lchk_safety
    cmpq  $0, 8(%rsp)
    jne   .Lchk_safety
    movq  $1, %rdi
    leaq  msg_i001(%rip), %rsi
    call  asff_diag_warn

.Lchk_safety:
    # Reuse the style-pass scratch slots for the assembler child and capture.
    movq  $0, 8(%rsp)
    # Layer 3: GNU `as --fatal-warnings` dry-run verification on .s files (A001)
    cmpq  $1, 0(%rsp)
    jne   .Lchk_run_static
    cmpq  $0, eng_no_asm(%rip)
    jne   .Lchk_run_static
    # Only run `as` on `.s` files (not `.asm` which may be NASM syntax)
    movq  %r12, %rdi
    call  std_strlen
    cmpq  $2, %rax
    jl    .Lchk_flush
    cmpb  $'.', -2(%r12,%rax,1)
    jne   .Lchk_run_static
    cmpb  $'s', -1(%r12,%rax,1)
    jne   .Lchk_run_static

    leaq  eng_as_argv(%rip), %rax
    leaq  path_as(%rip), %rcx
    movq  %rcx, 0(%rax)
    leaq  arg_fatal(%rip), %rcx
    movq  %rcx, 8(%rax)
    leaq  arg_dash_I(%rip), %rcx
    movq  %rcx, 16(%rax)
    leaq  arg_inc_dir(%rip), %rcx
    movq  %rcx, 24(%rax)
    leaq  arg_dash_o(%rip), %rcx
    movq  %rcx, 32(%rax)
    leaq  arg_devnull(%rip), %rcx
    movq  %rcx, 40(%rax)
    movq  %r12, 48(%rax)
    movq  $0, 56(%rax)

    call  asff_as_start
    movq  %rax, 8(%rsp)
    movq  %rdx, 16(%rsp)

.Lchk_run_static:
    # Layer 2: Rust-grade static safety verifier (S001-S012, M001-M012)
    movq  %r12, %rdi
    movq  eng_cur_buf(%rip), %rsi
    movq  %r13, %rdx
    movq  0(%rsp), %rcx
    call  asff_safety_check_file

    movq  8(%rsp), %rdi
    testq %rdi, %rdi
    jz    .Lchk_flush
    js    .Lchk_asm_serial
    movq  16(%rsp), %rsi
    call  asff_as_finish
    jmp   .Lchk_asm_result
.Lchk_asm_serial:
    leaq  path_as(%rip), %rdi
    leaq  eng_as_argv(%rip), %rsi
    movq  asff_g_envp(%rip), %rdx
    call  std_spawn_wait
.Lchk_asm_result:
    testq %rax, %rax
    jz    .Lchk_flush
    movq  $1, %rdi
    leaq  msg_a001(%rip), %rsi
    call  asff_diag_emit

.Lchk_flush:
    call  asff_diag_flush

.Lchk_done:
    call  eng_free_file
    addq  $24, %rsp
    popq  %r15
    popq  %r14
    popq  %r13
    popq  %r12
    popq  %rbx
    popq  %rbp
    ret

# Format one file: rdi = path
asff_format_file:
    pushq %rbx
    pushq %r12
    pushq %r13
    pushq %r14
    pushq %r15
    movq  %rdi, %r12

    leaq  eng_file_buf(%rip), %rsi
    movq  $262144, %rdx
    call  std_read_file
    testq %rax, %rax
    jl    .Lfmt_done
    incq  eng_files(%rip)
    movq  %rax, %r13           # orig_len

    leaq  eng_file_buf(%rip), %r14
    leaq  (%r14,%r13,1), %r15
    leaq  eng_out_buf(%rip), %rbx   # out cursor

.Lfmt_line:
    cmpq  %r15, %r14
    jge   .Lfmt_eof

    # Find end of line (%rcx)
    movq  %r14, %rcx
1:
    cmpq  %r15, %rcx
    jge   2f
    cmpb  $'\n', (%rcx)
    je    2f
    incq  %rcx
    jmp   1b
2:
    # Strip trailing \r, space, tab from [r14..rcx) -> %rdx = trimmed end
    movq  %rcx, %rdx
3:
    cmpq  %r14, %rdx
    jle   4f
    movzbl -1(%rdx), %eax
    cmpl  $'\r', %eax
    je    31f
    cmpl  $' ', %eax
    je    31f
    cmpl  $'\t', %eax
    jne   4f
31:
    decq  %rdx
    jmp   3b
4:
    # Expand leading tabs to 4 spaces, copy rest of line
    movq  %r14, %rdi
41:
    cmpq  %rdx, %rdi
    jge   43f
    movzbl (%rdi), %eax
    cmpl  $'\t', %eax
    jne   42f
    movb  $' ', 0(%rbx)
    movb  $' ', 1(%rbx)
    movb  $' ', 2(%rbx)
    movb  $' ', 3(%rbx)
    addq  $4, %rbx
    incq  %rdi
    jmp   41b
42:
    movb  %al, (%rbx)
    incq  %rbx
    incq  %rdi
    jmp   421f
421:
    cmpq  %rdx, %rdi
    jge   43f
    movb  (%rdi), %al
    movb  %al, (%rbx)
    incq  %rbx
    incq  %rdi
    jmp   421b
43:
    movb  $'\n', (%rbx)
    incq  %rbx

    movq  %rcx, %r14
    cmpq  %r15, %r14
    jge   .Lfmt_eof
    incq  %r14
    jmp   .Lfmt_line

.Lfmt_eof:
    leaq  eng_out_buf(%rip), %rax
    subq  %rax, %rbx           # new_len in %rbx

    # Compare orig vs formatted
    cmpq  %r13, %rbx
    jne   .Lfmt_changed
    xorq  %rcx, %rcx
    leaq  eng_file_buf(%rip), %rdi
    leaq  eng_out_buf(%rip), %rsi
5:
    cmpq  %r13, %rcx
    jge   .Lfmt_done
    movb  (%rdi,%rcx,1), %al
    cmpb  %al, (%rsi,%rcx,1)
    jne   .Lfmt_changed
    incq  %rcx
    jmp   5b

.Lfmt_changed:
    incq  eng_reformatted(%rip)
    cmpq  $2, eng_mode(%rip)   # format --check
    je    6f
    movq  %r12, %rdi
    leaq  eng_out_buf(%rip), %rsi
    movq  %rbx, %rdx
    call  std_write_file
    jmp   .Lfmt_done
6:
    leaq  msg_fmt_need(%rip), %rdi
    call  std_print
    movq  %r12, %rdi
    call  std_print
    leaq  str_nl(%rip), %rdi
    call  std_print

.Lfmt_done:
    popq  %r15
    popq  %r14
    popq  %r13
    popq  %r12
    popq  %rbx
    ret

# Process a path (file or directory): rdi = path, rsi = depth
asff_walk_path:
    pushq %rbx
    pushq %r12
    pushq %r13
    pushq %r14
    pushq %r15
    subq  $1048, %rsp         # [rsp..1023] = child path, 1024 = dents_len, 1032 = ign_saved
    movq  %rdi, %r12
    movq  %rsi, %r13

    # Try opening as directory first
    movq  $STD_SYS_OPEN, %rax
    movq  %r12, %rdi
    movq  $(STD_O_RDONLY | STD_O_DIRECTORY), %rsi
    xorq  %rdx, %rdx
    syscall
    testq %rax, %rax
    jl    .Lwalk_file

    movq  %rax, %r14          # dir fd
    cmpq  $6, %r13
    jge   .Lwalk_close

    # Check .gitignore / --exclude on subdirectories (depth > 0)
    testq %r13, %r13
    jz    .Lwalk_dir_enter
    cmpq  $0, eng_no_ignore(%rip)
    jne   1f
    movq  %r12, %rdi
    movq  $1, %rsi
    call  asff_ignore_match
    testq %rax, %rax
    jnz   .Lwalk_close
1:
    movq  eng_exclude_rx(%rip), %rdi
    testq %rdi, %rdi
    jz    .Lwalk_dir_enter
    movq  %r12, %rsi
    call  asff_regex_match
    testl %eax, %eax
    jnz   .Lwalk_close

.Lwalk_dir_enter:
    # Load per-directory .gitignore (saving rule count to restore on exit)
    movq  $0, 1032(%rsp)
    cmpq  $0, eng_no_ignore(%rip)
    jne   2f
    call  asff_ignore_save
    movq  %rax, 1032(%rsp)
    movq  %r12, %rdi
    call  asff_ignore_load_dir
2:
    movq  $8192, %rdi
    call  std_alloc
    testq %rax, %rax
    jz    .Lwalk_dir_restore
    movq  %rax, %r15

.Lwdents:
    movq  $STD_SYS_GETDENTS64, %rax
    movq  %r14, %rdi
    movq  %r15, %rsi
    movq  $8192, %rdx
    syscall
    testq %rax, %rax
    jle   .Lwalk_munmap
    movq  %rax, 1024(%rsp)
    xorq  %rbx, %rbx
.Lwentry:
    cmpq  1024(%rsp), %rbx
    jge   .Lwdents
    leaq  (%r15,%rbx,1), %rax
    movzwl 16(%rax), %ecx
    addq  %rcx, %rbx
    leaq  19(%rax), %rdi
    cmpb  $'.', (%rdi)        # skip hidden / . / ..
    je    .Lwentry
    pushq %rdi
    cmpq  $0, eng_no_ignore(%rip)
    jne   .Lwjoin
    leaq  dir_build(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   .Lwskip_pop
    jmp   .Lwjoin
.Lwskip_pop:
    popq  %rdi
    jmp   .Lwentry
.Lwjoin:

    # child = path + "/" + d_name
    movq  %rsp, %rdi
    addq  $8, %rdi
    movq  %r12, %rsi
    call  std_strcpy
    movq  %rax, %rdi
    leaq  str_slash(%rip), %rsi
    call  std_strcpy
    movq  %rax, %rdi
    popq  %rsi
    call  std_strcpy

    movq  %rsp, %rdi
    leaq  1(%r13), %rsi
    call  asff_walk_path
    jmp   .Lwentry

.Lwalk_munmap:
    movq  $STD_SYS_MUNMAP, %rax
    movq  %r15, %rdi
    movq  $8192, %rsi
    syscall
.Lwalk_dir_restore:
    cmpq  $0, eng_no_ignore(%rip)
    jne   .Lwalk_close
    movq  1032(%rsp), %rdi
    call  asff_ignore_restore
.Lwalk_close:
    movq  $STD_SYS_CLOSE, %rax
    movq  %r14, %rdi
    syscall
    jmp   .Lwalk_done

.Lwalk_file:
    # Filter by .gitignore (only when walked from a dir, depth > 0)
    testq %r13, %r13
    jz    3f
    cmpq  $0, eng_no_ignore(%rip)
    jne   3f
    movq  %r12, %rdi
    xorq  %rsi, %rsi
    call  asff_ignore_match
    testq %rax, %rax
    jnz   .Lwalk_done
3:
    # Filter by --exclude <regex>
    movq  eng_exclude_rx(%rip), %rdi
    testq %rdi, %rdi
    jz    4f
    movq  %r12, %rsi
    call  asff_regex_match
    testl %eax, %eax
    jnz   .Lwalk_done
4:
    # Filter by --match <regex>
    movq  eng_match_rx(%rip), %rdi
    testq %rdi, %rdi
    jz    5f
    movq  %r12, %rsi
    call  asff_regex_match
    testl %eax, %eax
    jz    .Lwalk_done
5:
    movq  %r12, %rdi
    call  asff_is_asm_file
    testl %eax, %eax
    jz    .Lwalk_done
    cmpq  $0, eng_mode(%rip)
    jne   6f
    movq  %r12, %rdi
    movq  %rax, %rsi
    call  asff_check_file
    jmp   .Lwalk_done
6:
    movq  %r12, %rdi
    call  asff_format_file

.Lwalk_done:
    addq  $1048, %rsp
    popq  %r15
    popq  %r14
    popq  %r13
    popq  %r12
    popq  %rbx
    ret

# Find value following flag rdi or rsi in argv[2..argc-1] -> rax = val_ptr or 0
asff_find_flag_val:
    pushq %r12
    pushq %r13
    pushq %r14
    pushq %r15
    movq  %rdi, %r12
    movq  %rsi, %r13
    movq  asff_g_argc(%rip), %r14
    movq  asff_g_argv(%rip), %r15
    movq  $2, %rcx
1:
    leaq  1(%rcx), %rax
    cmpq  %r14, %rax
    jge   2f
    pushq %rcx
    movq  (%r15,%rcx,8), %rdi
    movq  %r12, %rsi
    call  std_streq
    popq  %rcx
    testl %eax, %eax
    jnz   3f
    pushq %rcx
    movq  (%r15,%rcx,8), %rdi
    movq  %r13, %rsi
    call  std_streq
    popq  %rcx
    testl %eax, %eax
    jnz   3f
    incq  %rcx
    jmp   1b
2:
    xorq  %rax, %rax
    jmp   4f
3:
    movq  8(%r15,%rcx,8), %rax
4:
    popq  %r15
    popq  %r14
    popq  %r13
    popq  %r12
    ret

# Parse common flags (--no-ignore, --match/-m, --exclude/-e)
asff_parse_common_flags:
    call  asff_ignore_reset
    movq  asff_g_argc(%rip), %rdi
    movq  asff_g_argv(%rip), %rsi
    leaq  str_flag_noign(%rip), %rdx
    call  clasm_has_flag
    movq  %rax, eng_no_ignore(%rip)

    leaq  str_flag_match(%rip), %rdi
    leaq  str_flag_m(%rip), %rsi
    call  asff_find_flag_val
    movq  %rax, eng_match_rx(%rip)

    leaq  str_flag_excl(%rip), %rdi
    leaq  str_flag_e(%rip), %rsi
    call  asff_find_flag_val
    movq  %rax, eng_exclude_rx(%rip)
    ret

# Find first positional arg after argv[1] (skipping --flags and flag values) -> rax = ptr or 0
asff_find_target:
    movq  asff_g_argc(%rip), %rcx
    movq  asff_g_argv(%rip), %rdx
    movq  $2, %r8
1:
    cmpq  %rcx, %r8
    jge   2f
    movq  (%rdx,%r8,8), %rdi
    # Skip value-taking flags (--match/-m/--exclude/-e) + their argument
    pushq %rcx
    pushq %rdx
    pushq %r8
    leaq  str_flag_match(%rip), %rsi
    call  std_streq
    popq  %r8
    popq  %rdx
    popq  %rcx
    testl %eax, %eax
    jnz   11f
    movq  (%rdx,%r8,8), %rdi
    pushq %rcx
    pushq %rdx
    pushq %r8
    leaq  str_flag_m(%rip), %rsi
    call  std_streq
    popq  %r8
    popq  %rdx
    popq  %rcx
    testl %eax, %eax
    jnz   11f
    movq  (%rdx,%r8,8), %rdi
    pushq %rcx
    pushq %rdx
    pushq %r8
    leaq  str_flag_excl(%rip), %rsi
    call  std_streq
    popq  %r8
    popq  %rdx
    popq  %rcx
    testl %eax, %eax
    jnz   11f
    movq  (%rdx,%r8,8), %rdi
    pushq %rcx
    pushq %rdx
    pushq %r8
    leaq  str_flag_e(%rip), %rsi
    call  std_streq
    popq  %r8
    popq  %rdx
    popq  %rcx
    testl %eax, %eax
    jnz   11f

    movq  (%rdx,%r8,8), %rdi
    pushq %rcx
    pushq %rdx
    pushq %r8
    call  clasm_is_flag
    popq  %r8
    popq  %rdx
    popq  %rcx
    testl %eax, %eax
    jz    3f
    incq  %r8
    jmp   1b
11:
    addq  $2, %r8
    jmp   1b
2:
    xorq  %rax, %rax
    ret
3:
    movq  (%rdx,%r8,8), %rax
    ret

# Shared helper: walk explicit CLI target or default `.`
asff_walk_targets:
    call  asff_find_target
    testq %rax, %rax
    jz    1f
    movq  %rax, %rdi
    xorq  %rsi, %rsi
    jmp   asff_walk_path
1:
    leaq  dir_dot(%rip), %rdi
    xorq  %rsi, %rsi
    jmp   asff_walk_path

# Shared helper: print "<prefix><eng_files> file(s) checked)" as ok banner
asff_print_ok_files:
    movq  %rdi, %rsi
    leaq  eng_msg_buf(%rip), %rdi
    call  std_strcpy
    pushq %rax
    movq  eng_files(%rip), %rdi
    leaq  eng_num_buf(%rip), %rsi
    call  std_u64_to_dec
    popq  %rdi
    leaq  eng_num_buf(%rip), %rsi
    call  std_strcpy
    movq  %rax, %rdi
    leaq  msg_files_end(%rip), %rsi
    call  std_strcpy
    leaq  eng_msg_buf(%rip), %rdi
    jmp   clasm_print_ok

# ============================================================================
# asff check [path]
# ============================================================================
.globl asff_run_check
asff_run_check:
    movq  $0, eng_mode(%rip)
    movq  $0, eng_fix(%rip)
    movq  $0, eng_fixed_cnt(%rip)
    movq  $0, eng_fixed_files(%rip)
    movq  $0, eng_no_asm(%rip)
    movq  $0, eng_files(%rip)
    movq  $0, eng_errors(%rip)
    movq  $0, eng_warnings(%rip)
    movq  $0, eng_skipped_dial(%rip)
    movq  asff_g_argc(%rip), %rdi
    movq  asff_g_argv(%rip), %rsi
    leaq  str_flag_fix(%rip), %rdx
    call  clasm_has_flag
    movq  %rax, eng_fix(%rip)
    movq  asff_g_argc(%rip), %rdi
    movq  asff_g_argv(%rip), %rsi
    leaq  str_flag_noasm(%rip), %rdx
    call  clasm_has_flag
    movq  %rax, eng_no_asm(%rip)
    call  asff_parse_common_flags
    call  asff_diag_init_run
    call  asff_load_config
    call  asff_walk_targets
    call  asff_diag_flush_summary

    cmpq  $0, eng_skipped_dial(%rip)
    jle   2f
    leaq  str_note_dial_a(%rip), %rdi
    call  std_print
    movq  eng_skipped_dial(%rip), %rdi
    call  asff_print_u64
    leaq  str_note_dial_b(%rip), %rdi
    call  std_print
2:
    cmpq  $0, eng_fixed_cnt(%rip)
    jle   25f
    leaq  eng_msg_buf(%rip), %rdi
    leaq  msg_fix_a(%rip), %rsi
    call  std_strcpy
    pushq %rax
    movq  eng_fixed_cnt(%rip), %rdi
    leaq  eng_num_buf(%rip), %rsi
    call  std_u64_to_dec
    popq  %rdi
    leaq  eng_num_buf(%rip), %rsi
    call  std_strcpy
    movq  %rax, %rdi
    leaq  msg_fix_b(%rip), %rsi
    call  std_strcpy
    pushq %rax
    movq  eng_fixed_files(%rip), %rdi
    leaq  eng_num_buf(%rip), %rsi
    call  std_u64_to_dec
    popq  %rdi
    leaq  eng_num_buf(%rip), %rsi
    call  std_strcpy
    movq  %rax, %rdi
    leaq  msg_fix_c(%rip), %rsi
    call  std_strcpy
    leaq  eng_msg_buf(%rip), %rdi
    call  clasm_print_ok
25:
    movq  eng_errors(%rip), %rax
    orq   eng_warnings(%rip), %rax
    jne   3f
    leaq  msg_all_ok(%rip), %rdi
    call  asff_print_ok_files
    xorq  %rax, %rax
    ret
3:
    leaq  eng_msg_buf(%rip), %rdi
    leaq  msg_found_a(%rip), %rsi
    call  std_strcpy
    pushq %rax
    movq  eng_errors(%rip), %rdi
    leaq  eng_num_buf(%rip), %rsi
    call  std_u64_to_dec
    popq  %rdi
    leaq  eng_num_buf(%rip), %rsi
    call  std_strcpy
    movq  %rax, %rdi
    leaq  msg_found_b(%rip), %rsi
    call  std_strcpy
    pushq %rax
    movq  eng_warnings(%rip), %rdi
    leaq  eng_num_buf(%rip), %rsi
    call  std_u64_to_dec
    popq  %rdi
    leaq  eng_num_buf(%rip), %rsi
    call  std_strcpy
    movq  %rax, %rdi
    leaq  msg_found_warn(%rip), %rsi
    call  std_strcpy
    pushq %rax
    movq  eng_files(%rip), %rdi
    leaq  eng_num_buf(%rip), %rsi
    call  std_u64_to_dec
    popq  %rdi
    leaq  eng_num_buf(%rip), %rsi
    call  std_strcpy
    movq  %rax, %rdi
    leaq  msg_found_c(%rip), %rsi
    call  std_strcpy
    cmpq  $0, eng_errors(%rip)
    jne   4f
    leaq  msg_warn_prefix(%rip), %rdi
    call  std_eprint
    leaq  eng_msg_buf(%rip), %rdi
    call  std_eprint
    leaq  msg_check_nl(%rip), %rdi
    call  std_eprint
    jmp   5f
4:
    leaq  eng_msg_buf(%rip), %rdi
    call  clasm_print_err
5:
    movq  $1, %rax
    ret

# ============================================================================
# asff format [--check] [path]
# ============================================================================
.globl asff_run_format
asff_run_format:
    movq  $1, eng_mode(%rip)
    movq  asff_g_argc(%rip), %rdi
    movq  asff_g_argv(%rip), %rsi
    leaq  str_flag_chk(%rip), %rdx
    call  clasm_has_flag
    testl %eax, %eax
    jz    0f
    movq  $2, eng_mode(%rip)
0:
    movq  $0, eng_files(%rip)
    movq  $0, eng_reformatted(%rip)
    call  asff_parse_common_flags
    call  asff_walk_targets

    cmpq  $0, eng_reformatted(%rip)
    jne   3f
    leaq  msg_fmt_clean(%rip), %rdi
    call  asff_print_ok_files
    xorq  %rax, %rax
    ret
3:
    cmpq  $2, eng_mode(%rip)
    je    4f
    leaq  eng_msg_buf(%rip), %rdi
    leaq  msg_fmt_done(%rip), %rsi
    call  std_strcpy
    pushq %rax
    movq  eng_reformatted(%rip), %rdi
    leaq  eng_num_buf(%rip), %rsi
    call  std_u64_to_dec
    popq  %rdi
    leaq  eng_num_buf(%rip), %rsi
    call  std_strcpy
    movq  %rax, %rdi
    leaq  msg_fmt_of(%rip), %rsi
    call  std_strcpy
    leaq  eng_msg_buf(%rip), %rdi
    call  clasm_print_ok
    xorq  %rax, %rax
    ret
4:
    movq  $1, %rax
    ret
