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

.include "std/syscall.inc"
.include "std/mem.inc"
.include "std/io.inc"

.section .rodata
msg_s001: .asciz ": \033[31mS001\033[0m unbalanced stack pointer at `ret` (push/pop or sub/add %rsp mismatch)\n"
msg_s002_clob: .asciz ": \033[31mS002\033[0m callee-saved register modified without saving (`pushq`) in prologue\n"
msg_s002_order: .asciz ": \033[31mS002\033[0m callee-saved register popped out of order (mismatched push/pop)\n"
msg_s002_unrest: .asciz ": \033[31mS002\033[0m callee-saved register saved but not restored before `ret`\n"
msg_s003: .asciz ": \033[31mS003\033[0m `_start` must exit via syscall, not `ret` (guaranteed SIGSEGV)\n"
msg_s004: .asciz ": \033[31mS004\033[0m `%rcx`/`%r11` read after `syscall` without reload (kernel clobbers both)\n"
msg_s005: .asciz ": \033[31mS005\033[0m bare numeric operand missing `$` immediate prefix (dereferences absolute address)\n"
msg_s006: .asciz ": \033[31mS006\033[0m `div`/`idiv` without zeroing or sign-extending `%rdx` (SIGFPE / garbage)\n"
msg_s007: .asciz ": \033[31mS007\033[0m W^X violation: section has both writable and executable flags\n"
msg_s008: .asciz ": \033[31mS008\033[0m dangerous, privileged, or 32-bit ABI instruction in x86_64 user code\n"
msg_s009: .asciz ": \033[31mS009\033[0m function falls through into next global symbol without `ret`/`jmp`/`syscall`\n"
msg_s010_a: .asciz ": \033[31mS010\033[0m undefined local branch target `"
msg_s010_b: .asciz "`\n"
msg_s011: .asciz ": \033[31mS011\033[0m `syscall` without initializing syscall number in `%rax`\n"
msg_s012: .asciz ": \033[31mS012\033[0m unmatched conditional (`.if`/`.endif`) or macro (`.macro`/`.endm`) directive\n"

s_noqa1:    .asciz "asff: allow"
s_noqa2:    .asciz "noqa"
s_globl:    .asciz ".globl"
s_global:   .asciz ".global"
s_text:     .asciz ".text"
s_rodata:   .asciz ".rodata"
s_data:     .asciz ".data"
s_bss:      .asciz ".bss"
s_section:  .asciz ".section"
s_dottext:  .asciz ".text"
s_if:       .asciz ".if"
s_ifdef:    .asciz ".ifdef"
s_ifndef:   .asciz ".ifndef"
s_endif:    .asciz ".endif"
s_macro:    .asciz ".macro"
s_endm:     .asciz ".endm"
s_start:    .asciz "_start"

s_ret:      .asciz "ret"
s_retq:     .asciz "retq"
s_jmp:      .asciz "jmp"
s_ud2:      .asciz "ud2"
s_call:     .asciz "call"
s_callq:    .asciz "callq"
s_syscall:  .asciz "syscall"
s_pushq:    .asciz "pushq"
s_push:     .asciz "push"
s_popq:     .asciz "popq"
s_pop:      .asciz "pop"
s_subq:     .asciz "subq"
s_sub:      .asciz "sub"
s_addq:     .asciz "addq"
s_add:      .asciz "add"
s_leave:    .asciz "leave"
s_leaveq:   .asciz "leaveq"
s_cqto:     .asciz "cqto"
s_cqo:      .asciz "cqo"
s_cdq:      .asciz "cdq"
s_cltd:     .asciz "cltd"
s_div:      .asciz "div"
s_divq:     .asciz "divq"
s_divl:     .asciz "divl"
s_idiv:     .asciz "idiv"
s_idivq:    .asciz "idivq"
s_idivl:    .asciz "idivl"
s_int:      .asciz "int"
s_0x80:     .asciz "$0x80"
s_128:      .asciz "$128"
s_hlt:      .asciz "hlt"
s_cli:      .asciz "cli"
s_sti:      .asciz "sti"
s_inb:      .asciz "inb"
s_inw:      .asciz "inw"
s_inl:      .asciz "inl"
s_outb:     .asciz "outb"
s_outw:     .asciz "outw"
s_outl:     .asciz "outl"
s_sysenter: .asciz "sysenter"
s_sysexit:  .asciz "sysexit"
s_iret:     .asciz "iret"
s_iretq:    .asciz "iretq"
s_rsp:      .asciz "%rsp"
s_rbp:      .asciz "%rbp"
s_xor:      .asciz "xor"
s_lea:      .asciz "lea"
s_mov:      .asciz "mov"
s_cmp:      .asciz "cmp"
s_test:     .asciz "test"
s_and:      .asciz "and"
s_or:       .asciz "or"
s_imul:     .asciz "imul"
s_shl:      .asciz "shl"
s_shr:      .asciz "shr"
s_sal:      .asciz "sal"
s_sar:      .asciz "sar"
s_inc:      .asciz "inc"
s_dec:      .asciz "dec"
s_neg:      .asciz "neg"
s_not:      .asciz "not"
s_rep:      .asciz "rep"
s_loop:     .asciz "loop"
s_xchg:     .asciz "xchg"

# Register name tables
r_rbx: .asciz "%rbx"
r_ebx: .asciz "%ebx"
r_bx:  .asciz "%bx"
r_bl:  .asciz "%bl"
r_bh:  .asciz "%bh"
r_rbp: .asciz "%rbp"
r_ebp: .asciz "%ebp"
r_bp:  .asciz "%bp"
r_bpl: .asciz "%bpl"
r_r12:  .asciz "%r12"
r_r12d: .asciz "%r12d"
r_r12w: .asciz "%r12w"
r_r12b: .asciz "%r12b"
r_r13:  .asciz "%r13"
r_r13d: .asciz "%r13d"
r_r13w: .asciz "%r13w"
r_r13b: .asciz "%r13b"
r_r14:  .asciz "%r14"
r_r14d: .asciz "%r14d"
r_r14w: .asciz "%r14w"
r_r14b: .asciz "%r14b"
r_r15:  .asciz "%r15"
r_r15d: .asciz "%r15d"
r_r15w: .asciz "%r15w"
r_r15b: .asciz "%r15b"

r_rax: .asciz "%rax"
r_eax: .asciz "%eax"
r_ax:  .asciz "%ax"
r_al:  .asciz "%al"
r_ah:  .asciz "%ah"

r_rdx: .asciz "%rdx"
r_edx: .asciz "%edx"
r_dx:  .asciz "%dx"
r_dl:  .asciz "%dl"
r_dh:  .asciz "%dh"

r_rcx:  .asciz "%rcx"
r_ecx:  .asciz "%ecx"
r_cx:   .asciz "%cx"
r_cl:   .asciz "%cl"
r_ch:   .asciz "%ch"
r_r11:  .asciz "%r11"
r_r11d: .asciz "%r11d"
r_r11w: .asciz "%r11w"
r_r11b: .asciz "%r11b"

.section .bss
saf_labels:      .space 24576   # 512 * 48 bytes
saf_label_cnt:   .space 8
saf_globals:     .space 6144    # 128 * 48 bytes
saf_global_cnt:  .space 8

saf_line_buf:    .space 512
saf_raw_line:    .space 512
saf_rest_ptr:    .space 8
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
saf_push_stack:  .space 128     # 16 * 8 bytes
saf_push_depth:  .space 8
saf_snap_valid:  .space 8
saf_snap_sp:     .space 8
saf_snap_saved:  .space 8
saf_snap_pdepth: .space 8
saf_snap_pstack: .space 128
saf_sc_taint:    .space 8       # bit 0 = rcx, bit 1 = r11
saf_rdx_ready:   .space 8
saf_rax_ready:   .space 8
saf_path:        .space 8
saf_lineno:      .space 8

.text

# Helper: report error at current saf_path:saf_lineno with msg in %rdi
.globl asff_saf_err
asff_saf_err:
    movq  %rdi, %rsi
    movq  saf_lineno(%rip), %rdi
    jmp   asff_diag_emit

# Helper: check if C-string %rdi contains substring %rsi -> eax = 1/0
.globl asff_contains
asff_contains:
    pushq %r12
    pushq %r13
    movq  %rdi, %r12
    movq  %rsi, %r13
1:
    cmpb  $0, (%r12)
    je    2f
    movq  %r12, %rdi
    movq  %r13, %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   3f
    incq  %r12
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

# Helper: strip comments (respecting "...") & trim ws from [rdi..rsi) -> saf_line_buf
# Returns eax = 1 if line has inline suppression (# asff: allow / # noqa), 0 otherwise
asff_clean_line:
    pushq %rbx
    pushq %r12
    pushq %r13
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
    testl %ebx, %ebx
    jnz   12f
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
    pushq %rcx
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
    leaq  saf_tok(%rip), %rdi
    leaq  s_noqa1(%rip), %rsi
    call  asff_contains
    testl %eax, %eax
    jnz   18f
    leaq  saf_tok(%rip), %rdi
    leaq  s_noqa2(%rip), %rsi
    call  asff_contains
    testl %eax, %eax
    jz    19f
18:
    movl  $1, %r8d
19:
    popq  %rcx

2:
    # Trim trailing spaces/tabs
    leaq  saf_line_buf(%rip), %rdx
21:
    testq %rcx, %rcx
    jz    22f
    movzbl -1(%rdx,%rcx,1), %eax
    cmpl  $' ', %eax
    je    211f
    cmpl  $'\t', %eax
    jne   22f
211:
    decq  %rcx
    jmp   21b
22:
    movb  $0, (%rdx,%rcx,1)

    # Trim leading spaces/tabs by shifting left
    xorq  %rdi, %rdi
23:
    movzbl (%rdx,%rdi,1), %eax
    cmpl  $' ', %eax
    je    231f
    cmpl  $'\t', %eax
    jne   24f
231:
    incq  %rdi
    jmp   23b
24:
    testq %rdi, %rdi
    jz    26f
    xorq  %rsi, %rsi
25:
    movb  (%rdx,%rdi,1), %al
    movb  %al, (%rdx,%rsi,1)
    testb %al, %al
    jz    26f
    incq  %rdi
    incq  %rsi
    jmp   25b
26:
    movl  %r8d, %eax
    popq  %r13
    popq  %r12
    popq  %rbx
    ret

# Helper: check if symbol %rdi is in saf_globals -> eax = 1/0
asff_is_global_sym:
    pushq %rbx
    pushq %r12
    movq  %rdi, %r12
    xorq  %rbx, %rbx
1:
    cmpq  saf_global_cnt(%rip), %rbx
    jge   2f
    imulq $48, %rbx, %rax
    leaq  saf_globals(%rip), %rsi
    addq  %rax, %rsi
    movq  %r12, %rdi
    call  std_streq
    testl %eax, %eax
    jnz   3f
    incq  %rbx
    jmp   1b
2:
    xorl  %eax, %eax
    popq  %r12
    popq  %rbx
    ret
3:
    movl  $1, %eax
    popq  %r12
    popq  %rbx
    ret

# Helper: check if local label %rdi is in saf_labels -> eax = 1/0
asff_has_local_label:
    pushq %rbx
    pushq %r12
    movq  %rdi, %r12
    xorq  %rbx, %rbx
1:
    cmpq  saf_label_cnt(%rip), %rbx
    jge   2f
    imulq $48, %rbx, %rax
    leaq  saf_labels(%rip), %rsi
    addq  %rax, %rsi
    movq  %r12, %rdi
    call  std_streq
    testl %eax, %eax
    jnz   3f
    incq  %rbx
    jmp   1b
2:
    xorl  %eax, %eax
    popq  %r12
    popq  %rbx
    ret
3:
    movl  $1, %eax
    popq  %r12
    popq  %rbx
    ret

# Helper: map register string %rdi to callee-saved bitmask (1=rbx,2=rbp,4=r12,8=r13,16=r14,32=r15) or 0
asff_callee_bit:
    pushq %r12
    movq  %rdi, %r12
    cmpb  $'%', (%r12)
    jne   .Lcb_zero

    # rbx family
    leaq  r_rbx(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   .Lcb_rbx
    movq  %r12, %rdi
    leaq  r_ebx(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   .Lcb_rbx
    movq  %r12, %rdi
    leaq  r_bx(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   .Lcb_rbx
    movq  %r12, %rdi
    leaq  r_bl(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   .Lcb_rbx
    movq  %r12, %rdi
    leaq  r_bh(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   .Lcb_rbx

    # rbp family
    movq  %r12, %rdi
    leaq  r_rbp(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   .Lcb_rbp
    movq  %r12, %rdi
    leaq  r_ebp(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   .Lcb_rbp
    movq  %r12, %rdi
    leaq  r_bp(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   .Lcb_rbp
    movq  %r12, %rdi
    leaq  r_bpl(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   .Lcb_rbp

    # r12 family
    movq  %r12, %rdi
    leaq  r_r12(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   .Lcb_r12
    movq  %r12, %rdi
    leaq  r_r12d(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   .Lcb_r12
    movq  %r12, %rdi
    leaq  r_r12w(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   .Lcb_r12
    movq  %r12, %rdi
    leaq  r_r12b(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   .Lcb_r12

    # r13 family
    movq  %r12, %rdi
    leaq  r_r13(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   .Lcb_r13
    movq  %r12, %rdi
    leaq  r_r13d(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   .Lcb_r13
    movq  %r12, %rdi
    leaq  r_r13w(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   .Lcb_r13
    movq  %r12, %rdi
    leaq  r_r13b(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   .Lcb_r13

    # r14 family
    movq  %r12, %rdi
    leaq  r_r14(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   .Lcb_r14
    movq  %r12, %rdi
    leaq  r_r14d(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   .Lcb_r14
    movq  %r12, %rdi
    leaq  r_r14w(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   .Lcb_r14
    movq  %r12, %rdi
    leaq  r_r14b(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   .Lcb_r14

    # r15 family
    movq  %r12, %rdi
    leaq  r_r15(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   .Lcb_r15
    movq  %r12, %rdi
    leaq  r_r15d(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   .Lcb_r15
    movq  %r12, %rdi
    leaq  r_r15w(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   .Lcb_r15
    movq  %r12, %rdi
    leaq  r_r15b(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   .Lcb_r15

.Lcb_zero:
    xorl  %eax, %eax
    popq  %r12
    ret
.Lcb_rbx:
    movl  $1, %eax
    popq  %r12
    ret
.Lcb_rbp:
    movl  $2, %eax
    popq  %r12
    ret
.Lcb_r12:
    movl  $4, %eax
    popq  %r12
    ret
.Lcb_r13:
    movl  $8, %eax
    popq  %r12
    ret
.Lcb_r14:
    movl  $16, %eax
    popq  %r12
    ret
.Lcb_r15:
    movl  $32, %eax
    popq  %r12
    ret

# Helper: check if operand %rdi is %rax/%eax/%ax/%al/%ah -> eax = 1/0
asff_is_rax_reg:
    pushq %r12
    movq  %rdi, %r12
    cmpb  $'%', (%r12)
    jne   2f
    leaq  r_rax(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   1f
    movq  %r12, %rdi
    leaq  r_eax(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   1f
    movq  %r12, %rdi
    leaq  r_ax(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   1f
    movq  %r12, %rdi
    leaq  r_al(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   1f
    movq  %r12, %rdi
    leaq  r_ah(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   1f
2:
    xorl  %eax, %eax
    popq  %r12
    ret
1:
    movl  $1, %eax
    popq  %r12
    ret

# Helper: check if operand %rdi is %rdx/%edx/%dx/%dl/%dh -> eax = 1/0
asff_is_rdx_reg:
    pushq %r12
    movq  %rdi, %r12
    cmpb  $'%', (%r12)
    jne   2f
    leaq  r_rdx(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   1f
    movq  %r12, %rdi
    leaq  r_edx(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   1f
    movq  %r12, %rdi
    leaq  r_dx(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   1f
    movq  %r12, %rdi
    leaq  r_dl(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   1f
    movq  %r12, %rdi
    leaq  r_dh(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   1f
2:
    xorl  %eax, %eax
    popq  %r12
    ret
1:
    movl  $1, %eax
    popq  %r12
    ret

# Helper: check if operand %rdi mentions %rcx/%ecx/%cx/%cl/%ch (bit 0) or %r11* (bit 1)
# Works for both direct registers AND memory operands like (%rcx,%r11,8)!
asff_rcx_r11_mask:
    pushq %r12
    pushq %rbx
    movq  %rdi, %r12
    xorl  %ebx, %ebx

    leaq  r_rcx(%rip), %rsi
    call  asff_contains
    testl %eax, %eax
    jnz   1f
    movq  %r12, %rdi
    leaq  r_ecx(%rip), %rsi
    call  asff_contains
    testl %eax, %eax
    jnz   1f
    movq  %r12, %rdi
    leaq  r_cx(%rip), %rsi
    call  asff_contains
    testl %eax, %eax
    jnz   1f
    movq  %r12, %rdi
    leaq  r_cl(%rip), %rsi
    call  asff_contains
    testl %eax, %eax
    jnz   1f
    movq  %r12, %rdi
    leaq  r_ch(%rip), %rsi
    call  asff_contains
    testl %eax, %eax
    jz    2f
1:
    orl   $1, %ebx
2:
    movq  %r12, %rdi
    leaq  r_r11(%rip), %rsi
    call  asff_contains
    testl %eax, %eax
    jz    3f
    orl   $2, %ebx
3:
    movl  %ebx, %eax
    popq  %rbx
    popq  %r12
    ret

# Helper: parse immediate "$123" or "$0x10" from %rdi -> rax = value, rdx = 1 if valid else 0
.globl asff_parse_imm
asff_parse_imm:
    xorl  %edx, %edx
    xorl  %eax, %eax
    cmpb  $'$', (%rdi)
    jne   .Lpi_fail
    incq  %rdi
    # Check 0x hex
    cmpb  $'0', (%rdi)
    jne   .Lpi_dec
    cmpb  $'x', 1(%rdi)
    je    .Lpi_hex
    cmpb  $'X', 1(%rdi)
    je    .Lpi_hex
.Lpi_dec:
    movzbl (%rdi), %ecx
    subl  $'0', %ecx
    cmpl  $9, %ecx
    ja    .Lpi_fail
    xorq  %rax, %rax
1:
    movzbl (%rdi), %ecx
    testl %ecx, %ecx
    jz    .Lpi_ok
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
    testl %ecx, %ecx
    jz    .Lpi_ok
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
    testl %eax, %eax
    jz    .Lbn_yes
    cmpl  $'(', %eax
    je    .Lbn_no
    cmpl  $':', %eax
    je    .Lbn_no
    cmpl  $'x', %eax
    je    21f
    cmpl  $'X', %eax
    je    21f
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
    leaq  saf_line_buf(%rip), %rsi
    leaq  saf_mnem(%rip), %rdi
    xorq  %rcx, %rcx
    movb  $0, saf_op1(%rip)
    movb  $0, saf_op2(%rip)
1:
    movzbl (%rsi), %eax
    testl %eax, %eax
    jz    19f
    cmpl  $' ', %eax
    je    19f
    cmpl  $'\t', %eax
    je    19f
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
    cmpl  $' ', %eax
    je    21f
    cmpl  $'\t', %eax
    jne   22f
21:
    incq  %rsi
    jmp   2b
22:
    testl %eax, %eax
    jz    .Lsi_done

    # Read op1 until top-level ',' or NUL (tracking paren depth)
    leaq  saf_op1(%rip), %rdi
    xorq  %rcx, %rcx
    xorl  %edx, %edx         # paren depth
3:
    movzbl (%rsi), %eax
    testl %eax, %eax
    jz    39f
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
    testl %edx, %edx
    jnz   33f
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
    testq %rcx, %rcx
    jz    392f
    movzbl -1(%rdi,%rcx,1), %eax
    cmpl  $' ', %eax
    je    391f
    cmpl  $'\t', %eax
    jne   392f
391:
    decq  %rcx
    jmp   39b
392:
    movb  $0, (%rdi,%rcx,1)

    # Skip ws before op2
4:
    movzbl (%rsi), %eax
    cmpl  $' ', %eax
    je    41f
    cmpl  $'\t', %eax
    jne   42f
41:
    incq  %rsi
    jmp   4b
42:
    testl %eax, %eax
    jz    .Lsi_done
    leaq  saf_op2(%rip), %rdi
    xorq  %rcx, %rcx
43:
    movzbl (%rsi), %eax
    testl %eax, %eax
    jz    49f
    cmpq  $190, %rcx
    jge   44f
    movb  %al, (%rdi,%rcx,1)
    incq  %rcx
44:
    incq  %rsi
    jmp   43b
49:
    testq %rcx, %rcx
    jz    492f
    movzbl -1(%rdi,%rcx,1), %eax
    cmpl  $' ', %eax
    je    491f
    cmpl  $'\t', %eax
    jne   492f
491:
    decq  %rcx
    jmp   49b
492:
    movb  $0, (%rdi,%rcx,1)
.Lsi_done:
    ret

# Snapshot prologue stack state before first branch in function
asff_maybe_snapshot:
    cmpq  $0, saf_snap_valid(%rip)
    jne   1f
    movq  $1, saf_snap_valid(%rip)
    movq  saf_sp_delta(%rip), %rax
    movq  %rax, saf_snap_sp(%rip)
    movq  saf_saved_mask(%rip), %rax
    movq  %rax, saf_snap_saved(%rip)
    movq  saf_push_depth(%rip), %rax
    movq  %rax, saf_snap_pdepth(%rip)
    leaq  saf_snap_pstack(%rip), %rdi
    leaq  saf_push_stack(%rip), %rsi
    movq  $128, %rdx
    call  std_memcpy
    call  asff_mem_snapshot
1:
    ret

# Restore prologue snapshot on label after ret/jmp
asff_restore_snapshot:
    cmpq  $0, saf_snap_valid(%rip)
    je    1f
    movq  saf_snap_sp(%rip), %rax
    movq  %rax, saf_sp_delta(%rip)
    movq  saf_snap_saved(%rip), %rax
    movq  %rax, saf_saved_mask(%rip)
    movq  saf_snap_pdepth(%rip), %rax
    movq  %rax, saf_push_depth(%rip)
    leaq  saf_push_stack(%rip), %rdi
    leaq  saf_snap_pstack(%rip), %rsi
    movq  $128, %rdx
    call  std_memcpy
    call  asff_mem_restore
1:
    ret

# ============================================================================
# Public entry: asff_safety_check_file(rdi=path, rsi=buf, rdx=len, rcx=file_type)
# ============================================================================
.globl asff_safety_check_file
asff_safety_check_file:
    pushq %rbp
    pushq %rbx
    pushq %r12
    pushq %r13
    pushq %r14
    pushq %r15
    subq  $24, %rsp
    movq  %rdi, saf_path(%rip)
    movq  %rsi, 0(%rsp)       # buf start
    leaq  (%rsi,%rdx,1), %rax
    movq  %rax, 8(%rsp)       # buf end
    movq  %rcx, 16(%rsp)      # file_type

    movq  $0, saf_label_cnt(%rip)
    movq  $0, saf_global_cnt(%rip)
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
    leaq  saf_line_buf(%rip), %rdi
    call  asff_mem_pass1_line

    # Check .globl / .global
    leaq  saf_line_buf(%rip), %rdi
    leaq  s_globl(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   .Lp1_globl
    leaq  saf_line_buf(%rip), %rdi
    leaq  s_global(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    .Lp1_chk_local_lbl
.Lp1_globl:
    leaq  saf_line_buf(%rip), %rdi
    # skip directive token
11:
    movzbl (%rdi), %eax
    testl %eax, %eax
    jz    .Lp1_next
    cmpl  $' ', %eax
    je    12f
    cmpl  $'\t', %eax
    je    12f
    incq  %rdi
    jmp   11b
12:
    movzbl (%rdi), %eax
    cmpl  $' ', %eax
    je    121f
    cmpl  $'\t', %eax
    jne   13f
121:
    incq  %rdi
    jmp   12b
13:
    movq  saf_global_cnt(%rip), %rcx
    cmpq  $128, %rcx
    jge   .Lp1_next
    imulq $48, %rcx, %rax
    leaq  saf_globals(%rip), %rsi
    addq  %rax, %rsi
    xorq  %rdx, %rdx
14:
    movzbl (%rdi,%rdx,1), %eax
    testl %eax, %eax
    jz    15f
    cmpl  $' ', %eax
    je    15f
    cmpl  $'\t', %eax
    je    15f
    cmpl  $',', %eax
    je    15f
    cmpq  $46, %rdx
    jge   15f
    movb  %al, (%rsi,%rdx,1)
    incq  %rdx
    jmp   14b
15:
    movb  $0, (%rsi,%rdx,1)
    testq %rdx, %rdx
    jz    .Lp1_next
    incq  saf_global_cnt(%rip)
    jmp   .Lp1_next

.Lp1_chk_local_lbl:
    # Check if line starts with .L and contains ':'
    cmpb  $'.', saf_line_buf(%rip)
    jne   .Lp1_next
    cmpb  $'L', saf_line_buf+1(%rip)
    jne   .Lp1_next
    leaq  saf_line_buf(%rip), %rdi
    xorq  %rdx, %rdx
21:
    movzbl (%rdi,%rdx,1), %eax
    testl %eax, %eax
    jz    .Lp1_next
    cmpl  $':', %eax
    je    22f
    cmpl  $' ', %eax
    je    .Lp1_next
    cmpl  $'\t', %eax
    je    .Lp1_next
    incq  %rdx
    jmp   21b
22:
    movq  saf_label_cnt(%rip), %rcx
    cmpq  $512, %rcx
    jge   .Lp1_next
    imulq $48, %rcx, %rax
    leaq  saf_labels(%rip), %rsi
    addq  %rax, %rsi
    cmpq  $46, %rdx
    jle   23f
    movq  $46, %rdx
23:
    movq  %rsi, %rdi
    leaq  saf_line_buf(%rip), %rsi
    pushq %rdx
    call  std_memcpy
    popq  %rdx
    movq  saf_label_cnt(%rip), %rcx
    imulq $48, %rcx, %rax
    leaq  saf_labels(%rip), %rsi
    addq  %rax, %rsi
    movb  $0, (%rsi,%rdx,1)
    incq  saf_label_cnt(%rip)

.Lp1_next:
    movq  %rbx, %r14
    cmpq  %r15, %r14
    jge   .Lp2_start
    incq  %r14
    jmp   .Lp1_loop

    # ---- PASS 2: Full static safety verification ----
.Lp2_start:
    movq  $1, saf_in_text(%rip)
    movq  $0, saf_if_depth(%rip)
    movq  $0, saf_macro_depth(%rip)
    movq  $0, saf_in_func(%rip)
    movq  $0, saf_is_start(%rip)
    movq  $0, saf_func_has_insn(%rip)
    movq  $1, saf_last_term(%rip)
    movq  $0, saf_sp_delta(%rip)
    movq  $0, saf_saved_mask(%rip)
    movq  $0, saf_clob_warned(%rip)
    movq  $0, saf_push_depth(%rip)
    movq  $0, saf_snap_valid(%rip)
    movq  $0, saf_sc_taint(%rip)
    movq  $0, saf_rdx_ready(%rip)
    movq  $0, saf_rax_ready(%rip)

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
    leaq  saf_raw_line(%rip), %rdi
    leaq  saf_line_buf(%rip), %rsi
    call  std_strcpy
    leaq  saf_raw_line(%rip), %rax
    movq  %rax, saf_rest_ptr(%rip)

.Lp2_next_stmt:
    movq  saf_rest_ptr(%rip), %rsi
    # Skip leading spaces/tabs/semicolons
100:
    movzbl (%rsi), %eax
    testl %eax, %eax
    jz    .Lp2_next
    cmpl  $' ', %eax
    je    101f
    cmpl  $'\t', %eax
    je    101f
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
    testl %eax, %eax
    jz    105f
    cmpl  $'"', %eax
    jne   104f
    xorl  $1, %edx
    jmp   1041f
104:
    testl %edx, %edx
    jnz   1041f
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
    testq %rcx, %rcx
    jz    107f
    movzbl -1(%rdi,%rcx,1), %eax
    cmpl  $' ', %eax
    je    1061f
    cmpl  $'\t', %eax
    jne   107f
1061:
    decq  %rcx
    jmp   106b
107:
    movb  $0, (%rdi,%rcx,1)
    testq %rcx, %rcx
    jz    .Lp2_next_stmt

.Lp2_stmt_entry:
    # Check if statement starts with a label (first token ends with ':')
    leaq  saf_line_buf(%rip), %rdi
    xorq  %rcx, %rcx
.Lp2_scan_lbl:
    movzbl (%rdi,%rcx,1), %eax
    testl %eax, %eax
    jz    .Lp2_not_label
    cmpl  $':', %eax
    je    .Lp2_is_label
    cmpl  $' ', %eax
    je    .Lp2_not_label
    cmpl  $'\t', %eax
    je    .Lp2_not_label
    incq  %rcx
    jmp   .Lp2_scan_lbl

.Lp2_is_label:
    # Copy label name into saf_tok, and save any trailing instruction after ':'!
    pushq %rcx                # save colon offset
    cmpq  $126, %rcx
    jle   3f
    movq  $126, %rcx
3:
    leaq  saf_tok(%rip), %rdi
    leaq  saf_line_buf(%rip), %rsi
    movq  %rcx, %rdx
    pushq %rcx
    call  std_memcpy
    popq  %rcx
    leaq  saf_tok(%rip), %rdi
    movb  $0, (%rdi,%rcx,1)
    popq  %rcx                # restore colon offset

    # Shift any trailing instruction after ':' to start of saf_line_buf
    leaq  saf_line_buf(%rip), %rsi
    leaq  1(%rsi,%rcx,1), %rsi
301:
    movzbl (%rsi), %eax
    cmpl  $' ', %eax
    je    302f
    cmpl  $'\t', %eax
    jne   303f
302:
    incq  %rsi
    jmp   301b
303:
    leaq  saf_line_buf(%rip), %rdi
    call  std_strcpy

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
    leaq  saf_tok(%rip), %rdi
    call  asff_is_global_sym
    testl %eax, %eax
    jz    .Lp2_internal_fn_lbl

    # S009: previous global function fell through into this global function!
    cmpq  $0, saf_in_func(%rip)
    je    31f
    cmpq  $0, saf_func_has_insn(%rip)
    je    31f
    cmpq  $0, saf_last_term(%rip)
    jne   31f
    testl %r12d, %r12d
    jnz   31f
    leaq  msg_s009(%rip), %rdi
    call  asff_saf_err
31:
    # Start new function scope
    movq  $1, saf_in_func(%rip)
    movq  $0, saf_func_has_insn(%rip)
    movq  $0, saf_last_term(%rip)
    movq  $0, saf_sp_delta(%rip)
    movq  $0, saf_saved_mask(%rip)
    movq  $0, saf_clob_warned(%rip)
    movq  $0, saf_push_depth(%rip)
    movq  $0, saf_snap_valid(%rip)
    movq  $0, saf_sc_taint(%rip)
    movq  $0, saf_rdx_ready(%rip)
    movq  $0, saf_rax_ready(%rip)
    call  asff_mem_reset_func
    leaq  saf_tok(%rip), %rdi
    leaq  s_start(%rip), %rsi
    call  std_streq
    movq  %rax, saf_is_start(%rip)
    jmp   .Lp2_after_label

.Lp2_internal_fn_lbl:
    # Non-global named function (e.g. file-local helper): start fresh scope if previous ended
    cmpq  $0, saf_last_term(%rip)
    je    .Lp2_local_lbl
    movq  $1, saf_in_func(%rip)
    movq  $0, saf_func_has_insn(%rip)
    movq  $0, saf_last_term(%rip)
    movq  $0, saf_sp_delta(%rip)
    movq  $0, saf_saved_mask(%rip)
    movq  $0, saf_clob_warned(%rip)
    movq  $0, saf_push_depth(%rip)
    movq  $0, saf_snap_valid(%rip)
    movq  $0, saf_sc_taint(%rip)
    movq  $0, saf_rdx_ready(%rip)
    movq  $0, saf_rax_ready(%rip)
    movq  $0, saf_is_start(%rip)
    call  asff_mem_reset_func
    jmp   .Lp2_after_label

.Lp2_local_lbl:
    movq  $0, saf_sc_taint(%rip)
    call  asff_mem_on_label
    cmpq  $0, saf_last_term(%rip)
    je    35f
    call  asff_restore_snapshot
35:
    movq  $0, saf_last_term(%rip)

.Lp2_after_label:
    # If there was an instruction after `label:` on the same line, check it!
    cmpb  $0, saf_line_buf(%rip)
    jne   .Lp2_stmt_entry
    jmp   .Lp2_next_stmt

.Lp2_not_label:
    call  asff_split_insn

    # ---- Directives (start with '.') ----
    cmpb  $'.', saf_mnem(%rip)
    jne   .Lp2_insn

    # .text -> in_text = 1
    leaq  saf_mnem(%rip), %rdi
    leaq  s_text(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jz    41f
    movq  $1, saf_in_text(%rip)
    jmp   .Lp2_next_stmt
41:
    # .rodata / .data / .bss -> in_text = 0
    leaq  saf_mnem(%rip), %rdi
    leaq  s_rodata(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   411f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_data(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   411f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_bss(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jz    42f
411:
    movq  $0, saf_in_text(%rip)
    movq  $0, saf_in_func(%rip)
    jmp   .Lp2_next_stmt
42:
    # .section <name>[, "<flags>", ...] -> update in_text & check S007 (W^X)
    leaq  saf_mnem(%rip), %rdi
    leaq  s_section(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jz    43f
    leaq  saf_op1(%rip), %rdi
    leaq  s_dottext(%rip), %rsi
    call  std_starts_with
    movq  %rax, saf_in_text(%rip)
    testq %rax, %rax
    jnz   421f
    movq  $0, saf_in_func(%rip)
421:
    # S007: check if saf_op2 quoted flags contain both 'w' and 'x'
    cmpb  $'"', saf_op2(%rip)
    jne   .Lp2_next_stmt
    leaq  saf_op2+1(%rip), %rdi
    xorl  %ecx, %ecx         # bit 0 = 'w', bit 1 = 'x'
422:
    movzbl (%rdi), %eax
    testl %eax, %eax
    jz    423f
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
    testl %r12d, %r12d
    jnz   .Lp2_next_stmt
    leaq  msg_s007(%rip), %rdi
    call  asff_saf_err
    jmp   .Lp2_next_stmt
43:
    # S012: .if / .ifdef / .ifndef / .endif / .macro / .endm
    leaq  saf_mnem(%rip), %rdi
    leaq  s_if(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   431f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_ifdef(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   431f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_ifndef(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jz    432f
431:
    incq  saf_if_depth(%rip)
    jmp   .Lp2_next_stmt
432:
    leaq  saf_mnem(%rip), %rdi
    leaq  s_endif(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jz    433f
    cmpq  $0, saf_if_depth(%rip)
    jg    4321f
    testl %r12d, %r12d
    jnz   .Lp2_next_stmt
    leaq  msg_s012(%rip), %rdi
    call  asff_saf_err
    jmp   .Lp2_next_stmt
4321:
    decq  saf_if_depth(%rip)
    jmp   .Lp2_next_stmt
433:
    leaq  saf_mnem(%rip), %rdi
    leaq  s_macro(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jz    434f
    incq  saf_macro_depth(%rip)
    jmp   .Lp2_next_stmt
434:
    leaq  saf_mnem(%rip), %rdi
    leaq  s_endm(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jz    .Lp2_next_stmt
    cmpq  $0, saf_macro_depth(%rip)
    jg    4341f
    testl %r12d, %r12d
    jnz   .Lp2_next_stmt
    leaq  msg_s012(%rip), %rdi
    call  asff_saf_err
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

    # Rust-grade Memory Safety checks (M001-M008)
    movl  %r12d, %edi
    call  asff_mem_check_insn

    # S008: Dangerous / privileged / 32-bit ABI instructions
    leaq  saf_mnem(%rip), %rdi
    leaq  s_int(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jz    501f
    leaq  saf_op1(%rip), %rdi
    leaq  s_0x80(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   509f
    leaq  saf_op1(%rip), %rdi
    leaq  s_128(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   509f
    jmp   51f
501:
    leaq  saf_mnem(%rip), %rdi
    leaq  s_hlt(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   509f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_cli(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   509f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_sti(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   509f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_sysenter(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   509f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_sysexit(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   509f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_iret(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   509f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_iretq(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   509f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_inb(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   509f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_inw(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   509f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_inl(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   509f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_outb(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   509f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_outw(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   509f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_outl(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jz    51f
509:
    testl %r12d, %r12d
    jnz   51f
    leaq  msg_s008(%rip), %rdi
    call  asff_saf_err

51:
    # S005: Missing `$` immediate prefix on bare numeric operand
    # Only check ALU/mov/cmp/test/push instructions (never jmp/jcc/call/loop)
    leaq  saf_mnem(%rip), %rdi
    leaq  s_mov(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   511f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_add(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   511f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_sub(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   511f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_cmp(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   511f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_test(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   511f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_and(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   511f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_or(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   511f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_xor(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   511f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_push(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    52f
511:
    leaq  saf_op1(%rip), %rdi
    call  asff_is_bare_number
    testl %eax, %eax
    jz    52f
    testl %r12d, %r12d
    jnz   52f
    leaq  msg_s005(%rip), %rdi
    call  asff_saf_err

52:
    # S010: Undefined local .L* branch/call target + branch snapshot
    cmpb  $'j', saf_mnem(%rip)
    je    521f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_call(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   522f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_callq(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jz    53f
    jmp   522f
521:
    call  asff_maybe_snapshot
522:
    cmpb  $'.', saf_op1(%rip)
    jne   53f
    cmpb  $'L', saf_op1+1(%rip)
    jne   53f
    leaq  saf_op1(%rip), %rdi
    call  asff_has_local_label
    testl %eax, %eax
    jnz   53f
    testl %r12d, %r12d
    jnz   53f
    incq  asff_eng_errors(%rip)
    movq  saf_path(%rip), %rdi
    movq  saf_lineno(%rip), %rsi
    call  asff_print_loc
    leaq  msg_s010_a(%rip), %rdi
    call  std_print
    leaq  saf_op1(%rip), %rdi
    call  std_print
    leaq  msg_s010_b(%rip), %rdi
    call  std_print

53:
    # S004: Check if tainted %rcx / %r11 is READ by this instruction
    cmpq  $0, saf_sc_taint(%rip)
    je    54f
    # Implicit %rcx readers: rep* / loop*
    testq $1, saf_sc_taint(%rip)
    jz    530f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_rep(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   5301f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_loop(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    530f
5301:
    movq  $1, %rax
    jmp   535f
530:
    # Self-xor (xor %rcx, %rcx) is a pure write, not a read!
    leaq  saf_mnem(%rip), %rdi
    leaq  s_xor(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    531f
    leaq  saf_op1(%rip), %rdi
    leaq  saf_op2(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   54f
531:
    # Check op1 (source or sole operand — unless it's pop which writes op1)
    leaq  saf_mnem(%rip), %rdi
    leaq  s_pop(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   54f
    leaq  saf_op1(%rip), %rdi
    call  asff_rcx_r11_mask
    andq  saf_sc_taint(%rip), %rax
    jnz   535f
    # Also check op2 if it's a memory operand (has '(') OR cmp/test/add/sub/and/or/xor (reads op2 too)
    cmpb  $0, saf_op2(%rip)
    je    54f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_mov(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   532f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_lea(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    533f
532:
    # mov/lea only reads op2 if op2 is a memory dereference containing '('
    leaq  saf_op2(%rip), %rdi
    leaq  saf_tok(%rip), %rsi
    movb  $'(', (%rsi)
    movb  $0, 1(%rsi)
    call  asff_contains
    testl %eax, %eax
    jz    54f
533:
    leaq  saf_op2(%rip), %rdi
    call  asff_rcx_r11_mask
    andq  saf_sc_taint(%rip), %rax
    jz    54f
535:
    # Clear reported taint bit(s) so we don't spam
    notq  %rax
    andq  %rax, saf_sc_taint(%rip)
    testl %r12d, %r12d
    jnz   54f
    leaq  msg_s004(%rip), %rdi
    call  asff_saf_err

54:
    # ---- Specific instruction handlers ----

    # 1) syscall -> S011 + set sc_taint = 3, rax_ready = 0
    leaq  saf_mnem(%rip), %rdi
    leaq  s_syscall(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jz    61f
    cmpq  $0, saf_rax_ready(%rip)
    jne   601f
    testl %r12d, %r12d
    jnz   601f
    leaq  msg_s011(%rip), %rdi
    call  asff_saf_err
601:
    movq  $3, saf_sc_taint(%rip)
    movq  $0, saf_rax_ready(%rip)
    movl  %r12d, %edi
    call  asff_mem_on_syscall
    # Note: syscall could be sys_exit; treat as potential terminator only if exit, keep last_term=1 for S009 safety on exit blocks
    movq  $1, saf_last_term(%rip)
    jmp   .Lp2_next_stmt

61:
    # 2) call / callq -> clears volatile tracking (sc_taint, rdx_ready, rax_ready)
    leaq  saf_mnem(%rip), %rdi
    leaq  s_call(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   611f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_callq(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jz    62f
611:
    movq  $0, saf_sc_taint(%rip)
    movq  $0, saf_rdx_ready(%rip)
    movq  $0, saf_rax_ready(%rip)
    movq  $0, saf_last_term(%rip)
    movl  %r12d, %edi
    call  asff_mem_on_call
    jmp   .Lp2_next_stmt

62:
    # 3) ret / retq -> S003 (_start), S001 (sp_delta != 0), S002 (unrestored callee-saved), M001/M008
    leaq  saf_mnem(%rip), %rdi
    leaq  s_ret(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   621f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_retq(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jz    63f
621:
    movq  $1, saf_last_term(%rip)
    movl  %r12d, %edi
    call  asff_mem_on_ret
    testl %r12d, %r12d
    jnz   .Lp2_next_stmt
    cmpq  $0, saf_is_start(%rip)
    je    622f
    leaq  msg_s003(%rip), %rdi
    call  asff_saf_err
    jmp   .Lp2_next_stmt
622:
    cmpq  $0, saf_sp_delta(%rip)
    je    623f
    leaq  msg_s001(%rip), %rdi
    call  asff_saf_err
623:
    cmpq  $0, saf_push_depth(%rip)
    je    .Lp2_next_stmt
    leaq  msg_s002_unrest(%rip), %rdi
    call  asff_saf_err
    jmp   .Lp2_next_stmt

63:
    # 4) jmp / ud2 -> terminator
    leaq  saf_mnem(%rip), %rdi
    leaq  s_jmp(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   631f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_ud2(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jz    64f
631:
    movq  $1, saf_last_term(%rip)
    jmp   .Lp2_next_stmt

64:
    # 5) pushq / push -> sp_delta -= 8; if callee-saved reg, record in saved_mask & push_stack
    leaq  saf_mnem(%rip), %rdi
    leaq  s_pushq(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   641f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_push(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jz    65f
641:
    movq  $0, saf_last_term(%rip)
    subq  $8, saf_sp_delta(%rip)
    call  asff_mem_on_push
    leaq  saf_op1(%rip), %rdi
    call  asff_callee_bit
    testl %eax, %eax
    jz    .Lp2_next_stmt
    movl  %eax, %ecx
    orq   %rcx, saf_saved_mask(%rip)
    movq  saf_push_depth(%rip), %rdx
    cmpq  $16, %rdx
    jge   .Lp2_next_stmt
    leaq  saf_push_stack(%rip), %rdi
    movq  %rcx, (%rdi,%rdx,8)
    incq  saf_push_depth(%rip)
    jmp   .Lp2_next_stmt

65:
    # 6) popq / pop -> sp_delta += 8; check callee-saved restore order (S002)
    leaq  saf_mnem(%rip), %rdi
    leaq  s_popq(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   651f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_pop(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jz    66f
651:
    movq  $0, saf_last_term(%rip)
    addq  $8, saf_sp_delta(%rip)
    call  asff_mem_on_pop
    # Clear syscall taint / mark rax/rdx if popped into them
    leaq  saf_op1(%rip), %rdi
    call  asff_rcx_r11_mask
    notq  %rax
    andq  %rax, saf_sc_taint(%rip)
    leaq  saf_op1(%rip), %rdi
    call  asff_is_rax_reg
    testl %eax, %eax
    jz    6511f
    movq  $1, saf_rax_ready(%rip)
6511:
    leaq  saf_op1(%rip), %rdi
    call  asff_is_rdx_reg
    testl %eax, %eax
    jz    6512f
    movq  $1, saf_rdx_ready(%rip)
6512:
    leaq  saf_op1(%rip), %rdi
    call  asff_callee_bit
    testl %eax, %eax
    jz    .Lp2_next_stmt
    movl  %eax, %ecx
    movq  saf_push_depth(%rip), %rdx
    testq %rdx, %rdx
    jz    .Lp2_next_stmt
    leaq  saf_push_stack(%rip), %rdi
    cmpq  -8(%rdi,%rdx,8), %rcx
    je    652f
    # Mismatched pop order!
    testl %r12d, %r12d
    jnz   652f
    leaq  msg_s002_order(%rip), %rdi
    call  asff_saf_err
652:
    decq  saf_push_depth(%rip)
    notq  %rcx
    andq  %rcx, saf_saved_mask(%rip)
    jmp   .Lp2_next_stmt

66:
    # 7) subq / addq $imm, %rsp
    leaq  saf_mnem(%rip), %rdi
    leaq  s_subq(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   661f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_sub(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jz    662f
661:
    leaq  saf_op2(%rip), %rdi
    leaq  s_rsp(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jz    67f
    leaq  saf_op1(%rip), %rdi
    call  asff_parse_imm
    testl %edx, %edx
    jz    67f
    subq  %rax, saf_sp_delta(%rip)
    movq  %rax, %rdi
    call  asff_mem_on_sub_rsp
    movq  $0, saf_last_term(%rip)
    jmp   .Lp2_next_stmt
662:
    leaq  saf_mnem(%rip), %rdi
    leaq  s_addq(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   663f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_add(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jz    67f
663:
    leaq  saf_op2(%rip), %rdi
    leaq  s_rsp(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jz    67f
    leaq  saf_op1(%rip), %rdi
    call  asff_parse_imm
    testl %edx, %edx
    jz    67f
    addq  %rax, saf_sp_delta(%rip)
    movq  %rax, %rdi
    call  asff_mem_on_add_rsp
    movq  $0, saf_last_term(%rip)
    jmp   .Lp2_next_stmt

67:
    # 8) leave / leaveq -> restores rsp to rbp and pops rbp
    leaq  saf_mnem(%rip), %rdi
    leaq  s_leave(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   671f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_leaveq(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jz    68f
671:
    movq  $0, saf_last_term(%rip)
    movq  $0, saf_sp_delta(%rip)
    call  asff_mem_on_leave
    movq  saf_push_depth(%rip), %rdx
    testq %rdx, %rdx
    jz    .Lp2_next_stmt
    leaq  saf_push_stack(%rip), %rdi
    cmpq  $2, -8(%rdi,%rdx,8)
    jne   .Lp2_next_stmt
    decq  saf_push_depth(%rip)
    andq  $~2, saf_saved_mask(%rip)
    jmp   .Lp2_next_stmt

68:
    # 9) cqto / cqo / cdq / cltd -> rdx_ready = 1
    leaq  saf_mnem(%rip), %rdi
    leaq  s_cqto(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   681f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_cqo(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   681f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_cdq(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   681f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_cltd(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jz    69f
681:
    movq  $1, saf_rdx_ready(%rip)
    movq  $0, saf_last_term(%rip)
    jmp   .Lp2_next_stmt

69:
    # 10) div / divq / divl / idiv / idivq / idivl -> S006 if rdx_ready == 0
    leaq  saf_mnem(%rip), %rdi
    leaq  s_div(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   691f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_divq(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   691f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_divl(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   691f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_idiv(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   691f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_idivq(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   691f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_idivl(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jz    70f
691:
    movq  $0, saf_last_term(%rip)
    cmpq  $0, saf_rdx_ready(%rip)
    jne   .Lp2_next_stmt
    testl %r12d, %r12d
    jnz   .Lp2_next_stmt
    leaq  msg_s006(%rip), %rdi
    call  asff_saf_err
    jmp   .Lp2_next_stmt

70:
    # 11) General destination-register tracking (for S002 callee-saved clobber, rax_ready, rdx_ready, sc_taint clear)
    movq  $0, saf_last_term(%rip)

    # cmp* and test* do NOT write their destination operand!
    leaq  saf_mnem(%rip), %rdi
    leaq  s_cmp(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   .Lp2_next_stmt
    leaq  saf_mnem(%rip), %rdi
    leaq  s_test(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   .Lp2_next_stmt

    # Pick destination operand: op2 if non-empty, else op1 (for inc/dec/neg/not)
    leaq  saf_op2(%rip), %r13
    cmpb  $0, (%r13)
    jne   71f
    # Only single-operand write mnemonics: inc/dec/neg/not
    leaq  saf_mnem(%rip), %rdi
    leaq  s_inc(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   701f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_dec(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   701f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_neg(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   701f
    leaq  saf_mnem(%rip), %rdi
    leaq  s_not(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    .Lp2_next_stmt
701:
    leaq  saf_op1(%rip), %r13

71:
    # Only direct register writes (starts with '%')
    cmpb  $'%', (%r13)
    jne   .Lp2_next_stmt

    # Clear syscall taint if writing %rcx or %r11
    movq  %r13, %rdi
    call  asff_rcx_r11_mask
    notq  %rax
    andq  %rax, saf_sc_taint(%rip)

    # Mark rax_ready if writing %rax/%eax/...
    movq  %r13, %rdi
    call  asff_is_rax_reg
    testl %eax, %eax
    jz    72f
    movq  $1, saf_rax_ready(%rip)
72:
    # Mark rdx_ready if writing %rdx/%edx/...
    movq  %r13, %rdi
    call  asff_is_rdx_reg
    testl %eax, %eax
    jz    73f
    movq  $1, saf_rdx_ready(%rip)
73:
    # S002: Callee-saved register written without saving! (skip in _start or outside function)
    cmpq  $0, saf_in_func(%rip)
    je    .Lp2_next_stmt
    cmpq  $0, saf_is_start(%rip)
    jne   .Lp2_next_stmt
    movq  %r13, %rdi
    call  asff_callee_bit
    testl %eax, %eax
    jz    735f
    movl  %eax, %ecx
    testq %rcx, saf_saved_mask(%rip)
    jnz   735f
    testq %rcx, saf_clob_warned(%rip)
    jnz   735f
    orq   %rcx, saf_clob_warned(%rip)
    testl %r12d, %r12d
    jnz   735f
    leaq  msg_s002_clob(%rip), %rdi
    call  asff_saf_err
735:
    # xchg* also writes op1!
    leaq  saf_mnem(%rip), %rdi
    leaq  s_xchg(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    .Lp2_next_stmt
    leaq  saf_op1(%rip), %rdi
    call  asff_callee_bit
    testl %eax, %eax
    jz    .Lp2_next_stmt
    movl  %eax, %ecx
    testq %rcx, saf_saved_mask(%rip)
    jnz   .Lp2_next_stmt
    testq %rcx, saf_clob_warned(%rip)
    jnz   .Lp2_next_stmt
    orq   %rcx, saf_clob_warned(%rip)
    testl %r12d, %r12d
    jnz   .Lp2_next_stmt
    leaq  msg_s002_clob(%rip), %rdi
    call  asff_saf_err
    jmp   .Lp2_next_stmt

.Lp2_next:
    movq  %rbx, %r14
    cmpq  %r15, %r14
    jge   .Lp2_eof
    incq  %r14
    incq  %rbp
    jmp   .Lp2_loop

.Lp2_eof:
    # S012: Unclosed .if or .macro at EOF
    cmpq  $0, saf_if_depth(%rip)
    jne   81f
    cmpq  $0, saf_macro_depth(%rip)
    je    82f
81:
    movq  %rbp, saf_lineno(%rip)
    leaq  msg_s012(%rip), %rdi
    call  asff_saf_err
82:
    addq  $24, %rsp
    popq  %r15
    popq  %r14
    popq  %r13
    popq  %r12
    popq  %rbx
    popq  %rbp
    ret
