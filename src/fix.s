# src/fix.s — Safe auto-fix engine (`asff check --fix`)
# Safely auto-fixes 12 rules:
#   Style & Hygiene: W001, W002, W003, W004, I001
#   Performance:     P001, P002, P003, P004, P005, P007, P008
# Never modifies lines annotated with `# asff: allow` / `# noqa`,
# multi-statement `;` lines, label lines, macro bodies, or non-code sections.

.include "std/mem.inc"
.include "std/io.inc"

.section .rodata
fx_noqa1:     .asciz "asff: allow"
fx_noqa2:     .asciz "noqa"
fx_ifndef:    .asciz ".ifndef"
fx_ifndef_sp: .asciz ".ifndef "
fx_equ_sp:    .asciz ".equ "
fx_equ_one:   .asciz ", 1\n"
fx_endif_nl:  .asciz ".endif\n"
fx_inc_pfx:   .asciz "INC_"

fx_text:      .asciz ".text"
fx_rodata:    .asciz ".rodata"
fx_data:      .asciz ".data"
fx_bss:       .asciz ".bss"
fx_section:   .asciz ".section"
fx_macro:     .asciz ".macro"
fx_endm:      .asciz ".endm"
fx_exec_q:    .asciz "x\""

fx_movq:      .asciz "movq"
fx_movl:      .asciz "movl"
fx_cmpq:      .asciz "cmpq"
fx_cmpl:      .asciz "cmpl"
fx_cmpw:      .asciz "cmpw"
fx_cmpb:      .asciz "cmpb"
fx_addq:      .asciz "addq"
fx_subq:      .asciz "subq"
fx_shlq:      .asciz "shlq"
fx_shrq:      .asciz "shrq"
fx_salq:      .asciz "salq"
fx_sarq:      .asciz "sarq"
fx_imulq:     .asciz "imulq"
fx_imull:     .asciz "imull"
fx_leaq:      .asciz "leaq"
fx_jmp:       .asciz "jmp"

fx_xorl_sp:   .asciz "xorl  "
fx_testq_sp:  .asciz "testq "
fx_testl_sp:  .asciz "testl "
fx_testw_sp:  .asciz "testw "
fx_testb_sp:  .asciz "testb "
fx_shlq_sp:   .asciz "shlq  $"
fx_shll_sp:   .asciz "shll  $"
fx_movq_sp:   .asciz "movq  "
fx_comma_sp:  .asciz ", "
fx_two_sp:    .asciz "  "
fx_nl:        .asciz "\n"

.section .bss
fx_out_cur:     .space 8
fx_out_lim:     .space 8
fx_overflow:    .space 8
fx_cnt:         .space 8
fx_in_text:     .space 8
fx_macro_depth: .space 8
fx_wrap_inc:    .space 8
fx_indent_len:  .space 8
fx_cmt_ptr:     .space 8
fx_line_buf:    .space 512
fx_code_buf:    .space 512
fx_mnem:        .space 64
fx_op1:         .space 192
fx_op2:         .space 192
fx_base_buf:    .space 64
fx_guard_buf:   .space 128
fx_num_buf:     .space 32

.text

# Append C-string %rdi to fx_out_cur (bounds-checked)
fx_emit_str:
    movq  fx_out_cur(%rip), %rcx
    movq  fx_out_lim(%rip), %rdx
1:
    movzbl (%rdi), %eax
    testl %eax, %eax
    jz    2f
    cmpq  %rdx, %rcx
    jge   3f
    movb  %al, (%rcx)
    incq  %rcx
    incq  %rdi
    jmp   1b
2:
    movq  %rcx, fx_out_cur(%rip)
    ret
3:
    movq  $1, fx_overflow(%rip)
    ret

# Append %rsi bytes from %rdi to fx_out_cur
fx_emit_bytes:
    movq  fx_out_cur(%rip), %rcx
    movq  fx_out_lim(%rip), %rdx
    leaq  (%rcx,%rsi,1), %rax
    cmpq  %rdx, %rax
    jg    3f
    xorq  %r8, %r8
1:
    cmpq  %rsi, %r8
    jge   2f
    movb  (%rdi,%r8,1), %al
    movb  %al, (%rcx,%r8,1)
    incq  %r8
    jmp   1b
2:
    addq  %rsi, %rcx
    movq  %rcx, fx_out_cur(%rip)
    ret
3:
    movq  $1, fx_overflow(%rip)
    ret

# Emit indent spaces + optional trailing comment + newline (for rewritten lines)
fx_emit_cmt_nl:
    movq  fx_cmt_ptr(%rip), %rdi
    testq %rdi, %rdi
    jz    1f
    leaq  fx_two_sp(%rip), %rdi
    call  fx_emit_str
    movq  fx_cmt_ptr(%rip), %rdi
    call  fx_emit_str
1:
    leaq  fx_nl(%rip), %rdi
    jmp   fx_emit_str

# Emit deleted line: keep comment-only line if comment exists, else emit nothing
fx_emit_deleted:
    movq  fx_cmt_ptr(%rip), %rax
    testq %rax, %rax
    jz    1f
    leaq  fx_line_buf(%rip), %rdi
    movq  fx_indent_len(%rip), %rsi
    call  fx_emit_bytes
    movq  fx_cmt_ptr(%rip), %rdi
    call  fx_emit_str
    leaq  fx_nl(%rip), %rdi
    jmp   fx_emit_str
1:
    ret

# Build uppercase .ifndef guard name in fx_guard_buf from path %rdi
fx_make_guard:
    pushq %r12
    # Find basename after last '/'
    movq  %rdi, %r12
    movq  %rdi, %rcx
1:
    movzbl (%rcx), %eax
    testl %eax, %eax
    jz    2f
    cmpl  $'/', %eax
    jne   11f
    leaq  1(%rcx), %r12
11:
    incq  %rcx
    jmp   1b
2:
    leaq  fx_guard_buf(%rip), %rdi
    xorq  %rdx, %rdx
    # If starts with digit, prepend "INC_"
    movzbl (%r12), %eax
    cmpl  $'0', %eax
    jl    3f
    cmpl  $'9', %eax
    jg    3f
    leaq  fx_inc_pfx(%rip), %rsi
    call  std_strcpy
    leaq  fx_guard_buf(%rip), %rdi
    subq  %rdi, %rax
    movq  %rax, %rdx
3:
    movzbl (%r12), %eax
    testl %eax, %eax
    jz    5f
    cmpq  $120, %rdx
    jge   5f
    # a-z -> A-Z
    cmpl  $'a', %eax
    jl    31f
    cmpl  $'z', %eax
    jg    31f
    subl  $32, %eax
    jmp   4f
31:
    cmpl  $'A', %eax
    jl    32f
    cmpl  $'Z', %eax
    jle   4f
32:
    cmpl  $'0', %eax
    jl    33f
    cmpl  $'9', %eax
    jle   4f
33:
    movl  $'_', %eax
4:
    movb  %al, (%rdi,%rdx,1)
    incq  %rdx
    incq  %r12
    jmp   3b
5:
    movb  $0, (%rdi,%rdx,1)
    popq  %r12
    ret

# Quick scan buffer [rdi..rsi) for `.ifndef` -> eax = 1 if present, 0 if missing
fx_has_ifndef:
    pushq %rbx
    pushq %r12
    pushq %r13
    movq  %rdi, %r12
    movq  %rsi, %r13
1:
    cmpq  %r13, %r12
    jge   .Lhi_no
    movq  %r12, %rbx
2:
    cmpq  %r13, %rbx
    jge   3f
    cmpb  $'\n', (%rbx)
    je    3f
    incq  %rbx
    jmp   2b
3:
    movq  %r12, %rcx
4:
    cmpq  %rbx, %rcx
    jge   5f
    movzbl (%rcx), %eax
    cmpl  $' ', %eax
    je    41f
    cmpl  $'\t', %eax
    jne   42f
41:
    incq  %rcx
    jmp   4b
42:
    leaq  7(%rcx), %rdx
    cmpq  %rbx, %rdx
    jg    5f
    movq  %rcx, %rdi
    leaq  fx_ifndef(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   .Lhi_yes
5:
    movq  %rbx, %r12
    cmpq  %r13, %r12
    jge   .Lhi_no
    incq  %r12
    jmp   1b
.Lhi_yes:
    movl  $1, %eax
    popq  %r13
    popq  %r12
    popq  %rbx
    ret
.Lhi_no:
    xorl  %eax, %eax
    popq  %r13
    popq  %r12
    popq  %rbx
    ret

# Parse fx_code_buf into fx_mnem, fx_op1, fx_op2
fx_parse_insn:
    leaq  fx_code_buf(%rip), %rsi
    leaq  fx_mnem(%rip), %rdi
    xorq  %rcx, %rcx
1:
    movzbl (%rsi), %eax
    testl %eax, %eax
    jz    2f
    cmpl  $' ', %eax
    je    2f
    cmpl  $'\t', %eax
    je    2f
    cmpq  $62, %rcx
    jge   2f
    movb  %al, (%rdi,%rcx,1)
    incq  %rcx
    incq  %rsi
    jmp   1b
2:
    movb  $0, (%rdi,%rcx,1)
    # Skip whitespace before op1
3:
    movzbl (%rsi), %eax
    cmpl  $' ', %eax
    je    31f
    cmpl  $'\t', %eax
    jne   4f
31:
    incq  %rsi
    jmp   3b
4:
    # Copy op1 up to ',' outside '(...)'
    leaq  fx_op1(%rip), %rdi
    xorq  %rcx, %rcx
    xorl  %edx, %edx         # paren depth
41:
    movzbl (%rsi), %eax
    testl %eax, %eax
    jz    45f
    cmpl  $'(', %eax
    jne   42f
    incl  %edx
    jmp   44f
42:
    cmpl  $')', %eax
    jne   43f
    testl %edx, %edx
    jz    44f
    decl  %edx
    jmp   44f
43:
    testl %edx, %edx
    jnz   44f
    cmpl  $',', %eax
    je    45f
44:
    cmpq  $190, %rcx
    jge   441f
    movb  %al, (%rdi,%rcx,1)
    incq  %rcx
441:
    incq  %rsi
    jmp   41b
45:
    # Trim trailing ws from op1
    testq %rcx, %rcx
    jz    46f
    movzbl -1(%rdi,%rcx,1), %eax
    cmpl  $' ', %eax
    je    451f
    cmpl  $'\t', %eax
    jne   46f
451:
    decq  %rcx
    jmp   45b
46:
    movb  $0, (%rdi,%rcx,1)
    movb  $0, fx_op2(%rip)
    cmpb  $',', (%rsi)
    jne   .Lpi_done
    incq  %rsi
    # Skip leading ws before op2
5:
    movzbl (%rsi), %eax
    cmpl  $' ', %eax
    je    51f
    cmpl  $'\t', %eax
    jne   6f
51:
    incq  %rsi
    jmp   5b
6:
    leaq  fx_op2(%rip), %rdi
    xorq  %rcx, %rcx
61:
    movzbl (%rsi), %eax
    testl %eax, %eax
    jz    62f
    cmpq  $190, %rcx
    jge   62f
    movb  %al, (%rdi,%rcx,1)
    incq  %rcx
    incq  %rsi
    jmp   61b
62:
    testq %rcx, %rcx
    jz    63f
    movzbl -1(%rdi,%rcx,1), %eax
    cmpl  $' ', %eax
    je    621f
    cmpl  $'\t', %eax
    jne   63f
621:
    decq  %rcx
    jmp   62b
63:
    movb  $0, (%rdi,%rcx,1)
.Lpi_done:
    ret

# ============================================================================
# Safe Auto-Fix Engine
#   rdi = path, rsi = in_buf, rdx = in_len, rcx = out_buf,
#   r8  = file_type (1=.s/.asm, 2=.inc), r9 = is_non_gas (0=GAS, 1=other)
# Returns: rax = new_len, rdx = fix_count (0 if unchanged or overflow)
# ============================================================================
.globl asff_fix_file
asff_fix_file:
    # Preserve the original entry point's output-buffer contract.
    movq  $261000, %r10
    jmp   asff_fix_file_with_capacity

# Internal entry also takes output capacity in %r10.
.globl asff_fix_file_with_capacity
asff_fix_file_with_capacity:
    pushq %rbp
    pushq %rbx
    pushq %r12
    pushq %r13
    pushq %r14
    pushq %r15
    subq  $48, %rsp
    # Stack frame:
    #  0(%rsp) = path
    #  8(%rsp) = out_buf
    # 16(%rsp) = file_type
    # 24(%rsp) = is_non_gas
    # 32(%rsp) = suppressed
    # 40(%rsp) = trim_end
    movq  %rdi, 0(%rsp)
    movq  %rcx, 8(%rsp)
    movq  %r8, 16(%rsp)
    movq  %r9, 24(%rsp)

    movq  %rcx, fx_out_cur(%rip)
    leaq  (%rcx,%r10,1), %rax
    movq  %rax, fx_out_lim(%rip)
    movq  $0, fx_overflow(%rip)
    movq  $0, fx_cnt(%rip)
    movq  $0, fx_in_text(%rip)
    movq  $0, fx_macro_depth(%rip)
    movq  $0, fx_wrap_inc(%rip)

    movq  %rsi, %r14                 # cursor (line_start)
    leaq  (%rsi,%rdx,1), %r15        # buf_end

    # I001: wrap .inc header with .ifndef guard if missing
    cmpq  $2, 16(%rsp)
    jne   .Lfx_loop
    cmpq  $0, 24(%rsp)
    jne   .Lfx_loop
    testq %rdx, %rdx
    jz    .Lfx_loop

    movq  %r14, %rdi
    movq  %r15, %rsi
    call  fx_has_ifndef
    testl %eax, %eax
    jnz   .Lfx_loop

    movq  0(%rsp), %rdi
    call  fx_make_guard
    leaq  fx_ifndef_sp(%rip), %rdi
    call  fx_emit_str
    leaq  fx_guard_buf(%rip), %rdi
    call  fx_emit_str
    leaq  fx_nl(%rip), %rdi
    call  fx_emit_str
    leaq  fx_equ_sp(%rip), %rdi
    call  fx_emit_str
    leaq  fx_guard_buf(%rip), %rdi
    call  fx_emit_str
    leaq  fx_equ_one(%rip), %rdi
    call  fx_emit_str
    movq  $1, fx_wrap_inc(%rip)
    incq  fx_cnt(%rip)

.Lfx_loop:
    cmpq  %r15, %r14
    jge   .Lfx_eof

    # Find end of line -> %r13 (points to '\n' or %r15)
    movq  %r14, %r13
1:
    cmpq  %r15, %r13
    jge   2f
    cmpb  $'\n', (%r13)
    je    2f
    incq  %r13
    jmp   1b
2:
    # W004: missing trailing newline at EOF
    cmpq  %r15, %r13
    jne   21f
    incq  fx_cnt(%rip)
21:
    # W003: strip trailing '\r'
    movq  %r13, %rcx
    cmpq  %r14, %rcx
    jle   22f
    cmpb  $'\r', -1(%rcx)
    jne   22f
    decq  %rcx
    incq  fx_cnt(%rip)
22:
    # W001: strip trailing spaces/tabs
    movq  %rcx, %rax
23:
    cmpq  %r14, %rcx
    jle   24f
    movzbl -1(%rcx), %edx
    cmpl  $' ', %edx
    je    231f
    cmpl  $'\t', %edx
    jne   24f
231:
    decq  %rcx
    jmp   23b
24:
    cmpq  %rax, %rcx
    je    25f
    incq  fx_cnt(%rip)
25:
    movq  %rcx, 40(%rsp)             # trim_end

    # Copy [r14..trim_end) into fx_line_buf expanding leading tabs to 4 spaces (W002)
    movq  %r14, %rsi
    leaq  fx_line_buf(%rip), %rdi
    xorq  %rdx, %rdx                 # out idx
    xorl  %r8d, %r8d                 # saw_tab
    movl  $1, %r9d                   # in_leading_ws
26:
    cmpq  %rcx, %rsi
    jge   29f
    movzbl (%rsi), %eax
    testl %r9d, %r9d
    jz    28f
    cmpl  $' ', %eax
    je    27f
    cmpl  $'\t', %eax
    jne   275f
    # Expand leading tab -> 4 spaces
    cmpq  $490, %rdx
    jge   .Lfx_long_line
    movb  $' ', 0(%rdi,%rdx,1)
    movb  $' ', 1(%rdi,%rdx,1)
    movb  $' ', 2(%rdi,%rdx,1)
    movb  $' ', 3(%rdi,%rdx,1)
    addq  $4, %rdx
    movl  $1, %r8d
    incq  %rsi
    jmp   26b
275:
    xorl  %r9d, %r9d
27:
28:
    cmpq  $498, %rdx
    jge   .Lfx_long_line
    movb  %al, (%rdi,%rdx,1)
    incq  %rdx
    incq  %rsi
    jmp   26b
29:
    movb  $0, (%rdi,%rdx,1)
    testl %r8d, %r8d
    jz    30f
    incq  fx_cnt(%rip)
30:
    # Skip GAS/perf rewrites on non-GAS dialects
    cmpq  $0, 24(%rsp)
    jne   .Lfx_emit_orig

    # Compute indent_len
    leaq  fx_line_buf(%rip), %rsi
    xorq  %rcx, %rcx
31:
    cmpb  $' ', (%rsi,%rcx,1)
    jne   32f
    incq  %rcx
    jmp   31b
32:
    movq  %rcx, fx_indent_len(%rip)

    # Check inline suppression (# asff: allow / # noqa)
    movq  $0, 32(%rsp)
    leaq  fx_line_buf(%rip), %rdi
    leaq  fx_noqa1(%rip), %rsi
    call  asff_contains
    testl %eax, %eax
    jnz   33f
    leaq  fx_line_buf(%rip), %rdi
    leaq  fx_noqa2(%rip), %rsi
    call  asff_contains
    testl %eax, %eax
    jz    34f
33:
    movq  $1, 32(%rsp)
34:
    # Split fx_line_buf + indent_len into fx_code_buf and fx_cmt_ptr
    leaq  fx_line_buf(%rip), %rsi
    addq  fx_indent_len(%rip), %rsi
    leaq  fx_code_buf(%rip), %rdi
    xorq  %rcx, %rcx
    xorl  %edx, %edx                 # in_quote
    movq  $0, fx_cmt_ptr(%rip)
    xorl  %r12d, %r12d               # has_semicolon
35:
    movzbl (%rsi), %eax
    testl %eax, %eax
    jz    37f
    cmpl  $'"', %eax
    jne   351f
    xorl  $1, %edx
    jmp   354f
351:
    testl %edx, %edx
    jnz   354f
    cmpl  $'#', %eax
    jne   352f
    movq  %rsi, fx_cmt_ptr(%rip)
    jmp   37f
352:
    cmpl  $';', %eax
    jne   354f
    movl  $1, %r12d
354:
    cmpq  $500, %rcx
    jge   355f
    movb  %al, (%rdi,%rcx,1)
    incq  %rcx
355:
    incq  %rsi
    jmp   35b
37:
    # Trim trailing whitespace from fx_code_buf
    testq %rcx, %rcx
    jz    38f
    movzbl -1(%rdi,%rcx,1), %eax
    cmpl  $' ', %eax
    je    371f
    cmpl  $'\t', %eax
    jne   38f
371:
    decq  %rcx
    jmp   37b
38:
    movb  $0, (%rdi,%rcx,1)
    testq %rcx, %rcx
    jz    .Lfx_emit_orig

    # Track section & macro state
    cmpb  $'.', fx_code_buf(%rip)
    jne   40f
    leaq  fx_code_buf(%rip), %rdi
    leaq  fx_text(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    391f
    movq  $1, fx_in_text(%rip)
    jmp   .Lfx_emit_orig
391:
    leaq  fx_code_buf(%rip), %rdi
    leaq  fx_rodata(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   392f
    leaq  fx_code_buf(%rip), %rdi
    leaq  fx_data(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   392f
    leaq  fx_code_buf(%rip), %rdi
    leaq  fx_bss(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    393f
392:
    movq  $0, fx_in_text(%rip)
    jmp   .Lfx_emit_orig
393:
    leaq  fx_code_buf(%rip), %rdi
    leaq  fx_section(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    395f
    leaq  fx_code_buf(%rip), %rdi
    leaq  fx_text(%rip), %rsi
    call  asff_contains
    testl %eax, %eax
    jnz   394f
    leaq  fx_code_buf(%rip), %rdi
    leaq  fx_exec_q(%rip), %rsi
    call  asff_contains
    testl %eax, %eax
    jnz   394f
    movq  $0, fx_in_text(%rip)
    jmp   .Lfx_emit_orig
394:
    movq  $1, fx_in_text(%rip)
    jmp   .Lfx_emit_orig
395:
    leaq  fx_code_buf(%rip), %rdi
    leaq  fx_macro(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    396f
    incq  fx_macro_depth(%rip)
    jmp   .Lfx_emit_orig
396:
    leaq  fx_code_buf(%rip), %rdi
    leaq  fx_endm(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    .Lfx_emit_orig
    cmpq  $0, fx_macro_depth(%rip)
    jle   .Lfx_emit_orig
    decq  fx_macro_depth(%rip)
    jmp   .Lfx_emit_orig

40:
    # Only rewrite instructions in .text, outside macros, not suppressed, no ';'
    cmpq  $0, fx_in_text(%rip)
    je    .Lfx_emit_orig
    cmpq  $0, fx_macro_depth(%rip)
    jne   .Lfx_emit_orig
    cmpq  $0, 32(%rsp)
    jne   .Lfx_emit_orig
    testl %r12d, %r12d
    jnz   .Lfx_emit_orig

    call  fx_parse_insn
    # Never touch label lines (mnem ends with ':')
    leaq  fx_mnem(%rip), %rdi
    call  std_strlen
    testq %rax, %rax
    jz    .Lfx_emit_orig
    leaq  fx_mnem(%rip), %rcx
    cmpb  $':', -1(%rcx,%rax,1)
    je    .Lfx_emit_orig

    # ---- Fix P001: movq/movl $0, %reg -> xorl %r32, %r32 ----
    leaq  fx_mnem(%rip), %rdi
    leaq  fx_movq(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   .Lfx_p001_chk
    leaq  fx_mnem(%rip), %rdi
    leaq  fx_movl(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jz    .Lfx_p002
.Lfx_p001_chk:
    leaq  fx_op1(%rip), %rdi
    call  asff_perf_is_imm_zero
    testl %eax, %eax
    jz    .Lfx_p003
    leaq  fx_op2(%rip), %rdi
    call  asff_perf_reg_to_32
    testq %rax, %rax
    jz    .Lfx_p003
    movq  %rax, %rbx                 # r32 ptr
    movq  %r13, %rdi
    movq  %r15, %rsi
    call  asff_perf_flags_live
    testl %eax, %eax
    jnz   .Lfx_emit_orig
    # Emit: <indent>xorl  <r32>, <r32>[  <cmt>]\n
    leaq  fx_line_buf(%rip), %rdi
    movq  fx_indent_len(%rip), %rsi
    call  fx_emit_bytes
    leaq  fx_xorl_sp(%rip), %rdi
    call  fx_emit_str
    movq  %rbx, %rdi
    call  fx_emit_str
    leaq  fx_comma_sp(%rip), %rdi
    call  fx_emit_str
    movq  %rbx, %rdi
    call  fx_emit_str
    call  fx_emit_cmt_nl
    incq  fx_cnt(%rip)
    jmp   .Lfx_next

    # ---- Fix P003: movq %r64, %r64 -> delete ----
.Lfx_p003:
    leaq  fx_mnem(%rip), %rdi
    leaq  fx_movq(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jz    .Lfx_emit_orig
    leaq  fx_op1(%rip), %rdi
    call  asff_perf_is_gpr64
    testl %eax, %eax
    jz    .Lfx_emit_orig
    leaq  fx_op1(%rip), %rdi
    leaq  fx_op2(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jz    .Lfx_emit_orig
    call  fx_emit_deleted
    incq  fx_cnt(%rip)
    jmp   .Lfx_next

    # ---- Fix P002: cmp{q,l,w,b} $0, %reg -> test{q,l,w,b} %reg, %reg ----
.Lfx_p002:
    leaq  fx_mnem(%rip), %rdi
    leaq  fx_cmpq(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   .Lfx_p002_q
    leaq  fx_mnem(%rip), %rdi
    leaq  fx_cmpl(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   .Lfx_p002_l
    leaq  fx_mnem(%rip), %rdi
    leaq  fx_cmpw(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   .Lfx_p002_w
    leaq  fx_mnem(%rip), %rdi
    leaq  fx_cmpb(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jz    .Lfx_p004
    # cmpb
    leaq  fx_op1(%rip), %rdi
    call  asff_perf_is_imm_zero
    testl %eax, %eax
    jz    .Lfx_emit_orig
    leaq  fx_op2(%rip), %rdi
    call  asff_perf_is_gpr8
    testl %eax, %eax
    jz    .Lfx_emit_orig
    leaq  fx_testb_sp(%rip), %rbx
    jmp   .Lfx_p002_emit
.Lfx_p002_w:
    leaq  fx_op1(%rip), %rdi
    call  asff_perf_is_imm_zero
    testl %eax, %eax
    jz    .Lfx_emit_orig
    leaq  fx_op2(%rip), %rdi
    call  asff_perf_is_gpr16
    testl %eax, %eax
    jz    .Lfx_emit_orig
    leaq  fx_testw_sp(%rip), %rbx
    jmp   .Lfx_p002_emit
.Lfx_p002_l:
    leaq  fx_op1(%rip), %rdi
    call  asff_perf_is_imm_zero
    testl %eax, %eax
    jz    .Lfx_emit_orig
    leaq  fx_op2(%rip), %rdi
    call  asff_perf_is_gpr32
    testl %eax, %eax
    jz    .Lfx_emit_orig
    leaq  fx_testl_sp(%rip), %rbx
    jmp   .Lfx_p002_emit
.Lfx_p002_q:
    leaq  fx_op1(%rip), %rdi
    call  asff_perf_is_imm_zero
    testl %eax, %eax
    jz    .Lfx_emit_orig
    leaq  fx_op2(%rip), %rdi
    call  asff_perf_is_gpr64
    testl %eax, %eax
    jz    .Lfx_emit_orig
    leaq  fx_testq_sp(%rip), %rbx
.Lfx_p002_emit:
    leaq  fx_line_buf(%rip), %rdi
    movq  fx_indent_len(%rip), %rsi
    call  fx_emit_bytes
    movq  %rbx, %rdi
    call  fx_emit_str
    leaq  fx_op2(%rip), %rdi
    call  fx_emit_str
    leaq  fx_comma_sp(%rip), %rdi
    call  fx_emit_str
    leaq  fx_op2(%rip), %rdi
    call  fx_emit_str
    call  fx_emit_cmt_nl
    incq  fx_cnt(%rip)
    jmp   .Lfx_next

    # ---- Fix P004: addq/subq/shlq/shrq/salq/sarq $0, %r64 -> delete ----
.Lfx_p004:
    leaq  fx_mnem(%rip), %rdi
    leaq  fx_addq(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   .Lfx_p004_chk
    leaq  fx_mnem(%rip), %rdi
    leaq  fx_subq(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   .Lfx_p004_chk
    leaq  fx_mnem(%rip), %rdi
    leaq  fx_shlq(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   .Lfx_p004_chk
    leaq  fx_mnem(%rip), %rdi
    leaq  fx_shrq(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   .Lfx_p004_chk
    leaq  fx_mnem(%rip), %rdi
    leaq  fx_salq(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   .Lfx_p004_chk
    leaq  fx_mnem(%rip), %rdi
    leaq  fx_sarq(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jz    .Lfx_p005
.Lfx_p004_chk:
    leaq  fx_op1(%rip), %rdi
    call  asff_perf_is_imm_zero
    testl %eax, %eax
    jz    .Lfx_emit_orig
    leaq  fx_op2(%rip), %rdi
    call  asff_perf_is_gpr64
    testl %eax, %eax
    jz    .Lfx_emit_orig
    movq  %r13, %rdi
    movq  %r15, %rsi
    call  asff_perf_flags_live
    testl %eax, %eax
    jnz   .Lfx_emit_orig
    call  fx_emit_deleted
    incq  fx_cnt(%rip)
    jmp   .Lfx_next

    # ---- Fix P005: imulq/imull $2^k, %reg -> shlq/shll $k, %reg ----
.Lfx_p005:
    leaq  fx_mnem(%rip), %rdi
    leaq  fx_imulq(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   .Lfx_p005_q
    leaq  fx_mnem(%rip), %rdi
    leaq  fx_imull(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jz    .Lfx_p007
    # imull
    leaq  fx_op2(%rip), %rdi
    call  asff_perf_is_gpr32
    testl %eax, %eax
    jz    .Lfx_emit_orig
    leaq  fx_op1(%rip), %rdi
    movq  $30, %rsi
    call  asff_perf_pow2_shift
    testq %rax, %rax
    jz    .Lfx_emit_orig
    movq  %rax, %rbp
    leaq  fx_shll_sp(%rip), %rbx
    jmp   .Lfx_p005_emit
.Lfx_p005_q:
    leaq  fx_op2(%rip), %rdi
    call  asff_perf_is_gpr64
    testl %eax, %eax
    jz    .Lfx_emit_orig
    leaq  fx_op1(%rip), %rdi
    movq  $62, %rsi
    call  asff_perf_pow2_shift
    testq %rax, %rax
    jz    .Lfx_emit_orig
    movq  %rax, %rbp
    leaq  fx_shlq_sp(%rip), %rbx
.Lfx_p005_emit:
    movq  %r13, %rdi
    movq  %r15, %rsi
    call  asff_perf_flags_live
    testl %eax, %eax
    jnz   .Lfx_emit_orig
    leaq  fx_line_buf(%rip), %rdi
    movq  fx_indent_len(%rip), %rsi
    call  fx_emit_bytes
    movq  %rbx, %rdi
    call  fx_emit_str
    movq  %rbp, %rdi
    leaq  fx_num_buf(%rip), %rsi
    call  std_u64_to_dec
    leaq  fx_num_buf(%rip), %rdi
    call  fx_emit_str
    leaq  fx_comma_sp(%rip), %rdi
    call  fx_emit_str
    leaq  fx_op2(%rip), %rdi
    call  fx_emit_str
    call  fx_emit_cmt_nl
    incq  fx_cnt(%rip)
    jmp   .Lfx_next

    # ---- Fix P007: leaq (%r64), %r64 -> movq %src, %dst (or delete if same) ----
.Lfx_p007:
    leaq  fx_mnem(%rip), %rdi
    leaq  fx_leaq(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jz    .Lfx_p008
    leaq  fx_op1(%rip), %rdi
    leaq  fx_base_buf(%rip), %rsi
    call  asff_perf_extract_zero_lea_base
    testl %eax, %eax
    jz    .Lfx_emit_orig
    leaq  fx_op2(%rip), %rdi
    call  asff_perf_is_gpr64
    testl %eax, %eax
    jz    .Lfx_emit_orig
    leaq  fx_base_buf(%rip), %rdi
    leaq  fx_op2(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jz    .Lfx_p007_mov
    call  fx_emit_deleted
    incq  fx_cnt(%rip)
    jmp   .Lfx_next
.Lfx_p007_mov:
    leaq  fx_line_buf(%rip), %rdi
    movq  fx_indent_len(%rip), %rsi
    call  fx_emit_bytes
    leaq  fx_movq_sp(%rip), %rdi
    call  fx_emit_str
    leaq  fx_base_buf(%rip), %rdi
    call  fx_emit_str
    leaq  fx_comma_sp(%rip), %rdi
    call  fx_emit_str
    leaq  fx_op2(%rip), %rdi
    call  fx_emit_str
    call  fx_emit_cmt_nl
    incq  fx_cnt(%rip)
    jmp   .Lfx_next

    # ---- Fix P008: jmp <label> to immediately following <label>: -> delete ----
.Lfx_p008:
    leaq  fx_mnem(%rip), %rdi
    leaq  fx_jmp(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jz    .Lfx_emit_orig
    movq  %r13, %rdi
    movq  %r15, %rsi
    leaq  fx_op1(%rip), %rdx
    call  asff_perf_next_label_matches
    testl %eax, %eax
    jz    .Lfx_emit_orig
    call  fx_emit_deleted
    incq  fx_cnt(%rip)
    jmp   .Lfx_next

.Lfx_long_line:
    # Line too long for rewrite buffer: emit [r14..trim_end) + '\n' verbatim
    movq  %r14, %rdi
    movq  40(%rsp), %rsi
    subq  %r14, %rsi
    call  fx_emit_bytes
    leaq  fx_nl(%rip), %rdi
    call  fx_emit_str
    jmp   .Lfx_next

.Lfx_emit_orig:
    leaq  fx_line_buf(%rip), %rdi
    call  fx_emit_str
    leaq  fx_nl(%rip), %rdi
    call  fx_emit_str

.Lfx_next:
    movq  %r13, %r14
    cmpq  %r15, %r14
    jge   .Lfx_eof
    incq  %r14
    jmp   .Lfx_loop

.Lfx_eof:
    cmpq  $0, fx_wrap_inc(%rip)
    je    1f
    leaq  fx_endif_nl(%rip), %rdi
    call  fx_emit_str
1:
    cmpq  $0, fx_overflow(%rip)
    jne   2f
    movq  fx_out_cur(%rip), %rax
    subq  8(%rsp), %rax              # new_len
    movq  fx_cnt(%rip), %rdx         # fix_count
    jmp   3f
2:
    xorl  %eax, %eax
    xorl  %edx, %edx
3:
    addq  $48, %rsp
    popq  %r15
    popq  %r14
    popq  %r13
    popq  %r12
    popq  %rbx
    popq  %rbp
    ret
