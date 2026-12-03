# src/perf.s — x86_64 performance linter (P001-P008) & shared analysis helpers for asff
# Rules:
#   P001  Immediate zero move (`movq/movl $0, %reg`) -> use `xorl %r32, %r32`
#   P002  Compare register against `$0` (`cmp* $0, %reg`) -> use `test* %reg, %reg`
#   P003  Redundant self-move (`movq %r64, %r64`)
#   P004  No-op `$0` arithmetic/shift (`addq/subq/shlq/shrq/salq/sarq $0, %r64`)
#   P005  Power-of-two immediate multiply (`imulq/imull $2^k, %reg`) -> use `shlq/shll $k, %reg`
#   P006  Slow legacy/microcoded instruction (`loop*`, `enter`, `jrcxz`/`jecxz`, mem `xchg`)
#   P007  Zero-offset `leaq (%r64), %r64` used as register copy -> use `movq`
#   P008  Redundant `jmp` to immediately following label

.include "std/mem.inc"
.include "std/io.inc"

.section .rodata
msg_p001: .asciz ": \033[33mP001\033[0m `mov $0, %reg` — use `xorl %r32, %r32` (shorter, 0-latency zero-idiom)\n"
msg_p002: .asciz ": \033[33mP002\033[0m `cmp $0, %reg` — use `test %reg, %reg` (shorter, better macro-fusion)\n"
msg_p003: .asciz ": \033[33mP003\033[0m redundant self-move `movq %reg, %reg` (no-op)\n"
msg_p004: .asciz ": \033[33mP004\033[0m no-op immediate `$0` arithmetic/shift instruction\n"
msg_p005: .asciz ": \033[33mP005\033[0m `imul` by power of 2 — use `shl` (1-cycle vs 3-cycle latency)\n"
msg_p006: .asciz ": \033[33mP006\033[0m slow legacy/microcoded instruction (`loop*`, `enter`, `jrcxz`, or memory `xchg`)\n"
msg_p007: .asciz ": \033[33mP007\033[0m zero-offset `leaq (%reg), %dst` — use `movq` (0-cycle mov-elimination)\n"
msg_p008: .asciz ": \033[33mP008\033[0m redundant `jmp` to immediately following label\n"

p_movq:   .asciz "movq"
p_movl:   .asciz "movl"
p_cmpq:   .asciz "cmpq"
p_cmpl:   .asciz "cmpl"
p_cmpw:   .asciz "cmpw"
p_cmpb:   .asciz "cmpb"
p_addq:   .asciz "addq"
p_subq:   .asciz "subq"
p_shlq:   .asciz "shlq"
p_shrq:   .asciz "shrq"
p_salq:   .asciz "salq"
p_sarq:   .asciz "sarq"
p_imulq:  .asciz "imulq"
p_imull:  .asciz "imull"
p_leaq:   .asciz "leaq"
p_jmp:    .asciz "jmp"
p_loop:   .asciz "loop"
p_loope:  .asciz "loope"
p_loopne: .asciz "loopne"
p_loopz:  .asciz "loopz"
p_loopnz: .asciz "loopnz"
p_enter:  .asciz "enter"
p_jrcxz:  .asciz "jrcxz"
p_jecxz:  .asciz "jecxz"
p_xchg:   .asciz "xchg"
p_xchgq:  .asciz "xchgq"
p_xchgl:  .asciz "xchgl"
p_xchgw:  .asciz "xchgw"
p_xchgb:  .asciz "xchgb"

# Flag-liveness classifier prefixes/mnemonics
p_ret:     .asciz "ret"
p_call:    .asciz "call"
p_syscall: .asciz "syscall"
p_ud2:     .asciz "ud2"
p_cmov:    .asciz "cmov"
p_fcmov:   .asciz "fcmov"
p_set:     .asciz "set"
p_adc:     .asciz "adc"
p_adox:    .asciz "adox"
p_sbb:     .asciz "sbb"
p_rcl:     .asciz "rcl"
p_rcr:     .asciz "rcr"
p_pushf:   .asciz "pushf"
p_lahf:    .asciz "lahf"
p_cfi:     .asciz ".cfi_"
p_loc:     .asciz ".loc"
p_p2align: .asciz ".p2align"
p_align:   .asciz ".align"

p_cmp:     .asciz "cmp"
p_test:    .asciz "test"
p_xor:     .asciz "xor"
p_and:     .asciz "and"
p_or:      .asciz "or"
p_add:     .asciz "add"
p_sub:     .asciz "sub"
p_neg:     .asciz "neg"

# 64-bit GPR table (excluding %rsp for zero-idiom)
pr_rax:  .asciz "%rax"
pr_rbx:  .asciz "%rbx"
pr_rcx:  .asciz "%rcx"
pr_rdx:  .asciz "%rdx"
pr_rsi:  .asciz "%rsi"
pr_rdi:  .asciz "%rdi"
pr_rbp:  .asciz "%rbp"
pr_rsp:  .asciz "%rsp"
pr_r8:   .asciz "%r8"
pr_r9:   .asciz "%r9"
pr_r10:  .asciz "%r10"
pr_r11:  .asciz "%r11"
pr_r12:  .asciz "%r12"
pr_r13:  .asciz "%r13"
pr_r14:  .asciz "%r14"
pr_r15:  .asciz "%r15"

# 32-bit GPR table
pr_eax:  .asciz "%eax"
pr_ebx:  .asciz "%ebx"
pr_ecx:  .asciz "%ecx"
pr_edx:  .asciz "%edx"
pr_esi:  .asciz "%esi"
pr_edi:  .asciz "%edi"
pr_ebp:  .asciz "%ebp"
pr_esp:  .asciz "%esp"
pr_r8d:  .asciz "%r8d"
pr_r9d:  .asciz "%r9d"
pr_r10d: .asciz "%r10d"
pr_r11d: .asciz "%r11d"
pr_r12d: .asciz "%r12d"
pr_r13d: .asciz "%r13d"
pr_r14d: .asciz "%r14d"
pr_r15d: .asciz "%r15d"

# 16-bit & 8-bit GPRs (for P002 cmpw/cmpb $0, %reg)
pr_ax:   .asciz "%ax"
pr_bx:   .asciz "%bx"
pr_cx:   .asciz "%cx"
pr_dx:   .asciz "%dx"
pr_si:   .asciz "%si"
pr_di:   .asciz "%di"
pr_bp:   .asciz "%bp"
pr_sp:   .asciz "%sp"
pr_r8w:  .asciz "%r8w"
pr_r9w:  .asciz "%r9w"
pr_r10w: .asciz "%r10w"
pr_r11w: .asciz "%r11w"
pr_r12w: .asciz "%r12w"
pr_r13w: .asciz "%r13w"
pr_r14w: .asciz "%r14w"
pr_r15w: .asciz "%r15w"

pr_al:   .asciz "%al"
pr_ah:   .asciz "%ah"
pr_bl:   .asciz "%bl"
pr_bh:   .asciz "%bh"
pr_cl:   .asciz "%cl"
pr_ch:   .asciz "%ch"
pr_dl:   .asciz "%dl"
pr_dh:   .asciz "%dh"
pr_sil:  .asciz "%sil"
pr_dil:  .asciz "%dil"
pr_bpl:  .asciz "%bpl"
pr_spl:  .asciz "%spl"
pr_r8b:  .asciz "%r8b"
pr_r9b:  .asciz "%r9b"
pr_r10b: .asciz "%r10b"
pr_r11b: .asciz "%r11b"
pr_r12b: .asciz "%r12b"
pr_r13b: .asciz "%r13b"
pr_r14b: .asciz "%r14b"
pr_r15b: .asciz "%r15b"

.align 8
# Pairs of (src_reg, dst_reg32) for P001 zero-idiom (30 entries, NULL-terminated)
perf_z32_tbl:
    .quad pr_rax,  pr_eax
    .quad pr_rbx,  pr_ebx
    .quad pr_rcx,  pr_ecx
    .quad pr_rdx,  pr_edx
    .quad pr_rsi,  pr_esi
    .quad pr_rdi,  pr_edi
    .quad pr_rbp,  pr_ebp
    .quad pr_r8,   pr_r8d
    .quad pr_r9,   pr_r9d
    .quad pr_r10,  pr_r10d
    .quad pr_r11,  pr_r11d
    .quad pr_r12,  pr_r12d
    .quad pr_r13,  pr_r13d
    .quad pr_r14,  pr_r14d
    .quad pr_r15,  pr_r15d
    .quad pr_eax,  pr_eax
    .quad pr_ebx,  pr_ebx
    .quad pr_ecx,  pr_ecx
    .quad pr_edx,  pr_edx
    .quad pr_esi,  pr_esi
    .quad pr_edi,  pr_edi
    .quad pr_ebp,  pr_ebp
    .quad pr_r8d,  pr_r8d
    .quad pr_r9d,  pr_r9d
    .quad pr_r10d, pr_r10d
    .quad pr_r11d, pr_r11d
    .quad pr_r12d, pr_r12d
    .quad pr_r13d, pr_r13d
    .quad pr_r14d, pr_r14d
    .quad pr_r15d, pr_r15d
    .quad 0, 0

perf_gpr64_tbl:
    .quad pr_rax, pr_rbx, pr_rcx, pr_rdx, pr_rsi, pr_rdi, pr_rbp, pr_rsp
    .quad pr_r8, pr_r9, pr_r10, pr_r11, pr_r12, pr_r13, pr_r14, pr_r15
    .quad 0

perf_gpr32_tbl:
    .quad pr_eax, pr_ebx, pr_ecx, pr_edx, pr_esi, pr_edi, pr_ebp, pr_esp
    .quad pr_r8d, pr_r9d, pr_r10d, pr_r11d, pr_r12d, pr_r13d, pr_r14d, pr_r15d
    .quad 0

perf_gpr16_tbl:
    .quad pr_ax, pr_bx, pr_cx, pr_dx, pr_si, pr_di, pr_bp, pr_sp
    .quad pr_r8w, pr_r9w, pr_r10w, pr_r11w, pr_r12w, pr_r13w, pr_r14w, pr_r15w
    .quad 0

perf_gpr8_tbl:
    .quad pr_al, pr_ah, pr_bl, pr_bh, pr_cl, pr_ch, pr_dl, pr_dh
    .quad pr_sil, pr_dil, pr_bpl, pr_spl
    .quad pr_r8b, pr_r9b, pr_r10b, pr_r11b, pr_r12b, pr_r13b, pr_r14b, pr_r15b
    .quad 0

perf_flag_kill_pfx:
    .quad p_cmp, p_test, p_xor, p_and, p_or, p_add, p_sub, p_neg
    .quad 0

.section .bss
perf_tmp_tok:   .space 128
perf_base_buf:  .space 64

.text

# Helper: check if C-string %rdi is in NULL-terminated pointer array %rsi -> eax = 1/0
perf_in_tbl:
    pushq %r12
    pushq %r13
    movq  %rdi, %r12
    movq  %rsi, %r13
1:
    movq  (%r13), %rsi
    testq %rsi, %rsi
    jz    2f
    movq  %r12, %rdi
    call  asff_scan_streq
    testl %eax, %eax
    jnz   3f
    addq  $8, %r13
    jmp   1b
2:
    xorl  %eax, %eax
    popq  %r13
    popq  %r12
    ret
3:
    movl  $1, %eax
    popq  %r13
    popq  %r12
    ret

# Map 64-bit or 32-bit zeroable GPR (%rdi) -> 32-bit GPR static string ptr (%rax), or 0
.globl asff_perf_reg_to_32
asff_perf_reg_to_32:
    pushq %r12
    pushq %r13
    movq  %rdi, %r12
    leaq  perf_z32_tbl(%rip), %r13
1:
    movq  0(%r13), %rsi
    testq %rsi, %rsi
    jz    2f
    movq  %r12, %rdi
    call  asff_scan_streq
    testl %eax, %eax
    jnz   3f
    addq  $16, %r13
    jmp   1b
2:
    xorl  %eax, %eax
    popq  %r13
    popq  %r12
    ret
3:
    movq  8(%r13), %rax
    popq  %r13
    popq  %r12
    ret

# Check if %rdi is a 64-bit GPR (%rax..%r15) -> eax = 1/0
.globl asff_perf_is_gpr64
asff_perf_is_gpr64:
    leaq  perf_gpr64_tbl(%rip), %rsi
    jmp   perf_in_tbl

# Check if %rdi is a 32-bit GPR (%eax..%r15d) -> eax = 1/0
.globl asff_perf_is_gpr32
asff_perf_is_gpr32:
    leaq  perf_gpr32_tbl(%rip), %rsi
    jmp   perf_in_tbl

# Check if %rdi is a 16-bit GPR -> eax = 1/0
.globl asff_perf_is_gpr16
asff_perf_is_gpr16:
    leaq  perf_gpr16_tbl(%rip), %rsi
    jmp   perf_in_tbl

# Check if %rdi is an 8-bit GPR -> eax = 1/0
.globl asff_perf_is_gpr8
asff_perf_is_gpr8:
    leaq  perf_gpr8_tbl(%rip), %rsi
    jmp   perf_in_tbl

# Check if %rdi is immediate zero ($0 or $0x0) -> eax = 1/0
.globl asff_perf_is_imm_zero
asff_perf_is_imm_zero:
    call  asff_parse_imm
    testl %edx, %edx
    jz    1f
    testq %rax, %rax
    jnz   1f
    movl  $1, %eax
    ret
1:
    xorl  %eax, %eax
    ret

# Check if %rdi is a power-of-two immediate >= 2 with shift <= %rsi -> rax = shift k (1..rsi), or 0
.globl asff_perf_pow2_shift
asff_perf_pow2_shift:
    pushq %rbx
    movq  %rsi, %rbx
    call  asff_parse_imm
    testl %edx, %edx
    jz    1f
    cmpq  $2, %rax
    jl    1f
    # Check (val & (val - 1)) == 0
    leaq  -1(%rax), %rcx
    testq %rcx, %rax
    jnz   1f
    bsfq  %rax, %rax
    cmpq  %rbx, %rax
    jg    1f
    popq  %rbx
    ret
1:
    xorl  %eax, %eax
    popq  %rbx
    ret

# Extract pure zero-offset base register from "(%r64)" in %rdi -> copy "%r64" to %rsi, eax = 1/0
.globl asff_perf_extract_zero_lea_base
asff_perf_extract_zero_lea_base:
    pushq %r12
    pushq %r13
    movq  %rdi, %r12
    movq  %rsi, %r13
    cmpb  $'(', (%r12)
    jne   .Lez_no
    cmpb  $'%', 1(%r12)
    jne   .Lez_no
    # Copy from 1(%r12) up to ')' into %r13; must end with ')' and NUL
    xorq  %rcx, %rcx
1:
    movzbl 1(%r12,%rcx,1), %eax
    testl %eax, %eax
    jz    .Lez_no
    cmpl  $')', %eax
    je    2f
    cmpl  $',', %eax
    je    .Lez_no
    cmpl  $' ', %eax
    je    .Lez_no
    cmpq  $15, %rcx
    jge   .Lez_no
    movb  %al, (%r13,%rcx,1)
    incq  %rcx
    jmp   1b
2:
    # Must be nothing after ')'
    cmpb  $0, 2(%r12,%rcx,1)
    jne   .Lez_no
    movb  $0, (%r13,%rcx,1)
    movq  %r13, %rdi
    call  asff_perf_is_gpr64
    popq  %r13
    popq  %r12
    ret
.Lez_no:
    xorl  %eax, %eax
    popq  %r13
    popq  %r12
    ret

# Lookahead: check if RFLAGS may be live after current line
#   rdi = ptr after current line (points to '\n' or next line or buf_end)
#   rsi = buf_end
# Returns: rax = 1 (flags live / conservative) or 0 (flags definitely dead)
.globl asff_perf_flags_live
asff_perf_flags_live:
    pushq %rbx
    pushq %r12
    pushq %r13
    pushq %r14
    movq  %rdi, %r12         # cursor
    movq  %rsi, %r13         # buf_end
    xorq  %r14, %r14         # lines scanned (cap at 16)

    # Skip '\n' if pointing at end of current line
    cmpq  %r13, %r12
    jge   .Lfl_dead
    cmpb  $'\n', (%r12)
    jne   .Lfl_loop
    incq  %r12

.Lfl_loop:
    cmpq  %r13, %r12
    jge   .Lfl_dead
    cmpq  $16, %r14
    jge   .Lfl_live
    incq  %r14

    # Find end of line -> %rbx
    movq  %r12, %rbx
1:
    cmpq  %r13, %rbx
    jge   2f
    cmpb  $'\n', (%rbx)
    je    2f
    incq  %rbx
    jmp   1b
2:
    # Skip leading whitespace
    movq  %r12, %rcx
3:
    cmpq  %rbx, %rcx
    jge   .Lfl_next
    movzbl (%rcx), %eax
    cmpl  $' ', %eax
    je    31f
    cmpl  $'\t', %eax
    je    31f
    cmpl  $'\r', %eax
    jne   4f
31:
    incq  %rcx
    jmp   3b
4:
    # Comment line -> skip
    cmpb  $'#', (%rcx)
    je    .Lfl_next
5:
    # Extract first token into perf_tmp_tok
    leaq  perf_tmp_tok(%rip), %rdi
    xorq  %rdx, %rdx
51:
    cmpq  %rbx, %rcx
    jge   52f
    movzbl (%rcx), %eax
    cmpl  $' ', %eax
    je    52f
    cmpl  $'\t', %eax
    je    52f
    cmpl  $'\r', %eax
    je    52f
    cmpl  $'#', %eax
    je    52f
    cmpl  $';', %eax
    je    52f
    cmpq  $60, %rdx
    jge   52f
    movb  %al, (%rdi,%rdx,1)
    incq  %rdx
    incq  %rcx
    jmp   51b
52:
    movb  $0, (%rdi,%rdx,1)
    testq %rdx, %rdx
    jz    .Lfl_next

    # Unparsed statements on the line can read flags.
    movq  %rcx, %rax
.Lfl_semicolon:
    cmpq  %rbx, %rax
    jae   .Lfl_token
    cmpb  $'#', (%rax)
    je    .Lfl_token
    cmpb  $';', (%rax)
    je    .Lfl_live
    incq  %rax
    jmp   .Lfl_semicolon
.Lfl_token:
    # If token ends with ':' -> label -> conservative live
    cmpb  $':', -1(%rdi,%rdx,1)
    je    .Lfl_live

    cmpb  $'.', perf_tmp_tok(%rip)
    jne   .Lfl_insn
    leaq  perf_tmp_tok(%rip), %rdi
    leaq  p_cfi(%rip), %rsi
    call  asff_scan_starts_with
    testl %eax, %eax
    jnz   .Lfl_next
    leaq  perf_tmp_tok(%rip), %rdi
    leaq  p_loc(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
    jnz   .Lfl_next
    leaq  perf_tmp_tok(%rip), %rdi
    leaq  p_p2align(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
    jnz   .Lfl_next
    leaq  perf_tmp_tok(%rip), %rdi
    leaq  p_align(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
    jnz   .Lfl_next
    jmp   .Lfl_live

.Lfl_insn:
    # Returns and ABI calls end the local flags lifetime.
    leaq  perf_tmp_tok(%rip), %rdi
    leaq  p_ret(%rip), %rsi
    call  asff_scan_starts_with
    testl %eax, %eax
    jnz   .Lfl_dead

    leaq  perf_tmp_tok(%rip), %rdi
    leaq  p_jmp(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
    jnz   .Lfl_live

    leaq  perf_tmp_tok(%rip), %rdi
    leaq  p_call(%rip), %rsi
    call  asff_scan_starts_with
    testl %eax, %eax
    jnz   .Lfl_dead

    leaq  perf_tmp_tok(%rip), %rdi
    leaq  p_syscall(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
    jnz   .Lfl_next   # Linux can restore the incoming user flags.

    leaq  perf_tmp_tok(%rip), %rdi
    leaq  p_ud2(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
    jnz   .Lfl_dead

    # Flag consumers: conditional branches, cmov*, fcmov*, set*, adc*, adox*, sbb*, rcl*, rcr*, pushf*, lahf and conditional loops
    cmpb  $'j', perf_tmp_tok(%rip)
    je    .Lfl_live

    leaq  perf_tmp_tok(%rip), %rdi
    leaq  p_cmov(%rip), %rsi
    call  asff_scan_starts_with
    testl %eax, %eax
    jnz   .Lfl_live

    leaq  perf_tmp_tok(%rip), %rdi
    leaq  p_fcmov(%rip), %rsi
    call  asff_scan_starts_with
    testl %eax, %eax
    jnz   .Lfl_live

    leaq  perf_tmp_tok(%rip), %rdi
    leaq  p_set(%rip), %rsi
    call  asff_scan_starts_with
    testl %eax, %eax
    jnz   .Lfl_live

    leaq  perf_tmp_tok(%rip), %rdi
    leaq  p_adc(%rip), %rsi
    call  asff_scan_starts_with
    testl %eax, %eax
    jnz   .Lfl_live

    leaq  perf_tmp_tok(%rip), %rdi
    leaq  p_adox(%rip), %rsi
    call  asff_scan_starts_with
    testl %eax, %eax
    jnz   .Lfl_live

    leaq  perf_tmp_tok(%rip), %rdi
    leaq  p_sbb(%rip), %rsi
    call  asff_scan_starts_with
    testl %eax, %eax
    jnz   .Lfl_live

    leaq  perf_tmp_tok(%rip), %rdi
    leaq  p_rcl(%rip), %rsi
    call  asff_scan_starts_with
    testl %eax, %eax
    jnz   .Lfl_live

    leaq  perf_tmp_tok(%rip), %rdi
    leaq  p_rcr(%rip), %rsi
    call  asff_scan_starts_with
    testl %eax, %eax
    jnz   .Lfl_live

    leaq  perf_tmp_tok(%rip), %rdi
    leaq  p_pushf(%rip), %rsi
    call  asff_scan_starts_with
    testl %eax, %eax
    jnz   .Lfl_live

    leaq  perf_tmp_tok(%rip), %rdi
    leaq  p_lahf(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
    jnz   .Lfl_live

    leaq  perf_tmp_tok(%rip), %rdi
    leaq  p_loope(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
    jnz   .Lfl_live

    leaq  perf_tmp_tok(%rip), %rdi
    leaq  p_loopne(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
    jnz   .Lfl_live

    leaq  perf_tmp_tok(%rip), %rdi
    leaq  p_loopz(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
    jnz   .Lfl_live

    leaq  perf_tmp_tok(%rip), %rdi
    leaq  p_loopnz(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
    jnz   .Lfl_live

    # Definite flag-clobbering ALU instructions -> flags dead!
    leaq  perf_flag_kill_pfx(%rip), %r8
6:
    movq  (%r8), %rsi
    testq %rsi, %rsi
    jz    .Lfl_next
    pushq %r8
    leaq  perf_tmp_tok(%rip), %rdi
    call  asff_scan_starts_with
    popq  %r8
    testl %eax, %eax
    jz    61f
    # Integer ALU mnemonics only: e.g. subss and xorps preserve EFLAGS.
    leaq  perf_tmp_tok(%rip), %rdi
    movq  (%r8), %rsi
60:
    cmpb  $0, (%rsi)
    je    62f
    incq  %rsi
    incq  %rdi
    jmp   60b
62:
    movzbl (%rdi), %eax
    testl %eax, %eax
    jz    .Lfl_dead
    cmpb  $0, 1(%rdi)
    jne   61f
    cmpb  $'q', %al
    je    .Lfl_dead
    cmpb  $'l', %al
    je    .Lfl_dead
    cmpb  $'w', %al
    je    .Lfl_dead
    cmpb  $'b', %al
    je    .Lfl_dead
61:
    addq  $8, %r8
    jmp   6b

.Lfl_next:
    movq  %rbx, %r12
    cmpq  %r13, %r12
    jge   .Lfl_dead
    incq  %r12
    jmp   .Lfl_loop

.Lfl_dead:
    xorl  %eax, %eax
    popq  %r14
    popq  %r13
    popq  %r12
    popq  %rbx
    ret
.Lfl_live:
    movl  $1, %eax
    popq  %r14
    popq  %r13
    popq  %r12
    popq  %rbx
    ret

# Lookahead for P008: check if next non-empty/non-comment line is "<target_label>:"
#   rdi = line_end (points to '\n' or buf_end), rsi = buf_end, rdx = target_label
# Returns: eax = 1 if matches, 0 otherwise
.globl asff_perf_next_label_matches
asff_perf_next_label_matches:
    pushq %rbx
    pushq %r12
    pushq %r13
    pushq %r14
    movq  %rdi, %r12         # cursor
    movq  %rsi, %r13         # buf_end
    movq  %rdx, %r14         # target_label

    # Target must be non-empty and not indirect (*...)
    cmpb  $0, (%r14)
    je    .Lnl_no
    cmpb  $'*', (%r14)
    je    .Lnl_no

    cmpq  %r13, %r12
    jge   .Lnl_no
    cmpb  $'\n', (%r12)
    jne   .Lnl_loop
    incq  %r12

.Lnl_loop:
    cmpq  %r13, %r12
    jge   .Lnl_no
    # Find end of line -> %rbx
    movq  %r12, %rbx
1:
    cmpq  %r13, %rbx
    jge   2f
    cmpb  $'\n', (%rbx)
    je    2f
    incq  %rbx
    jmp   1b
2:
    # Skip leading whitespace
    movq  %r12, %rcx
3:
    cmpq  %rbx, %rcx
    jge   .Lnl_skip
    movzbl (%rcx), %eax
    cmpl  $' ', %eax
    je    31f
    cmpl  $'\t', %eax
    je    31f
    cmpl  $'\r', %eax
    jne   4f
31:
    incq  %rcx
    jmp   3b
4:
    # Comment-only line -> skip
    cmpb  $'#', (%rcx)
    je    .Lnl_skip

    # Extract first token into perf_tmp_tok
    leaq  perf_tmp_tok(%rip), %rdi
    xorq  %rdx, %rdx
5:
    cmpq  %rbx, %rcx
    jge   6f
    movzbl (%rcx), %eax
    cmpl  $' ', %eax
    je    6f
    cmpl  $'\t', %eax
    je    6f
    cmpl  $'\r', %eax
    je    6f
    cmpl  $'#', %eax
    je    6f
    cmpq  $120, %rdx
    jge   6f
    movb  %al, (%rdi,%rdx,1)
    incq  %rdx
    incq  %rcx
    jmp   5b
6:
    cmpq  $2, %rdx
    jl    .Lnl_no
    cmpb  $':', -1(%rdi,%rdx,1)
    jne   .Lnl_no
    # Strip trailing ':' and compare with %r14
    movb  $0, -1(%rdi,%rdx,1)
    movq  %r14, %rsi
    call  asff_scan_streq
    popq  %r14
    popq  %r13
    popq  %r12
    popq  %rbx
    ret

.Lnl_skip:
    movq  %rbx, %r12
    cmpq  %r13, %r12
    jge   .Lnl_no
    incq  %r12
    jmp   .Lnl_loop

.Lnl_no:
    xorl  %eax, %eax
    popq  %r14
    popq  %r13
    popq  %r12
    popq  %rbx
    ret

# ============================================================================
# Main per-instruction performance checker (called from safety.s .Lp2_insn)
#   rdi = suppress (1 if # asff: allow / # noqa)
#   rsi = line_end
#   rdx = buf_end
#   rcx = rest_ptr (remaining ';' statements on same line)
# ============================================================================
.globl asff_perf_check_insn
asff_perf_check_insn:
    pushq %r12
    pushq %r13
    pushq %r14
    testl %edi, %edi
    jnz   .Lpc_done
    movq  %rsi, %r12         # line_end
    movq  %rdx, %r13         # buf_end
    movq  %rcx, %r14         # rest_ptr

    # ---- P001: movq/movl $0, %reg (when flags not live) ----
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  p_movq(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
    jnz   .Lp001_chk
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  p_movl(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
    jz    .Lp002
.Lp001_chk:
    leaq  asff_saf_op1(%rip), %rdi
    call  asff_perf_is_imm_zero
    testl %eax, %eax
    jz    .Lp003
    leaq  asff_saf_op2(%rip), %rdi
    call  asff_perf_reg_to_32
    testq %rax, %rax
    jz    .Lp003
    # Skip if another statement follows on the same line or flags are live
    cmpb  $0, (%r14)
    jne   .Lpc_done
    movq  %r12, %rdi
    movq  %r13, %rsi
    call  asff_perf_flags_live
    testl %eax, %eax
    jnz   .Lpc_done
    leaq  msg_p001(%rip), %rdi
    call  asff_saf_warn
    jmp   .Lpc_done

    # ---- P003: redundant self-move `movq %r64, %r64` ----
.Lp003:
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  p_movq(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
    jz    .Lpc_done
    leaq  asff_saf_op1(%rip), %rdi
    call  asff_perf_is_gpr64
    testl %eax, %eax
    jz    .Lpc_done
    leaq  asff_saf_op1(%rip), %rdi
    leaq  asff_saf_op2(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
    jz    .Lpc_done
    leaq  msg_p003(%rip), %rdi
    call  asff_saf_warn
    jmp   .Lpc_done

    # ---- P002: cmp{q,l,w,b} $0, %reg ----
.Lp002:
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  p_cmpq(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
    jnz   .Lp002_q
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  p_cmpl(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
    jnz   .Lp002_l
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  p_cmpw(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
    jnz   .Lp002_w
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  p_cmpb(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
    jz    .Lp004
    # cmpb
    leaq  asff_saf_op1(%rip), %rdi
    call  asff_perf_is_imm_zero
    testl %eax, %eax
    jz    .Lpc_done
    leaq  asff_saf_op2(%rip), %rdi
    call  asff_perf_is_gpr8
    testl %eax, %eax
    jz    .Lpc_done
    jmp   .Lp002_emit
.Lp002_w:
    leaq  asff_saf_op1(%rip), %rdi
    call  asff_perf_is_imm_zero
    testl %eax, %eax
    jz    .Lpc_done
    leaq  asff_saf_op2(%rip), %rdi
    call  asff_perf_is_gpr16
    testl %eax, %eax
    jz    .Lpc_done
    jmp   .Lp002_emit
.Lp002_l:
    leaq  asff_saf_op1(%rip), %rdi
    call  asff_perf_is_imm_zero
    testl %eax, %eax
    jz    .Lpc_done
    leaq  asff_saf_op2(%rip), %rdi
    call  asff_perf_is_gpr32
    testl %eax, %eax
    jz    .Lpc_done
    jmp   .Lp002_emit
.Lp002_q:
    leaq  asff_saf_op1(%rip), %rdi
    call  asff_perf_is_imm_zero
    testl %eax, %eax
    jz    .Lpc_done
    leaq  asff_saf_op2(%rip), %rdi
    call  asff_perf_is_gpr64
    testl %eax, %eax
    jz    .Lpc_done
.Lp002_emit:
    leaq  msg_p002(%rip), %rdi
    call  asff_saf_warn
    jmp   .Lpc_done

    # ---- P004: addq/subq/shlq/shrq/salq/sarq $0, %r64 (when flags not live) ----
.Lp004:
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  p_addq(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
    jnz   .Lp004_chk
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  p_subq(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
    jnz   .Lp004_chk
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  p_shlq(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
    jnz   .Lp004_chk
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  p_shrq(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
    jnz   .Lp004_chk
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  p_salq(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
    jnz   .Lp004_chk
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  p_sarq(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
    jz    .Lp005
.Lp004_chk:
    leaq  asff_saf_op1(%rip), %rdi
    call  asff_perf_is_imm_zero
    testl %eax, %eax
    jz    .Lpc_done
    leaq  asff_saf_op2(%rip), %rdi
    call  asff_perf_is_gpr64
    testl %eax, %eax
    jz    .Lpc_done
    cmpb  $0, (%r14)
    jne   .Lpc_done
    movq  %r12, %rdi
    movq  %r13, %rsi
    call  asff_perf_flags_live
    testl %eax, %eax
    jnz   .Lpc_done
    leaq  msg_p004(%rip), %rdi
    call  asff_saf_warn
    jmp   .Lpc_done

    # ---- P005: imulq/imull $2^k, %reg (2-operand, when flags not live) ----
.Lp005:
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  p_imulq(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
    jnz   .Lp005_q
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  p_imull(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
    jz    .Lp006
    # imull
    leaq  asff_saf_op2(%rip), %rdi
    call  asff_perf_is_gpr32
    testl %eax, %eax
    jz    .Lpc_done
    leaq  asff_saf_op1(%rip), %rdi
    movq  $30, %rsi
    call  asff_perf_pow2_shift
    testq %rax, %rax
    jz    .Lpc_done
    jmp   .Lp005_chk
.Lp005_q:
    leaq  asff_saf_op2(%rip), %rdi
    call  asff_perf_is_gpr64
    testl %eax, %eax
    jz    .Lpc_done
    leaq  asff_saf_op1(%rip), %rdi
    movq  $62, %rsi
    call  asff_perf_pow2_shift
    testq %rax, %rax
    jz    .Lpc_done
.Lp005_chk:
    cmpb  $0, (%r14)
    jne   .Lpc_done
    movq  %r12, %rdi
    movq  %r13, %rsi
    call  asff_perf_flags_live
    testl %eax, %eax
    jnz   .Lpc_done
    leaq  msg_p005(%rip), %rdi
    call  asff_saf_warn
    jmp   .Lpc_done

    # ---- P006: slow legacy/microcoded instructions ----
.Lp006:
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  p_loop(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
    jnz   .Lp006_emit
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  p_loope(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
    jnz   .Lp006_emit
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  p_loopne(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
    jnz   .Lp006_emit
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  p_loopz(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
    jnz   .Lp006_emit
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  p_loopnz(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
    jnz   .Lp006_emit
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  p_enter(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
    jnz   .Lp006_emit
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  p_jrcxz(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
    jnz   .Lp006_emit
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  p_jecxz(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
    jnz   .Lp006_emit

    # xchg with memory operand (implicit LOCK prefix)
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  p_xchg(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
    jnz   .Lp006_xchg
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  p_xchgq(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
    jnz   .Lp006_xchg
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  p_xchgl(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
    jnz   .Lp006_xchg
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  p_xchgw(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
    jnz   .Lp006_xchg
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  p_xchgb(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
    jz    .Lp007
.Lp006_xchg:
    leaq  asff_saf_op1(%rip), %rdi
    leaq  p_lparen(%rip), %rsi
    call  asff_contains
    testl %eax, %eax
    jnz   .Lp006_emit
    leaq  asff_saf_op2(%rip), %rdi
    leaq  p_lparen(%rip), %rsi
    call  asff_contains
    testl %eax, %eax
    jz    .Lpc_done
.Lp006_emit:
    leaq  msg_p006(%rip), %rdi
    call  asff_saf_warn
    jmp   .Lpc_done

    # ---- P007: zero-offset `leaq (%r64), %r64` ----
.Lp007:
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  p_leaq(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
    jz    .Lp008
    leaq  asff_saf_op1(%rip), %rdi
    leaq  perf_base_buf(%rip), %rsi
    call  asff_perf_extract_zero_lea_base
    testl %eax, %eax
    jz    .Lpc_done
    leaq  asff_saf_op2(%rip), %rdi
    call  asff_perf_is_gpr64
    testl %eax, %eax
    jz    .Lpc_done
    leaq  msg_p007(%rip), %rdi
    call  asff_saf_warn
    jmp   .Lpc_done

    # ---- P008: redundant `jmp` to immediately following label ----
.Lp008:
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  p_jmp(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
    jz    .Lpc_done
    cmpb  $0, (%r14)
    jne   .Lpc_done
    movq  %r12, %rdi
    movq  %r13, %rsi
    leaq  asff_saf_op1(%rip), %rdx
    call  asff_perf_next_label_matches
    testl %eax, %eax
    jz    .Lpc_done
    leaq  msg_p008(%rip), %rdi
    call  asff_saf_warn

.Lpc_done:
    popq  %r14
    popq  %r13
    popq  %r12
    ret

.section .rodata
p_lparen: .asciz "("
.text
