# src/safety.s — Rust-grade static safety verifier for x86_64 GAS assembly
# Rules:
#   S001  Unbalanced stack pointer (push/pop or sub/add %rsp) at ret
#   S002  Callee-saved register clobbered without save/restore or mismatched pop order
#   S003  _start returns with `ret` instead of exit syscall (guaranteed SIGSEGV)
#   S004  %rcx or %r11 read after `syscall` without reload (kernel clobbers both)
#   S005  Bare numeric operand missing `$` prefix (dereferences absolute address)
#   S006  div/idiv without initializing %rdx (xor/mov/cqto/cdq)
#   S007  W^X violation: section is both writable and executable ("awx")
#   S008  Dangerous/privileged or wrong-ABI instruction (int $0x80, hlt, cli, sti, in/out)
#   S009  Global function falls through into next global function without terminator
#   S010  Undefined local .L* branch target
#   S011  syscall executed without setting syscall number in %rax
#   S012  Unmatched .if/.ifdef/.ifndef/.endif or .macro/.endm directive

.include "asmr-reuse/gas-macros/gas_test_jnz.inc"
.include "asmr-reuse/gas-macros/gas_test_jz.inc"
.include "asmr-reuse/gas-macros/gas_call_addr.inc"
.include "asmr-reuse/gas-macros/gas_test_cstr.inc"
.include "gas-macros/stack.inc"
.include "gas-macros/branch.inc"
.include "asmr-reuse/linux/linux_syscall0.inc"
.include "asmr-reuse/linux/linux_syscall2.inc"
.include "std/syscall.inc"
.include "mem/mem.inc"
.include "std/io.inc"
.include "asmr-reuse/std/std_fnv1a64_body.inc"
.include "include/scan_ops.inc"

.section .rodata
msg_s001: .asciz ": \033[31mS001\033[0m unbalanced stack pointer at `ret` (push/pop or sub/add %rsp mismatch)\n"
msg_s002_clob: .asciz ": \033[31mS002\033[0m callee-saved register modified without saving its incoming value\n"
msg_s002_order: .asciz ": \033[31mS002\033[0m callee-saved register popped out of order (mismatched push/pop)\n"
msg_s002_unrest: .asciz ": \033[31mS002\033[0m callee-saved register saved but not restored before `ret`\n"
msg_s003: .asciz ": \033[31mS003\033[0m `_start` must exit via syscall, not `ret` (guaranteed SIGSEGV)\n"
msg_s004: .asciz ": \033[31mS004\033[0m `%rcx`/`%r11` read after `syscall` without reload (kernel clobbers both)\n"
msg_s005: .asciz ": \033[31mS005\033[0m bare numeric operand missing `$` immediate prefix (dereferences absolute address)\n"
msg_s006: .asciz ": \033[31mS006\033[0m `div`/`idiv` without zeroing or sign-extending `%rdx` (SIGFPE / garbage)\n"
msg_s007: .asciz ": \033[31mS007\033[0m W^X violation: section has both writable and executable flags\n"
msg_s008: .asciz ": \033[31mS008\033[0m dangerous, privileged, or 32-bit ABI instruction in x86_64 user code\n"
msg_s009: .asciz ": \033[31mS009\033[0m function falls through into next global symbol without `ret`/`jmp`/`syscall`\n"
msg_s010: .asciz ": \033[31mS010\033[0m undefined local branch target (`.L*` label not defined in file)\n"
msg_s011: .asciz ": \033[31mS011\033[0m `syscall` without initializing syscall number in `%rax`\n"
msg_s012: .asciz ": \033[31mS012\033[0m unmatched conditional (`.if`/`.endif`) or macro (`.macro`/`.endm`) directive\n"

s_noqa1:    .asciz "asff: allow"
s_noqa2:    .asciz "noqa"
.irp name, globl, global, text, rodata, data, bss, section
s_\name: .asciz ".\name"
.endr
s_dottext:  .asciz ".text"
.irp name, if, ifdef, ifndef, ifb, ifnb, ifc, ifnc, endif, macro, endm
s_\name: .asciz ".\name"
.endr
s_returns_void: .asciz "# asff: returns-void"
s_cfi_start: .asciz ".cfi_startproc"
s_cfi_end:  .asciz ".cfi_endproc"
s_cfi_reg:  .asciz ".cfi_def_cfa_register"
s_cfi_adj:  .asciz ".cfi_adjust_cfa_offset"
s_cfi_off:  .asciz ".cfi_def_cfa_offset"
s_eh_begin: .asciz ".Lcst_begin"
s_eh_end:   .asciz ".Lcst_end"
s_uleb128:  .asciz ".uleb128"
s_byte:     .asciz ".byte"
s_lock:     .asciz "lock"
s_set:      .asciz "set"
s_start:    .asciz "_start"

.irp name, ret, retq, jmp, jmpq, ud2, call, callq, syscall, pushq, push, popq, pop, gas_push, gas_pop, gas_cfi_push, gas_cfi_pop
s_\name: .asciz "\name"
.endr
.irp name, gas_clear_qwords, gas_raxne, gas_digit, std_exit, linux_syscall, linux_sysl
s_\name: .asciz "\name"
.endr
.irp name, gas_span, gas_span32
s_\name: .asciz "\name"
.endr
.irp name, gas_save_args, gas_pass_args, gas_call_addr, gas_test_cstr, gas_index_addr, gas_index_addr_copy, gas_inc_jae, gas_next, gas_next2, gas_je_any, gas_je_cases, branch_str_any, gas_space_tab_branch, scan_space_tab_branch, gas_comdat, gas_rodata_comdat, gas_rust_section, gas_tail, mem_streq
s_\name: .asciz "\name"
.endr
.equ GAS_ARG_COUNT, 6
.equ GAS_ARG_SLOT, 192
gas_arg_names: .ascii "first\0\0\0second\0\0third\0\0\0fourth\0\0fifth\0\0\0sixth\0\0\0"
gas_arg_sources: .ascii "%rdi%rsi%rdx%rcx%r8\0%r9\0"
gas_branch_names: .ascii "width\0\0\0value\0\0\0space\0\0\0other\0\0\0"
gas_call_names: .ascii "address\0callee\0\0"
gas_index_names: .ascii "table\0\0\0shift\0\0\0index\0\0\0result\0\0"
gas_index_copy_names: .ascii "table\0\0\0shift\0\0\0index\0\0\0scratch\0result\0\0"
gas_inc_jae_names: .ascii "cursor\0\0limit\0\0\0target\0\0"
gas_next_names: .ascii "cursor\0\0target\0\0"
gas_tail_names: .ascii "symbol\0\0target\0\0"
s_tail_jump: .asciz ": jmp "
gas_next2_names: .ascii "first\0\0\0second\0\0target\0\0"
gas_digit_names: .ascii "target\0\0value\0\0\0"
gas_span_names: .ascii "source\0\0label\0\0\0length\0\0"
std_exit_names: .ascii "code\0\0\0\0"
linux_syscall_names: .ascii "nr\0\0\0\0\0\0a1\0\0\0\0\0\0a2\0\0\0\0\0\0a3\0\0\0\0\0\0"
.equ GAS_NO_OPERAND, GAS_ARG_COUNT
.equ GAS_EXIT_NR, GAS_ARG_COUNT + 1
.equ GAS_RAX, GAS_ARG_COUNT + 2
.equ GAS_RDI, GAS_ARG_COUNT + 3
.equ GAS_RSI, GAS_ARG_COUNT + 4
.equ GAS_RDX, GAS_ARG_COUNT + 5
.equ GAS_EAX, GAS_ARG_COUNT + 6
.equ GAS_ASCII_ZERO, GAS_ARG_COUNT + 7
.equ GAS_DIGIT_MAX, GAS_ARG_COUNT + 8
.equ GAS_EDX, GAS_ARG_COUNT + 9
gas_fixed_operands: .ascii "\0\0\0\0\0", "$60\0\0", "%rax\0", "%rdi\0", "%rsi\0", "%rdx\0", "%eax\0", "$48\0\0", "$9\0\0\0", "%edx\0"
# Each step contains an opcode, operand slots, a final-step marker and an immediate-source flag.
.macro macro_step opcode, source, destination, last=0, immediate=0
.Lmacro_step\@:
    .ascii "\opcode"
    .org .Lmacro_step\@ + 8
    .byte \source, \destination, \last, \immediate
.endm
gas_index_steps:
    macro_step shlq, 1, 2
    macro_step leaq, 0, 3
    macro_step addq, 2, 3, 1
gas_index_copy_steps:
    macro_step movq, 2, 3
    macro_step shlq, 1, 3
    macro_step leaq, 0, 4
    macro_step addq, 3, 4, 1
.macro span_steps width, length_reg
gas_span_\width\()_steps:
    macro_step movq, 0, GAS_RDI
    macro_step leaq, 1, GAS_RSI
    macro_step mov\width, 2, \length_reg, last=1, immediate=1
.endm
span_steps q, GAS_RDX
span_steps l, GAS_EDX
.purgem span_steps
gas_inc_jae_steps:
    macro_step incq, 0, GAS_NO_OPERAND
    macro_step cmpq, 1, 0
    macro_step jae, 2, GAS_NO_OPERAND, 1
gas_next_steps:
    macro_step incq, 0, GAS_NO_OPERAND
    macro_step jmp, 1, GAS_NO_OPERAND, 1
gas_next2_steps:
    macro_step incq, 0, GAS_NO_OPERAND
    macro_step incq, 1, GAS_NO_OPERAND
    macro_step jmp, 2, GAS_NO_OPERAND, 1
gas_digit_steps:
    macro_step subl, GAS_ASCII_ZERO, 1
    macro_step cmpl, GAS_DIGIT_MAX, 1
    macro_step ja, 0, GAS_NO_OPERAND, 1
std_exit_steps:
    macro_step movq, GAS_EXIT_NR, GAS_RAX
    macro_step movq, 0, GAS_RDI
    macro_step syscall, GAS_NO_OPERAND, GAS_NO_OPERAND, 1
linux_syscall_steps:
.irp count, 0, 1, 2, 3
    .long .Llinux_syscall_\count - linux_syscall_steps
.endr
.irp count, 0, 1, 2, 3
.Llinux_syscall_\count:
    macro_step movq, 0, GAS_RAX
    .if \count >= 1
        macro_step movq, 1, GAS_RDI
    .endif
    .if \count >= 2
        macro_step movq, 2, GAS_RSI
    .endif
    .if \count >= 3
        macro_step movq, 3, GAS_RDX
    .endif
    macro_step syscall, GAS_NO_OPERAND, GAS_NO_OPERAND, 1
.endr
linux_sysl_steps:
    macro_step movl, 0, GAS_EAX
    macro_step syscall, GAS_NO_OPERAND, GAS_NO_OPERAND, 1
.purgem macro_step
str_branch_names: .ascii "input\0\0\0target\0\0aliases\0"
s_rip_address: .asciz "(%rip)"
s_gas_test: .asciz "gas_test_"
gas_test_names: .ascii "width\0\0\0value\0\0\0target\0\0"
.irp name, subq, sub, addq, add, leave, leaveq, cqto, cqo, cdq, cltd, div, divq, divl, idiv, idivq, idivl
s_\name: .asciz "\name"
.endr
s_int:      .asciz "int"
s_0x80:     .asciz "$0x80"
s_128:      .asciz "$128"
.irp name, hlt, cli, sti, inb, inw, inl, outb, outw, outl, sysenter, sysexit, iret, iretq
s_\name: .asciz "\name"
.endr
s_rsp:      .asciz "%rsp"
s_rbp:      .asciz "%rbp"
s_cpuid:    .asciz "cpuid"
s_xchgq:    .asciz "xchgq"
.align 8
saf_cpuid_scratch:
    .ascii "%rsi\0", "%rdi\0", "%r8\0\0", "%r9\0\0", "%r10\0", "%r11\0"
s_movq:     .asciz "movq"
s_prsp:     .asciz "(%rsp)"
s_prbp:     .asciz "(%rbp)"
.irp name, xor, lea, leaq, mov, cmp, test, and, or, imul, shl, shr, sal, sar, inc, dec, neg, not, rep, loop
s_\name: .asciz "\name"
.endr
s_xchg:     .asciz "xchg"

# Register name tables
.irp name, rbx, ebx, bx, bl, bh, rbp, ebp, bp
r_\name: .asciz "%\name"
.endr
.irp name, bpl, r12, r12d, r12w, r12b, r13, r13d, r13w, r13b, r14, r14d, r14w, r14b, r15, r15d, r15w, r15b
r_\name: .asciz "%\name"
.endr

.irp name, rax, eax, ax, al, ah
r_\name: .asciz "%\name"
.endr

.irp name, rdx, edx, dx, dl, dh
r_\name: .asciz "%\name"
.endr

.irp name, rcx, ecx, cx, cl, ch, r11, r11d, r11w, r11b
r_\name: .asciz "%\name"
.endr

.section .bss
# Each entry is two qwords: label hash and whether a later edge targets it.
.equ SAF_LABEL_CAP, 131072
.equ SAF_LABEL_STRIDE, 16
saf_lbl_ht:      .space SAF_LABEL_CAP * SAF_LABEL_STRIDE
saf_lbl_base:    .space 8
saf_lbl_mask:    .space 8
saf_label_cnt:   .space 8
saf_lbl_overflow:.space 8
saf_glb_ht:      .space 131072  # 16384 * 8B open-addressed FNV-1a hash table
saf_global_cnt:  .space 8
saf_bsnap_cnt:   .space 8
# Per-function forward edges: hash, stack state, slot facts and push order.
.equ SAF_EDGE_SIZE, 192
.equ SAF_EDGE_LIMIT, 1024
saf_bsnap_tbl:   .space SAF_EDGE_LIMIT * SAF_EDGE_SIZE
.globl asff_saf_stack_unknown
asff_saf_stack_unknown: .space 8
saf_cfi_active:  .space 8
saf_probe_cfi:    .space 8
saf_eh_field:     .space 8
saf_cpuid_reg:   .space 8
saf_cpuid_line:  .space 8

saf_line_buf:    .space 512
saf_raw_line:    .space 512
saf_rest_ptr:    .space 8
saf_clear_cursor: .space 8
saf_args_pending: .space 8
saf_args_pass: .space 8
saf_macro_args: .space GAS_ARG_COUNT*GAS_ARG_SLOT
saf_branch_step: .space 8
saf_macro_step: .space 8
saf_case_cursor: .space 8
saf_case_jump: .space 8
saf_case_width: .space 1
saf_case_shared: .space 1
saf_follow_mnem: .space 8
saf_follow_operand: .space 8
saf_str_branch: .space 8
.globl asff_saf_next_line
asff_saf_next_line: .space 8   # End of current line, zero if another statement follows
.globl asff_saf_file_end
asff_saf_file_end: .space 8
.globl asff_saf_mnem
asff_saf_mnem:
saf_mnem:        .space 64
.globl asff_saf_op1
asff_saf_op1:
saf_op1:         .space 192
.globl asff_saf_op2
asff_saf_op2:
saf_op2:         .space 192
saf_tok:         .space 128

# Function state
saf_p1_rodata:   .space 8
saf_in_text:     .space 8
saf_if_depth:    .space 8
saf_macro_depth: .space 8
.globl asff_saf_in_func
asff_saf_in_func:
saf_in_func:     .space 8
.globl asff_saf_is_start
asff_saf_is_start:
saf_is_start:    .space 8
saf_func_has_insn: .space 8
saf_last_term:   .space 8
.globl asff_saf_sp_delta
asff_saf_sp_delta:
saf_sp_delta:    .space 8
saf_saved_mask:  .space 8
saf_clob_warned: .space 8
saf_push_stack:  .space 128     # 16 *(stack offset << 8 | register bit)
saf_push_depth:  .space 8
saf_sc_taint:    .space 8       # bit 0 = rcx, bit 1 = r11
saf_sc_defined:  .space 8       # SETcc wrote %cl, %r11b or %ch
saf_rdx_ready:   .space 8
saf_rax_ready:   .space 8
saf_path:        .space 8
.globl asff_saf_lineno
asff_saf_lineno:
saf_lineno:      .space 8

.text

# Helper: report error at current saf_path:saf_lineno with msg in %rdi
.globl asff_saf_err
asff_saf_err:
    movq  %rdi, %rsi
    movq  saf_lineno(%rip), %rdi
    jmp   asff_diag_emit

# Report a warning at the current file and line.
.globl asff_saf_warn
asff_saf_warn:
    movq  %rdi, %rsi
    movq  saf_lineno(%rip), %rdi
    jmp   asff_diag_warn

# Set the return contract from the comment on the current .cfi_startproc.
# rdi/rsi delimit the source line; the complete comment must match.
asff_read_return_contract:
    leaq  s_returns_void(%rip), %rcx
.Lret_contract_find:
    cmpq  %rsi, %rdi
    jae   .Lret_contract_done
    cmpb  $'#', (%rdi)
    je    .Lret_contract_match
    incq  %rdi
    jmp   .Lret_contract_find
.Lret_contract_match:
    movzbl (%rcx), %eax
    gas_test_jz l, %eax, .Lret_contract_tail
    cmpq  %rsi, %rdi
    jae   .Lret_contract_done
    cmpb  %al, (%rdi)
    jne   .Lret_contract_done
    incq  %rcx
    incq  %rdi
    jmp   .Lret_contract_match
.Lret_contract_tail:
    cmpq  %rsi, %rdi
    jae   .Lret_contract_void
    movzbl (%rdi), %eax
    incq  %rdi
    gas_je_any b, %al, .Lret_contract_tail, $' ', $'\t', $'\r'
    ret
.Lret_contract_void:
    movq  $1, asff_mem_returns_void(%rip)
.Lret_contract_done:
    ret

# Compare C strings in 16-byte groups once the first byte matches. SSE2 is
# baseline on x86-64. At a page boundary use the bytewise implementation.
.globl asff_scan_streq
asff_scan_streq:
    xorl  %edx, %edx
    movzbl (%rsi), %eax
    jmp   .Lscan_compare_first

.globl asff_scan_starts_with
asff_scan_starts_with:
    movl  $1, %edx
    movzbl (%rsi), %eax
    gas_test_jz l, %eax, .Lscan_compare_yes
.Lscan_compare_first:
    cmpb  %al, (%rdi)
    jne   .Lscan_compare_no
    gas_test_jz l, %eax, .Lscan_compare_yes
    pxor  %xmm2, %xmm2
.Lscan_compare_block:
    movl  %edi, %eax
    andl  $4095, %eax
    cmpl  $4080, %eax
    ja    .Lscan_compare_tail
    movl  %esi, %eax
    andl  $4095, %eax
    cmpl  $4080, %eax
    ja    .Lscan_compare_tail
    movdqu (%rdi), %xmm0
    movdqu (%rsi), %xmm1
    pcmpeqb %xmm1, %xmm0
    pcmpeqb %xmm2, %xmm1
    pmovmskb %xmm0, %ecx
    pmovmskb %xmm1, %eax
    xorl  $65535, %ecx
    movl  %eax, %r8d
    orl   %ecx, %r8d
    jnz   .Lscan_compare_stop
    addq  $16, %rdi
    addq  $16, %rsi
    jmp   .Lscan_compare_block
.Lscan_compare_stop:
    bsfl  %r8d, %r8d
    gas_test_jnz l, %edx, .Lscan_compare_prefix
    bt    %r8d, %ecx
    setnc %al
    movzbl %al, %eax
    ret
.Lscan_compare_prefix:
    bt    %r8d, %eax
    setc  %al
    movzbl %al, %eax
    ret
.Lscan_compare_tail:
    gas_test_jnz l, %edx, mem_starts_with
    jmp   mem_streq
.Lscan_compare_yes:
    movl  $1, %eax
    ret
.Lscan_compare_no:
    xorl  %eax, %eax
    ret

# Helper: check if C-string %rdi contains substring %rsi -> eax = 1/0
.globl asff_contains
asff_contains:
    gas_push r12, r13
    movq  %rdi, %r12
    movq  %rsi, %r13
1:
    cmpb  $0, (%r12)
    je    2f
    movq  %r12, %rdi
    movq  %r13, %rsi
    call  asff_scan_starts_with
    gas_test_jnz l, %eax, 3f
    incq  %r12
    jmp   1b
2:
    xorl  %eax, %eax
    gas_pop r13, r12
    ret
3:
    movl  $1, %eax
    gas_pop r13, r12
    ret

# Helper: strip comments (respecting "...") & trim ws from [rdi..rsi) -> saf_line_buf
# Returns eax = 1 if line has inline suppression (# asff: allow / # noqa), 0 otherwise
.globl asff_clean_line
.hidden asff_clean_line
asff_clean_line:
    gas_push rbx, r12, r13
    movq  %rdi, %r12         # start
    movq  %rsi, %r13         # end
    xorl  %ebx, %ebx         # in_quote
    xorl  %ecx, %ecx         # out_idx
    leaq  saf_line_buf(%rip), %rdx
    xorl  %r8d, %r8d         # suppress flag

    # First copy into saf_line_buf up to unquoted '#'
1:
    cmpq  %r13, %r12
    jge   2f
    movzbl (%r12), %eax
    cmpl  $'\r', %eax
    je    2f
    cmpl  $'"', %eax
    jne   11f
    xorl  $1, %ebx
    jmp   12f
11:
    gas_test_jnz l, %ebx, 12f
    cmpl  $'#', %eax
    je    15f
12:
    cmpl  $510, %ecx
    jge   13f
    movb  %al, (%rdx,%rcx,1)
    incq  %rcx
13:
    incq  %r12
    jmp   1b

15:
    # Found comment starting at %r12 -> check if comment contains "asff: allow" or "noqa"
    movb  $0, (%rdx,%rcx,1)
    # Temporarily scan [%r12 .. %r13) into saf_tok for substring match
    gas_push rcx
    xorq  %r9, %r9
    leaq  saf_tok(%rip), %rdi
16:
    cmpq  %r13, %r12
    jge   17f
    cmpq  $126, %r9
    jge   17f
    movb  (%r12), %al
    movb  %al, (%rdi,%r9,1)
    incq  %r9
    incq  %r12
    jmp   16b
17:
    movb  $0, (%rdi,%r9,1)
    scan_test_pair asff_contains, saf_tok, s_noqa1
    jnz   18f
    scan_test_pair asff_contains, saf_tok, s_noqa2
18:
    movl  %eax, %r8d
    gas_pop rcx

2:
    # Trim trailing spaces/tabs
    leaq  saf_line_buf(%rip), %rdx
21:
    gas_test_jz q, %rcx, 22f
    movzbl -1(%rdx,%rcx,1), %eax
    scan_space_tab_branch l, %eax, 211f, 22f
211:
    decq  %rcx
    jmp   21b
22:
    movb  $0, (%rdx,%rcx,1)

    # Trim leading spaces/tabs by shifting left
    xorq  %rdi, %rdi
23:
    movzbl (%rdx,%rdi,1), %eax
    scan_space_tab_branch l, %eax, 231f, 24f
231:
    incq  %rdi
    jmp   23b
24:
    gas_test_jz q, %rdi, 26f
    xorq  %rsi, %rsi
25:
    movb  (%rdx,%rdi,1), %al
    movb  %al, (%rdx,%rsi,1)
    gas_test_jz b, %al, 26f
    incq  %rdi
    incq  %rsi
    jmp   25b
26:
    movl  %r8d, %eax
    gas_pop r13, r12, rbx
    ret

# Helper: 64-bit FNV-1a hash of buffer (rdi=ptr, rsi=len) -> rax != 0
asff_fnv1a_n:
    gas_push rdi, rsi
    std_fnv1a64_body
    gas_pop rsi, rdi
    jmp   .Lfnv_nonzero

# Helper: 64-bit FNV-1a hash of NUL-terminated C-string (rdi) -> rax != 0
asff_fnv1a_cstr:
    movabsq $14695981039346656037, %rax
    movabsq $1099511628211, %rcx
1:
    movzbl (%rdi), %edx
    gas_test_jz b, %dl, .Lfnv_nonzero
    xorq  %rdx, %rax
    imulq %rcx, %rax
    incq  %rdi
    jmp   1b
.Lfnv_nonzero:
    gas_test_jnz q, %rax, 3f
    movq  $1, %rax
3:
    ret

# Helper: insert global symbol (rdi=ptr, rsi=len) into saf_glb_ht
asff_glb_ht_insert:
    cmpq  $12288, saf_global_cnt(%rip)
    jae   .Lghi_done
    call  asff_fnv1a_n
    movq  %rax, %rcx
    andq  $0x3fff, %rcx
    leaq  saf_glb_ht(%rip), %r8
.Lghi_probe:
    movq  (%r8,%rcx,8), %rdx
    gas_test_jz q, %rdx, .Lghi_store
    cmpq  %rax, %rdx
    je    .Lghi_done
    incq  %rcx
    andq  $0x3fff, %rcx
    jmp   .Lghi_probe
.Lghi_store:
    movq  %rax, (%r8,%rcx,8)
    incq  saf_global_cnt(%rip)
.Lghi_done:
    ret

# Helper: check if symbol %rdi is in saf_glb_ht -> eax = 1/0
asff_is_global_sym:
    call  asff_fnv1a_cstr
    movq  %rax, %rcx
    andq  $0x3fff, %rcx
    leaq  saf_glb_ht(%rip), %r8
.Ligs_probe:
    movq  (%r8,%rcx,8), %rdx
    gas_test_jz q, %rdx, .Ligs_no
    cmpq  %rax, %rdx
    je    .Ligs_yes
    incq  %rcx
    andq  $0x3fff, %rcx
    jmp   .Ligs_probe
.Ligs_yes:
    movl  $1, %eax
    ret
.Ligs_no:
    xorl  %eax, %eax
    ret

# Find hash %rax in the current table, or its empty slot. Result is %rcx.
asff_lbl_slot:
    movq  saf_lbl_base(%rip), %r8
    movq  saf_lbl_mask(%rip), %r10
    movq  %rax, %rdx
.Llbl_probe:
    andq  %r10, %rdx
    movq  %rdx, %rcx
    shlq  $4, %rcx
    addq  %r8, %rcx
    gas_je_any q, (%rcx), .Llbl_found, $0, %rax
    incq  %rdx
    jmp   .Llbl_probe
.Llbl_found:
    ret

# Grow at 75% occupancy and rehash the live entries with their edge flags.
asff_lbl_grow:
    gas_push r12, r13, r14, r15
    movq  saf_lbl_base(%rip), %r12
    movq  saf_lbl_mask(%rip), %r13
    incq  %r13
    shlq  $4, %r13
    leaq  (%r13,%r13), %rdi
    call  std_alloc
    gas_test_jz q, %rax, .Llbl_alloc_failed
    movq  %rax, saf_lbl_base(%rip)
    movq  saf_lbl_mask(%rip), %rax
    leaq  1(%rax,%rax), %rax
    movq  %rax, saf_lbl_mask(%rip)
    movq  %r12, %r14
    leaq  (%r12,%r13), %r15
.Llbl_rehash:
    movq  (%r14), %rax
    gas_test_jz q, %rax, .Llbl_rehash_next
    call  asff_lbl_slot
    movq  %rax, (%rcx)
    movq  8(%r14), %rax
    movq  %rax, 8(%rcx)
.Llbl_rehash_next:
    addq  $SAF_LABEL_STRIDE, %r14
    cmpq  %r15, %r14
    jb    .Llbl_rehash
    cmpq  $(SAF_LABEL_CAP * SAF_LABEL_STRIDE), %r13
    je    .Llbl_grow_done
    linux_syscall2 $STD_SYS_MUNMAP, %r12, %r13
    jmp   .Llbl_grow_done
.Llbl_alloc_failed:
    movq  $1, saf_lbl_overflow(%rip)
.Llbl_grow_done:
    gas_pop r15, r14, r13, r12
    ret

# Insert a local label (rdi=ptr, rsi=len).
asff_lbl_ht_insert:
    cmpq  $0, saf_lbl_overflow(%rip)
    jne   .Llbl_insert_done
    call  asff_fnv1a_n
    movq  saf_lbl_mask(%rip), %rdx
    incq  %rdx
    shrq  $2, %rdx
    leaq  (%rdx,%rdx,2), %rdx
    cmpq  %rdx, saf_label_cnt(%rip)
    jb    .Llbl_insert_slot
    pushq %rax
    call  asff_lbl_grow
    gas_pop rax
    cmpq  $0, saf_lbl_overflow(%rip)
    jne   .Llbl_insert_done
.Llbl_insert_slot:
    call  asff_lbl_slot
    cmpq  $0, (%rcx)
    jne   .Llbl_insert_done
    movq  %rax, (%rcx)
    incq  saf_label_cnt(%rip)
.Llbl_insert_done:
    ret

# eax = label found or table incomplete, rcx = matched entry (zero if absent).
asff_has_local_label:
    call  asff_fnv1a_cstr
    call  asff_lbl_slot
    cmpq  $0, (%rcx)
    je    .Lhll_missing
    movl  $1, %eax
    ret
.Lhll_missing:
    xorl  %ecx, %ecx
    movl  saf_lbl_overflow(%rip), %eax
    ret

# Mark a later branch or a compiler jump-table reference to a known .L label.
asff_mark_backward_edge:
    leaq  saf_line_buf(%rip), %rdi
    movzbl (%rdi), %r9d
asff_mark_edge_operand:
1:
    movzbl (%rdi), %eax
    gas_test_jz l, %eax, 4f
    gas_je_space_tab b, %al, 2f
    incq  %rdi
    jmp   1b
2:
    incq  %rdi
    gas_je_space_tab b, (%rdi), 2b
    cmpw  $0x4c2e, (%rdi)     # ".L"
    jne   4f
    movq  %rdi, %rsi
3:
    movzbl (%rsi), %eax
    gas_test_jz l, %eax, 31f
    gas_je_any b, %al, 31f, $' ', $'\t', $';'
    cmpb  $'e', %r9b
    jne   .Ledge_match_table
    cmpl  $0x664c2e2d, (%rsi) # "-.Lf" in .uleb128 .Ltmp...-.Lfunc_begin...
    je    33f
.Ledge_match_table:
    cmpl  $0x4a4c2e2d, (%rsi) # "-.LJ" in .long .LBB...-.LJTI...
    jne   32f
    gas_je_any w, 4(%rsi), 33f, $0x4954  # "TI"
32:
    incq  %rsi
    jmp   3b
31:
    cmpb  $'j', %r9b
    jne   4f
33:
    movb  $0, (%rsi)
asff_mark_known_label:
    call  asff_has_local_label
    gas_test_jz q, %rcx, 4f
    movq  $1, 8(%rcx)
4:
    ret

# LLVM LSDA call-site entries are start, length, landing pad and action.
# Mark the third field only: call sites and range boundaries fall through.
asff_mark_eh_edge:
    cmpl  $0x73634c2e, saf_line_buf(%rip) # ".Lcs"
    jne   .Leh_field
    leaq  saf_line_buf(%rip), %rdi
    scan_prefix s_eh_begin
    jz    .Leh_end
    clear_qwords saf_eh_field
    ret
.Leh_end:
    leaq  saf_line_buf(%rip), %rdi
    scan_prefix s_eh_end
    jz    .Leh_done
    movq  $-1, saf_eh_field(%rip)
    ret
.Leh_field:
    cmpq  $0, saf_eh_field(%rip)
    jl    .Leh_done
    leaq  saf_line_buf(%rip), %rdi
    scan_prefix s_uleb128
    jnz   .Leh_uleb
    leaq  saf_line_buf(%rip), %rdi
    scan_prefix s_byte
    jz    .Leh_done
    jmp   .Leh_advance
.Leh_uleb:
    cmpq  $2, saf_eh_field(%rip)
    jne   .Leh_advance
    leaq  saf_line_buf(%rip), %rdi
    movl  $'e', %r9d
    call  asff_mark_edge_operand
.Leh_advance:
    incq  saf_eh_field(%rip)
    andq  $3, saf_eh_field(%rip)
.Leh_done:
    ret

# Helper: map register string %rdi to callee-saved bitmask (1=rbx,2=rbp,4=r12,8=r13,16=r14,32=r15) or 0
asff_callee_bit:
    gas_push r12
    movq  %rdi, %r12
    cmpb  $'%', (%r12)
    jne   .Lcb_zero

    # rbx family
    scan_test r_rbx
    jnz   .Lcb_rbx
    movq  %r12, %rdi
    scan_test r_ebx
    jnz   .Lcb_rbx
    movq  %r12, %rdi
    scan_test r_bx
    jnz   .Lcb_rbx
    movq  %r12, %rdi
    scan_test r_bl
    jnz   .Lcb_rbx
    movq  %r12, %rdi
    scan_test r_bh
    jnz   .Lcb_rbx

    # rbp family
    movq  %r12, %rdi
    scan_test r_rbp
    jnz   .Lcb_rbp
    movq  %r12, %rdi
    scan_test r_ebp
    jnz   .Lcb_rbp
    movq  %r12, %rdi
    scan_test r_bp
    jnz   .Lcb_rbp
    movq  %r12, %rdi
    scan_test r_bpl
    jnz   .Lcb_rbp

    # r12 family
    movq  %r12, %rdi
    scan_test r_r12
    jnz   .Lcb_r12
    movq  %r12, %rdi
    scan_test r_r12d
    jnz   .Lcb_r12
    movq  %r12, %rdi
    scan_test r_r12w
    jnz   .Lcb_r12
    movq  %r12, %rdi
    scan_test r_r12b
    jnz   .Lcb_r12

    # r13 family
    movq  %r12, %rdi
    scan_test r_r13
    jnz   .Lcb_r13
    movq  %r12, %rdi
    scan_test r_r13d
    jnz   .Lcb_r13
    movq  %r12, %rdi
    scan_test r_r13w
    jnz   .Lcb_r13
    movq  %r12, %rdi
    scan_test r_r13b
    jnz   .Lcb_r13

    # r14 family
    movq  %r12, %rdi
    scan_test r_r14
    jnz   .Lcb_r14
    movq  %r12, %rdi
    scan_test r_r14d
    jnz   .Lcb_r14
    movq  %r12, %rdi
    scan_test r_r14w
    jnz   .Lcb_r14
    movq  %r12, %rdi
    scan_test r_r14b
    jnz   .Lcb_r14

    # r15 family
    movq  %r12, %rdi
    scan_test r_r15
    jnz   .Lcb_r15
    movq  %r12, %rdi
    scan_test r_r15d
    jnz   .Lcb_r15
    movq  %r12, %rdi
    scan_test r_r15w
    jnz   .Lcb_r15
    movq  %r12, %rdi
    scan_test r_r15b
    jnz   .Lcb_r15

.Lcb_zero:
    xorl  %eax, %eax
    gas_pop r12
    ret
.Lcb_rbx:
    movl  $1, %eax
    gas_pop r12
    ret
.Lcb_rbp:
    movl  $2, %eax
    gas_pop r12
    ret
.Lcb_r12:
    movl  $4, %eax
    gas_pop r12
    ret
.Lcb_r13:
    movl  $8, %eax
    gas_pop r12
    ret
.Lcb_r14:
    movl  $16, %eax
    gas_pop r12
    ret
.Lcb_r15:
    movl  $32, %eax
    gas_pop r12
    ret

# Helper: check if operand %rdi is %rax/%eax/%ax/%al/%ah -> eax = 1/0
asff_is_rax_reg:
    gas_push r12
    movq  %rdi, %r12
    cmpb  $'%', (%r12)
    jne   2f
    scan_test r_rax
    jnz   1f
    movq  %r12, %rdi
    scan_test r_eax
    jnz   1f
    movq  %r12, %rdi
    scan_test r_ax
    jnz   1f
    movq  %r12, %rdi
    scan_test r_al
    jnz   1f
    movq  %r12, %rdi
    scan_test r_ah
    jnz   1f
2:
    xorl  %eax, %eax
    gas_pop r12
    ret
1:
    movl  $1, %eax
    gas_pop r12
    ret

# Helper: check if operand %rdi is %rdx/%edx/%dx/%dl/%dh -> eax = 1/0
asff_is_rdx_reg:
    gas_push r12
    movq  %rdi, %r12
    cmpb  $'%', (%r12)
    jne   2f
    scan_test r_rdx
    jnz   1f
    movq  %r12, %rdi
    scan_test r_edx
    jnz   1f
    movq  %r12, %rdi
    scan_test r_dx
    jnz   1f
    movq  %r12, %rdi
    scan_test r_dl
    jnz   1f
    movq  %r12, %rdi
    scan_test r_dh
    jnz   1f
2:
    xorl  %eax, %eax
    gas_pop r12
    ret
1:
    movl  $1, %eax
    gas_pop r12
    ret

# Helper: check if operand %rdi mentions %rcx/%ecx/%cx/%cl/%ch (bit 0) or %r11* (bit 1)
# Works for both direct registers AND memory operands like (%rcx,%r11,8)!
asff_rcx_r11_mask:
    gas_push r12, rbx
    movq  %rdi, %r12
    xorl  %ebx, %ebx

    gas_test_cstr r_rcx, asff_contains
    jnz   1f
    movq  %r12, %rdi
    gas_test_cstr r_ecx, asff_contains
    jnz   1f
    movq  %r12, %rdi
    gas_test_cstr r_cx, asff_contains
    jnz   1f
    movq  %r12, %rdi
    gas_test_cstr r_cl, asff_contains
    jnz   1f
    movq  %r12, %rdi
    gas_test_cstr r_ch, asff_contains
    jz    2f
1:
    orl   $1, %ebx
2:
    movq  %r12, %rdi
    gas_test_cstr r_r11, asff_contains
    jz    3f
    orl   $2, %ebx
3:
    movl  %ebx, %eax
    gas_pop rbx, r12
    ret

# Exact byte-register replacements after a syscall. Wider reads remain tainted.
asff_sc_byte_bit:
    xorl  %eax, %eax
    cmpl  $0x006c6325, (%rdi)  # %cl
    jne   .Lsc_byte_high
    movl  $1, %eax
    ret
.Lsc_byte_high:
    cmpl  $0x00686325, (%rdi)  # %ch
    jne   .Lsc_byte_r11
    movl  $4, %eax
    ret
.Lsc_byte_r11:
    cmpl  $0x31317225, (%rdi)  # %r11b
    jne   .Lsc_byte_done
    cmpw  $'b', 4(%rdi)
    jne   .Lsc_byte_done
    movl  $2, %eax
.Lsc_byte_done:
    ret

asff_sc_read_mask:
    call  asff_sc_byte_bit
    testq %rax, saf_sc_defined(%rip)
    jz    asff_rcx_r11_mask
    xorl  %eax, %eax
    ret

# Helper: parse immediate "$123" or "$0x10" from %rdi -> rax = value, rdx = 1 if valid else 0
.globl asff_parse_imm
asff_parse_imm:
    xorl  %edx, %edx
    xorl  %eax, %eax
    cmpb  $'$', (%rdi)
    jne   .Lpi_fail
    incq  %rdi
.Lpi_unsigned:
    # Check 0x hex
    cmpb  $'0', (%rdi)
    jne   .Lpi_dec
    gas_je_any b, 1(%rdi), .Lpi_hex, $'x', $'X'
.Lpi_dec:
    movzbl (%rdi), %ecx
    subl  $'0', %ecx
    cmpl  $9, %ecx
    ja    .Lpi_fail
    xorq  %rax, %rax
1:
    movzbl (%rdi), %ecx
    gas_test_jz l, %ecx, .Lpi_ok
    subl  $'0', %ecx
    cmpl  $9, %ecx
    ja    .Lpi_fail
    imulq $10, %rax, %rax
    addq  %rcx, %rax
    incq  %rdi
    jmp   1b
.Lpi_hex:
    addq  $2, %rdi
    xorq  %rax, %rax
    cmpb  $0, (%rdi)
    je    .Lpi_fail
2:
    movzbl (%rdi), %ecx
    gas_test_jz l, %ecx, .Lpi_ok
    cmpl  $'0', %ecx
    jl    .Lpi_fail
    cmpl  $'9', %ecx
    jle   21f
    cmpl  $'a', %ecx
    jl    22f
    cmpl  $'f', %ecx
    jle   23f
    jmp   .Lpi_fail
22:
    cmpl  $'A', %ecx
    jl    .Lpi_fail
    cmpl  $'F', %ecx
    jg    .Lpi_fail
    subl  $('A' - 10), %ecx
    jmp   24f
21:
    subl  $'0', %ecx
    jmp   24f
23:
    subl  $('a' - 10), %ecx
24:
    shlq  $4, %rax
    addq  %rcx, %rax
    incq  %rdi
    jmp   2b
.Lpi_ok:
    movl  $1, %edx
    ret
.Lpi_fail:
    xorl  %edx, %edx
    xorl  %eax, %eax
    ret

# Helper: check if operand %rdi is a bare numeric literal (S005: missing `$`) -> eax = 1/0
asff_is_bare_number:
    movq  %rdi, %rsi
    cmpb  $0, (%rsi)
    je    .Lbn_no
    cmpb  $'-', (%rsi)
    jne   1f
    incq  %rsi
1:
    movzbl (%rsi), %eax
    subl  $'0', %eax
    cmpl  $9, %eax
    ja    .Lbn_no
    # Scan entire operand: if it has '(' or ':' -> valid memory/segment operand, NOT bare number
    # If it ends with 'f' or 'b' and only digits before it -> numeric local label, NOT bare number
    movq  %rsi, %rcx
2:
    movzbl (%rcx), %eax
    gas_test_jz l, %eax, .Lbn_yes
    gas_je_any l, %eax, .Lbn_no, $'(', $':'
    gas_je_any l, %eax, 21f, $'x', $'X'
    cmpl  $'0', %eax
    jl    .Lbn_no
    cmpl  $'9', %eax
    jle   21f
    # Allow hex digits only if starts with 0x
    cmpb  $'0', (%rsi)
    jne   .Lbn_no
    cmpb  $'x', 1(%rsi)
    je    22f
    cmpb  $'X', 1(%rsi)
    jne   .Lbn_no
22:
    cmpl  $'a', %eax
    jl    23f
    cmpl  $'f', %eax
    jle   21f
    jmp   .Lbn_no
23:
    cmpl  $'A', %eax
    jl    .Lbn_no
    cmpl  $'F', %eax
    jg    .Lbn_no
21:
    incq  %rcx
    jmp   2b
.Lbn_yes:
    movl  $1, %eax
    ret
.Lbn_no:
    xorl  %eax, %eax
    ret

# Helper: split saf_line_buf into saf_mnem, saf_op1, saf_op2
asff_split_insn:
    leaq  saf_line_buf(%rip), %rdi
    leaq  saf_mnem(%rip), %rsi
    jmp   asff_saf_split_stmt

# rdi = statement, rsi = output (64-byte mnemonic and two 192-byte operands).
.globl asff_saf_split_stmt
asff_saf_split_stmt:
    movq  %rsi, %r8
    movq  %rdi, %rsi
    movq  %r8, %rdi
    xorq  %rcx, %rcx
    movb  $0, 64(%r8)
    movb  $0, 256(%r8)
1:
    movzbl (%rsi), %eax
    gas_test_jz l, %eax, 19f
    gas_je_space_tab l, %eax, 19f
    cmpq  $62, %rcx
    jge   11f
    # Lowercase ASCII A-Z
    cmpl  $'A', %eax
    jl    10f
    cmpl  $'Z', %eax
    jg    10f
    addl  $32, %eax
10:
    movb  %al, (%rdi,%rcx,1)
    incq  %rcx
11:
    incq  %rsi
    jmp   1b
19:
    movb  $0, (%rdi,%rcx,1)

    # Skip ws before op1
2:
    movzbl (%rsi), %eax
    scan_space_tab_branch l, %eax, 21f, 22f
21:
    incq  %rsi
    jmp   2b
22:
    gas_test_jz l, %eax, .Lsi_done

    # Read op1 until top-level ',' or NUL (tracking paren depth)
    leaq  64(%r8), %rdi
    xorq  %rcx, %rcx
    xorl  %edx, %edx         # paren depth
3:
    movzbl (%rsi), %eax
    gas_test_jz l, %eax, 39f
    cmpl  $'(', %eax
    jne   31f
    incl  %edx
    jmp   33f
31:
    cmpl  $')', %eax
    jne   32f
    decl  %edx
    jmp   33f
32:
    gas_test_jnz l, %edx, 33f
    cmpl  $',', %eax
    je    38f
33:
    cmpq  $190, %rcx
    jge   34f
    movb  %al, (%rdi,%rcx,1)
    incq  %rcx
34:
    incq  %rsi
    jmp   3b
38:
    incq  %rsi               # skip ','
    # Trim trailing ws from op1
39:
    gas_test_jz q, %rcx, 392f
    movzbl -1(%rdi,%rcx,1), %eax
    scan_space_tab_branch l, %eax, 391f, 392f
391:
    decq  %rcx
    jmp   39b
392:
    movb  $0, (%rdi,%rcx,1)

    # Skip ws before op2
4:
    movzbl (%rsi), %eax
    scan_space_tab_branch l, %eax, 41f, 42f
41:
    incq  %rsi
    jmp   4b
42:
    gas_test_jz l, %eax, .Lsi_done
    leaq  256(%r8), %rdi
    xorq  %rcx, %rcx
43:
    movzbl (%rsi), %eax
    gas_test_jz l, %eax, 49f
    cmpq  $190, %rcx
    jge   44f
    movb  %al, (%rdi,%rcx,1)
    incq  %rcx
44:
    incq  %rsi
    jmp   43b
49:
    gas_test_jz q, %rcx, 492f
    movzbl -1(%rdi,%rcx,1), %eax
    scan_space_tab_branch l, %eax, 491f, 492f
491:
    decq  %rcx
    jmp   49b
492:
    movb  $0, (%rdi,%rcx,1)
.Lsi_done:
    ret

# Find the pending edges for the next definition of a label.
# rdi = label; rax = snapshot or zero, rdx = hash
asff_find_edge:
    call  asff_fnv1a_cstr
asff_find_hashed_edge:
    movq  %rax, %rdx
    movq  saf_bsnap_cnt(%rip), %rcx
    leaq  saf_bsnap_tbl(%rip), %rax
.Ledge_search:
    gas_test_jz q, %rcx, .Ledge_missing
    cmpq  %rdx, 0(%rax)
    je    .Ledge_found
    addq  $SAF_EDGE_SIZE, %rax
    decq  %rcx
    jmp   .Ledge_search
.Ledge_missing:
    xorl  %eax, %eax
.Ledge_found:
    ret

# rdi = target label; record stack facts for its forward entry.
asff_record_branch_snap:
    gas_je_any b, (%rdi), .Ledge_return, $0, $'*'
    movzbl (%rdi), %eax
    subl  $'0', %eax
    cmpl  $9, %eax
    ja    .Ledge_named
    # `12f` targets the next `12:`. Consuming the entry at that definition
    # lets the same numeric label be reused later without aliasing its state.
    xorl  %esi, %esi
.Ledge_numeric_digit:
    movzbl (%rdi,%rsi,1), %eax
    subl  $'0', %eax
    cmpl  $9, %eax
    ja    .Ledge_numeric_end
    incq  %rsi
    jmp   .Ledge_numeric_digit
.Ledge_numeric_end:
    cmpw  $'f', (%rdi,%rsi,1)
    jne   .Ledge_return
    call  asff_fnv1a_n
    call  asff_find_hashed_edge
    jmp   .Ledge_found_target
.Ledge_named:
    call  asff_find_edge
.Ledge_found_target:
    gas_test_jnz q, %rax, .Ledge_merge
    movq  saf_bsnap_cnt(%rip), %rcx
    cmpq  $SAF_EDGE_LIMIT, %rcx
    jae   .Ledge_return
    imulq $SAF_EDGE_SIZE, %rcx, %rcx
    leaq  saf_bsnap_tbl(%rip), %rax
    addq  %rcx, %rax
    incq  saf_bsnap_cnt(%rip)
    movq  %rdx, 0(%rax)
    movq  saf_sp_delta(%rip), %rdx
    movq  %rdx, 8(%rax)
    movq  saf_saved_mask(%rip), %rdx
    movq  %rdx, 16(%rax)
    movq  saf_push_depth(%rip), %rdx
    movq  %rdx, 24(%rax)
    movq  asff_mem_slot_init(%rip), %rdx
    movq  %rdx, 32(%rax)
    movq  asff_saf_stack_unknown(%rip), %rdx
    orq   asff_mem_dyn_rsp(%rip), %rdx
    movq  %rdx, 40(%rax)
    movq  asff_mem_narrow_mask(%rip), %rdx
    movq  %rdx, 176(%rax)
    leaq  48(%rax), %rdi
    leaq  saf_push_stack(%rip), %rsi
    movq  $128, %rdx
    jmp   mem_memcpy
.Ledge_merge:
    movq  asff_mem_narrow_mask(%rip), %rdx
    andq  %rdx, 176(%rax)
    # Keep definite facts only. A slot is uninitialized if every incoming
    # state proves it. Conflicting frame shapes cannot justify a stack error.
    movq  asff_mem_slot_init(%rip), %rdx
    orq   %rdx, 32(%rax)
    movq  asff_saf_stack_unknown(%rip), %rdx
    orq   asff_mem_dyn_rsp(%rip), %rdx
    orq   %rdx, 40(%rax)
    movq  saf_sp_delta(%rip), %rdx
    cmpq  %rdx, 8(%rax)
    jne   .Ledge_conflict
    movq  saf_push_depth(%rip), %rdx
    cmpq  %rdx, 24(%rax)
    jne   .Ledge_conflict
    movq  saf_saved_mask(%rip), %rdx
    cmpq  %rdx, 16(%rax)
    jne   .Ledge_conflict
    call  asff_compare_push_order
    jne   .Ledge_conflict
.Ledge_return:
    ret
.Ledge_conflict:
    movq  $1, 40(%rax)
    ret

# rdi = label; use its direct edge after a terminator, or merge fallthrough.
asff_restore_label_snap:
    call  asff_find_edge
    gas_test_jz q, %rax, .Llabel_without_edge
    movq  $0, 0(%rax)
    cmpq  $0, saf_last_term(%rip)
    je    .Llabel_merge
    movq  8(%rax), %rdx
    movq  %rdx, saf_sp_delta(%rip)
    movq  16(%rax), %rdx
    movq  %rdx, saf_saved_mask(%rip)
    movq  24(%rax), %rdx
    movq  %rdx, saf_push_depth(%rip)
    movq  32(%rax), %rdx
    movq  %rdx, asff_mem_slot_init(%rip)
    movq  40(%rax), %rdx
    movq  %rdx, asff_saf_stack_unknown(%rip)
    clear_qwords asff_mem_dyn_rsp
    movq  176(%rax), %rdx
    movq  %rdx, asff_mem_narrow_mask(%rip)
    leaq  saf_push_stack(%rip), %rdi
    leaq  48(%rax), %rsi
    movq  $128, %rdx
    jmp   mem_memcpy
.Llabel_merge:
    movq  176(%rax), %rdx
    andq  %rdx, asff_mem_narrow_mask(%rip)
    movq  32(%rax), %rdx
    orq   %rdx, asff_mem_slot_init(%rip)
    movq  40(%rax), %rdx
    orq   %rdx, asff_saf_stack_unknown(%rip)
    movq  8(%rax), %rdx
    cmpq  %rdx, saf_sp_delta(%rip)
    jne   .Llabel_conflict
    movq  24(%rax), %rdx
    cmpq  %rdx, saf_push_depth(%rip)
    jne   .Llabel_conflict
    movq  16(%rax), %rdx
    cmpq  %rdx, saf_saved_mask(%rip)
    jne   .Llabel_conflict
    call  asff_compare_push_order
    jne   .Llabel_conflict
    ret
.Llabel_without_edge:
    cmpq  $0, saf_last_term(%rip)
    je    .Llabel_return
    clear_qwords asff_mem_narrow_mask
    # A block placed after a jump can be reached by a later backward edge,
    # an indirect jump or an exception edge. Its entry is unresolved.
    cmpq  $0, saf_cfi_active(%rip)
    je    .Llabel_return
    movq  $-1, asff_mem_slot_init(%rip)
.Llabel_conflict:
    movq  $1, asff_saf_stack_unknown(%rip)
.Llabel_return:
    ret

# Compare the recorded push order with the active stack. %rax is the edge.
asff_compare_push_order:
    leaq  48(%rax), %rsi
    leaq  saf_push_stack(%rip), %rdi
    movq  saf_push_depth(%rip), %rcx
    testq %rcx, %rcx
    repe cmpsq
    ret

# A full-width copy of %rbx to a scratch register outside cpuid's outputs
# can preserve it for the immediately following cpuid / xchgq pair.
asff_cpuid_save:
    leaq  saf_mnem(%rip), %rdi
    scan_test s_movq
    jz    .Lcpuid_done
    leaq  saf_op1(%rip), %rdi
    scan_test r_rbx
    jz    .Lcpuid_done
    leaq  saf_cpuid_scratch(%rip), %r8
    movl  $6, %ecx
.Lcpuid_scratch:
    gas_push rcx, r8
    leaq  saf_op2(%rip), %rdi
    movq  %r8, %rsi
    call  asff_scan_streq
    gas_pop r8, rcx
    gas_test_jnz l, %eax, .Lcpuid_save_hit
    addq  $5, %r8
    decq  %rcx
    jnz   .Lcpuid_scratch
    ret
.Lcpuid_save_hit:
    movq  %r8, saf_cpuid_reg(%rip)
.Lcpuid_done:
    ret

# Report an unprotected cpuid at its own line.
asff_cpuid_finish:
    movq  saf_cpuid_line(%rip), %rdi
    clear_qwords saf_cpuid_line
    gas_test_jz q, %rdi, .Lcpuid_done
    leaq  msg_s002_clob(%rip), %rsi
    jmp   asff_diag_emit

# Return 1 only for the xchgq which returns the saved value to %rbx.
asff_cpuid_restore:
    leaq  saf_mnem(%rip), %rdi
    scan_test s_xchgq
    jz    .Lcpuid_done
    leaq  saf_op1(%rip), %rdi
    scan_test r_rbx
    jz    .Lcpuid_done
    leaq  saf_op2(%rip), %rdi
    movq  saf_cpuid_reg(%rip), %rsi
    gas_test_jnz q, %rsi, mem_streq
    xorl  %eax, %eax
    ret

# ============================================================================
# Public entry: asff_safety_check_file(rdi=path, rsi=buf, rdx=len, rcx=file_type)
# ============================================================================
.globl asff_safety_check_file
asff_safety_check_file:
    gas_push rbp, rbx, r12, r13, r14, r15
    subq  $24, %rsp
    movq  %rdi, saf_path(%rip)
    movq  %rsi, 0(%rsp)       # buf start
    leaq  (%rsi,%rdx,1), %rax
    movq  %rax, 8(%rsp)       # buf end
    movq  %rcx, 16(%rsp)      # file_type

    clear_qwords saf_label_cnt, saf_lbl_overflow
    movq  $-1, saf_eh_field(%rip)
    clear_qwords saf_global_cnt
    leaq  saf_lbl_ht(%rip), %rdi
    movq  %rdi, saf_lbl_base(%rip)
    movq  $(SAF_LABEL_CAP - 1), saf_lbl_mask(%rip)
    xorl  %esi, %esi
    movq  $(SAF_LABEL_CAP * SAF_LABEL_STRIDE), %rdx
    call  mem_memset
    leaq  saf_glb_ht(%rip), %rdi
    xorl  %esi, %esi
    movq  $131072, %rdx
    call  mem_memset
    call  asff_mem_reset_file

    # ---- PASS 1: collect .L* local labels, .globl/.global symbols, & section symbols/sizes ----
    movq  0(%rsp), %r14
    movq  8(%rsp), %r15
.Lp1_loop:
    cmpq  %r15, %r14
    jge   .Lp2_start
    movq  %r14, %rbx
1:
    cmpq  %r15, %rbx
    jge   2f
    cmpb  $'\n', (%rbx)
    je    2f
    incq  %rbx
    jmp   1b
2:
    movq  %r14, %rdi
    movq  %rbx, %rsi
    call  asff_clean_line
    cmpb  $0, saf_line_buf(%rip)
    je    .Lp1_next

    # Pass cleaned line to memsafe Pass 1 (collects .rodata/.text/.data/.bss symbols & sizes)
    gas_call_addr saf_line_buf, asff_mem_pass1_line

    # Check .globl / .global
    leaq  saf_line_buf(%rip), %rdi
    scan_prefix s_globl
    jnz   .Lp1_globl
    leaq  saf_line_buf(%rip), %rdi
    scan_prefix s_global
    jz    .Lp1_chk_local_lbl
.Lp1_globl:
    leaq  saf_line_buf(%rip), %r12
    # skip directive token
11:
    movzbl (%r12), %eax
    gas_test_jz l, %eax, .Lp1_next
    gas_je_space_tab l, %eax, .Lp1_globl_next
    incq  %r12
    jmp   11b
.Lp1_globl_skip:
    incq  %r12
.Lp1_globl_next:
    movzbl (%r12), %eax
    gas_je_any l, %eax, .Lp1_globl_skip, $' ', $'\t', $','
    gas_test_jz l, %eax, .Lp1_next
    gas_je_any l, %eax, .Lp1_next, $'#', $';', $'\r'
    xorl  %edx, %edx
14:
    movzbl (%r12,%rdx,1), %eax
    gas_test_jz l, %eax, 15f
    gas_je_any l, %eax, 15f, $' ', $'\t', $',', $'#', $';', $'\r'
    incq  %rdx
    jmp   14b
15:
    movq  %r12, %rdi
    addq  %rdx, %r12
    movq  %rdx, %rsi
    call  asff_glb_ht_insert
    jmp   .Lp1_globl_next

.Lp1_chk_local_lbl:
    call  asff_mark_eh_edge
    gas_je_any l, saf_line_buf(%rip), .Lp1_str_branch, $0x6e617262  # bran
    gas_je_any l, saf_line_buf(%rip), .Lp1_try_space_tab, $0x5f736167  # gas_
    cmpl  $0x6e616373, saf_line_buf(%rip)     # scan
    jne   .Lp1_chk_branch
.Lp1_try_space_tab:
    call  asff_saf_tail_args
    gas_test_jnz l, %eax, .Lp1_tail_target
    call  asff_saf_test_branch
    gas_test_jnz l, %eax, .Lp1_macro_target
    call  asff_saf_cursor_branch
    gas_test_jnz l, %eax, .Lp1_mark_macro_target
    call  asff_saf_case_begin
    gas_test_jnz l, %eax, .Lp1_case_next
    call  asff_saf_space_tab_start
    gas_test_jnz q, %rsi, .Lp1_space_tab
.Lp1_chk_branch:
    cmpb  $'j', saf_line_buf(%rip)
    je    .Lp1_mark_edge
    cmpl  $0x6e6f6c2e, saf_line_buf(%rip) # ".lon"
    jne   .Lp1_label_definition
    cmpb  $'g', saf_line_buf+4(%rip)
    jne   .Lp1_label_definition
.Lp1_mark_edge:
    call  asff_mark_backward_edge
    jmp   .Lp1_next
.Lp1_str_branch:
    leaq  saf_line_buf(%rip), %rdi
    scan_prefix s_branch_str_any
    jz    .Lp1_next
    movzbl saf_line_buf+14(%rip), %eax
    gas_je_space_tab l, %eax, .Lp1_str_args
    jmp   .Lp1_next
.Lp1_str_args:
    call  asff_saf_read_str_branch
    gas_test_jz l, %eax, .Lp1_next
    leaq  saf_macro_args+GAS_ARG_SLOT(%rip), %rdi
    call  asff_mark_known_label
    jmp   .Lp1_next
.Lp1_macro_target:
    leaq  saf_macro_args+2*GAS_ARG_SLOT(%rip), %rdi
.Lp1_mark_macro_target:
    call  asff_mark_known_label
    jmp   .Lp1_next
.Lp1_tail_target:
    leaq  saf_macro_args+GAS_ARG_SLOT(%rip), %rdi
    call  asff_mark_known_label
    cmpw  $0x4c2e, saf_macro_args(%rip)  # .L
    jne   .Lp1_next
    gas_call_addr saf_macro_args, mem_strlen
    movq  %rax, %rsi
    gas_call_addr saf_macro_args, asff_lbl_ht_insert
    jmp   .Lp1_next
.Lp1_case_next:
    call  asff_saf_case_next
    gas_test_jz l, %eax, .Lp1_next
    gas_call_addr saf_op2, asff_mark_known_label
    jmp   .Lp1_case_next
.Lp1_space_tab:
    call  asff_saf_read_space_tab
    gas_test_jz l, %eax, .Lp1_next
    leaq  saf_macro_args+2*GAS_ARG_SLOT(%rip), %rdi
    call  asff_mark_known_label
    leaq  saf_macro_args+3*GAS_ARG_SLOT(%rip), %rdi
    call  asff_mark_known_label
    jmp   .Lp1_next
.Lp1_label_definition:
    # Check if line starts with .L and contains ':'
    cmpb  $'.', saf_line_buf(%rip)
    jne   .Lp1_next
    cmpb  $'L', saf_line_buf+1(%rip)
    jne   .Lp1_next
    leaq  saf_line_buf(%rip), %rdi
    xorl  %edx, %edx
21:
    movzbl (%rdi,%rdx,1), %eax
    gas_test_jz l, %eax, .Lp1_next
    cmpl  $':', %eax
    je    22f
    gas_je_space_tab l, %eax, .Lp1_next
    incq  %rdx
    jmp   21b
22:
    leaq  saf_line_buf(%rip), %rdi
    movq  %rdx, %rsi
    call  asff_lbl_ht_insert

.Lp1_next:
    movq  %rbx, %r14
    cmpq  %r15, %r14
    jge   .Lp2_start
    incq  %r14
    jmp   .Lp1_loop

    # ---- PASS 2: Full static safety verification ----
.Lp2_start:
    clear_qwords saf_cpuid_reg, saf_cpuid_line
    movq  $1, saf_in_text(%rip)
    clear_qwords saf_if_depth, saf_macro_depth, saf_in_func, saf_is_start, saf_func_has_insn
    movq  $1, saf_last_term(%rip)
    clear_qwords saf_sp_delta, saf_saved_mask, saf_clob_warned, saf_push_depth, asff_saf_stack_unknown
    clear_qwords saf_cfi_active, saf_probe_cfi, saf_bsnap_cnt, saf_sc_taint, saf_sc_defined
    clear_qwords saf_rdx_ready, saf_rax_ready
    clear_qwords saf_clear_cursor, saf_args_pending, saf_branch_step, saf_macro_step, saf_case_cursor, saf_follow_mnem, saf_str_branch

    movq  0(%rsp), %r14
    movq  8(%rsp), %r15
    movq  $1, %rbp            # line number

.Lp2_loop:
    cmpq  %r15, %r14
    jge   .Lp2_eof
    movq  %rbp, saf_lineno(%rip)
    movq  %r14, %rbx
1:
    cmpq  %r15, %rbx
    jge   2f
    cmpb  $'\n', (%rbx)
    je    2f
    incq  %rbx
    jmp   1b
2:
    movq  %r14, %rdi
    movq  %rbx, %rsi
    call  asff_clean_line
    movl  %eax, %r12d         # r12d = inline suppress flag
    cmpb  $0, saf_line_buf(%rip)
    je    .Lp2_next

    # Copy cleaned line to saf_raw_line so we can split on unquoted ';' statements
    scan_copy_text saf_raw_line, saf_line_buf
    leaq  saf_raw_line(%rip), %rax
    movq  %rax, saf_rest_ptr(%rip)

.Lp2_next_stmt:
    cmpq  $0, saf_follow_mnem(%rip)
    jne   .Lp2_follow_insn
    cmpq  $0, saf_str_branch(%rip)
    jne   .Lp2_str_branch_jump
    cmpq  $0, saf_branch_step(%rip)
    jne   .Lp2_space_tab_next
    cmpq  $0, saf_macro_step(%rip)
    jne   .Lp2_macro_step
    cmpq  $0, saf_case_cursor(%rip)
    jne   .Lp2_case_next
    cmpq  $0, saf_clear_cursor(%rip)
    jne   .Lp2_clear_next
    cmpq  $0, saf_args_pending(%rip)
    jne   .Lp2_save_arg_next
    movq  saf_rest_ptr(%rip), %rsi
    # Skip leading spaces/tabs/semicolons
100:
    movzbl (%rsi), %eax
    gas_test_jz l, %eax, .Lp2_next
    gas_je_space_tab l, %eax, 101f
    cmpl  $';', %eax
    jne   102f
101:
    incq  %rsi
    jmp   100b
102:
    # Copy next statement up to unquoted ';' or NUL into saf_line_buf
    leaq  saf_line_buf(%rip), %rdi
    xorq  %rcx, %rcx
    xorl  %edx, %edx          # in_quote
103:
    movzbl (%rsi), %eax
    gas_test_jz l, %eax, 105f
    cmpl  $'"', %eax
    jne   104f
    xorl  $1, %edx
    jmp   1041f
104:
    gas_test_jnz l, %edx, 1041f
    cmpl  $';', %eax
    je    105f
1041:
    cmpq  $510, %rcx
    jge   1042f
    movb  %al, (%rdi,%rcx,1)
    incq  %rcx
1042:
    incq  %rsi
    jmp   103b
105:
    movq  %rsi, saf_rest_ptr(%rip)
    # Trim trailing spaces/tabs from statement
106:
    gas_test_jz q, %rcx, 107f
    movzbl -1(%rdi,%rcx,1), %eax
    scan_space_tab_branch l, %eax, 1061f, 107f
1061:
    decq  %rcx
    jmp   106b
107:
    movb  $0, (%rdi,%rcx,1)
    gas_test_jz q, %rcx, .Lp2_next_stmt

.Lp2_stmt_entry:
    cmpl  $0x5f736167, saf_line_buf(%rip)  # gas_
    jne   .Lp2_stmt_label
    cmpq  $0, saf_macro_depth(%rip)
    jne   .Lp2_stmt_label
    call  asff_saf_tail_args
    gas_test_jnz l, %eax, .Lp2_tail_entry
.Lp2_stmt_label:
    # Check if statement starts with a label (first token ends with ':')
    leaq  saf_line_buf(%rip), %rdi
    xorq  %rcx, %rcx
.Lp2_scan_lbl:
    movzbl (%rdi,%rcx,1), %eax
    gas_test_jz l, %eax, .Lp2_not_label
    cmpl  $':', %eax
    je    .Lp2_is_label
    gas_je_space_tab l, %eax, .Lp2_not_label
    incq  %rcx
    jmp   .Lp2_scan_lbl

.Lp2_is_label:
    gas_push rcx
    call  asff_cpuid_finish
    clear_qwords saf_cpuid_reg
    gas_pop rcx
    # Copy label name into saf_tok, and save any trailing instruction after ':'!
    gas_push rcx  # save colon offset
    cmpq  $126, %rcx
    jle   3f
    movq  $126, %rcx
3:
    leaq  saf_tok(%rip), %rdi
    leaq  saf_line_buf(%rip), %rsi
    movq  %rcx, %rdx
    gas_push rcx
    call  mem_memcpy
    gas_pop rcx
    leaq  saf_tok(%rip), %rdi
    movb  $0, (%rdi,%rcx,1)
    gas_pop rcx  # restore colon offset

    # Shift any trailing instruction after ':' to start of saf_line_buf
    leaq  saf_line_buf(%rip), %rsi
    leaq  1(%rsi,%rcx,1), %rsi
301:
    movzbl (%rsi), %eax
    scan_space_tab_branch l, %eax, 302f, 303f
302:
    incq  %rsi
    jmp   301b
303:
    gas_call_addr saf_line_buf, mem_strcpy

    # Ignore labels in non-text sections or inside macros
    cmpq  $0, saf_in_text(%rip)
    je    .Lp2_after_label
    cmpq  $0, saf_macro_depth(%rip)
    jne   .Lp2_after_label

    # Local label (.L* or digit 1:) -> reset syscall taint; if after ret/jmp restore prologue snapshot
    movzbl saf_tok(%rip), %eax
    cmpl  $'.', %eax
    je    .Lp2_local_lbl
    subl  $'0', %eax
    cmpl  $9, %eax
    jbe   .Lp2_local_lbl

    # Non-local label: check if global symbol
    gas_call_addr saf_tok, asff_is_global_sym
    gas_test_jz l, %eax, .Lp2_internal_fn_lbl

    # S009: previous global function fell through into this global function!
    cmpq  $0, saf_in_func(%rip)
    je    31f
    cmpq  $0, saf_func_has_insn(%rip)
    je    31f
    cmpq  $0, saf_last_term(%rip)
    jne   31f
    gas_test_jnz l, %r12d, 31f
    gas_call_addr msg_s009, asff_saf_err
31:
    # Start new function scope
    movq  $1, saf_in_func(%rip)
    clear_qwords saf_func_has_insn, saf_last_term, saf_sp_delta, saf_saved_mask, saf_clob_warned
    clear_qwords saf_push_depth, asff_saf_stack_unknown, saf_cfi_active, saf_probe_cfi, saf_bsnap_cnt
    clear_qwords saf_sc_taint, saf_sc_defined, saf_rdx_ready, saf_rax_ready
    call  asff_mem_reset_func
    scan_equal saf_tok, s_start
    movq  %rax, saf_is_start(%rip)
    jmp   .Lp2_after_label

.Lp2_internal_fn_lbl:
    # Non-global named function (e.g. file-local helper): start fresh scope if previous ended
    cmpq  $0, saf_last_term(%rip)
    je    .Lp2_local_lbl
    movq  $1, saf_in_func(%rip)
    clear_qwords saf_func_has_insn, saf_last_term, saf_sp_delta, saf_saved_mask, saf_clob_warned
    clear_qwords saf_push_depth, asff_saf_stack_unknown, saf_cfi_active, saf_probe_cfi, saf_bsnap_cnt
    clear_qwords saf_sc_taint, saf_sc_defined, saf_rdx_ready, saf_rax_ready, saf_is_start
    call  asff_mem_reset_func
    jmp   .Lp2_after_label

.Lp2_local_lbl:
    clear_qwords saf_sc_taint, saf_sc_defined
    call  asff_mem_on_label
    cmpq  $0, saf_in_func(%rip)
    je    .Lp2_after_label
    gas_call_addr saf_tok, asff_restore_label_snap
    gas_call_addr saf_tok, asff_has_local_label
    gas_test_jz q, %rcx, 35f
    cmpq  $0, 8(%rcx)
    je    35f
    clear_qwords asff_mem_narrow_mask
    movq  $-1, asff_mem_slot_init(%rip)
35:
    clear_qwords saf_last_term

.Lp2_after_label:
    # If there was an instruction after `label:` on the same line, check it!
    cmpb  $0, saf_line_buf(%rip)
    jne   .Lp2_stmt_entry
    jmp   .Lp2_next_stmt

.Lp2_tail_entry:
    call  asff_cpuid_finish
    clear_qwords saf_cpuid_reg
    movl  $1, %eax
    call  asff_saf_set_section
    scan_copy_text saf_line_buf, saf_macro_args
    scan_append_text s_tail_jump
    movq  %rax, %rdi
    leaq  saf_macro_args+GAS_ARG_SLOT(%rip), %rsi
    call  mem_strcpy
    jmp   .Lp2_stmt_label

.Lp2_not_label:
    call  asff_split_insn
    # A LOCK prefix does not change the instruction's register operands.
    leaq  saf_mnem(%rip), %rdi
    scan_test s_lock
    jz    .Lp2_prefix_done
    leaq  saf_line_buf+4(%rip), %rsi
.Lp2_lock_space:
    movzbl (%rsi), %eax
    scan_space_tab_branch b, %al, .Lp2_lock_advance, .Lp2_lock_body
.Lp2_lock_advance:
    incq  %rsi
    jmp   .Lp2_lock_space
.Lp2_lock_body:
    gas_call_addr saf_line_buf, mem_strcpy
    call  asff_split_insn
.Lp2_prefix_done:
    gas_call_addr saf_mnem, asff_comdat_kind
    gas_test_jnz l, %eax, .Lp2_comdat_section

    # ---- Directives (start with '.') ----
    cmpb  $'.', saf_mnem(%rip)
    jne   .Lp2_insn
    call  asff_cpuid_finish
    clear_qwords saf_cpuid_reg

    # .text -> in_text = 1
    leaq  saf_mnem(%rip), %rdi
    scan_test s_text
    jz    41f
    movq  $1, saf_in_text(%rip)
    jmp   .Lp2_next_stmt
41:
    # .rodata / .data / .bss -> in_text = 0
    leaq  saf_mnem(%rip), %rdi
    scan_test s_rodata
    jnz   411f
    leaq  saf_mnem(%rip), %rdi
    scan_test s_data
    jnz   411f
    leaq  saf_mnem(%rip), %rdi
    scan_test s_bss
    jz    42f
411:
    clear_qwords saf_in_text, saf_in_func
    jmp   .Lp2_next_stmt
42:
    # .section <name>[, "<flags>", ...] -> update in_text & check S007 (W^X)
    leaq  saf_mnem(%rip), %rdi
    scan_test s_section
    jz    43f
    leaq  saf_op1(%rip), %rdi
    leaq  s_dottext(%rip), %rsi
    call  asff_scan_starts_with
.Lp2_set_section:
    call  asff_saf_set_section
421:
    # S007: check if saf_op2 quoted flags contain both 'w' and 'x'
    cmpb  $'"', saf_op2(%rip)
    jne   .Lp2_next_stmt
    leaq  saf_op2+1(%rip), %rdi
    xorl  %ecx, %ecx         # bit 0 = 'w', bit 1 = 'x'
422:
    movzbl (%rdi), %eax
    gas_test_jz l, %eax, 423f
    cmpl  $'"', %eax
    je    423f
    cmpl  $'w', %eax
    jne   4221f
    orl   $1, %ecx
4221:
    cmpl  $'x', %eax
    jne   4222f
    orl   $2, %ecx
4222:
    incq  %rdi
    jmp   422b
423:
    cmpl  $3, %ecx
    jne   .Lp2_next_stmt
    gas_test_jnz l, %r12d, .Lp2_next_stmt
    gas_call_addr msg_s007, asff_saf_err
    jmp   .Lp2_next_stmt
.Lp2_comdat_section:
    movl  %eax, %r13d
    call  asff_cpuid_finish
    clear_qwords saf_cpuid_reg
    xorl  %eax, %eax
    cmpl  $1, %r13d
    sete  %al
    jmp   .Lp2_set_section
43:
    # .cfi_startproc / .cfi_endproc: explicit compiler function boundaries
    leaq  saf_mnem(%rip), %rdi
    scan_test s_cfi_start
    jz    4301f
    movq  $1, saf_in_func(%rip)
    clear_qwords saf_func_has_insn, saf_last_term, saf_sp_delta, saf_saved_mask, saf_clob_warned
    clear_qwords saf_push_depth, asff_saf_stack_unknown
    movq  $1, saf_cfi_active(%rip)
    clear_qwords saf_probe_cfi, saf_bsnap_cnt, saf_sc_taint, saf_sc_defined, saf_rdx_ready
    clear_qwords saf_rax_ready
    call  asff_mem_reset_func
    movq  %r14, %rdi
    movq  %rbx, %rsi
    call  asff_read_return_contract
    jmp   .Lp2_next_stmt
4301:
    leaq  saf_mnem(%rip), %rdi
    scan_test s_cfi_end
    jz    4302f
    clear_qwords asff_mem_returns_void, saf_in_func
    movq  $1, saf_last_term(%rip)
    clear_qwords asff_saf_stack_unknown, saf_cfi_active, saf_probe_cfi, saf_bsnap_cnt
    jmp   .Lp2_next_stmt
4302:
    # LLVM describes a page-probe loop with CFA in %r11 until %rsp
    # has reached the target, then restores the CFA to %rsp.
    cmpq  $0, saf_cfi_active(%rip)
    je    .Lp2_after_probe
    leaq  saf_mnem(%rip), %rdi
    scan_test s_cfi_reg
    jz    .Lp2_probe_adjust
    leaq  saf_op1(%rip), %rdi
    scan_test r_r11
    jz    .Lp2_probe_restore
    movq  $1, saf_probe_cfi(%rip)
    jmp   .Lp2_next_stmt
.Lp2_probe_restore:
    cmpq  $2, saf_probe_cfi(%rip)
    jne   .Lp2_probe_reset
    leaq  saf_op1(%rip), %rdi
    scan_test s_rsp
    jz    .Lp2_probe_reset
    movq  $3, saf_probe_cfi(%rip)
    jmp   .Lp2_next_stmt
.Lp2_probe_adjust:
    cmpq  $1, saf_probe_cfi(%rip)
    jne   .Lp2_probe_offset
    leaq  saf_mnem(%rip), %rdi
    scan_test s_cfi_adj
    jz    .Lp2_after_probe
    movq  $2, saf_probe_cfi(%rip)
    jmp   .Lp2_next_stmt
.Lp2_probe_offset:
    cmpq  $3, saf_probe_cfi(%rip)
    jne   .Lp2_after_probe
    leaq  saf_mnem(%rip), %rdi
    scan_test s_cfi_off
    jz    .Lp2_after_probe
    # The operand is a bare integer in CFI.
    gas_call_addr saf_op1, .Lpi_unsigned
    gas_test_jz l, %edx, .Lp2_probe_reset
    movq  $8, %rdx
    subq  %rax, %rdx
    movq  %rdx, saf_sp_delta(%rip)
.Lp2_probe_reset:
    clear_qwords saf_probe_cfi
    jmp   .Lp2_next_stmt
.Lp2_after_probe:
    # S012: balance conditional and macro directives.
    leaq  saf_mnem(%rip), %rdi
    scan_test s_if
    jnz   431f
    leaq  saf_mnem(%rip), %rdi
    scan_test s_ifdef
    jnz   431f
    leaq  saf_mnem(%rip), %rdi
    scan_test s_ifndef
    jnz   431f
    leaq  saf_mnem(%rip), %rdi
    scan_test s_ifb
    jnz   431f
    leaq  saf_mnem(%rip), %rdi
    scan_test s_ifnb
    jnz   431f
    leaq  saf_mnem(%rip), %rdi
    scan_test s_ifc
    jnz   431f
    leaq  saf_mnem(%rip), %rdi
    scan_test s_ifnc
    jz    432f
431:
    incq  saf_if_depth(%rip)
    jmp   .Lp2_next_stmt
432:
    leaq  saf_mnem(%rip), %rdi
    scan_test s_endif
    jz    433f
    cmpq  $0, saf_if_depth(%rip)
    jg    4321f
    gas_test_jnz l, %r12d, .Lp2_next_stmt
    gas_call_addr msg_s012, asff_saf_err
    jmp   .Lp2_next_stmt
4321:
    decq  saf_if_depth(%rip)
    jmp   .Lp2_next_stmt
433:
    leaq  saf_mnem(%rip), %rdi
    scan_test s_macro
    jz    434f
    incq  saf_macro_depth(%rip)
    jmp   .Lp2_next_stmt
434:
    leaq  saf_mnem(%rip), %rdi
    scan_test s_endm
    jz    .Lp2_next_stmt
    cmpq  $0, saf_macro_depth(%rip)
    jg    4341f
    gas_test_jnz l, %r12d, .Lp2_next_stmt
    gas_call_addr msg_s012, asff_saf_err
    jmp   .Lp2_next_stmt
4341:
    decq  saf_macro_depth(%rip)
    jmp   .Lp2_next_stmt

    # ---- Instruction checks ----
.Lp2_insn:
    cmpq  $0, saf_in_text(%rip)
    je    .Lp2_next_stmt
    cmpq  $0, saf_macro_depth(%rip)
    jne   .Lp2_next_stmt

    movq  $1, saf_func_has_insn(%rip)

    cmpl  $0x5f647473, saf_mnem(%rip)  # "std_"
    jne   .Lp2_try_linux_syscall
    leaq  saf_mnem(%rip), %rdi
    scan_test s_std_exit
    jnz   .Lp2_std_exit
.Lp2_try_linux_syscall:
    cmpl  $0x756e696c, saf_mnem(%rip)  # "linu"
    jne   .Lp2_scan_aliases
    leaq  saf_mnem(%rip), %rdi
    scan_test s_linux_sysl
    jnz   .Lp2_linux_sysl
    leaq  saf_mnem(%rip), %rdi
    scan_prefix s_linux_syscall
    jnz   .Lp2_linux_syscall
.Lp2_scan_aliases:
    gas_je_any l, saf_mnem(%rip), .Lp2_try_space_tab, $0x6e616373  # scan
    gas_je_any l, saf_mnem(%rip), .Lp2_try_str_branch, $0x6e617262  # bran
    cmpl  $0x5f736167, saf_mnem(%rip)  # "gas_"
    jne   .Lp2_plain_insn
    leaq  saf_mnem(%rip), %rdi
    scan_test s_gas_push
    jz    .Lp2_try_gas_pop
    leaq  saf_line_buf+8(%rip), %rdi
    leaq  asff_saf_push(%rip), %rsi
    jmp   .Lp2_stack_list
.Lp2_try_gas_pop:
    leaq  saf_mnem(%rip), %rdi
    scan_test s_gas_pop
    jz    .Lp2_try_cfi_push
    leaq  saf_line_buf+7(%rip), %rdi
    leaq  asff_saf_pop(%rip), %rsi
.Lp2_stack_list:
    call  asff_saf_stack_list
    jmp   .Lp2_next_stmt

.Lp2_try_cfi_push:
    leaq  saf_mnem(%rip), %rdi
    scan_test s_gas_cfi_push
    jz    .Lp2_try_cfi_pop
    leaq  saf_line_buf+12(%rip), %rdi
    leaq  asff_saf_push(%rip), %rsi
    jmp   .Lp2_cfi_stack
.Lp2_try_cfi_pop:
    leaq  saf_mnem(%rip), %rdi
    scan_test s_gas_cfi_pop
    jz    .Lp2_try_gas_clear
    leaq  saf_line_buf+11(%rip), %rdi
    leaq  asff_saf_pop(%rip), %rsi
.Lp2_cfi_stack:
    # The first operand is the initial CFA offset.
    movzbl (%rdi), %eax
    gas_je_space_tab b, %al, .Lp2_cfi_stack_space
.Lp2_skip_cfa:
    movzbl (%rdi), %eax
    gas_test_jz b, %al, .Lp2_next_stmt
    gas_je_any b, %al, .Lp2_stack_list, $',', $' ', $'\t'
    incq  %rdi
    jmp   .Lp2_skip_cfa
.Lp2_cfi_stack_space:
    incq  %rdi
    jmp   .Lp2_cfi_stack

.Lp2_try_gas_clear:
    leaq  saf_mnem(%rip), %rdi
    scan_test s_gas_clear_qwords
    jz    .Lp2_try_gas_save_args
    call  asff_saf_clear_start
    movq  %rax, saf_clear_cursor(%rip)
.Lp2_clear_next:
    call  asff_saf_clear_operand
    gas_test_jz l, %eax, .Lp2_next_stmt
    movl  $0x3024, saf_op1(%rip)        # $0
    jmp   .Lp2_macro_movq

.Lp2_try_gas_save_args:
    leaq  saf_mnem(%rip), %rdi
    scan_test s_gas_save_args
    jnz   .Lp2_read_save_args
    leaq  saf_mnem(%rip), %rdi
    scan_test s_gas_pass_args
    jz    .Lp2_try_call_addr
    movq  $1, saf_args_pass(%rip)
    jmp   .Lp2_read_arg_moves
.Lp2_read_save_args:
    clear_qwords saf_args_pass
.Lp2_read_arg_moves:
    call  asff_saf_arg_moves
    cmpq  $0, saf_args_pending(%rip)
    je    .Lp2_next_stmt
.Lp2_save_arg_next:
    bsfq  saf_args_pending(%rip), %rcx
    btrq  %rcx, saf_args_pending(%rip)
    leaq  gas_arg_sources(%rip), %rdx
    movl  (%rdx,%rcx,4), %r8d
    leaq  saf_macro_args(%rip), %rdx
    imulq $GAS_ARG_SLOT, %rcx, %rcx
    movq  (%rdx,%rcx), %rax
    shlq  $8, %rax
    orb   $'%', %al
    cmpq  $0, saf_args_pass(%rip)
    je    .Lp2_store_arg_move
    xchgq %r8, %rax
.Lp2_store_arg_move:
    movq  %r8, saf_op1(%rip)
    movq  %rax, saf_op2(%rip)
.Lp2_macro_movq:
    movl  $0x71766f6d, saf_mnem(%rip)    # movq
    movb  $0, saf_mnem+4(%rip)
    jmp   .Lp2_plain_insn

.Lp2_try_str_branch:
    leaq  saf_mnem(%rip), %rdi
    scan_test s_branch_str_any
    jz    .Lp2_plain_insn
    call  asff_saf_read_str_branch
    gas_test_jz l, %eax, .Lp2_next_stmt

    # The aliases use static addresses. Check the input read, predicate call
    # and shared taken edge once, regardless of the number of aliases.
    leaq  saf_macro_args+GAS_ARG_SLOT(%rip), %rax
    movq  %rax, saf_str_branch(%rip)
    movq  $0x6c6c6163, saf_follow_mnem(%rip)  # call
    leaq  s_mem_streq(%rip), %rax
    movq  %rax, saf_follow_operand(%rip)
    scan_copy_text saf_op1, saf_macro_args
    movq  $0x69647225, saf_op2(%rip)        # %rdi
    jmp   .Lp2_macro_movq

.Lp2_str_branch_jump:
    movq  saf_str_branch(%rip), %rsi
    clear_qwords saf_str_branch
    movl  $0x007a6e6a, saf_mnem(%rip)       # jnz
    movb  $0, saf_op2(%rip)
    gas_call_addr saf_op1, mem_strcpy
    jmp   .Lp2_plain_insn

.Lp2_try_call_addr:
    leaq  saf_mnem(%rip), %rdi
    scan_test s_gas_call_addr
    jnz   .Lp2_read_call_addr
    leaq  saf_mnem(%rip), %rdi
    scan_test s_gas_test_cstr
    jz    .Lp2_try_space_tab
.Lp2_read_call_addr:
    leaq  saf_line_buf+13(%rip), %rsi
    leaq  gas_call_names(%rip), %rdi
    movl  $2, %edx
    call  asff_saf_read_macro_args
    movq  saf_args_pending(%rip), %rax
    clear_qwords saf_args_pending
    cmpq  $3, %rax
    jne   .Lp2_next_stmt

    # Check the address load first, then the call with the actual callee.
    movq  $0x6c6c6163, saf_follow_mnem(%rip)  # call
    leaq  saf_macro_args+GAS_ARG_SLOT(%rip), %rax
    movq  %rax, saf_follow_operand(%rip)
    scan_copy_text saf_op1, saf_macro_args
    leaq  saf_op1+GAS_ARG_SLOT-7(%rip), %rdx
    cmpq  %rdx, %rax
    cmovaq %rdx, %rax          # Reserve space for "(%rip)" and NUL.
    scan_append_text s_rip_address
    leaq  saf_mnem(%rip), %rdi
    scan_test s_gas_test_cstr
    movq  $0x69647225, saf_op2(%rip)        # %rdi
    jz    .Lp2_call_addr_load
    movq  $0x69737225, saf_op2(%rip)        # %rsi
.Lp2_call_addr_load:
    movq  $0x7161656c, saf_mnem(%rip)       # leaq
    jmp   .Lp2_plain_insn

.Lp2_try_space_tab:
    call  asff_saf_test_branch
    gas_test_jnz l, %eax, .Lp2_test_branch
    call  asff_saf_cursor_branch
    gas_test_jnz l, %eax, .Lp2_macro_start
    call  asff_saf_case_begin
    gas_test_jnz l, %eax, .Lp2_case_next
    call  asff_saf_space_tab_start
    gas_test_jz q, %rsi, .Lp2_try_index
    call  asff_saf_read_space_tab
    gas_test_jz l, %eax, .Lp2_next_stmt
    movq  $4, saf_branch_step(%rip)
.Lp2_space_tab_next:
    decq  saf_branch_step(%rip)
    movq  saf_branch_step(%rip), %rax
    testb $1, %al
    jz    .Lp2_space_tab_jump
    movl  $0x00706d63, saf_mnem(%rip)    # cmp
    movb  saf_macro_args(%rip), %al
    orb   $32, %al                     # Match normalized instruction mnemonics.
    movb  %al, saf_mnem+3(%rip)
    movb  $0, saf_mnem+4(%rip)
    movl  $0x3924, saf_op1(%rip)         # $9
    cmpq  $3, saf_branch_step(%rip)
    jne   .Lp2_space_tab_value
    movl  $0x323324, saf_op1(%rip)       # $32
.Lp2_space_tab_value:
    leaq  saf_op2(%rip), %rdi
    leaq  saf_macro_args+GAS_ARG_SLOT(%rip), %rsi
    call  mem_strcpy
    jmp   .Lp2_plain_insn
.Lp2_space_tab_jump:
    movb  $0, saf_op2(%rip)
    movl  $0x656e6a, saf_mnem(%rip)      # jne
    leaq  saf_macro_args+3*GAS_ARG_SLOT(%rip), %rsi
    gas_test_jz l, %eax, .Lp2_space_tab_target
    movl  $0x656a, saf_mnem(%rip)        # je
    leaq  saf_macro_args+2*GAS_ARG_SLOT(%rip), %rsi
.Lp2_space_tab_target:
    gas_call_addr saf_op1, mem_strcpy
    jmp   .Lp2_plain_insn

.Lp2_case_next:
    call  asff_saf_case_next
    gas_test_jz l, %eax, .Lp2_next_stmt
    leaq  saf_macro_args+GAS_ARG_SLOT(%rip), %rdi
    leaq  saf_op2(%rip), %rsi
    call  mem_strcpy
    leaq  saf_macro_args+GAS_ARG_SLOT(%rip), %rax
    movq  %rax, saf_follow_operand(%rip)
    movq  saf_case_jump(%rip), %rax
    movq  %rax, saf_follow_mnem(%rip)
    movl  $0x00706d63, saf_mnem(%rip)    # cmp
    movzbl saf_case_width(%rip), %eax
    movw  %ax, saf_mnem+3(%rip)
    scan_copy_text saf_op2, saf_macro_args
    jmp   .Lp2_plain_insn

.Lp2_std_exit:
    leaq  saf_line_buf+8(%rip), %rsi
    leaq  std_exit_names(%rip), %rdi
    movl  $1, %edx
    call  asff_saf_read_macro_args
    movq  saf_args_pending(%rip), %rax
    clear_qwords saf_args_pending
    cmpq  $1, %rax
    jne   .Lp2_next_stmt
    leaq  std_exit_steps(%rip), %rdx
    jmp   .Lp2_macro_start
.Lp2_linux_syscall:
    movzbl saf_mnem+13(%rip), %r13d
    subl  $'0', %r13d
    cmpl  $3, %r13d
    ja    .Lp2_scan_aliases
    cmpb  $0, saf_mnem+14(%rip)
    jne   .Lp2_scan_aliases
    leaq  saf_line_buf+14(%rip), %rsi
    jmp   .Lp2_linux_args
.Lp2_linux_sysl:
    xorl  %r13d, %r13d
    leaq  saf_line_buf+10(%rip), %rsi
.Lp2_linux_args:
    leaq  linux_syscall_names(%rip), %rdi
    leal  1(%r13), %edx
    call  asff_saf_read_macro_args
    leal  1(%r13), %ecx
    movl  $1, %eax
    shll  %cl, %eax
    decl  %eax
    movq  saf_args_pending(%rip), %rcx
    clear_qwords saf_args_pending
    cmpq  %rax, %rcx
    jne   .Lp2_next_stmt
    leaq  linux_sysl_steps(%rip), %rdx
    cmpb  $'l', saf_mnem+9(%rip)
    je    .Lp2_macro_start
    leaq  linux_syscall_steps(%rip), %rdx
    movslq (%rdx,%r13,4), %rax
    addq  %rax, %rdx
    jmp   .Lp2_macro_start
.Lp2_try_index:
    leaq  saf_mnem(%rip), %rdi
    scan_test s_gas_index_addr
    jz    .Lp2_try_index_copy
    leaq  saf_line_buf+14(%rip), %rsi
    leaq  gas_index_names(%rip), %rdi
    movl  $4, %edx
    call  asff_saf_read_macro_args
    leaq  gas_index_steps(%rip), %rdx
    movl  $15, %ecx
    jmp   .Lp2_index_start
.Lp2_try_index_copy:
    leaq  saf_mnem(%rip), %rdi
    scan_test s_gas_index_addr_copy
    jz    .Lp2_try_span
    leaq  saf_line_buf+19(%rip), %rsi
    leaq  gas_index_copy_names(%rip), %rdi
    movl  $5, %edx
    call  asff_saf_read_macro_args
    leaq  gas_index_copy_steps(%rip), %rdx
    movl  $31, %ecx
    jmp   .Lp2_index_start
.Lp2_try_span:
    leaq  saf_mnem(%rip), %rdi
    scan_test s_gas_span
    jnz   .Lp2_span_args
    leaq  saf_mnem(%rip), %rdi
    scan_test s_gas_span32
    jz    .Lp2_plain_insn
.Lp2_span_args:
    leaq  saf_line_buf+8(%rip), %rsi
    cmpb  $'3', saf_mnem+8(%rip)
    jne   1f
    addq  $2, %rsi
1:
    leaq  gas_span_names(%rip), %rdi
    movl  $3, %edx
    call  asff_saf_read_macro_args
    leaq  gas_span_q_steps(%rip), %rdx
    leaq  gas_span_l_steps(%rip), %rax
    cmpb  $'3', saf_mnem+8(%rip)
    cmoveq %rax, %rdx
    movl  $7, %ecx
.Lp2_index_start:
    movq  saf_args_pending(%rip), %rax
    clear_qwords saf_args_pending
    cmpq  %rcx, %rax
    jne   .Lp2_next_stmt
.Lp2_macro_start:
    movq  %rdx, saf_macro_step(%rip)
.Lp2_macro_step:
    movq  saf_macro_step(%rip), %rdx
    movq  (%rdx), %rax
    movq  %rax, saf_mnem(%rip)
    movzbl 8(%rdx), %eax
    call  asff_saf_step_operand
    leaq  saf_op1(%rip), %rdi
    cmpb  $0, 11(%rdx)
    je    1f
    movb  $'$', (%rdi)
    incq  %rdi
1:
    call  mem_strcpy
    # The table operand becomes a RIP-relative memory expression for leaq.
    cmpl  $0x7161656c, saf_mnem(%rip)
    jne   .Lp2_macro_dst
    leaq  saf_op1+GAS_ARG_SLOT-7(%rip), %rdx
    cmpq  %rdx, %rax
    cmovaq %rdx, %rax
    scan_append_text s_rip_address
.Lp2_macro_dst:
    movq  saf_macro_step(%rip), %rdx
    movzbl 9(%rdx), %eax
    call  asff_saf_step_operand
    xorl  %eax, %eax
    cmpb  $0, 10(%rdx)
    leaq  12(%rdx), %rdx
    cmovneq %rax, %rdx
    movq  %rdx, saf_macro_step(%rip)
    gas_call_addr saf_op2, mem_strcpy
    jmp   .Lp2_plain_insn

.Lp2_test_branch:
    movq  %rax, saf_follow_mnem(%rip)
    leaq  saf_macro_args+2*GAS_ARG_SLOT(%rip), %rax
    movq  %rax, saf_follow_operand(%rip)
    movl  $0x74736574, saf_mnem(%rip)  # test
    movzbl saf_macro_args(%rip), %eax
    orb   $32, %al
    movw  %ax, saf_mnem+4(%rip)
    leaq  saf_op1(%rip), %rdi
    leaq  saf_macro_args+GAS_ARG_SLOT(%rip), %rsi
    call  mem_strcpy
    leaq  saf_op2(%rip), %rdi
    leaq  saf_macro_args+GAS_ARG_SLOT(%rip), %rsi
    call  mem_strcpy
    jmp   .Lp2_plain_insn
.Lp2_follow_insn:
    movq  saf_follow_mnem(%rip), %rax
    clear_qwords saf_follow_mnem
    movq  %rax, saf_mnem(%rip)
    movb  $0, saf_op2(%rip)
    leaq  saf_op1(%rip), %rdi
    movq  saf_follow_operand(%rip), %rsi
    call  mem_strcpy

.Lp2_plain_insn:
    # Lookahead must start at the very next statement.
    xorl  %eax, %eax
    movq  saf_rest_ptr(%rip), %rcx
    cmpb  $0, (%rcx)
    cmoveq %rbx, %rax
    movq  saf_clear_cursor(%rip), %rdx
    orq   saf_args_pending(%rip), %rdx
    orq   saf_branch_step(%rip), %rdx
    orq   saf_macro_step(%rip), %rdx
    orq   saf_case_cursor(%rip), %rdx
    orq   saf_follow_mnem(%rip), %rdx
    orq   saf_str_branch(%rip), %rdx
    je    .Lp2_set_lookahead
    xorl  %eax, %eax
.Lp2_set_lookahead:
    movq  %rax, asff_saf_next_line(%rip)
    movq  %r15, asff_saf_file_end(%rip)

    # Rust-grade Memory Safety checks (M001-M012)
    movl  %r12d, %edi
    call  asff_mem_check_insn

    # Performance checks (P001-P008)
    movl  %r12d, %edi
    movq  %rbx, %rsi
    movq  %r15, %rdx
    movq  saf_rest_ptr(%rip), %rcx
    call  asff_perf_check_insn

    cmpq  $0, saf_cpuid_line(%rip)
    je    .Lcpuid_instruction
    call  asff_cpuid_restore
    gas_test_jz l, %eax, .Lcpuid_unrestored
    clear_qwords saf_cpuid_line, saf_cpuid_reg, saf_last_term
    jmp   .Lp2_next_stmt
.Lcpuid_unrestored:
    call  asff_cpuid_finish
    clear_qwords saf_cpuid_reg
.Lcpuid_instruction:
    leaq  saf_mnem(%rip), %rdi
    scan_test s_cpuid
    jz    .Lcpuid_next_save
    cmpq  $0, saf_in_func(%rip)
    je    .Lcpuid_next_save
    cmpq  $0, saf_is_start(%rip)
    jne   .Lcpuid_next_save
    cmpq  $0, asff_saf_stack_unknown(%rip)
    jne   .Lcpuid_next_save
    testq $1, saf_saved_mask(%rip)
    jnz   .Lcpuid_next_save
    gas_test_jnz l, %r12d, .Lcpuid_next_save
    movq  saf_lineno(%rip), %rax
    movq  %rax, saf_cpuid_line(%rip)
    cmpq  $0, saf_cpuid_reg(%rip)
    jne   .Lcpuid_checked
    call  asff_cpuid_finish
.Lcpuid_next_save:
    clear_qwords saf_cpuid_reg
    call  asff_cpuid_save
.Lcpuid_checked:
    # S008: Dangerous / privileged / 32-bit ABI instructions
    leaq  saf_mnem(%rip), %rdi
    scan_test s_int
    jz    501f
    leaq  saf_op1(%rip), %rdi
    scan_test s_0x80
    jnz   509f
    leaq  saf_op1(%rip), %rdi
    scan_test s_128
    jnz   509f
    jmp   51f
501:
    leaq  saf_mnem(%rip), %rdi
    scan_test s_hlt
    jnz   509f
    leaq  saf_mnem(%rip), %rdi
    scan_test s_cli
    jnz   509f
    leaq  saf_mnem(%rip), %rdi
    scan_test s_sti
    jnz   509f
    leaq  saf_mnem(%rip), %rdi
    scan_test s_sysenter
    jnz   509f
    leaq  saf_mnem(%rip), %rdi
    scan_test s_sysexit
    jnz   509f
    leaq  saf_mnem(%rip), %rdi
    scan_test s_iret
    jnz   509f
    leaq  saf_mnem(%rip), %rdi
    scan_test s_iretq
    jnz   509f
    leaq  saf_mnem(%rip), %rdi
    scan_test s_inb
    jnz   509f
    leaq  saf_mnem(%rip), %rdi
    scan_test s_inw
    jnz   509f
    leaq  saf_mnem(%rip), %rdi
    scan_test s_inl
    jnz   509f
    leaq  saf_mnem(%rip), %rdi
    scan_test s_outb
    jnz   509f
    leaq  saf_mnem(%rip), %rdi
    scan_test s_outw
    jnz   509f
    leaq  saf_mnem(%rip), %rdi
    scan_test s_outl
    jz    51f
509:
    gas_test_jnz l, %r12d, 51f
    gas_call_addr msg_s008, asff_saf_err

51:
    # S005: Missing `$` immediate prefix on bare numeric operand
    # Only check ALU/mov/cmp/test/push instructions (never jmp/jcc/call/loop)
    leaq  saf_mnem(%rip), %rdi
    scan_prefix s_mov
    jnz   511f
    leaq  saf_mnem(%rip), %rdi
    scan_prefix s_add
    jnz   511f
    leaq  saf_mnem(%rip), %rdi
    scan_prefix s_sub
    jnz   511f
    leaq  saf_mnem(%rip), %rdi
    scan_prefix s_cmp
    jnz   511f
    leaq  saf_mnem(%rip), %rdi
    scan_prefix s_test
    jnz   511f
    leaq  saf_mnem(%rip), %rdi
    scan_prefix s_and
    jnz   511f
    leaq  saf_mnem(%rip), %rdi
    scan_prefix s_or
    jnz   511f
    leaq  saf_mnem(%rip), %rdi
    scan_prefix s_xor
    jnz   511f
    leaq  saf_mnem(%rip), %rdi
    scan_prefix s_push
    jz    52f
511:
    gas_call_addr saf_op1, asff_is_bare_number
    gas_test_jz l, %eax, 52f
    gas_test_jnz l, %r12d, 52f
    gas_call_addr msg_s005, asff_saf_err

52:
    # S010: Undefined local .L* branch/call target + branch snapshot
    cmpb  $'j', saf_mnem(%rip)
    je    521f
    leaq  saf_mnem(%rip), %rdi
    scan_test s_call
    jnz   522f
    leaq  saf_mnem(%rip), %rdi
    scan_test s_callq
    jz    53f
    jmp   522f
521:
    gas_call_addr saf_op1, asff_record_branch_snap
522:
    cmpb  $'.', saf_op1(%rip)
    jne   53f
    cmpb  $'L', saf_op1+1(%rip)
    jne   53f
    gas_call_addr saf_op1, asff_has_local_label
    gas_test_jnz l, %eax, 53f
    gas_test_jnz l, %r12d, 53f
    gas_call_addr msg_s010, asff_saf_err

53:
    # S004: Check if tainted %rcx / %r11 is READ by this instruction
    cmpq  $0, saf_sc_taint(%rip)
    je    54f
    leaq  saf_mnem(%rip), %rdi
    scan_prefix s_set
    jz    .Lsc_implicit
    gas_call_addr saf_op1, asff_sc_byte_bit
    gas_test_jz q, %rax, .Lsc_implicit
    orq   %rax, saf_sc_defined(%rip)
    jmp   54f
.Lsc_implicit:
    # Implicit %rcx readers: rep* / loop*
    testq $1, saf_sc_taint(%rip)
    jz    530f
    leaq  saf_mnem(%rip), %rdi
    scan_prefix s_rep
    jnz   5301f
    leaq  saf_mnem(%rip), %rdi
    scan_prefix s_loop
    jz    530f
5301:
    movq  $1, %rax
    jmp   535f
530:
    # Self-xor (xor %rcx, %rcx) is a pure write, not a read!
    leaq  saf_mnem(%rip), %rdi
    scan_prefix s_xor
    jz    531f
    leaq  saf_op1(%rip), %rdi
    scan_test saf_op2
    jnz   54f
531:
    # Check op1 (source or sole operand — unless it's pop which writes op1)
    leaq  saf_mnem(%rip), %rdi
    scan_prefix s_pop
    jnz   54f
    gas_call_addr saf_op1, asff_sc_read_mask
    andq  saf_sc_taint(%rip), %rax
    jnz   535f
    # Also check op2 if it's a memory operand (has '(') OR cmp/test/add/sub/and/or/xor (reads op2 too)
    cmpb  $0, saf_op2(%rip)
    je    54f
    leaq  saf_mnem(%rip), %rdi
    scan_prefix s_mov
    jnz   532f
    leaq  saf_mnem(%rip), %rdi
    scan_prefix s_lea
    jz    533f
532:
    # mov/lea only reads op2 if op2 is a memory dereference containing '('
    leaq  saf_op2(%rip), %rdi
    leaq  saf_tok(%rip), %rsi
    movb  $'(', (%rsi)
    movb  $0, 1(%rsi)
    call  asff_contains
    gas_test_jz l, %eax, 54f
533:
    gas_call_addr saf_op2, asff_sc_read_mask
    andq  saf_sc_taint(%rip), %rax
    jz    54f
535:
    call  asff_saf_report_sc_read

54:
    # ---- Specific instruction handlers ----

    # 1) syscall -> S011 + set sc_taint = 3, rax_ready = 0
    leaq  saf_mnem(%rip), %rdi
    scan_test s_syscall
    jz    61f
    cmpq  $0, saf_rax_ready(%rip)
    jne   601f
    gas_test_jnz l, %r12d, 601f
    gas_call_addr msg_s011, asff_saf_err
601:
    movq  $3, saf_sc_taint(%rip)
    clear_qwords saf_sc_defined, saf_rax_ready
    movl  %r12d, %edi
    call  asff_mem_on_syscall
    # Note: syscall could be sys_exit; treat as potential terminator only if exit, keep last_term=1 for S009 safety on exit blocks
    movq  $1, saf_last_term(%rip)
    jmp   .Lp2_next_stmt

61:
    # 2) call / callq -> clears volatile tracking (sc_taint, rdx_ready, rax_ready)
    leaq  saf_mnem(%rip), %rdi
    scan_test s_call
    jnz   611f
    leaq  saf_mnem(%rip), %rdi
    scan_test s_callq
    jz    62f
611:
    clear_qwords saf_sc_taint, saf_sc_defined, saf_rdx_ready, saf_rax_ready, saf_last_term
    movl  %r12d, %edi
    call  asff_mem_on_call
    jmp   .Lp2_next_stmt

62:
    # 3) ret / retq -> S003 (_start), S001 (sp_delta != 0), S002 (unrestored callee-saved), M001/M008
    leaq  saf_mnem(%rip), %rdi
    scan_test s_ret
    jnz   621f
    leaq  saf_mnem(%rip), %rdi
    scan_test s_retq
    jz    63f
621:
    movq  $1, saf_last_term(%rip)
    movl  %r12d, %edi
    call  asff_mem_on_ret
    gas_test_jnz l, %r12d, .Lp2_next_stmt
    cmpq  $0, saf_is_start(%rip)
    je    622f
    gas_call_addr msg_s003, asff_saf_err
    jmp   .Lp2_next_stmt
622:
    cmpq  $0, asff_saf_stack_unknown(%rip)
    jne   .Lp2_next_stmt
    cmpq  $0, asff_mem_dyn_rsp(%rip)
    jne   .Lp2_next_stmt
    cmpq  $0, saf_sp_delta(%rip)
    je    623f
    gas_call_addr msg_s001, asff_saf_err
623:
    cmpq  $0, saf_push_depth(%rip)
    je    .Lp2_next_stmt
    gas_call_addr msg_s002_unrest, asff_saf_err
    jmp   .Lp2_next_stmt

63:
    # 4) jmp / jmpq / ud2 -> terminator
    leaq  saf_mnem(%rip), %rdi
    scan_test s_jmp
    jnz   631f
    leaq  saf_mnem(%rip), %rdi
    scan_test s_jmpq
    jnz   631f
    leaq  saf_mnem(%rip), %rdi
    scan_test s_ud2
    jz    64f
631:
    movq  $1, saf_last_term(%rip)
    jmp   .Lp2_next_stmt

64:
    # 5) pushq / push -> sp_delta -= 8; if callee-saved reg, record in saved_mask & push_stack
    leaq  saf_mnem(%rip), %rdi
    scan_test s_pushq
    jnz   641f
    leaq  saf_mnem(%rip), %rdi
    scan_test s_push
    jz    65f
641:
    call  asff_saf_push
    jmp   .Lp2_next_stmt

65:
    # 6) popq / pop -> sp_delta += 8; check callee-saved restore order (S002)
    leaq  saf_mnem(%rip), %rdi
    scan_test s_popq
    jnz   651f
    leaq  saf_mnem(%rip), %rdi
    scan_test s_pop
    jz    66f
651:
    call  asff_saf_pop
    jmp   .Lp2_next_stmt

66:
    # LEA can adjust %rsp without changing the condition flags.
    leaq  saf_mnem(%rip), %rdi
    scan_test s_leaq
    jnz   .Llea_rsp
    leaq  saf_mnem(%rip), %rdi
    scan_test s_lea
    jz    .Limmediate_rsp
.Llea_rsp:
    leaq  saf_op2(%rip), %rdi
    scan_test s_rsp
    jz    67f
    gas_call_addr saf_op1, asff_mem_rsp_displacement
    gas_test_jz l, %edx, .Llea_rsp_unknown
    addq  %rax, saf_sp_delta(%rip)
    movq  %rax, %rdi
    testq %rdi, %rdi
    js    .Llea_rsp_sub
    call  asff_mem_on_add_rsp
    jmp   .Llea_rsp_done
.Llea_rsp_sub:
    negq  %rdi
    call  asff_mem_on_sub_rsp
    jmp   .Llea_rsp_done
.Llea_rsp_unknown:
    movq  $1, asff_mem_dyn_rsp(%rip)
.Llea_rsp_done:
    clear_qwords saf_last_term
    jmp   .Lp2_next_stmt
.Limmediate_rsp:
    # 7) subq / addq $imm, %rsp
    leaq  saf_mnem(%rip), %rdi
    scan_test s_subq
    jnz   661f
    leaq  saf_mnem(%rip), %rdi
    scan_test s_sub
    jz    662f
661:
    leaq  saf_op2(%rip), %rdi
    scan_test s_rsp
    jz    67f
    gas_call_addr saf_op1, asff_parse_imm
    gas_test_jz l, %edx, 67f
    subq  %rax, saf_sp_delta(%rip)
    movq  %rax, %rdi
    call  asff_mem_on_sub_rsp
    clear_qwords saf_last_term
    jmp   .Lp2_next_stmt
662:
    leaq  saf_mnem(%rip), %rdi
    scan_test s_addq
    jnz   663f
    leaq  saf_mnem(%rip), %rdi
    scan_test s_add
    jz    67f
663:
    leaq  saf_op2(%rip), %rdi
    scan_test s_rsp
    jz    67f
    gas_call_addr saf_op1, asff_parse_imm
    gas_test_jz l, %edx, 67f
    addq  %rax, saf_sp_delta(%rip)
    movq  %rax, %rdi
    call  asff_mem_on_add_rsp
    clear_qwords saf_last_term
    jmp   .Lp2_next_stmt

67:
    # 8) leave / leaveq -> restores rsp to rbp and pops rbp
    leaq  saf_mnem(%rip), %rdi
    scan_test s_leave
    jnz   671f
    leaq  saf_mnem(%rip), %rdi
    scan_test s_leaveq
    jz    68f
671:
    clear_qwords saf_last_term, saf_sp_delta
    call  asff_mem_on_leave
    movq  saf_push_depth(%rip), %rdx
    gas_test_jz q, %rdx, .Lp2_next_stmt
    leaq  saf_push_stack(%rip), %rdi
    cmpb  $2, -8(%rdi,%rdx,8)
    jne   .Lp2_next_stmt
    decq  saf_push_depth(%rip)
    andq  $~2, saf_saved_mask(%rip)
    jmp   .Lp2_next_stmt

68:
    # 9) cqto / cqo / cdq / cltd -> rdx_ready = 1
    leaq  saf_mnem(%rip), %rdi
    scan_test s_cqto
    jnz   681f
    leaq  saf_mnem(%rip), %rdi
    scan_test s_cqo
    jnz   681f
    leaq  saf_mnem(%rip), %rdi
    scan_test s_cdq
    jnz   681f
    leaq  saf_mnem(%rip), %rdi
    scan_test s_cltd
    jz    69f
681:
    movq  $1, saf_rdx_ready(%rip)
    clear_qwords saf_last_term
    jmp   .Lp2_next_stmt

69:
    # 10) div / divq / divl / idiv / idivq / idivl -> S006 if rdx_ready == 0
    leaq  saf_mnem(%rip), %rdi
    scan_test s_div
    jnz   691f
    leaq  saf_mnem(%rip), %rdi
    scan_test s_divq
    jnz   691f
    leaq  saf_mnem(%rip), %rdi
    scan_test s_divl
    jnz   691f
    leaq  saf_mnem(%rip), %rdi
    scan_test s_idiv
    jnz   691f
    leaq  saf_mnem(%rip), %rdi
    scan_test s_idivq
    jnz   691f
    leaq  saf_mnem(%rip), %rdi
    scan_test s_idivl
    jz    70f
691:
    clear_qwords saf_last_term
    cmpq  $0, saf_rdx_ready(%rip)
    jne   .Lp2_next_stmt
    gas_test_jnz l, %r12d, .Lp2_next_stmt
    gas_call_addr msg_s006, asff_saf_err
    jmp   .Lp2_next_stmt

70:
    # 11) General destination-register tracking (for S002 callee-saved clobber, rax_ready, rdx_ready, sc_taint clear)
    clear_qwords saf_last_term

    # cmp* and test* do NOT write their destination operand!
    leaq  saf_mnem(%rip), %rdi
    scan_prefix s_cmp
    jnz   .Lp2_next_stmt
    leaq  saf_mnem(%rip), %rdi
    scan_prefix s_test
    jnz   .Lp2_next_stmt

    # Pick destination operand: op2 if non-empty, else op1 (for inc/dec/neg/not)
    leaq  saf_op2(%rip), %r13
    cmpb  $0, (%r13)
    jne   71f
    # Only single-operand write mnemonics: inc/dec/neg/not
    leaq  saf_mnem(%rip), %rdi
    scan_prefix s_inc
    jnz   701f
    leaq  saf_mnem(%rip), %rdi
    scan_prefix s_dec
    jnz   701f
    leaq  saf_mnem(%rip), %rdi
    scan_prefix s_neg
    jnz   701f
    leaq  saf_mnem(%rip), %rdi
    scan_prefix s_not
    jz    .Lp2_next_stmt
701:
    leaq  saf_op1(%rip), %r13

71:
    # Only direct register writes (starts with '%'); handle movq %callee, N(%rsp)/(%rbp) on mem dest
    cmpb  $'%', (%r13)
    je    715f
    cmpq  $0, saf_in_func(%rip)
    je    .Lp2_next_stmt
    leaq  saf_mnem(%rip), %rdi
    scan_test s_movq
    jz    .Lp2_next_stmt
    gas_call_addr saf_op1, asff_callee_bit
    gas_test_jz l, %eax, .Lp2_next_stmt
    pushq %rax
    scan_test_pair asff_contains, saf_op2, s_prsp
    jnz   711f
    scan_test_pair asff_contains, saf_op2, s_prbp
    jz    712f
711:
    gas_pop rcx
    orq   %rcx, saf_saved_mask(%rip)
    jmp   .Lp2_next_stmt
712:
    gas_pop rcx
    jmp   .Lp2_next_stmt
715:

    # Clear syscall taint if writing %rcx or %r11
    movq  %r13, %rdi
    call  asff_rcx_r11_mask
    notq  %rax
    andq  %rax, saf_sc_taint(%rip)

    # Mark rax_ready if writing %rax/%eax/...
    movq  %r13, %rdi
    call  asff_is_rax_reg
    gas_test_jz l, %eax, 72f
    movq  $1, saf_rax_ready(%rip)
72:
    # Mark rdx_ready if writing %rdx/%edx/...
    movq  %r13, %rdi
    call  asff_is_rdx_reg
    gas_test_jz l, %eax, 73f
    movq  $1, saf_rdx_ready(%rip)
73:
    # S002 requires a known incoming save state.
    cmpq  $0, asff_saf_stack_unknown(%rip)
    jne   .Lp2_next_stmt
    cmpq  $0, saf_in_func(%rip)
    je    .Lp2_next_stmt
    cmpq  $0, saf_is_start(%rip)
    jne   .Lp2_next_stmt
    movq  %r13, %rdi
    call  asff_callee_bit
    gas_test_jz l, %eax, 735f
    movl  %eax, %ecx
    testq %rcx, saf_saved_mask(%rip)
    jnz   735f
    testq %rcx, saf_clob_warned(%rip)
    jnz   735f
    orq   %rcx, saf_clob_warned(%rip)
    gas_test_jnz l, %r12d, 735f
    gas_call_addr msg_s002_clob, asff_saf_err
735:
    # xchg* also writes op1!
    leaq  saf_mnem(%rip), %rdi
    scan_prefix s_xchg
    jz    .Lp2_next_stmt
    gas_call_addr saf_op1, asff_callee_bit
    gas_test_jz l, %eax, .Lp2_next_stmt
    movl  %eax, %ecx
    testq %rcx, saf_saved_mask(%rip)
    jnz   .Lp2_next_stmt
    testq %rcx, saf_clob_warned(%rip)
    jnz   .Lp2_next_stmt
    orq   %rcx, saf_clob_warned(%rip)
    gas_test_jnz l, %r12d, .Lp2_next_stmt
    gas_call_addr msg_s002_clob, asff_saf_err
    jmp   .Lp2_next_stmt

.Lp2_next:
    movq  %rbx, %r14
    cmpq  %r15, %r14
    jge   .Lp2_eof
    incq  %r14
    incq  %rbp
    jmp   .Lp2_loop

.Lp2_eof:
    call  asff_cpuid_finish
    # S012: Unclosed .if or .macro at EOF
    cmpq  $0, saf_if_depth(%rip)
    jne   81f
    cmpq  $0, saf_macro_depth(%rip)
    je    82f
81:
    movq  %rbp, saf_lineno(%rip)
    gas_call_addr msg_s012, asff_saf_err
82:
    movq  saf_lbl_mask(%rip), %rsi
    cmpq  $(SAF_LABEL_CAP - 1), %rsi
    je    .Lp2_free_done
    incq  %rsi
    shlq  $4, %rsi
    movq  saf_lbl_base(%rip), %rdi
    linux_syscall0 $STD_SYS_MUNMAP
.Lp2_free_done:
    addq  $24, %rsp
    gas_pop r15, r14, r13, r12, rbx, rbp
    ret

# Report and clear the tainted registers read by an instruction (%rax).
asff_saf_report_sc_read:
    notq  %rax
    andq  %rax, saf_sc_taint(%rip)
    gas_test_jnz l, %r12d, .Lsc_report_done
    leaq  msg_s004(%rip), %rdi
    jmp   asff_saf_err
.Lsc_report_done:
    ret

# Apply one pushq, with its register in saf_op1.
asff_saf_push:
    subq  $8, %rsp
    cmpq  $0, saf_sc_taint(%rip)
    je    .Lstack_push_apply
    gas_call_addr saf_op1, asff_sc_read_mask
    andq  saf_sc_taint(%rip), %rax
    jz    .Lstack_push_apply
    call  asff_saf_report_sc_read
.Lstack_push_apply:
    clear_qwords saf_last_term
    subq  $8, saf_sp_delta(%rip)
    call  asff_mem_on_push
    gas_call_addr saf_op1, asff_callee_bit
    gas_test_jz l, %eax, .Lstack_push_done
    movl  %eax, %ecx
    testq %rcx, saf_saved_mask(%rip)
    jnz   .Lstack_push_done
    orq   %rcx, saf_saved_mask(%rip)
    movq  saf_push_depth(%rip), %rdx
    cmpq  $16, %rdx
    jge   .Lstack_push_done
    leaq  saf_push_stack(%rip), %rdi
    movq  saf_sp_delta(%rip), %rax
    shlq  $8, %rax
    orq   %rcx, %rax
    movq  %rax, (%rdi,%rdx,8)
    incq  saf_push_depth(%rip)
.Lstack_push_done:
    addq  $8, %rsp
    ret

# Apply one popq, with its register in saf_op1.
asff_saf_pop:
    subq  $8, %rsp
    clear_qwords saf_last_term
    addq  $8, saf_sp_delta(%rip)
    call  asff_mem_on_pop
    # Clear syscall taint / mark rax/rdx if popped into them
    gas_call_addr saf_op1, asff_rcx_r11_mask
    notq  %rax
    andq  %rax, saf_sc_taint(%rip)
    gas_call_addr saf_op1, asff_is_rax_reg
    gas_test_jz l, %eax, 6511f
    movq  $1, saf_rax_ready(%rip)
6511:
    gas_call_addr saf_op1, asff_is_rdx_reg
    gas_test_jz l, %eax, 6512f
    movq  $1, saf_rdx_ready(%rip)
6512:
    gas_call_addr saf_op1, asff_callee_bit
    movl  %eax, %ecx
    movq  saf_push_depth(%rip), %rdx
    gas_test_jz q, %rdx, .Lpop_unsaved_slot
    leaq  saf_push_stack(%rip), %rdi
    movq  -8(%rdi,%rdx,8), %rax
    movq  %rax, %rdi
    sarq  $8, %rdi
    addq  $8, %rdi
    cmpq  saf_sp_delta(%rip), %rdi
    jne   .Lpop_unsaved_slot
    # The popped slot contains an incoming callee-saved value.
    andl  $255, %eax
    decq  saf_push_depth(%rip)
    movl  %eax, %edx
    notq  %rdx
    andq  %rdx, saf_saved_mask(%rip)
    cmpl  %eax, %ecx
    je    .Lstack_pop_done
    leaq  msg_s002_order(%rip), %rdi
    jmp   .Lpop_report
.Lpop_unsaved_slot:
    # An ordinary push/pop pair may use a register saved in another slot.
    gas_test_jz l, %ecx, .Lstack_pop_done
    testq %rcx, saf_saved_mask(%rip)
    jnz   .Lstack_pop_done
    leaq  msg_s002_clob(%rip), %rdi
.Lpop_report:
    cmpq  $0, saf_in_func(%rip)
    je    .Lstack_pop_done
    cmpq  $0, saf_is_start(%rip)
    jne   .Lstack_pop_done
    cmpq  $0, asff_saf_stack_unknown(%rip)
    jne   .Lstack_pop_done
    cmpq  $0, asff_mem_dyn_rsp(%rip)
    jne   .Lstack_pop_done
    gas_test_jnz l, %r12d, .Lstack_pop_done
    call  asff_saf_err
.Lstack_pop_done:
    addq  $8, %rsp
    ret

# Apply the stack macros in argument order. GNU as checks that each operand
# is a valid register. Keep the same source line for every diagnostic.
asff_saf_stack_list:
    gas_push r13, r14, r15
    movq  %rdi, %r13
    movq  %rsi, %r14
    leaq  saf_op1(%rip), %r15
.Lstack_arg:
    movzbl (%r13), %eax
    gas_test_jz b, %al, .Lstack_list_done
    gas_je_any b, %al, .Lstack_sep, $' ', $'\t', $',', $'"'
    movb  $'%', (%r15)
    movl  $1, %ecx
.Lstack_reg:
    movzbl (%r13), %eax
    gas_test_jz b, %al, .Lstack_reg_done
    gas_je_any b, %al, .Lstack_reg_done, $' ', $'\t', $',', $'"'
    cmpq  $191, %rcx
    jae   .Lstack_reg_advance
    movb  %al, (%r15,%rcx)
    incq  %rcx
.Lstack_reg_advance:
    incq  %r13
    jmp   .Lstack_reg
.Lstack_reg_done:
    movb  $0, (%r15,%rcx)
    call  *%r14
    jmp   .Lstack_arg
.Lstack_sep:
    incq  %r13
    jmp   .Lstack_arg
.Lstack_list_done:
    gas_pop r15, r14, r13
    ret

# Find the operand list, optionally introduced by the GNU as keyword addresses=.
asff_saf_clear_start:
    leaq  saf_line_buf+16(%rip), %rax
.Lclear_start_space:
    movzbl (%rax), %ecx
    scan_space_tab_branch b, %cl, .Lclear_start_advance, .Lclear_start_keyword
.Lclear_start_advance:
    incq  %rax
    jmp   .Lclear_start_space
.Lclear_start_keyword:
    movabsq $0x6573736572646461, %rcx   # addresse
    cmpq  %rcx, (%rax)
    jne   .Lclear_start_done
    cmpb  $'s', 8(%rax)
    jne   .Lclear_start_done
    leaq  9(%rax), %rcx
.Lclear_start_equals:
    movzbl (%rcx), %edx
    gas_je_space_tab l, %edx, .Lclear_start_next
    cmpb  $'=', %dl
    jne   .Lclear_start_done
    leaq  1(%rcx), %rax
.Lclear_start_done:
    ret
.Lclear_start_next:
    incq  %rcx
    jmp   .Lclear_start_equals

asff_saf_arg_moves:
    leaq  saf_line_buf+13(%rip), %rsi
    leaq  gas_arg_names(%rip), %rdi
    movl  $GAS_ARG_COUNT, %edx
    jmp   asff_saf_read_macro_args

# Parse a gas_test_* branch. Return its normalized jump mnemonic and keep
# the width, value and target in the argument slots.
asff_saf_test_branch:
    gas_push r12
    leaq  saf_line_buf(%rip), %rdi
    scan_prefix s_gas_test
    jz    .Ltest_branch_no_match
    leaq  saf_line_buf+9(%rip), %rsi
    movzwl (%rsi), %eax
    movl  $0x656a, %r12d                    # je
    cmpw  $0x7a6a, %ax                      # jz
    je    .Ltest_branch_short
    movl  $0x736a, %r12d                    # js
    cmpw  %r12w, %ax
    je    .Ltest_branch_short
    movl  $0x6c6a, %r12d                    # jl
    cmpw  %r12w, %ax
    jne   .Ltest_branch_jnz
    cmpb  $'e', 2(%rsi)
    jne   .Ltest_branch_short
    movl  $0x656c6a, %r12d                  # jle
    jmp   .Ltest_branch_long
.Ltest_branch_jnz:
    movl  $0x656e6a, %r12d                  # jne
    cmpw  $0x6e6a, %ax                      # jn
    jne   .Ltest_branch_no_match
    cmpb  $'z', 2(%rsi)
    jne   .Ltest_branch_no_match
.Ltest_branch_long:
    incq  %rsi
.Ltest_branch_short:
    addq  $2, %rsi
    movzbl (%rsi), %eax
    scan_space_tab_branch b, %al, .Ltest_branch_args, .Ltest_branch_no_match
.Ltest_branch_args:
    leaq  gas_test_names(%rip), %rdi
    movl  $3, %edx
    call  asff_saf_read_macro_args
    xorl  %eax, %eax
    cmpq  $7, saf_args_pending(%rip)
    cmove %r12d, %eax
    clear_qwords saf_args_pending
    jmp   .Ltest_branch_done
.Ltest_branch_no_match:
    xorl  %eax, %eax
.Ltest_branch_done:
    gas_pop r12
    ret

# Return the operand string for a macro step slot in %rsi.
asff_saf_step_operand:
    cmpq  $GAS_ARG_COUNT, %rax
    jae   .Lstep_fixed
    imulq $GAS_ARG_SLOT, %rax, %rax
    leaq  saf_macro_args(%rip), %rsi
    addq  %rax, %rsi
    ret
.Lstep_fixed:
    subq  $GAS_ARG_COUNT, %rax
    leaq  (%rax,%rax,4), %rax
    leaq  gas_fixed_operands(%rip), %rsi
    addq  %rax, %rsi
    ret

# Parse a cursor or digit branch. Return instruction steps in rdx and target in rdi.
asff_saf_cursor_branch:
    leaq  saf_line_buf(%rip), %rdi
    scan_prefix s_gas_inc_jae
    jz    .Lcursor_inc2
    leaq  saf_line_buf+11(%rip), %rsi
    leaq  gas_inc_jae_names(%rip), %rdi
    leaq  gas_inc_jae_steps(%rip), %rdx
    jmp   .Lcursor_branch_three
.Lcursor_inc2:
    leaq  saf_line_buf(%rip), %rdi
    scan_prefix s_gas_next2
    jz    .Lcursor_inc
    leaq  saf_line_buf+9(%rip), %rsi
    leaq  gas_next2_names(%rip), %rdi
    leaq  gas_next2_steps(%rip), %rdx
.Lcursor_branch_three:
    movl  $3, %ecx
    jmp   .Lcursor_branch_boundary
.Lcursor_inc:
    leaq  saf_line_buf(%rip), %rdi
    scan_prefix s_gas_next
    jz    asff_saf_digit_branch
    leaq  saf_line_buf+8(%rip), %rsi
    leaq  gas_next_names(%rip), %rdi
    leaq  gas_next_steps(%rip), %rdx
    movl  $2, %ecx
.Lcursor_branch_boundary:
    movzbl (%rsi), %eax
    gas_je_space_tab l, %eax, .Lcursor_branch_args
.Lcursor_branch_invalid:
    xorl  %eax, %eax
    ret
.Lcursor_branch_args:
    subq  $24, %rsp
    movq  %rdx, (%rsp)
    movl  $1, %eax
    shll  %cl, %eax
    decl  %eax
    movq  %rax, 8(%rsp)
    movl  %ecx, %edx
    call  asff_saf_read_macro_args
    movq  8(%rsp), %rcx
    xorl  %eax, %eax
    cmpq  %rcx, saf_args_pending(%rip)
    sete  %al
    clear_qwords saf_args_pending
    # The branch target is the last required argument.
    bsrq  %rcx, %rdi
    imulq $GAS_ARG_SLOT, %rdi
    leaq  saf_macro_args(%rip), %rcx
    addq  %rcx, %rdi
    movq  (%rsp), %rdx
    addq  $24, %rsp
    ret

asff_saf_digit_branch:
    leaq  saf_line_buf(%rip), %rdi
    scan_prefix s_gas_digit
    jz    .Ldigit_branch_invalid
    leaq  saf_line_buf+9(%rip), %rsi
    movzbl (%rsi), %eax
    scan_space_tab_branch b, %al, .Ldigit_branch_args, .Ldigit_branch_invalid
.Ldigit_branch_args:
    subq  $8, %rsp
    leaq  gas_digit_names(%rip), %rdi
    movl  $2, %edx
    call  asff_saf_read_macro_args
    addq  $8, %rsp
    movq  saf_args_pending(%rip), %rcx
    clear_qwords saf_args_pending
    cmpq  $3, %rcx
    je    .Ldigit_branch_ready
    cmpq  $1, %rcx
    jne   .Ldigit_branch_invalid
    movq  $0x78616525, saf_macro_args+GAS_ARG_SLOT(%rip) # %eax
.Ldigit_branch_ready:
    leaq  saf_macro_args(%rip), %rdi
    leaq  gas_digit_steps(%rip), %rdx
    movl  $1, %eax
    ret
.Ldigit_branch_invalid:
    xorl  %eax, %eax
    ret

# Return the operand list in rsi for either spelling of the space/tab branch.
asff_saf_space_tab_start:
    subq  $8, %rsp
    leaq  saf_line_buf(%rip), %rdi
    scan_prefix s_gas_space_tab_branch
    jz    .Lspace_tab_local
    leaq  saf_line_buf+20(%rip), %rsi
    jmp   .Lspace_tab_boundary
.Lspace_tab_local:
    leaq  saf_line_buf(%rip), %rdi
    scan_prefix s_scan_space_tab_branch
    jz    .Lspace_tab_no_match
    leaq  saf_line_buf+21(%rip), %rsi
.Lspace_tab_boundary:
    movzbl (%rsi), %eax
    gas_je_space_tab l, %eax, .Lspace_tab_start_done
.Lspace_tab_no_match:
    xorl  %esi, %esi
.Lspace_tab_start_done:
    addq  $8, %rsp
    ret

asff_saf_read_space_tab:
    subq  $8, %rsp
    leaq  gas_branch_names(%rip), %rdi
    movl  $4, %edx
    call  asff_saf_read_macro_args
    movq  saf_args_pending(%rip), %rax
    clear_qwords saf_args_pending
    cmpq  $15, %rax
    sete  %al
    movzbl %al, %eax
    addq  $8, %rsp
    ret

asff_saf_read_str_branch:
    subq  $8, %rsp
    leaq  saf_line_buf+14(%rip), %rsi
    leaq  str_branch_names(%rip), %rdi
    movl  $3, %edx
    call  asff_saf_read_macro_args
    movq  saf_args_pending(%rip), %rax
    clear_qwords saf_args_pending
    cmpq  $7, %rax
    sete  %al
    movzbl %al, %eax
    addq  $8, %rsp
    ret

# Parse positional immediate-compare branch macros.
# Retain the comparison operand and consume each immediate/target pair on demand.
asff_saf_case_begin:
    gas_push r12
    movq  $0x656a, saf_case_jump(%rip)   # je
    leaq  saf_line_buf(%rip), %rdi
    scan_prefix s_gas_raxne
    jz    .Lcase_try_cases
    leaq  saf_line_buf+9(%rip), %r12
    movzbl (%r12), %eax
    gas_je_space_tab l, %eax, .Lcase_raxne
    jmp   .Lcase_not_found
.Lcase_raxne:
    movq  $0x656e6a, saf_case_jump(%rip) # jne
    movb  $0, saf_case_shared(%rip)
    movb  $'q', saf_case_width(%rip)
    movq  $0x78617225, saf_macro_args(%rip) # %rax
    jmp   .Lcase_start
.Lcase_try_cases:
    leaq  saf_line_buf(%rip), %rdi
    scan_prefix s_gas_je_cases
    jz    .Lcase_try_any
    movb  $0, saf_case_shared(%rip)
    leaq  saf_line_buf+12(%rip), %rsi
    jmp   .Lcase_boundary
.Lcase_try_any:
    leaq  saf_line_buf(%rip), %rdi
    scan_prefix s_gas_je_any
    jz    .Lcase_not_found
    movb  $1, saf_case_shared(%rip)
    leaq  saf_line_buf+10(%rip), %rsi
.Lcase_boundary:
    movzbl (%rsi), %eax
    gas_je_space_tab l, %eax, .Lcase_read_width
    jmp   .Lcase_not_found
.Lcase_read_width:
    call  asff_saf_case_operand
    cmpq  $1, %rcx
    jne   .Lcase_not_found
    cmpb  $',', (%rsi)
    jne   .Lcase_not_found
    movb  saf_op2(%rip), %al
    movb  %al, saf_case_width(%rip)
    incq  %rsi
    call  asff_saf_case_operand
    gas_test_jz q, %rcx, .Lcase_not_found
    cmpb  $',', (%rsi)
    jne   .Lcase_not_found
    leaq  1(%rsi), %r12
    scan_copy_text saf_macro_args, saf_op2
    cmpb  $0, saf_case_shared(%rip)
    je    .Lcase_start
    movq  %r12, %rsi
    call  asff_saf_case_operand
    gas_test_jz q, %rcx, .Lcase_not_found
    cmpb  $',', (%rsi)
    jne   .Lcase_not_found
    leaq  1(%rsi), %r12
    leaq  saf_macro_args+GAS_ARG_SLOT(%rip), %rdi
    leaq  saf_op2(%rip), %rsi
    call  mem_strcpy
.Lcase_start:
    movq  %r12, saf_case_cursor(%rip)
    movl  $1, %eax
    gas_pop r12
    ret
.Lcase_not_found:
    xorl  %eax, %eax
    gas_pop r12
    ret

# Return one immediate in saf_op1 and one target in saf_op2.
asff_saf_case_next:
    gas_push r12
    movq  saf_case_cursor(%rip), %rsi
    gas_test_jz q, %rsi, .Lcase_end
    call  asff_saf_case_operand
    gas_test_jz q, %rcx, .Lcase_end
    cmpb  $0, saf_case_shared(%rip)
    jne   .Lcase_shared_target
    cmpb  $',', (%rsi)
    jne   .Lcase_end
    leaq  1(%rsi), %r12
    leaq  saf_op2(%rip), %rsi
    leaq  saf_op1(%rip), %rdi
    cmpq  $0x656e6a, saf_case_jump(%rip) # jne via gas_raxne
    jne   .Lcase_copy_immediate
    movb  $'$', (%rdi)
    incq  %rdi
.Lcase_copy_immediate:
    call  mem_strcpy
    movq  %r12, %rsi
    call  asff_saf_case_operand
    gas_test_jz q, %rcx, .Lcase_end
    jmp   .Lcase_advance
.Lcase_shared_target:
    movq  %rsi, %r12
    leaq  saf_op2(%rip), %rsi
    gas_call_addr saf_op1, mem_strcpy
    leaq  saf_op2(%rip), %rdi
    leaq  saf_macro_args+GAS_ARG_SLOT(%rip), %rsi
    call  mem_strcpy
    movq  %r12, %rsi
.Lcase_advance:
    xorl  %eax, %eax
    cmpb  $',', (%rsi)
    leaq  1(%rsi), %rsi
    cmoveq %rsi, %rax
    movq  %rax, saf_case_cursor(%rip)
    movl  $1, %eax
    gas_pop r12
    ret
.Lcase_end:
    clear_qwords saf_case_cursor
    xorl  %eax, %eax
    gas_pop r12
    ret

asff_saf_case_operand:
    subq  $8, %rsp
    call  asff_saf_skip_arg_space
    cmpw  $0x2724, (%rsi)              # $'
    jne   .Lcase_operand_general
    movl  $4, %edx
    cmpb  $0x5c, 2(%rsi)
    jne   .Lcase_operand_literal
    incl  %edx
.Lcase_operand_literal:
    cmpb  $0x27, -1(%rsi,%rdx)
    jne   .Lcase_operand_general
    leaq  saf_op2(%rip), %rdi
    movl  %edx, %ecx
    rep movsb
    movb  $0, (%rdi)
    movl  %edx, %ecx
    jmp   .Lcase_operand_done
.Lcase_operand_general:
    xorl  %r9d, %r9d
    call  asff_saf_macro_operand
.Lcase_operand_done:
    addq  $8, %rsp
    jmp   asff_saf_skip_arg_space

# rsi = operand list, rdi = padded formal names, edx = number of slots.
# Collect in formal order and leave omitted optional slots out of the mask.
asff_saf_read_macro_args:
    gas_push r12, r13, r14, r15
    subq  $8, %rsp
    movq  %rdi, %r12
    movl  %edx, %r13d
    clear_qwords saf_args_pending
    xorl  %r14d, %r14d
.Largs_parse:
    call  asff_saf_skip_arg_space
    cmpb  $0, (%rsi)
    je    .Largs_done
    cmpb  $',', (%rsi)
    je    .Largs_next
    movl  %r14d, %r15d
    movl  $1, %r9d
    call  asff_saf_macro_operand
    call  asff_saf_skip_arg_space
    cmpb  $'=', (%rsi)
    jne   .Largs_store

    movq  saf_op2(%rip), %rax
    xorl  %r15d, %r15d
.Largs_keyword:
    cmpq  %rax, (%r12,%r15,8)
    je    .Largs_value
    incl  %r15d
    cmpl  %r13d, %r15d
    jb    .Largs_keyword
.Largs_value:
    incq  %rsi
    call  asff_saf_skip_arg_space
    call  asff_saf_macro_operand
    call  asff_saf_skip_arg_space
.Largs_store:
    cmpl  %r13d, %r15d
    jae   .Largs_next
    btrq  %r15, saf_args_pending(%rip)
    gas_test_jz q, %rcx, .Largs_next
    imulq $GAS_ARG_SLOT, %r15, %rax
    leaq  saf_macro_args(%rip), %rdi
    addq  %rax, %rdi
    movq  %rsi, %r10
    leaq  saf_op2(%rip), %rsi
    incq  %rcx
    rep movsb
    movq  %r10, %rsi
    btsq  %r15, saf_args_pending(%rip)
.Largs_next:
    incl  %r14d
    cmpb  $',', (%rsi)
    jne   .Largs_parse
    incq  %rsi
    jmp   .Largs_parse
.Largs_done:
    addq  $8, %rsp
    gas_pop r15, r14, r13, r12
    ret

asff_saf_skip_arg_space:
    movzbl (%rsi), %eax
    gas_je_space_tab l, %eax, .Largs_advance_space
    ret
.Largs_advance_space:
    incq  %rsi
    jmp   asff_saf_skip_arg_space

# Read the next GAS vararg destination for gas_clear_qwords into saf_op2.
asff_saf_clear_operand:
    movq  saf_clear_cursor(%rip), %rsi
.Lclear_skip:
    movzbl (%rsi), %eax
    gas_test_jz l, %eax, .Lclear_empty
    gas_je_any l, %eax, .Lclear_sep, $' ', $'\t', $','
    xorl  %r9d, %r9d
    call  asff_saf_macro_operand
    xorl  %eax, %eax
    cmpb  $0, (%rsi)
    cmoveq %rax, %rsi
    movq  %rsi, saf_clear_cursor(%rip)
    movl  $1, %eax
    ret
.Lclear_sep:
    incq  %rsi
    jmp   .Lclear_skip
.Lclear_empty:
    clear_qwords saf_clear_cursor
    ret

# rsi = argument cursor, r9d = stop at keyword assignment. Write saf_op2,
# return the length in rcx and leave rsi on the delimiter. Parentheses and
# quotes may contain separators.
asff_saf_macro_operand:
    leaq  saf_op2(%rip), %rdi
    movq  $0, (%rdi)
    xorl  %ecx, %ecx                 # copied bytes
    xorl  %edx, %edx                 # parentheses depth
    xorl  %r8d, %r8d                 # quoted operand
.Lmacro_operand_read:
    movzbl (%rsi), %eax
    gas_test_jz l, %eax, .Lmacro_operand_done
    cmpl  $'"', %eax
    jne   .Lmacro_operand_unquoted
    xorl  $1, %r8d
    jmp   .Lmacro_operand_advance
.Lmacro_operand_unquoted:
    gas_test_jnz l, %r8d, .Lmacro_operand_copy
    cmpl  $'(', %eax
    jne   .Lmacro_operand_close_paren
    incl  %edx
    jmp   .Lmacro_operand_copy
.Lmacro_operand_close_paren:
    cmpl  $')', %eax
    jne   .Lmacro_operand_separator
    decl  %edx
    jmp   .Lmacro_operand_copy
.Lmacro_operand_separator:
    gas_test_jnz l, %edx, .Lmacro_operand_copy
    gas_je_any l, %eax, .Lmacro_operand_done, $' ', $'\t', $','
    gas_test_jz l, %r9d, .Lmacro_operand_copy
    cmpb  $'=', %al
    je    .Lmacro_operand_done
.Lmacro_operand_copy:
    cmpq  $190, %rcx
    jae   .Lmacro_operand_advance
    movb  %al, (%rdi,%rcx)
    incq  %rcx
.Lmacro_operand_advance:
    incq  %rsi
    jmp   .Lmacro_operand_read
.Lmacro_operand_done:
    movb  $0, (%rdi,%rcx)
    ret

asff_saf_set_section:
    movq  %rax, saf_in_text(%rip)
    clear_qwords saf_in_func
    movq  $1, saf_last_term(%rip)
    clear_qwords asff_saf_stack_unknown, saf_cfi_active, saf_probe_cfi, saf_bsnap_cnt
    ret

# Recognize a tail entry and leave its two GAS arguments in formal order.
asff_saf_tail_args:
    leaq  saf_line_buf(%rip), %rdi
    scan_prefix s_gas_tail
    jz    .Ltail_args_no
    leaq  saf_line_buf+8(%rip), %rsi
    gas_je_space_tab b, (%rsi), .Ltail_args_read
.Ltail_args_no:
    xorl  %eax, %eax
    ret
.Ltail_args_read:
    subq  $8, %rsp
    leaq  gas_tail_names(%rip), %rdi
    movl  $2, %edx
    call  asff_saf_read_macro_args
    xorl  %eax, %eax
    cmpq  $3, saf_args_pending(%rip)
    sete  %al
    clear_qwords saf_args_pending
    addq  $8, %rsp
    ret

# rdi = mnemonic or cleaned source. Return 1 for text, 2 for rodata.
# Recognize the supported GAS macros that emit section directives.
.globl asff_comdat_kind
asff_comdat_kind:
    cmpb  $'.', (%rdi)
    jne   .Lcomdat_prefix
    incq  %rdi
.Lcomdat_prefix:
    cmpl  $0x5f736167, (%rdi)         # gas_
    jne   .Lcomdat_unknown
    gas_push rdi
    scan_prefix s_gas_rust_section
    gas_pop rdi
    jz    .Lcomdat_text
    movzbl 16(%rdi), %ecx
    movl  $1, %eax
    jmp   .Lcomdat_boundary
.Lcomdat_text:
    gas_push rdi
    scan_prefix s_gas_comdat
    gas_pop rdi
    jz    .Lcomdat_tail
    movzbl 10(%rdi), %ecx
    movl  $1, %eax
    jmp   .Lcomdat_boundary
.Lcomdat_tail:
    gas_push rdi
    scan_prefix s_gas_tail
    gas_pop rdi
    jz    .Lcomdat_rodata
    movzbl 8(%rdi), %ecx
    movl  $1, %eax
    jmp   .Lcomdat_boundary
.Lcomdat_rodata:
    gas_push rdi
    scan_prefix s_gas_rodata_comdat
    gas_pop rdi
    jz    .Lcomdat_unknown
    movzbl 17(%rdi), %ecx
    movl  $2, %eax
.Lcomdat_boundary:
    gas_test_jz l, %ecx, .Lcomdat_done
    gas_je_space_tab l, %ecx, .Lcomdat_done
.Lcomdat_unknown:
    xorl  %eax, %eax
.Lcomdat_done:
    ret
