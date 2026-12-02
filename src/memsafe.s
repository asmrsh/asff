# src/memsafe.s — Rust-grade static memory safety verifier for x86_64 GAS assembly
# Rules:
#   M001  Dangling stack pointer returned in %rax (use-after-return)
#   M002  Stack buffer out-of-bounds write, return-address clobber, or red-zone access
#   M003  Write to immutable .rodata/.text memory (direct, indirect, rep, or syscall)
#   M004  Null pointer dereference (explicit memory op, rep string op, or syscall)
#   M005  Use-after-free or double-free (munmap pointer dereferenced, passed, or freed twice)
#   M006  Unchecked syscall / mmap return pointer dereference (may be -errno / MAP_FAILED)
#   M007  Read from uninitialized stack slot (allocated via subq $N, %rsp)
#   M008  Direction flag (`std`) left set across `call` or `ret` (reverse memory corruption)
#   M009  Static buffer out-of-bounds access (.bss/.data/.rodata, bounded ptr, rep, syscall)
#   M010  Stack pointer escapes into global memory (lifetime violation / dangling after return)
#   M011  32-bit operation truncates 64-bit pointer (chops upper 32 address bits)
#   M012  Runtime W^X violation (`mmap`/`mprotect` with `PROT_WRITE | PROT_EXEC`)

.include "std/mem.inc"
.include "std/io.inc"

.section .rodata
msg_m001: .asciz ": \033[31mM001\033[0m dangling stack pointer returned in `%rax` (use-after-return)\n"
msg_m002_rz: .asciz ": \033[31mM002\033[0m stack red-zone access below `%rsp` (corrupted by calls/signals)\n"
msg_m002_oob: .asciz ": \033[31mM002\033[0m stack out-of-bounds write past allocated frame (overwrites saved regs / return address)\n"
msg_m003: .asciz ": \033[31mM003\033[0m write to immutable `.rodata`/`.text` memory (guaranteed SIGSEGV)\n"
msg_m004: .asciz ": \033[31mM004\033[0m null pointer dereference (register is known zero/NULL)\n"
msg_m005_uaf: .asciz ": \033[31mM005\033[0m use-after-free: dereferencing pointer freed by `munmap`\n"
msg_m005_df: .asciz ": \033[31mM005\033[0m double-free: `munmap` called on already-freed pointer\n"
msg_m006: .asciz ": \033[31mM006\033[0m unchecked syscall return pointer dereference (must check for `-errno` / `MAP_FAILED`)\n"
msg_m007: .asciz ": \033[31mM007\033[0m read from uninitialized stack slot (write or initialize before reading)\n"
msg_m008: .asciz ": \033[31mM008\033[0m direction flag (`std`) not cleared with `cld` before `call`/`ret`\n"
msg_m009_sym: .asciz ": \033[31mM009\033[0m static buffer out-of-bounds access on global symbol\n"
msg_m009_ptr: .asciz ": \033[31mM009\033[0m static buffer out-of-bounds access via bounded pointer\n"
msg_m009_rep: .asciz ": \033[31mM009\033[0m static buffer overflow in string instruction (`rep` count exceeds buffer size)\n"
msg_m009_sys: .asciz ": \033[31mM009\033[0m static syscall buffer overflow (`%rdx` length exceeds `%rsi` buffer capacity)\n"
msg_m010: .asciz ": \033[31mM010\033[0m stack pointer escapes into global memory (dangling pointer after return)\n"
msg_m011: .asciz ": \033[31mM011\033[0m 32-bit operation truncates 64-bit pointer (chops upper 32 address bits)\n"
msg_m012: .asciz ": \033[31mM012\033[0m runtime W^X violation: `mmap`/`mprotect` with `PROT_WRITE | PROT_EXEC`\n"

ms_std:     .asciz "std"
ms_cld:     .asciz "cld"
ms_lea:     .asciz "lea"
ms_cmp:     .asciz "cmp"
ms_test:    .asciz "test"
ms_mov:     .asciz "mov"
ms_movl:    .asciz "movl"
ms_movzb:   .asciz "movzb"
ms_movsb:   .asciz "movsb"
ms_movzw:   .asciz "movzw"
ms_movsw:   .asciz "movsw"
ms_movsl:   .asciz "movsl"
ms_cmov:    .asciz "cmov"
ms_set:     .asciz "set"
ms_add:     .asciz "add"
ms_addl:    .asciz "addl"
ms_sub:     .asciz "sub"
ms_subl:    .asciz "subl"
ms_xor:     .asciz "xor"
ms_or:      .asciz "or"
ms_and:     .asciz "and"
ms_xchg:    .asciz "xchg"
ms_inc:     .asciz "inc"
ms_dec:     .asciz "dec"
ms_neg:     .asciz "neg"
ms_not:     .asciz "not"
ms_div:     .asciz "div"
ms_idiv:    .asciz "idiv"
ms_mul:     .asciz "mul"
ms_rep:     .asciz "rep"
ms_stos:    .asciz "stos"
ms_movs:    .asciz "movs"
ms_lods:    .asciz "lods"
ms_scas:    .asciz "scas"
ms_cmps:    .asciz "cmps"
ms_push:    .asciz "push"
ms_pop:     .asciz "pop"
ms_call:    .asciz "call"
ms_ret:     .asciz "ret"
ms_syscall: .asciz "syscall"
ms_leave:   .asciz "leave"
ms_nop:     .asciz "nop"
ms_ud2:     .asciz "ud2"
ms_cqto:    .asciz "cqto"
ms_cqo:     .asciz "cqo"
ms_cdq:     .asciz "cdq"
ms_cltd:    .asciz "cltd"
ms_munmap:  .asciz "MUNMAP"
ms_munmap_l: .asciz "munmap"
ms_mprotect: .asciz "MPROTECT"
ms_mprotect_l: .asciz "mprotect"
ms_mmap:    .asciz "MMAP"
ms_mmap_l:  .asciz "mmap"
ms_sread:   .asciz "LINUX_READ"
ms_sread2:  .asciz "SYS_READ"
ms_swrite:  .asciz "LINUX_WRITE"
ms_swrite2: .asciz "SYS_WRITE"
ms_rip:     .asciz "%rip"

# Pass 1 section & data directives
md_rodata:  .asciz ".rodata"
md_text:    .asciz ".text"
md_data:    .asciz ".data"
md_bss:     .asciz ".bss"
md_section: .asciz ".section"
md_space:   .asciz ".space"
md_skip:    .asciz ".skip"
md_zero:    .asciz ".zero"
md_quad:    .asciz ".quad"
md_long:    .asciz ".long"
md_int:     .asciz ".int"
md_word:    .asciz ".word"
md_short:   .asciz ".short"
md_value:   .asciz ".value"
md_byte:    .asciz ".byte"
md_asciz:   .asciz ".asciz"
md_string:  .asciz ".string"
md_ascii:   .asciz ".ascii"
md_balign:  .asciz ".balign"
md_align:   .asciz ".align"
md_p2align: .asciz ".p2align"
md_globl:   .asciz ".globl"
md_global:  .asciz ".global"
md_equ:     .asciz ".equ"
md_set:     .asciz ".set"

# Compact register name table for asff_mem_reg_id: pairs of (name_str, id)
mr_rax: .asciz "%rax"
mr_eax: .asciz "%eax"
mr_ax:  .asciz "%ax"
mr_al:  .asciz "%al"
mr_ah:  .asciz "%ah"
mr_rbx: .asciz "%rbx"
mr_ebx: .asciz "%ebx"
mr_bx:  .asciz "%bx"
mr_bl:  .asciz "%bl"
mr_bh:  .asciz "%bh"
mr_rcx: .asciz "%rcx"
mr_ecx: .asciz "%ecx"
mr_cx:  .asciz "%cx"
mr_cl:  .asciz "%cl"
mr_ch:  .asciz "%ch"
mr_rdx: .asciz "%rdx"
mr_edx: .asciz "%edx"
mr_dx:  .asciz "%dx"
mr_dl:  .asciz "%dl"
mr_dh:  .asciz "%dh"
mr_rsi: .asciz "%rsi"
mr_esi: .asciz "%esi"
mr_si:  .asciz "%si"
mr_sil: .asciz "%sil"
mr_rdi: .asciz "%rdi"
mr_edi: .asciz "%edi"
mr_di:  .asciz "%di"
mr_dil: .asciz "%dil"
mr_rbp: .asciz "%rbp"
mr_ebp: .asciz "%ebp"
mr_bp:  .asciz "%bp"
mr_bpl: .asciz "%bpl"
mr_rsp: .asciz "%rsp"
mr_esp: .asciz "%esp"
mr_sp:  .asciz "%sp"
mr_spl: .asciz "%spl"

.section .rodata
.balign 8
mr_table:
    .quad mr_rax, 0, mr_eax, 0, mr_ax, 0, mr_al, 0, mr_ah, 0
    .quad mr_rbx, 1, mr_ebx, 1, mr_bx, 1, mr_bl, 1, mr_bh, 1
    .quad mr_rcx, 2, mr_ecx, 2, mr_cx, 2, mr_cl, 2, mr_ch, 2
    .quad mr_rdx, 3, mr_edx, 3, mr_dx, 3, mr_dl, 3, mr_dh, 3
    .quad mr_rsi, 4, mr_esi, 4, mr_si, 4, mr_sil, 4
    .quad mr_rdi, 5, mr_edi, 5, mr_di, 5, mr_dil, 5
    .quad mr_rbp, 6, mr_ebp, 6, mr_bp, 6, mr_bpl, 6
    .quad mr_rsp, 7, mr_esp, 7, mr_sp, 7, mr_spl, 7
    .quad 0, 0

.section .bss
# Unified Pass 1 symbol table (up to 512 symbols across .rodata/.text/.data/.bss)
mem_sym_names:      .space 24576    # 512 * 48 bytes
mem_sym_ro:         .space 4096     # 512 * 8 bytes (1 = .rodata or .text)
mem_sym_size:       .space 4096     # 512 * 8 bytes (0 = alias/empty, >0 = byte size, -1 = unknown)
mem_sym_cnt:        .space 8
mem_p1_sec:         .space 8        # 0=.text, 1=.rodata, 2=.data, 3=.bss, 4=other
mem_p1_cur:         .space 8        # active symbol index for data size accumulation (-1 = none)

# Parsed memory operand state
mem_op_valid:       .space 8
mem_op_has_disp:    .space 8
mem_op_disp:        .space 8
mem_op_base:        .space 8        # 0..15 or -1
mem_op_idx:         .space 8        # 0..15 or -1
mem_op_is_rip:      .space 8
mem_op_sym:         .space 64
mem_op_tmp:         .space 32

# Per-function memory safety state
mem_stack_ptr_mask: .space 8        # M001/M010: regs pointing into stack frame
mem_ro_ptr_mask:    .space 8        # M003: regs pointing into .rodata/.text
mem_null_mask:      .space 8        # M004: regs known to be 0 / NULL
mem_freed_mask:     .space 8        # M005: regs pointing to munmap-ed memory
mem_unchecked_mask: .space 8        # M006: regs holding unchecked syscall return
mem_ptr_mask:       .space 8        # M011: regs holding known 64-bit pointers
mem_slot_init:      .space 8        # M007: bit k = 8*k(%rsp) initialized
mem_df_set:         .space 8        # M008: direction flag (std) currently set
mem_reg_imm:        .space 128      # 16 * 8 bytes: known constant immediate per reg (-1 = unknown)
mem_reg_cap:        .space 128      # 16 * 8 bytes: known remaining buffer bytes per reg (-1 = unknown)
mem_rdi_alias:      .space 8        # Last reg copied into %rdi (-1 = none)
mem_dyn_rsp:        .space 8        # 1 if %rsp was dynamically adjusted (VLA/alloca)

# Snapshot state for multi-exit functions
mem_snap_slot_init: .space 8
mem_snap_stack_ptr: .space 8
mem_snap_ro_ptr:    .space 8
mem_snap_freed:     .space 8
mem_snap_ptr:       .space 8
mem_snap_df:        .space 8
mem_snap_cap:       .space 128

.text

# Caller-saved register mask: rax(0), rcx(2), rdx(3), rsi(4), rdi(5), r8(8), r9(9), r10(10), r11(11)
# = 0b0000_1111_0011_1101 = 0x0F3D
.equ MEM_CALLER_SAVED_MASK, 0x0F3D

# ============================================================================
# Helper: map register string %rdi -> eax = 0..15, or -1 if not a GP register
# ============================================================================
asff_mem_reg_id:
    pushq %rbx
    pushq %r12
    movq  %rdi, %r12
    cmpb  $'%', (%r12)
    jne   .Lmri_none

    # Fast path for %r8..%r15 (with optional d/w/b suffix)
    cmpb  $'r', 1(%r12)
    jne   .Lmri_tbl
    movzbl 2(%r12), %eax
    cmpl  $'8', %eax
    je    .Lmri_r89
    cmpl  $'9', %eax
    je    .Lmri_r89
    cmpl  $'1', %eax
    jne   .Lmri_tbl
    movzbl 3(%r12), %ecx
    subl  $'0', %ecx
    cmpl  $5, %ecx
    ja    .Lmri_tbl
    movzbl 4(%r12), %edx
    testl %edx, %edx
    jz    1f
    cmpl  $'d', %edx
    je    2f
    cmpl  $'w', %edx
    je    2f
    cmpl  $'b', %edx
    jne   .Lmri_none
2:
    cmpb  $0, 5(%r12)
    jne   .Lmri_none
1:
    leal  10(%rcx), %eax
    popq  %r12
    popq  %rbx
    ret

.Lmri_r89:
    subl  $'0', %eax
    movzbl 3(%r12), %edx
    testl %edx, %edx
    jz    3f
    cmpl  $'d', %edx
    je    4f
    cmpl  $'w', %edx
    je    4f
    cmpl  $'b', %edx
    jne   .Lmri_none
4:
    cmpb  $0, 4(%r12)
    jne   .Lmri_none
3:
    popq  %r12
    popq  %rbx
    ret

.Lmri_tbl:
    leaq  mr_table(%rip), %rbx
5:
    movq  (%rbx), %rsi
    testq %rsi, %rsi
    jz    .Lmri_none
    movq  %r12, %rdi
    call  std_streq
    testl %eax, %eax
    jnz   6f
    addq  $16, %rbx
    jmp   5b
6:
    movq  8(%rbx), %rax
    popq  %r12
    popq  %rbx
    ret

.Lmri_none:
    movl  $-1, %eax
    popq  %r12
    popq  %rbx
    ret

# ============================================================================
# Helper: parse signed decimal or hex integer from [rdi..rsi) -> rax=val, edx=1/0
# ============================================================================
asff_mem_parse_s64:
    xorl  %edx, %edx
    xorq  %rax, %rax
    cmpq  %rsi, %rdi
    jge   .Lmps_fail
    xorl  %r8d, %r8d          # neg flag
    cmpb  $'-', (%rdi)
    jne   1f
    movl  $1, %r8d
    incq  %rdi
    cmpq  %rsi, %rdi
    jge   .Lmps_fail
1:
    # Check 0x prefix
    leaq  2(%rdi), %rcx
    cmpq  %rsi, %rcx
    jg    .Lmps_dec
    cmpb  $'0', (%rdi)
    jne   .Lmps_dec
    cmpb  $'x', 1(%rdi)
    je    .Lmps_hex
    cmpb  $'X', 1(%rdi)
    je    .Lmps_hex
.Lmps_dec:
    movzbl (%rdi), %ecx
    subl  $'0', %ecx
    cmpl  $9, %ecx
    ja    .Lmps_fail
2:
    cmpq  %rsi, %rdi
    jge   .Lmps_ok
    movzbl (%rdi), %ecx
    subl  $'0', %ecx
    cmpl  $9, %ecx
    ja    .Lmps_fail
    imulq $10, %rax, %rax
    addq  %rcx, %rax
    incq  %rdi
    jmp   2b
.Lmps_hex:
    addq  $2, %rdi
    cmpq  %rsi, %rdi
    jge   .Lmps_fail
3:
    cmpq  %rsi, %rdi
    jge   .Lmps_ok
    movzbl (%rdi), %ecx
    cmpl  $'0', %ecx
    jl    .Lmps_fail
    cmpl  $'9', %ecx
    jle   31f
    cmpl  $'a', %ecx
    jl    32f
    cmpl  $'f', %ecx
    jle   33f
    jmp   .Lmps_fail
32:
    cmpl  $'A', %ecx
    jl    .Lmps_fail
    cmpl  $'F', %ecx
    jg    .Lmps_fail
    subl  $('A' - 10), %ecx
    jmp   34f
31:
    subl  $'0', %ecx
    jmp   34f
33:
    subl  $('a' - 10), %ecx
34:
    shlq  $4, %rax
    addq  %rcx, %rax
    incq  %rdi
    jmp   3b
.Lmps_ok:
    testl %r8d, %r8d
    jz    4f
    negq  %rax
4:
    movl  $1, %edx
    ret
.Lmps_fail:
    xorl  %edx, %edx
    xorq  %rax, %rax
    ret

# ============================================================================
# Helper: parse AT&T memory operand %rdi into mem_op_* globals
# ============================================================================
asff_mem_parse_op:
    pushq %rbx
    pushq %r12
    pushq %r13
    movq  %rdi, %r12

    movq  $0, mem_op_valid(%rip)
    movq  $0, mem_op_has_disp(%rip)
    movq  $0, mem_op_disp(%rip)
    movq  $-1, mem_op_base(%rip)
    movq  $-1, mem_op_idx(%rip)
    movq  $0, mem_op_is_rip(%rip)
    movb  $0, mem_op_sym(%rip)

    # Skip leading '*' for indirect jmp/call operands
    cmpb  $'*', (%r12)
    jne   1f
    incq  %r12
1:
    # Reject immediate operands ($...)
    cmpb  $'$', (%r12)
    je    .Lmpo_done

    # Find '(' in operand
    movq  %r12, %rbx
2:
    movzbl (%rbx), %eax
    testl %eax, %eax
    jz    .Lmpo_done
    cmpl  $'(', %eax
    je    3f
    incq  %rbx
    jmp   2b
3:
    movq  $1, mem_op_valid(%rip)

    # Prefix before '(' is [r12 .. rbx)
    cmpq  %rbx, %r12
    jge   .Lmpo_inside

    # Check if prefix starts with identifier char (A-Z, a-z, _, .)
    movzbl (%r12), %eax
    cmpl  $'_', %eax
    je    31f
    cmpl  $'.', %eax
    je    31f
    cmpl  $'A', %eax
    jl    32f
    cmpl  $'Z', %eax
    jle   31f
    cmpl  $'a', %eax
    jl    32f
    cmpl  $'z', %eax
    jg    32f
31:
    # Copy symbol name up to '(', '+', '-', ' ', '\t'
    leaq  mem_op_sym(%rip), %rdi
    xorq  %rcx, %rcx
    movq  %r12, %rsi
311:
    cmpq  %rbx, %rsi
    jge   312f
    movzbl (%rsi), %eax
    cmpl  $'+', %eax
    je    312f
    cmpl  $'-', %eax
    je    312f
    cmpl  $' ', %eax
    je    312f
    cmpl  $'\t', %eax
    je    312f
    cmpq  $62, %rcx
    jge   312f
    movb  %al, (%rdi,%rcx,1)
    incq  %rcx
    incq  %rsi
    jmp   311b
312:
    movb  $0, (%rdi,%rcx,1)
    # Check for +off or -off between symbol name and '('
    cmpq  %rbx, %rsi
    jge   .Lmpo_inside
    cmpb  $'+', (%rsi)
    jne   313f
    incq  %rsi
    movq  %rsi, %rdi
    movq  %rbx, %rsi
    call  asff_mem_parse_s64
    testl %edx, %edx
    jz    .Lmpo_inside
    movq  $1, mem_op_has_disp(%rip)
    movq  %rax, mem_op_disp(%rip)
    jmp   .Lmpo_inside
313:
    cmpb  $'-', (%rsi)
    jne   .Lmpo_inside
    movq  %rsi, %rdi
    movq  %rbx, %rsi
    call  asff_mem_parse_s64
    testl %edx, %edx
    jz    .Lmpo_inside
    movq  $1, mem_op_has_disp(%rip)
    movq  %rax, mem_op_disp(%rip)
    jmp   .Lmpo_inside
32:
    # Try parsing signed integer displacement [r12 .. rbx)
    movq  %r12, %rdi
    movq  %rbx, %rsi
    call  asff_mem_parse_s64
    testl %edx, %edx
    jz    .Lmpo_inside
    movq  $1, mem_op_has_disp(%rip)
    movq  %rax, mem_op_disp(%rip)

.Lmpo_inside:
    # Parse inside '(' ... ')'
    leaq  1(%rbx), %r13       # after '('
    # Skip spaces
40:
    movzbl (%r13), %eax
    cmpl  $' ', %eax
    je    401f
    cmpl  $'\t', %eax
    jne   41f
401:
    incq  %r13
    jmp   40b
41:
    # Read base register token up to ',' or ')' or space
    leaq  mem_op_tmp(%rip), %rdi
    xorq  %rcx, %rcx
42:
    movzbl (%r13), %eax
    testl %eax, %eax
    jz    43f
    cmpl  $',', %eax
    je    43f
    cmpl  $')', %eax
    je    43f
    cmpl  $' ', %eax
    je    43f
    cmpl  $'\t', %eax
    je    43f
    cmpq  $30, %rcx
    jge   421f
    movb  %al, (%rdi,%rcx,1)
    incq  %rcx
421:
    incq  %r13
    jmp   42b
43:
    movb  $0, (%rdi,%rcx,1)
    testq %rcx, %rcx
    jz    45f
    # Check %rip
    leaq  mem_op_tmp(%rip), %rdi
    leaq  ms_rip(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jz    44f
    movq  $1, mem_op_is_rip(%rip)
    jmp   .Lmpo_done
44:
    leaq  mem_op_tmp(%rip), %rdi
    call  asff_mem_reg_id
    movslq %eax, %rax
    movq  %rax, mem_op_base(%rip)

45:
    # Skip to ',' or ')'
    movzbl (%r13), %eax
    testl %eax, %eax
    jz    .Lmpo_done
    cmpl  $')', %eax
    je    .Lmpo_done
    cmpl  $',', %eax
    je    46f
    incq  %r13
    jmp   45b
46:
    incq  %r13                # skip ','
47:
    movzbl (%r13), %eax
    cmpl  $' ', %eax
    je    471f
    cmpl  $'\t', %eax
    jne   48f
471:
    incq  %r13
    jmp   47b
48:
    # Read index register token up to ',' or ')' or space
    leaq  mem_op_tmp(%rip), %rdi
    xorq  %rcx, %rcx
49:
    movzbl (%r13), %eax
    testl %eax, %eax
    jz    50f
    cmpl  $',', %eax
    je    50f
    cmpl  $')', %eax
    je    50f
    cmpl  $' ', %eax
    je    50f
    cmpl  $'\t', %eax
    je    50f
    cmpq  $30, %rcx
    jge   491f
    movb  %al, (%rdi,%rcx,1)
    incq  %rcx
491:
    incq  %r13
    jmp   49b
50:
    movb  $0, (%rdi,%rcx,1)
    testq %rcx, %rcx
    jz    .Lmpo_done
    leaq  mem_op_tmp(%rip), %rdi
    call  asff_mem_reg_id
    movslq %eax, %rax
    movq  %rax, mem_op_idx(%rip)

.Lmpo_done:
    popq  %r13
    popq  %r12
    popq  %rbx
    ret

# ============================================================================
# Helper: find symbol %rdi in mem_sym_names -> eax = index (0..cnt-1) or -1
# ============================================================================
asff_mem_find_sym:
    pushq %rbx
    pushq %r12
    movq  %rdi, %r12
    cmpb  $0, (%r12)
    je    2f
    xorq  %rbx, %rbx
1:
    cmpq  mem_sym_cnt(%rip), %rbx
    jge   2f
    imulq $48, %rbx, %rax
    leaq  mem_sym_names(%rip), %rsi
    addq  %rax, %rsi
    movq  %r12, %rdi
    call  std_streq
    testl %eax, %eax
    jnz   3f
    incq  %rbx
    jmp   1b
2:
    movl  $-1, %eax
    popq  %r12
    popq  %rbx
    ret
3:
    movl  %ebx, %eax
    popq  %r12
    popq  %rbx
    ret

# ============================================================================
# Helper: determine memory access width (1/2/4/8) from asff_saf_mnem
#   edi = is_write (0=read, 1=write) -> eax = width
# ============================================================================
asff_mem_access_width:
    pushq %rbx
    movl  %edi, %ebx
    testl %ebx, %ebx
    jnz   10f
    # Read side of zero/sign-extending moves uses source width
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_movzb(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   .Lmaw_1
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_movsb(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   .Lmaw_1
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_movzw(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   .Lmaw_2
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_movsw(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   .Lmaw_2
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_movsl(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   .Lmaw_4
10:
    leaq  asff_saf_mnem(%rip), %rdi
    call  std_strlen
    testq %rax, %rax
    jz    .Lmaw_1
    leaq  asff_saf_mnem(%rip), %rcx
    movzbl -1(%rcx,%rax,1), %eax
    cmpl  $'q', %eax
    je    .Lmaw_8
    cmpl  $'l', %eax
    je    .Lmaw_4
    cmpl  $'w', %eax
    je    .Lmaw_2
.Lmaw_1:
    movl  $1, %eax
    popq  %rbx
    ret
.Lmaw_2:
    movl  $2, %eax
    popq  %rbx
    ret
.Lmaw_4:
    movl  $4, %eax
    popq  %rbx
    ret
.Lmaw_8:
    movl  $8, %eax
    popq  %rbx
    ret

# ============================================================================
# Helper: check if operand %rdi is a 32-bit GP register (%eax..%r15d) -> eax=1/0
# ============================================================================
asff_mem_is_reg32:
    cmpb  $'%', (%rdi)
    jne   2f
    # %eax/%ebx/%ecx/%edx/%esi/%edi/%ebp/%esp -> starts with "%e", len == 4
    cmpb  $'e', 1(%rdi)
    jne   1f
    cmpb  $0, 2(%rdi)
    je    2f
    cmpb  $0, 3(%rdi)
    je    2f
    cmpb  $0, 4(%rdi)
    jne   2f
    movl  $1, %eax
    ret
1:
    # %r8d/%r9d (len 4, ends with 'd') or %r10d..%r15d (len 5, ends with 'd')
    cmpb  $'r', 1(%rdi)
    jne   2f
    cmpb  $'8', 2(%rdi)
    je    11f
    cmpb  $'9', 2(%rdi)
    je    11f
    cmpb  $'1', 2(%rdi)
    jne   2f
    cmpb  $'d', 4(%rdi)
    jne   2f
    cmpb  $0, 5(%rdi)
    jne   2f
    movl  $1, %eax
    ret
11:
    cmpb  $'d', 3(%rdi)
    jne   2f
    cmpb  $0, 4(%rdi)
    jne   2f
    movl  $1, %eax
    ret
2:
    xorl  %eax, %eax
    ret

# ============================================================================
# Helper: clear all 16 entries of mem_reg_imm and mem_reg_cap to -1
# ============================================================================
asff_mem_reset_imm_cap:
    xorq  %rcx, %rcx
    leaq  mem_reg_imm(%rip), %rdi
    leaq  mem_reg_cap(%rip), %rsi
1:
    cmpq  $16, %rcx
    jge   2f
    movq  $-1, (%rdi,%rcx,8)
    movq  $-1, (%rsi,%rcx,8)
    incq  %rcx
    jmp   1b
2:
    ret

# ============================================================================
# Helper: clear register bit %edi (0..15) in all taint masks, imm, and cap
# ============================================================================
asff_mem_clear_reg:
    movl  %edi, %ecx
    movq  $1, %rax
    shlq  %cl, %rax
    notq  %rax
    andq  %rax, mem_stack_ptr_mask(%rip)
    andq  %rax, mem_ro_ptr_mask(%rip)
    andq  %rax, mem_null_mask(%rip)
    andq  %rax, mem_freed_mask(%rip)
    andq  %rax, mem_unchecked_mask(%rip)
    andq  %rax, mem_ptr_mask(%rip)
    movslq %edi, %rdx
    leaq  mem_reg_imm(%rip), %rax
    movq  $-1, (%rax,%rdx,8)
    leaq  mem_reg_cap(%rip), %rax
    movq  $-1, (%rax,%rdx,8)
    cmpq  $5, %rdx
    je    2f
    cmpq  mem_rdi_alias(%rip), %rdx
    jne   3f
2:
    movq  $-1, mem_rdi_alias(%rip)
3:
    ret

# ============================================================================
# Helper: check implicit pointer dereference on register %edi (0..15)
#   edi = reg_id, esi = is_write (0/1), edx = suppress
# ============================================================================
asff_mem_check_reg_ptr:
    pushq %rbx
    pushq %r12
    pushq %r13
    movl  %edi, %ecx
    movq  $1, %rbx
    shlq  %cl, %rbx           # rbx = 1 << reg_id
    movl  %esi, %r12d         # r12d = is_write
    movl  %edx, %r13d         # r13d = suppress

    # M004: null pointer
    testq %rbx, mem_null_mask(%rip)
    jz    1f
    movq  %rbx, %rax
    notq  %rax
    andq  %rax, mem_null_mask(%rip)
    testl %r13d, %r13d
    jnz   1f
    leaq  msg_m004(%rip), %rdi
    call  asff_saf_err
1:
    # M005: use-after-free
    testq %rbx, mem_freed_mask(%rip)
    jz    2f
    movq  %rbx, %rax
    notq  %rax
    andq  %rax, mem_freed_mask(%rip)
    testl %r13d, %r13d
    jnz   2f
    leaq  msg_m005_uaf(%rip), %rdi
    call  asff_saf_err
2:
    # M006: unchecked syscall return pointer
    testq %rbx, mem_unchecked_mask(%rip)
    jz    3f
    movq  $0, mem_unchecked_mask(%rip)
    testl %r13d, %r13d
    jnz   3f
    leaq  msg_m006(%rip), %rdi
    call  asff_saf_err
3:
    # M003: write to .rodata/.text pointer
    testl %r12d, %r12d
    jz    4f
    testq %rbx, mem_ro_ptr_mask(%rip)
    jz    4f
    testl %r13d, %r13d
    jnz   4f
    leaq  msg_m003(%rip), %rdi
    call  asff_saf_err
4:
    popq  %r13
    popq  %r12
    popq  %rbx
    ret

# ============================================================================
# Helper: check memory dereference in mem_op_*
#   edi = is_write (0=read, 1=write), esi = suppress_flag
# ============================================================================
asff_mem_check_deref:
    pushq %rbx
    pushq %r12
    pushq %r13
    movl  %edi, %ebx          # is_write
    movl  %esi, %r12d         # suppress

    cmpq  $0, mem_op_valid(%rip)
    je    .Lmcd_done

    # 1) RIP-relative symbol checks: M003 (.rodata/.text write) & M009 (static symbol bounds)
    cmpq  $0, mem_op_is_rip(%rip)
    je    10f
    leaq  mem_op_sym(%rip), %rdi
    call  asff_mem_find_sym
    cmpl  $0, %eax
    jl    .Lmcd_done
    movslq %eax, %r13         # r13 = sym index

    # M003: write to .rodata or .text symbol
    testl %ebx, %ebx
    jz    5f
    leaq  mem_sym_ro(%rip), %rcx
    cmpq  $0, (%rcx,%r13,8)
    je    5f
    testl %r12d, %r12d
    jnz   .Lmcd_done
    leaq  msg_m003(%rip), %rdi
    call  asff_saf_err
    jmp   .Lmcd_done
5:
    # M009: static buffer out-of-bounds on symbol with known size > 0
    leaq  mem_sym_size(%rip), %rcx
    movq  (%rcx,%r13,8), %r13 # r13 = sym_size
    cmpq  $0, %r13
    jle   .Lmcd_done
    movl  %ebx, %edi
    call  asff_mem_access_width
    movslq %eax, %rdx         # rdx = access_width
    movq  mem_op_disp(%rip), %rax
    cmpq  $0, %rax
    jl    6f
    addq  %rdx, %rax
    cmpq  %r13, %rax
    jle   .Lmcd_done
6:
    testl %r12d, %r12d
    jnz   .Lmcd_done
    leaq  msg_m009_sym(%rip), %rdi
    call  asff_saf_err
    jmp   .Lmcd_done

10:
    # Register-base checks
    movq  mem_op_base(%rip), %rcx
    cmpq  $0, %rcx
    jl    .Lmcd_done

    # Compute bit = 1 << base
    movq  $1, %rdx
    shlq  %cl, %rdx

    # 2) M004: Null pointer dereference (when base is NULL and no index reg)
    cmpq  $-1, mem_op_idx(%rip)
    jne   20f
    testq %rdx, mem_null_mask(%rip)
    jz    20f
    movq  %rdx, %rax
    notq  %rax
    andq  %rax, mem_null_mask(%rip)
    testl %r12d, %r12d
    jnz   20f
    pushq %rcx
    pushq %rdx
    leaq  msg_m004(%rip), %rdi
    call  asff_saf_err
    popq  %rdx
    popq  %rcx

20:
    # 3) M005: Use-after-free (dereferencing munmap-ed pointer)
    testq %rdx, mem_freed_mask(%rip)
    jz    30f
    movq  %rdx, %rax
    notq  %rax
    andq  %rax, mem_freed_mask(%rip)
    testl %r12d, %r12d
    jnz   30f
    pushq %rcx
    pushq %rdx
    leaq  msg_m005_uaf(%rip), %rdi
    call  asff_saf_err
    popq  %rdx
    popq  %rcx

30:
    # 4) M006: Unchecked syscall return pointer dereference
    testq %rdx, mem_unchecked_mask(%rip)
    jz    40f
    movq  $0, mem_unchecked_mask(%rip)
    testl %r12d, %r12d
    jnz   40f
    pushq %rcx
    pushq %rdx
    leaq  msg_m006(%rip), %rdi
    call  asff_saf_err
    popq  %rdx
    popq  %rcx

40:
    # 5) M003: Indirect write through .rodata/.text-tainted pointer
    testl %ebx, %ebx
    jz    45f
    testq %rdx, mem_ro_ptr_mask(%rip)
    jz    45f
    testl %r12d, %r12d
    jnz   45f
    pushq %rcx
    pushq %rdx
    leaq  msg_m003(%rip), %rdi
    call  asff_saf_err
    popq  %rdx
    popq  %rcx

45:
    # 6) M009: Bounded pointer OOB (base != %rbp, %rsp and no index reg)
    cmpq  $6, %rcx
    je    50f
    cmpq  $7, %rcx
    je    60f
    cmpq  $-1, mem_op_idx(%rip)
    jne   .Lmcd_done
    leaq  mem_reg_cap(%rip), %rax
    movq  (%rax,%rcx,8), %r13 # r13 = remaining capacity
    cmpq  $0, %r13
    jl    .Lmcd_done
    movl  %ebx, %edi
    call  asff_mem_access_width
    movslq %eax, %rdx
    movq  mem_op_disp(%rip), %rax
    cmpq  $0, %rax
    jl    46f
    addq  %rdx, %rax
    cmpq  %r13, %rax
    jle   .Lmcd_done
46:
    testl %r12d, %r12d
    jnz   .Lmcd_done
    leaq  msg_m009_ptr(%rip), %rdi
    call  asff_saf_err
    jmp   .Lmcd_done

50:
    # 7) Frame-pointer write (-N(%rbp)) marks stack slots initialized (avoids M007 FP)
    testl %ebx, %ebx
    jz    .Lmcd_done
    cmpq  $0, mem_op_disp(%rip)
    jge   .Lmcd_done
    movq  $-1, mem_slot_init(%rip)
    jmp   .Lmcd_done

60:
    # 8) Stack-pointer (%rsp) checks: M002 (red-zone / width-aware OOB) & M007 (uninit slot read)
    cmpq  $-1, mem_op_idx(%rip)
    jne   .Lmcd_done
    cmpq  $0, asff_saf_in_func(%rip)
    je    .Lmcd_done
    cmpq  $0, asff_saf_is_start(%rip)
    jne   .Lmcd_done

    movq  mem_op_disp(%rip), %rax

    # M002a: Red-zone access (disp < 0 below %rsp)
    cmpq  $0, %rax
    jge   62f
    testl %r12d, %r12d
    jnz   .Lmcd_done
    leaq  msg_m002_rz(%rip), %rdi
    call  asff_saf_err
    jmp   .Lmcd_done

62:
    # Skip static frame bounds / slot tracking if %rsp was dynamically adjusted (alloca/VLA)
    cmpq  $0, mem_dyn_rsp(%rip)
    jne   .Lmcd_done
    # Compute frame_size = -asff_saf_sp_delta (only when sp_delta <= 0)
    movq  asff_saf_sp_delta(%rip), %r13
    cmpq  $0, %r13
    jg    .Lmcd_done
    negq  %r13                # r13 = frame_size >= 0

    testl %ebx, %ebx
    jz    65f

    # WRITE to disp(%rsp):
    # M002b: disp + width > frame_size overwrites return address or caller frame!
    movl  $1, %edi
    call  asff_mem_access_width
    movslq %eax, %rdx
    movq  mem_op_disp(%rip), %rax
    leaq  (%rax,%rdx,1), %rcx
    cmpq  %r13, %rcx
    jle   63f
    testl %r12d, %r12d
    jnz   .Lmcd_done
    leaq  msg_m002_oob(%rip), %rdi
    call  asff_saf_err
    jmp   .Lmcd_done
63:
    # Mark slot (disp / 8) initialized in mem_slot_init
    shrq  $3, %rax
    cmpq  $64, %rax
    jge   .Lmcd_done
    movq  %rax, %rcx
    movq  $1, %rdx
    shlq  %cl, %rdx
    orq   %rdx, mem_slot_init(%rip)
    jmp   .Lmcd_done

65:
    # READ from disp(%rsp):
    # M007: if 0 <= disp < frame_size and slot (disp/8) is uninitialized!
    cmpq  %r13, %rax
    jge   .Lmcd_done
    shrq  $3, %rax
    cmpq  $64, %rax
    jge   .Lmcd_done
    movq  %rax, %rcx
    movq  $1, %rdx
    shlq  %cl, %rdx
    testq %rdx, mem_slot_init(%rip)
    jnz   .Lmcd_done
    orq   %rdx, mem_slot_init(%rip)
    testl %r12d, %r12d
    jnz   .Lmcd_done
    leaq  msg_m007(%rip), %rdi
    call  asff_saf_err

.Lmcd_done:
    popq  %r13
    popq  %r12
    popq  %rbx
    ret

# ============================================================================
# Helper: count comma-separated items in %rdi -> rax >= 1 (0 if empty)
# ============================================================================
asff_mem_count_items:
    xorl  %eax, %eax
1:
    movzbl (%rdi), %ecx
    cmpl  $' ', %ecx
    je    11f
    cmpl  $'\t', %ecx
    jne   2f
11:
    incq  %rdi
    jmp   1b
2:
    testl %ecx, %ecx
    jz    .Lmci_cnt_done
    movq  $1, %rax
3:
    movzbl (%rdi), %ecx
    testl %ecx, %ecx
    jz    .Lmci_cnt_done
    cmpl  $',', %ecx
    jne   4f
    incq  %rax
4:
    incq  %rdi
    jmp   3b
.Lmci_cnt_done:
    ret

# ============================================================================
# Helper: count unescaped string bytes in %rdi (pointing at or before '"') -> rax (-1 if invalid)
# ============================================================================
asff_mem_str_bytes:
    # Find opening '"'
1:
    movzbl (%rdi), %ecx
    testl %ecx, %ecx
    jz    .Lmsb_fail
    cmpl  $'"', %ecx
    je    2f
    incq  %rdi
    jmp   1b
2:
    incq  %rdi
    xorq  %rax, %rax
3:
    movzbl (%rdi), %ecx
    testl %ecx, %ecx
    jz    .Lmsb_fail
    cmpl  $'"', %ecx
    je    .Lmsb_ok
    cmpl  $'\\', %ecx
    jne   4f
    incq  %rdi
    movzbl (%rdi), %ecx
    testl %ecx, %ecx
    jz    .Lmsb_fail
    # Octal escape \033 -> skip up to 2 extra octal digits
    cmpl  $'0', %ecx
    jl    4f
    cmpl  $'7', %ecx
    jg    4f
    movzbl 1(%rdi), %edx
    cmpl  $'0', %edx
    jl    4f
    cmpl  $'7', %edx
    jg    4f
    incq  %rdi
    movzbl 1(%rdi), %edx
    cmpl  $'0', %edx
    jl    4f
    cmpl  $'7', %edx
    jg    4f
    incq  %rdi
4:
    incq  %rax
    incq  %rdi
    jmp   3b
.Lmsb_ok:
    ret
.Lmsb_fail:
    movq  $-1, %rax
    ret

# ============================================================================
# Public lifecycle hooks called from src/safety.s
# ============================================================================

.globl asff_mem_reset_file
asff_mem_reset_file:
    movq  $0, mem_sym_cnt(%rip)
    movq  $0, mem_p1_sec(%rip)
    movq  $-1, mem_p1_cur(%rip)
    jmp   asff_mem_reset_func

# Pass 1 line analyzer: collects .rodata/.text/.data/.bss symbols & static sizes
#   rdi = cleaned NUL-terminated line
.globl asff_mem_pass1_line
asff_mem_pass1_line:
    pushq %rbx
    pushq %r12
    pushq %r13
    movq  %rdi, %r12

    # 1) Section switches
    leaq  md_rodata(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    10f
    movq  $1, mem_p1_sec(%rip)
    movq  $-1, mem_p1_cur(%rip)
    jmp   .Lmp1_done
10:
    movq  %r12, %rdi
    leaq  md_text(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    11f
    movq  $0, mem_p1_sec(%rip)
    movq  $-1, mem_p1_cur(%rip)
    jmp   .Lmp1_done
11:
    movq  %r12, %rdi
    leaq  md_data(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    12f
    movq  $2, mem_p1_sec(%rip)
    movq  $-1, mem_p1_cur(%rip)
    jmp   .Lmp1_done
12:
    movq  %r12, %rdi
    leaq  md_bss(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    13f
    movq  $3, mem_p1_sec(%rip)
    movq  $-1, mem_p1_cur(%rip)
    jmp   .Lmp1_done
13:
    movq  %r12, %rdi
    leaq  md_section(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    20f
    movq  $-1, mem_p1_cur(%rip)
    movq  %r12, %rdi
    leaq  md_rodata(%rip), %rsi
    call  asff_contains
    testl %eax, %eax
    jz    131f
    movq  $1, mem_p1_sec(%rip)
    jmp   .Lmp1_done
131:
    movq  %r12, %rdi
    leaq  md_bss(%rip), %rsi
    call  asff_contains
    testl %eax, %eax
    jz    132f
    movq  $3, mem_p1_sec(%rip)
    jmp   .Lmp1_done
132:
    movq  %r12, %rdi
    leaq  md_data(%rip), %rsi
    call  asff_contains
    testl %eax, %eax
    jz    133f
    movq  $2, mem_p1_sec(%rip)
    jmp   .Lmp1_done
133:
    movq  %r12, %rdi
    leaq  md_text(%rip), %rsi
    call  asff_contains
    testl %eax, %eax
    jz    134f
    movq  $0, mem_p1_sec(%rip)
    jmp   .Lmp1_done
134:
    movq  $4, mem_p1_sec(%rip)
    jmp   .Lmp1_done

20:
    # 2) Check for label at start of line (`sym:` with no space before `:`)
    xorq  %rdx, %rdx
21:
    movzbl (%r12,%rdx,1), %eax
    testl %eax, %eax
    jz    30f
    cmpl  $':', %eax
    je    22f
    cmpl  $' ', %eax
    je    30f
    cmpl  $'\t', %eax
    je    30f
    incq  %rdx
    jmp   21b
22:
    testq %rdx, %rdx
    jz    30f
    # Skip local labels (starting with '.' or digit '0'..'9')
    movzbl (%r12), %eax
    cmpl  $'.', %eax
    je    229f
    subl  $'0', %eax
    cmpl  $9, %eax
    jbe   229f
    # Register symbol if table not full
    movq  mem_sym_cnt(%rip), %rbx
    cmpq  $512, %rbx
    jge   228f
    imulq $48, %rbx, %rax
    leaq  mem_sym_names(%rip), %rdi
    addq  %rax, %rdi
    movq  %rdx, %rcx
    cmpq  $46, %rcx
    jle   221f
    movq  $46, %rcx
221:
    xorq  %r8, %r8
222:
    cmpq  %rcx, %r8
    jge   223f
    movb  (%r12,%r8,1), %al
    movb  %al, (%rdi,%r8,1)
    incq  %r8
    jmp   222b
223:
    movb  $0, (%rdi,%rcx,1)
    # is_ro = 1 if sec == 0 (.text) or sec == 1 (.rodata)
    xorq  %rax, %rax
    movq  mem_p1_sec(%rip), %r8
    cmpq  $0, %r8
    je    224f
    cmpq  $1, %r8
    jne   225f
224:
    movq  $1, %rax
225:
    leaq  mem_sym_ro(%rip), %rdi
    movq  %rax, (%rdi,%rbx,8)
    # initial size = 0 for .rodata/.data/.bss, -1 for .text/other
    movq  $-1, %rax
    cmpq  $1, %r8
    jl    226f
    cmpq  $3, %r8
    jg    226f
    xorq  %rax, %rax
226:
    leaq  mem_sym_size(%rip), %rdi
    movq  %rax, (%rdi,%rbx,8)
    incq  mem_sym_cnt(%rip)
    testq %rax, %rax
    jl    228f
    movq  %rbx, mem_p1_cur(%rip)
    jmp   23f
228:
    movq  $-1, mem_p1_cur(%rip)
    jmp   23f
229:
    movq  $-1, mem_p1_cur(%rip)
    jmp   .Lmp1_done

23:
    # Advance r12 past ':' and whitespace to parse inline directive (e.g. `buf: .space 64`)
    leaq  1(%r12,%rdx,1), %r12
24:
    movzbl (%r12), %eax
    cmpl  $' ', %eax
    je    241f
    cmpl  $'\t', %eax
    jne   30f
241:
    incq  %r12
    jmp   24b

30:
    # 3) Data directive size accumulation for mem_p1_cur
    cmpb  $'.', (%r12)
    jne   .Lmp1_done
    movq  mem_p1_cur(%rip), %rbx
    cmpq  $0, %rbx
    jl    .Lmp1_done
    leaq  mem_sym_size(%rip), %rcx
    cmpq  $0, (%rcx,%rbx,8)
    jl    .Lmp1_done

    # Alignment / meta directives terminate current symbol size tracking
    movq  %r12, %rdi
    leaq  md_balign(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   309f
    movq  %r12, %rdi
    leaq  md_align(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   309f
    movq  %r12, %rdi
    leaq  md_p2align(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   309f
    movq  %r12, %rdi
    leaq  md_globl(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   309f
    movq  %r12, %rdi
    leaq  md_global(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   309f
    movq  %r12, %rdi
    leaq  md_equ(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   309f
    movq  %r12, %rdi
    leaq  md_set(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    31f
309:
    movq  $-1, mem_p1_cur(%rip)
    jmp   .Lmp1_done

31:
    # Find end of directive token -> r13 points to argument
    movq  %r12, %r13
311:
    movzbl (%r13), %eax
    testl %eax, %eax
    jz    .Lmp1_done
    cmpl  $' ', %eax
    je    312f
    cmpl  $'\t', %eax
    je    312f
    incq  %r13
    jmp   311b
312:
    movzbl (%r13), %eax
    cmpl  $' ', %eax
    je    313f
    cmpl  $'\t', %eax
    jne   32f
313:
    incq  %r13
    jmp   312b

32:
    # .space / .skip / .zero N[,fill]
    movq  %r12, %rdi
    leaq  md_space(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   321f
    movq  %r12, %rdi
    leaq  md_skip(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   321f
    movq  %r12, %rdi
    leaq  md_zero(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    33f
321:
    # Find end of first arg (up to ',' or NUL), then trim trailing whitespace
    movq  %r13, %rsi
322:
    movzbl (%rsi), %eax
    testl %eax, %eax
    jz    3225f
    cmpl  $',', %eax
    je    3225f
    incq  %rsi
    jmp   322b
3225:
    cmpq  %r13, %rsi
    jle   323f
    movzbl -1(%rsi), %eax
    cmpl  $' ', %eax
    je    3226f
    cmpl  $'\t', %eax
    jne   323f
3226:
    decq  %rsi
    jmp   3225b
323:
    movq  %r13, %rdi
    call  asff_mem_parse_s64
    testl %edx, %edx
    jz    399f
    cmpq  $0, %rax
    jl    399f
    leaq  mem_sym_size(%rip), %rcx
    addq  %rax, (%rcx,%rbx,8)
    jmp   .Lmp1_done

33:
    # .quad -> 8 * count
    movq  %r12, %rdi
    leaq  md_quad(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    34f
    movq  %r13, %rdi
    call  asff_mem_count_items
    shlq  $3, %rax
    leaq  mem_sym_size(%rip), %rcx
    addq  %rax, (%rcx,%rbx,8)
    jmp   .Lmp1_done

34:
    # .long / .int -> 4 * count
    movq  %r12, %rdi
    leaq  md_long(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   341f
    movq  %r12, %rdi
    leaq  md_int(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    35f
341:
    movq  %r13, %rdi
    call  asff_mem_count_items
    shlq  $2, %rax
    leaq  mem_sym_size(%rip), %rcx
    addq  %rax, (%rcx,%rbx,8)
    jmp   .Lmp1_done

35:
    # .word / .short / .value -> 2 * count
    movq  %r12, %rdi
    leaq  md_word(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   351f
    movq  %r12, %rdi
    leaq  md_short(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   351f
    movq  %r12, %rdi
    leaq  md_value(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    36f
351:
    movq  %r13, %rdi
    call  asff_mem_count_items
    shlq  $1, %rax
    leaq  mem_sym_size(%rip), %rcx
    addq  %rax, (%rcx,%rbx,8)
    jmp   .Lmp1_done

36:
    # .byte -> 1 * count
    movq  %r12, %rdi
    leaq  md_byte(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    37f
    movq  %r13, %rdi
    call  asff_mem_count_items
    leaq  mem_sym_size(%rip), %rcx
    addq  %rax, (%rcx,%rbx,8)
    jmp   .Lmp1_done

37:
    # .asciz / .string -> len + 1
    movq  %r12, %rdi
    leaq  md_asciz(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   371f
    movq  %r12, %rdi
    leaq  md_string(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    38f
371:
    movq  %r13, %rdi
    call  asff_mem_str_bytes
    cmpq  $0, %rax
    jl    399f
    incq  %rax
    leaq  mem_sym_size(%rip), %rcx
    addq  %rax, (%rcx,%rbx,8)
    jmp   .Lmp1_done

38:
    # .ascii -> len
    movq  %r12, %rdi
    leaq  md_ascii(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    .Lmp1_done
    movq  %r13, %rdi
    call  asff_mem_str_bytes
    cmpq  $0, %rax
    jl    399f
    leaq  mem_sym_size(%rip), %rcx
    addq  %rax, (%rcx,%rbx,8)
    jmp   .Lmp1_done

399:
    # Unknown size expression -> mark unbounded (-1) to prevent false positives
    leaq  mem_sym_size(%rip), %rcx
    movq  $-1, (%rcx,%rbx,8)

.Lmp1_done:
    popq  %r13
    popq  %r12
    popq  %rbx
    ret

.globl asff_mem_reset_func
asff_mem_reset_func:
    movq  $0, mem_stack_ptr_mask(%rip)
    movq  $0, mem_ro_ptr_mask(%rip)
    movq  $0, mem_null_mask(%rip)
    movq  $0, mem_freed_mask(%rip)
    movq  $0, mem_unchecked_mask(%rip)
    movq  $0, mem_ptr_mask(%rip)
    movq  $-1, mem_slot_init(%rip)
    movq  $0, mem_df_set(%rip)
    movq  $-1, mem_rdi_alias(%rip)
    movq  $0, mem_dyn_rsp(%rip)
    jmp   asff_mem_reset_imm_cap

.globl asff_mem_on_label
asff_mem_on_label:
    # Conservative join point: clear null, unchecked, imm, cap, rdi_alias
    movq  $0, mem_null_mask(%rip)
    movq  $0, mem_unchecked_mask(%rip)
    movq  $-1, mem_rdi_alias(%rip)
    jmp   asff_mem_reset_imm_cap

.globl asff_mem_snapshot
asff_mem_snapshot:
    movq  mem_slot_init(%rip), %rax
    movq  %rax, mem_snap_slot_init(%rip)
    movq  mem_stack_ptr_mask(%rip), %rax
    movq  %rax, mem_snap_stack_ptr(%rip)
    movq  mem_ro_ptr_mask(%rip), %rax
    movq  %rax, mem_snap_ro_ptr(%rip)
    movq  mem_freed_mask(%rip), %rax
    movq  %rax, mem_snap_freed(%rip)
    movq  mem_ptr_mask(%rip), %rax
    movq  %rax, mem_snap_ptr(%rip)
    movq  mem_df_set(%rip), %rax
    movq  %rax, mem_snap_df(%rip)
    leaq  mem_snap_cap(%rip), %rdi
    leaq  mem_reg_cap(%rip), %rsi
    movq  $128, %rdx
    jmp   std_memcpy

.globl asff_mem_restore
asff_mem_restore:
    movq  mem_snap_slot_init(%rip), %rax
    orq   %rax, mem_slot_init(%rip)
    movq  mem_snap_stack_ptr(%rip), %rax
    movq  %rax, mem_stack_ptr_mask(%rip)
    movq  mem_snap_ro_ptr(%rip), %rax
    movq  %rax, mem_ro_ptr_mask(%rip)
    movq  mem_snap_freed(%rip), %rax
    movq  %rax, mem_freed_mask(%rip)
    movq  mem_snap_ptr(%rip), %rax
    movq  %rax, mem_ptr_mask(%rip)
    movq  mem_snap_df(%rip), %rax
    movq  %rax, mem_df_set(%rip)
    leaq  mem_reg_cap(%rip), %rdi
    leaq  mem_snap_cap(%rip), %rsi
    movq  $128, %rdx
    jmp   std_memcpy

.globl asff_mem_on_push
asff_mem_on_push:
    shlq  $1, mem_slot_init(%rip)
    orq   $1, mem_slot_init(%rip)
    ret

.globl asff_mem_on_pop
asff_mem_on_pop:
    movq  mem_slot_init(%rip), %rax
    shrq  $1, %rax
    movq  $1, %rdx
    shlq  $63, %rdx
    orq   %rdx, %rax
    movq  %rax, mem_slot_init(%rip)
    leaq  asff_saf_op1(%rip), %rdi
    call  asff_mem_reg_id
    cmpl  $0, %eax
    jl    1f
    movl  %eax, %edi
    call  asff_mem_clear_reg
1:
    ret

# rdi = bytes subtracted from %rsp
.globl asff_mem_on_sub_rsp
asff_mem_on_sub_rsp:
    shrq  $3, %rdi
    cmpq  $64, %rdi
    jl    1f
    movq  $0, mem_slot_init(%rip)
    ret
1:
    movq  %rdi, %rcx
    shlq  %cl, mem_slot_init(%rip)
    ret

# rdi = bytes added to %rsp
.globl asff_mem_on_add_rsp
asff_mem_on_add_rsp:
    shrq  $3, %rdi
    cmpq  $64, %rdi
    jl    1f
    movq  $-1, mem_slot_init(%rip)
    ret
1:
    testq %rdi, %rdi
    jz    2f
    movq  %rdi, %rcx
    movq  mem_slot_init(%rip), %rax
    shrq  %cl, %rax
    # Fill top rdi bits with 1s
    movq  $-1, %rdx
    movl  $64, %ecx
    subl  %edi, %ecx
    shlq  %cl, %rdx
    orq   %rdx, %rax
    movq  %rax, mem_slot_init(%rip)
2:
    ret

.globl asff_mem_on_leave
asff_mem_on_leave:
    movq  $-1, mem_slot_init(%rip)
    movq  $0, mem_dyn_rsp(%rip)
    movl  $6, %edi
    jmp   asff_mem_clear_reg

# edi = suppress_flag
.globl asff_mem_on_call
asff_mem_on_call:
    pushq %r12
    movl  %edi, %r12d
    # M008: direction flag left set across call
    cmpq  $0, mem_df_set(%rip)
    je    1f
    movq  $0, mem_df_set(%rip)
    testl %r12d, %r12d
    jnz   1f
    leaq  msg_m008(%rip), %rdi
    call  asff_saf_err
1:
    # Clear caller-saved registers in all taint masks
    movq  $~MEM_CALLER_SAVED_MASK, %rax
    andq  %rax, mem_stack_ptr_mask(%rip)
    andq  %rax, mem_ro_ptr_mask(%rip)
    andq  %rax, mem_null_mask(%rip)
    andq  %rax, mem_freed_mask(%rip)
    andq  %rax, mem_unchecked_mask(%rip)
    andq  %rax, mem_ptr_mask(%rip)
    # Clear mem_reg_imm and mem_reg_cap for caller-saved regs
    xorq  %rcx, %rcx
    leaq  mem_reg_imm(%rip), %rdi
    leaq  mem_reg_cap(%rip), %rsi
2:
    cmpq  $16, %rcx
    jge   3f
    movq  $1, %rdx
    shlq  %cl, %rdx
    testq $MEM_CALLER_SAVED_MASK, %rdx
    jz    21f
    movq  $-1, (%rdi,%rcx,8)
    movq  $-1, (%rsi,%rcx,8)
21:
    incq  %rcx
    jmp   2b
3:
    movq  $-1, mem_rdi_alias(%rip)
    popq  %r12
    ret

# edi = suppress_flag
.globl asff_mem_on_ret
asff_mem_on_ret:
    pushq %r12
    movl  %edi, %r12d
    testl %r12d, %r12d
    jnz   .Lmor_done
    # M001: dangling stack pointer returned in %rax (bit 0)
    testq $1, mem_stack_ptr_mask(%rip)
    jz    1f
    leaq  msg_m001(%rip), %rdi
    call  asff_saf_err
1:
    # M008: direction flag left set across ret
    cmpq  $0, mem_df_set(%rip)
    je    .Lmor_done
    leaq  msg_m008(%rip), %rdi
    call  asff_saf_err
.Lmor_done:
    popq  %r12
    ret

# edi = suppress_flag
.globl asff_mem_on_syscall
asff_mem_on_syscall:
    pushq %rbx
    pushq %r12
    movl  %edi, %r12d
    movq  mem_reg_imm(%rip), %rbx   # rbx = sysno (%rax imm, or -1)

    # M005: SYS_MUNMAP (11)
    cmpq  $11, %rbx
    jne   20f
    testq $32, mem_freed_mask(%rip)
    jz    10f
    testl %r12d, %r12d
    jnz   10f
    leaq  msg_m005_df(%rip), %rdi
    call  asff_saf_err
10:
    orq   $32, mem_freed_mask(%rip)
    movq  mem_rdi_alias(%rip), %rcx
    cmpq  $0, %rcx
    jl    50f
    cmpq  $15, %rcx
    jg    50f
    movq  $1, %rax
    shlq  %cl, %rax
    orq   %rax, mem_freed_mask(%rip)
    jmp   50f

20:
    # M012: Runtime W^X check on SYS_MMAP (9) or SYS_MPROTECT (10)
    cmpq  $9, %rbx
    je    21f
    cmpq  $10, %rbx
    jne   30f
21:
    movq  mem_reg_imm+24(%rip), %rax   # %rdx (prot)
    cmpq  $0, %rax
    jl    50f
    andq  $6, %rax
    cmpq  $6, %rax                     # PROT_WRITE(2) | PROT_EXEC(4)
    jne   50f
    testl %r12d, %r12d
    jnz   50f
    leaq  msg_m012(%rip), %rdi
    call  asff_saf_err
    jmp   50f

30:
    # SYS_READ (0) / SYS_GETDENTS64 (217): kernel writes %rdx bytes into (%rsi)
    cmpq  $0, %rbx
    je    31f
    cmpq  $217, %rbx
    jne   40f
31:
    movl  $4, %edi                     # %rsi
    movl  $1, %esi                     # is_write = 1
    movl  %r12d, %edx
    call  asff_mem_check_reg_ptr
    testq $16, mem_stack_ptr_mask(%rip)
    jz    32f
    movq  $-1, mem_slot_init(%rip)
32:
    # M009: check %rdx <= mem_reg_cap[%rsi]
    movq  mem_reg_imm+24(%rip), %rax   # %rdx len
    movq  mem_reg_cap+32(%rip), %rcx   # %rsi cap
    cmpq  $0, %rax
    jl    50f
    cmpq  $0, %rcx
    jl    50f
    cmpq  %rcx, %rax
    jle   50f
    testl %r12d, %r12d
    jnz   50f
    leaq  msg_m009_sys(%rip), %rdi
    call  asff_saf_err
    jmp   50f

40:
    # SYS_WRITE (1): kernel reads %rdx bytes from (%rsi)
    cmpq  $1, %rbx
    jne   50f
    movl  $4, %edi                     # %rsi
    xorl  %esi, %esi                   # is_write = 0
    movl  %r12d, %edx
    call  asff_mem_check_reg_ptr
    movq  mem_reg_imm+24(%rip), %rax   # %rdx len
    movq  mem_reg_cap+32(%rip), %rcx   # %rsi cap
    cmpq  $0, %rax
    jl    50f
    cmpq  $0, %rcx
    jl    50f
    cmpq  %rcx, %rax
    jle   50f
    testl %r12d, %r12d
    jnz   50f
    leaq  msg_m009_sys(%rip), %rdi
    call  asff_saf_err

50:
    # Syscall clobbers %rax(0), %rcx(2), %r11(11)
    movq  $~(1 | 4 | 2048), %rax
    andq  %rax, mem_stack_ptr_mask(%rip)
    andq  %rax, mem_ro_ptr_mask(%rip)
    andq  %rax, mem_null_mask(%rip)
    andq  %rax, mem_freed_mask(%rip)
    andq  %rax, mem_ptr_mask(%rip)
    movq  $-1, mem_reg_imm(%rip)       # %rax
    movq  $-1, mem_reg_imm+16(%rip)    # %rcx
    movq  $-1, mem_reg_imm+88(%rip)    # %r11
    movq  $-1, mem_reg_cap(%rip)
    movq  $-1, mem_reg_cap+16(%rip)
    movq  $-1, mem_reg_cap+88(%rip)
    # Mark %rax as unchecked syscall return (M006)
    movq  $1, mem_unchecked_mask(%rip)
    # If SYS_MMAP (9), %rax holds a 64-bit pointer (M011)
    cmpq  $9, %rbx
    jne   51f
    orq   $1, mem_ptr_mask(%rip)
51:
    popq  %r12
    popq  %rbx
    ret

# ============================================================================
# Main per-instruction memory safety checker: asff_mem_check_insn(edi=suppress)
# ============================================================================
.globl asff_mem_check_insn
asff_mem_check_insn:
    pushq %rbp
    pushq %rbx
    pushq %r12
    pushq %r13
    pushq %r14
    pushq %r15
    movl  %edi, %r12d         # r12d = suppress_flag

    # 1) std / cld (M008)
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_std(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jz    10f
    movq  $1, mem_df_set(%rip)
    jmp   .Lmci_done
10:
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_cld(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jz    20f
    movq  $0, mem_df_set(%rip)
    jmp   .Lmci_done

20:
    # 2) Skip instructions handled by dedicated hooks or non-memory ops
    cmpb  $'j', asff_saf_mnem(%rip)
    je    .Lmci_done
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_call(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   .Lmci_done
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_ret(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   .Lmci_done
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_syscall(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   .Lmci_done
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_pop(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   .Lmci_done
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_leave(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   .Lmci_done
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_nop(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   .Lmci_done
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_ud2(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   .Lmci_done

    # push* -> only check memory read on op1 (e.g. pushq (%rax))
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_push(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    25f
    leaq  asff_saf_op1(%rip), %rdi
    call  asff_mem_parse_op
    xorl  %edi, %edi
    movl  %r12d, %esi
    call  asff_mem_check_deref
    jmp   .Lmci_done

25:
    # cqto/cqo/cdq/cltd -> clears %rdx (3) masks
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_cqto(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   251f
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_cqo(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   251f
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_cdq(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   251f
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_cltd(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jz    30f
251:
    movl  $3, %edi
    call  asff_mem_clear_reg
    jmp   .Lmci_done

30:
    # 3) rep* string ops (rep stos*, rep movs*, rep lods*, rep scas*, rep cmps*)
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_rep(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    40f
    # Determine element size from last char of op1 (b=1, w=2, l=4, q=8)
    leaq  asff_saf_op1(%rip), %rdi
    call  std_strlen
    movq  $1, %r14            # r14 = elem_size
    testq %rax, %rax
    jz    .Lmci_done
    leaq  asff_saf_op1(%rip), %rcx
    movzbl -1(%rcx,%rax,1), %eax
    cmpl  $'q', %eax
    jne   301f
    movq  $8, %r14
    jmp   304f
301:
    cmpl  $'l', %eax
    jne   302f
    movq  $4, %r14
    jmp   304f
302:
    cmpl  $'w', %eax
    jne   304f
    movq  $2, %r14
304:
    # Check rep stos* -> writes (%rdi)
    leaq  asff_saf_op1(%rip), %rdi
    leaq  ms_stos(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    310f
    testq $32, mem_stack_ptr_mask(%rip)
    jz    305f
    movq  $-1, mem_slot_init(%rip)
305:
    movl  $5, %edi
    movl  $1, %esi
    movl  %r12d, %edx
    call  asff_mem_check_reg_ptr
    # M009: check (%rcx * elem_size) <= mem_reg_cap[%rdi]
    movq  mem_reg_imm+16(%rip), %rax   # %rcx
    movq  mem_reg_cap+40(%rip), %rcx   # %rdi cap
    cmpq  $0, %rax
    jl    309f
    cmpq  $0, %rcx
    jl    309f
    imulq %r14, %rax
    cmpq  %rcx, %rax
    jle   309f
    testl %r12d, %r12d
    jnz   309f
    leaq  msg_m009_rep(%rip), %rdi
    call  asff_saf_err
309:
    # rep stos* modifies %rdi and %rcx
    movq  $-1, mem_reg_imm+16(%rip)
    movq  $-1, mem_reg_cap+40(%rip)
    jmp   .Lmci_done

310:
    # Check rep movs* -> reads (%rsi), writes (%rdi)
    leaq  asff_saf_op1(%rip), %rdi
    leaq  ms_movs(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    320f
    testq $32, mem_stack_ptr_mask(%rip)
    jz    311f
    movq  $-1, mem_slot_init(%rip)
311:
    movl  $5, %edi            # %rdi write
    movl  $1, %esi
    movl  %r12d, %edx
    call  asff_mem_check_reg_ptr
    movl  $4, %edi            # %rsi read
    xorl  %esi, %esi
    movl  %r12d, %edx
    call  asff_mem_check_reg_ptr
    movq  mem_reg_imm+16(%rip), %rax   # %rcx
    cmpq  $0, %rax
    jl    319f
    imulq %r14, %rax                   # bytes
    movq  mem_reg_cap+40(%rip), %rcx   # %rdi cap
    cmpq  $0, %rcx
    jl    312f
    cmpq  %rcx, %rax
    jle   312f
    testl %r12d, %r12d
    jnz   319f
    leaq  msg_m009_rep(%rip), %rdi
    call  asff_saf_err
    jmp   319f
312:
    movq  mem_reg_cap+32(%rip), %rcx   # %rsi cap
    cmpq  $0, %rcx
    jl    319f
    cmpq  %rcx, %rax
    jle   319f
    testl %r12d, %r12d
    jnz   319f
    leaq  msg_m009_rep(%rip), %rdi
    call  asff_saf_err
319:
    movq  $-1, mem_reg_imm+16(%rip)
    movq  $-1, mem_reg_cap+32(%rip)
    movq  $-1, mem_reg_cap+40(%rip)
    jmp   .Lmci_done

320:
    # rep scas* -> reads (%rdi); rep lods* -> reads (%rsi); rep cmps* -> reads both
    leaq  asff_saf_op1(%rip), %rdi
    leaq  ms_scas(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    321f
    movl  $5, %edi
    xorl  %esi, %esi
    movl  %r12d, %edx
    call  asff_mem_check_reg_ptr
    movq  $-1, mem_reg_imm+16(%rip)
    movq  $-1, mem_reg_cap+40(%rip)
    jmp   .Lmci_done
321:
    leaq  asff_saf_op1(%rip), %rdi
    leaq  ms_lods(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    322f
    movl  $4, %edi
    xorl  %esi, %esi
    movl  %r12d, %edx
    call  asff_mem_check_reg_ptr
    movq  $-1, mem_reg_imm+16(%rip)
    movq  $-1, mem_reg_cap+32(%rip)
    jmp   .Lmci_done
322:
    leaq  asff_saf_op1(%rip), %rdi
    leaq  ms_cmps(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    .Lmci_done
    movl  $4, %edi
    xorl  %esi, %esi
    movl  %r12d, %edx
    call  asff_mem_check_reg_ptr
    movl  $5, %edi
    xorl  %esi, %esi
    movl  %r12d, %edx
    call  asff_mem_check_reg_ptr
    movq  $-1, mem_reg_imm+16(%rip)
    movq  $-1, mem_reg_cap+32(%rip)
    movq  $-1, mem_reg_cap+40(%rip)
    jmp   .Lmci_done

40:
    # 4) lea* — computes address, NEVER dereferences memory!
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_lea(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    50f

    leaq  asff_saf_op2(%rip), %rdi
    call  asff_mem_reg_id
    movl  %eax, %r13d         # r13d = dst_reg
    cmpl  $0, %r13d
    jl    .Lmci_done

    # Parse op1 BEFORE clearing dst_reg (in case op1 uses dst_reg as base!)
    leaq  asff_saf_op1(%rip), %rdi
    call  asff_mem_parse_op

    # Determine new stack_ptr (r14d), ro_ptr (r15d), ptr_flag (ebp), and cap (rbx)
    xorl  %r14d, %r14d
    xorl  %r15d, %r15d
    xorl  %ebp, %ebp
    movq  $-1, %rbx           # unknown capacity
    cmpq  $0, mem_op_valid(%rip)
    je    45f

    cmpq  $0, mem_op_is_rip(%rip)
    je    41f
    movl  $1, %ebp            # RIP-relative address is a 64-bit pointer
    leaq  mem_op_sym(%rip), %rdi
    call  asff_mem_find_sym
    cmpl  $0, %eax
    jl    45f
    movslq %eax, %rcx
    leaq  mem_sym_ro(%rip), %rdx
    movq  (%rdx,%rcx,8), %rax
    movl  %eax, %r15d
    leaq  mem_sym_size(%rip), %rdx
    movq  (%rdx,%rcx,8), %rax
    cmpq  $0, %rax
    jle   45f
    subq  mem_op_disp(%rip), %rax
    cmpq  $0, %rax
    jge   401f
    xorq  %rax, %rax
401:
    movq  %rax, %rbx
    jmp   45f
41:
    movq  mem_op_base(%rip), %rcx
    cmpq  $7, %rcx            # %rsp
    jne   42f
    movl  $1, %r14d
    movl  $1, %ebp
    # Compute stack buffer capacity if static frame & disp >= 0 & no index reg
    cmpq  $0, mem_dyn_rsp(%rip)
    jne   411f
    cmpq  $-1, mem_op_idx(%rip)
    jne   411f
    movq  asff_saf_sp_delta(%rip), %rax
    cmpq  $0, %rax
    jg    411f
    negq  %rax
    subq  mem_op_disp(%rip), %rax
    cmpq  $0, %rax
    jl    411f
    movq  %rax, %rbx
411:
    # Mark stack slots >= disp/8 as escaped/initialized (if disp >= 0)
    movq  mem_op_disp(%rip), %rax
    cmpq  $0, %rax
    jl    45f
    shrq  $3, %rax
    cmpq  $64, %rax
    jge   45f
    movq  %rax, %rcx
    movq  $-1, %rdx
    shlq  %cl, %rdx
    orq   %rdx, mem_slot_init(%rip)
    jmp   45f
42:
    cmpq  $6, %rcx            # %rbp
    jne   43f
    cmpq  $0, mem_op_has_disp(%rip)
    je    45f
    cmpq  $0, mem_op_disp(%rip)
    jge   45f
    movl  $1, %r14d
    movl  $1, %ebp
    jmp   45f
43:
    cmpq  $0, %rcx
    jl    45f
    movq  $1, %rdx
    shlq  %cl, %rdx
    testq %rdx, mem_stack_ptr_mask(%rip)
    jz    44f
    movl  $1, %r14d
44:
    testq %rdx, mem_ro_ptr_mask(%rip)
    jz    441f
    movl  $1, %r15d
441:
    testq %rdx, mem_ptr_mask(%rip)
    jz    45f
    movl  $1, %ebp
    # Propagate capacity for leaq disp(%base), %dst when no index reg
    cmpq  $-1, mem_op_idx(%rip)
    jne   45f
    leaq  mem_reg_cap(%rip), %rax
    movq  (%rax,%rcx,8), %rax
    cmpq  $0, %rax
    jl    45f
    subq  mem_op_disp(%rip), %rax
    cmpq  $0, %rax
    jge   442f
    xorq  %rax, %rax
442:
    movq  %rax, %rbx
45:
    movl  %r13d, %edi
    call  asff_mem_clear_reg
    movl  %r13d, %ecx
    movq  $1, %rdx
    shlq  %cl, %rdx
    testl %r14d, %r14d
    jz    46f
    orq   %rdx, mem_stack_ptr_mask(%rip)
46:
    testl %r15d, %r15d
    jz    47f
    orq   %rdx, mem_ro_ptr_mask(%rip)
47:
    testl %ebp, %ebp
    jz    48f
    orq   %rdx, mem_ptr_mask(%rip)
48:
    movslq %r13d, %rcx
    leaq  mem_reg_cap(%rip), %rax
    movq  %rbx, (%rax,%rcx,8)
    jmp   .Lmci_done

50:
    # 5) cmp* / test* — read-only, and clears unchecked_mask if testing an unchecked reg
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_cmp(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   51f
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_test(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    60f
51:
    leaq  asff_saf_op1(%rip), %rdi
    call  asff_mem_reg_id
    cmpl  $0, %eax
    jl    52f
    movl  %eax, %ecx
    movq  $1, %rdx
    shlq  %cl, %rdx
    testq %rdx, mem_unchecked_mask(%rip)
    jz    52f
    movq  $0, mem_unchecked_mask(%rip)
52:
    leaq  asff_saf_op2(%rip), %rdi
    call  asff_mem_reg_id
    cmpl  $0, %eax
    jl    53f
    movl  %eax, %ecx
    movq  $1, %rdx
    shlq  %cl, %rdx
    testq %rdx, mem_unchecked_mask(%rip)
    jz    53f
    movq  $0, mem_unchecked_mask(%rip)
53:
    # Check memory reads on op1 and op2
    leaq  asff_saf_op1(%rip), %rdi
    call  asff_mem_parse_op
    xorl  %edi, %edi
    movl  %r12d, %esi
    call  asff_mem_check_deref
    leaq  asff_saf_op2(%rip), %rdi
    call  asff_mem_parse_op
    xorl  %edi, %edi
    movl  %r12d, %esi
    call  asff_mem_check_deref
    jmp   .Lmci_done

60:
    # 6) General instructions: check if 1-operand or 2-operand
    cmpb  $0, asff_saf_op2(%rip)
    je    .Lmci_one_op

    # ---- 2-operand instruction ----
    # Determine if pure overwrite of op2 (mov* / cmov*) -> r14d = 1 if pure write
    xorl  %r14d, %r14d
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_mov(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   61f
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_cmov(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    62f
61:
    movl  $1, %r14d
62:
    # Check op1 memory read (and write if xchg*)
    leaq  asff_saf_op1(%rip), %rdi
    call  asff_mem_parse_op
    xorl  %edi, %edi
    movl  %r12d, %esi
    call  asff_mem_check_deref
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_xchg(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    63f
    movl  $1, %edi
    movl  %r12d, %esi
    call  asff_mem_check_deref
63:
    # Check op2 memory read (if read-modify-write) and write
    leaq  asff_saf_op2(%rip), %rdi
    call  asff_mem_parse_op
    cmpq  $0, mem_op_valid(%rip)
    je    64f
    testl %r14d, %r14d
    jnz   631f
    xorl  %edi, %edi
    movl  %r12d, %esi
    call  asff_mem_check_deref
631:
    # M010: Check if storing a stack pointer into global (%rip-relative) memory!
    cmpq  $0, mem_op_is_rip(%rip)
    je    632f
    cmpq  $0, asff_saf_in_func(%rip)
    je    632f
    cmpq  $0, asff_saf_is_start(%rip)
    jne   632f
    testl %r14d, %r14d
    jz    632f
    leaq  asff_saf_op1(%rip), %rdi
    call  asff_mem_reg_id
    cmpl  $0, %eax
    jl    632f
    cmpl  $7, %eax            # %rsp itself
    je    6315f
    movl  %eax, %ecx
    movq  $1, %rdx
    shlq  %cl, %rdx
    testq %rdx, mem_stack_ptr_mask(%rip)
    jz    632f
6315:
    testl %r12d, %r12d
    jnz   632f
    leaq  msg_m010(%rip), %rdi
    call  asff_saf_err
632:
    movl  $1, %edi
    movl  %r12d, %esi
    call  asff_mem_check_deref
    jmp   .Lmci_done

64:
    # op2 is NOT memory: check if op2 is a register
    leaq  asff_saf_op2(%rip), %rdi
    call  asff_mem_reg_id
    movl  %eax, %r13d         # r13d = dst_reg
    cmpl  $0, %r13d
    jl    .Lmci_done

    leaq  asff_saf_op1(%rip), %rdi
    call  asff_mem_reg_id
    movl  %eax, %ebx          # ebx = src_reg (or -1)

    # Track dynamic %rsp modifications (e.g. subq %rax, %rsp / andq $-16, %rsp)
    cmpl  $7, %r13d
    jne   640f
    # movq %rbp, %rsp restores frame pointer -> clears dyn_rsp
    cmpl  $6, %ebx
    jne   6401f
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_mov(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    6401f
    movq  $0, mem_dyn_rsp(%rip)
    jmp   640f
6401:
    # If not immediate add/sub to %rsp, mark dynamic %rsp
    cmpb  $'$', asff_saf_op1(%rip)
    jne   6402f
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_sub(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   640f
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_add(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   640f
6402:
    movq  $1, mem_dyn_rsp(%rip)
640:

    # Check or*/and* self-test (e.g. orq %rax, %rax) -> clears unchecked_mask
    cmpl  %r13d, %ebx
    jne   65f
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_or(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   641f
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_and(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    65f
641:
    movl  %r13d, %ecx
    movq  $1, %rdx
    shlq  %cl, %rdx
    testq %rdx, mem_unchecked_mask(%rip)
    jz    .Lmci_done
    movq  $0, mem_unchecked_mask(%rip)
    jmp   .Lmci_done

65:
    # Check self-zeroing: xor* %r, %r or sub* %r, %r
    cmpl  %r13d, %ebx
    jne   66f
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_xor(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   651f
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_sub(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    66f
651:
    movl  %r13d, %edi
    call  asff_mem_clear_reg
    movl  %r13d, %ecx
    movq  $1, %rdx
    shlq  %cl, %rdx
    orq   %rdx, mem_null_mask(%rip)
    movslq %r13d, %rax
    leaq  mem_reg_imm(%rip), %rdx
    movq  $0, (%rdx,%rax,8)
    jmp   .Lmci_done

66:
    # Check mov* (not cmov*)
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_mov(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    70f

    # 66a: mov $imm, %dst
    cmpb  $'$', asff_saf_op1(%rip)
    jne   665f
    movl  %r13d, %edi
    call  asff_mem_clear_reg
    leaq  asff_saf_op1(%rip), %rdi
    call  asff_parse_imm
    testl %edx, %edx
    jz    662f
    testq %rax, %rax
    jnz   661f
    # mov $0, %dst -> mark null!
    movl  %r13d, %ecx
    movq  $1, %rdx
    shlq  %cl, %rdx
    orq   %rdx, mem_null_mask(%rip)
661:
    movslq %r13d, %rcx
    leaq  mem_reg_imm(%rip), %rdx
    movq  %rax, (%rdx,%rcx,8)
    jmp   .Lmci_done
662:
    # Symbolic immediate into %rax: recognize common Linux syscall constants
    cmpl  $0, %r13d
    jne   .Lmci_done
    leaq  asff_saf_op1(%rip), %rdi
    leaq  ms_munmap(%rip), %rsi
    call  asff_contains
    testl %eax, %eax
    jnz   6631f
    leaq  asff_saf_op1(%rip), %rdi
    leaq  ms_munmap_l(%rip), %rsi
    call  asff_contains
    testl %eax, %eax
    jnz   6631f
    leaq  asff_saf_op1(%rip), %rdi
    leaq  ms_mprotect(%rip), %rsi
    call  asff_contains
    testl %eax, %eax
    jnz   6632f
    leaq  asff_saf_op1(%rip), %rdi
    leaq  ms_mprotect_l(%rip), %rsi
    call  asff_contains
    testl %eax, %eax
    jnz   6632f
    leaq  asff_saf_op1(%rip), %rdi
    leaq  ms_mmap(%rip), %rsi
    call  asff_contains
    testl %eax, %eax
    jnz   6633f
    leaq  asff_saf_op1(%rip), %rdi
    leaq  ms_mmap_l(%rip), %rsi
    call  asff_contains
    testl %eax, %eax
    jnz   6633f
    leaq  asff_saf_op1(%rip), %rdi
    leaq  ms_sread(%rip), %rsi
    call  asff_contains
    testl %eax, %eax
    jnz   6634f
    leaq  asff_saf_op1(%rip), %rdi
    leaq  ms_sread2(%rip), %rsi
    call  asff_contains
    testl %eax, %eax
    jnz   6634f
    leaq  asff_saf_op1(%rip), %rdi
    leaq  ms_swrite(%rip), %rsi
    call  asff_contains
    testl %eax, %eax
    jnz   6635f
    leaq  asff_saf_op1(%rip), %rdi
    leaq  ms_swrite2(%rip), %rsi
    call  asff_contains
    testl %eax, %eax
    jz    .Lmci_done
6635:
    movq  $1, mem_reg_imm(%rip)        # SYS_WRITE
    jmp   .Lmci_done
6634:
    movq  $0, mem_reg_imm(%rip)        # SYS_READ
    jmp   .Lmci_done
6633:
    movq  $9, mem_reg_imm(%rip)        # SYS_MMAP
    jmp   .Lmci_done
6632:
    movq  $10, mem_reg_imm(%rip)       # SYS_MPROTECT
    jmp   .Lmci_done
6631:
    movq  $11, mem_reg_imm(%rip)       # SYS_MUNMAP
    jmp   .Lmci_done

665:
    # 66b: mov %src, %dst
    cmpl  $0, %ebx
    jl    669f

    # M011: Check 32-bit movl %src32, %dst32 truncating a 64-bit pointer!
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_movl(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jz    6650f
    leaq  asff_saf_op1(%rip), %rdi
    call  asff_mem_is_reg32
    testl %eax, %eax
    jz    6650f
    movl  %ebx, %ecx
    movq  $1, %rdx
    shlq  %cl, %rdx
    testq %rdx, mem_ptr_mask(%rip)
    jz    6650f
    testl %r12d, %r12d
    jnz   6650f
    leaq  msg_m011(%rip), %rdi
    call  asff_saf_err
6650:
    # Special case: movq %rsp, %rbp (frame pointer setup)
    cmpl  $7, %ebx
    jne   666f
    cmpl  $6, %r13d
    jne   6651f
    movl  $6, %edi
    call  asff_mem_clear_reg
    jmp   .Lmci_done
6651:
    # movq %rsp, %dst (dst != %rbp, %rsp): stack ptr escaped!
    cmpl  $7, %r13d
    je    .Lmci_done
    movl  %r13d, %edi
    call  asff_mem_clear_reg
    movl  %r13d, %ecx
    movq  $1, %rdx
    shlq  %cl, %rdx
    orq   %rdx, mem_stack_ptr_mask(%rip)
    orq   %rdx, mem_ptr_mask(%rip)
    movq  $-1, mem_slot_init(%rip)
    # Set capacity = -asff_saf_sp_delta if static frame
    cmpq  $0, mem_dyn_rsp(%rip)
    jne   .Lmci_done
    movq  asff_saf_sp_delta(%rip), %rax
    cmpq  $0, %rax
    jg    .Lmci_done
    negq  %rax
    movslq %r13d, %rcx
    leaq  mem_reg_cap(%rip), %rdx
    movq  %rax, (%rdx,%rcx,8)
    jmp   .Lmci_done

666:
    # General mov %src, %dst: propagate all 6 taint masks + imm + cap from src (ebx) to dst (r13d)
    cmpl  %r13d, %ebx
    je    .Lmci_done
    movl  %ebx, %ecx
    movq  $1, %r14            # src_bit
    shlq  %cl, %r14
    movl  %r13d, %ecx
    movq  $1, %r15            # dst_bit
    shlq  %cl, %r15

    # Read src bits, imm, cap BEFORE clearing dst
    xorl  %ebp, %ebp          # bit0=stack, bit1=ro, bit2=null, bit3=freed, bit4=unck, bit5=ptr
    testq %r14, mem_stack_ptr_mask(%rip)
    jz    6661f
    orl   $1, %ebp
6661:
    testq %r14, mem_ro_ptr_mask(%rip)
    jz    6662f
    orl   $2, %ebp
6662:
    testq %r14, mem_null_mask(%rip)
    jz    6663f
    orl   $4, %ebp
6663:
    testq %r14, mem_freed_mask(%rip)
    jz    6664f
    orl   $8, %ebp
6664:
    testq %r14, mem_unchecked_mask(%rip)
    jz    6665f
    orl   $16, %ebp
6665:
    testq %r14, mem_ptr_mask(%rip)
    jz    6666f
    orl   $32, %ebp
6666:
    movslq %ebx, %rcx
    leaq  mem_reg_imm(%rip), %rax
    pushq (%rax,%rcx,8)       # save src_imm
    leaq  mem_reg_cap(%rip), %rax
    pushq (%rax,%rcx,8)       # save src_cap

    movl  %r13d, %edi
    call  asff_mem_clear_reg

    popq  %rdx                # src_cap
    popq  %rax                # src_imm
    movslq %r13d, %rcx
    leaq  mem_reg_imm(%rip), %rsi
    movq  %rax, (%rsi,%rcx,8)
    leaq  mem_reg_cap(%rip), %rsi
    movq  %rdx, (%rsi,%rcx,8)

    testl $1, %ebp
    jz    6671f
    orq   %r15, mem_stack_ptr_mask(%rip)
6671:
    testl $2, %ebp
    jz    6672f
    orq   %r15, mem_ro_ptr_mask(%rip)
6672:
    testl $4, %ebp
    jz    6673f
    orq   %r15, mem_null_mask(%rip)
6673:
    testl $8, %ebp
    jz    6674f
    orq   %r15, mem_freed_mask(%rip)
6674:
    testl $16, %ebp
    jz    6675f
    orq   %r15, mem_unchecked_mask(%rip)
6675:
    testl $32, %ebp
    jz    6676f
    orq   %r15, mem_ptr_mask(%rip)
6676:
    # Track alias if copying into %rdi (5) for munmap UAF tracking
    cmpl  $5, %r13d
    jne   .Lmci_done
    movslq %ebx, %rax
    movq  %rax, mem_rdi_alias(%rip)
    jmp   .Lmci_done

669:
    # mov mem, %dst -> clears all masks on dst
    movl  %r13d, %edi
    call  asff_mem_clear_reg
    jmp   .Lmci_done

70:
    # Check add* / sub* on reg (preserves stack_ptr, ro_ptr, freed, ptr; clears null, unchecked, imm)
    xorl  %r15d, %r15d        # 1 = add, 2 = sub
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_add(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    701f
    movl  $1, %r15d
    jmp   71f
701:
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_sub(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    75f
    movl  $2, %r15d
71:
    # M011: Check 32-bit addl/subl on a 64-bit pointer register!
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_addl(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jnz   710f
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_subl(%rip), %rsi
    call  std_streq
    testl %eax, %eax
    jz    711f
710:
    leaq  asff_saf_op2(%rip), %rdi
    call  asff_mem_is_reg32
    testl %eax, %eax
    jz    711f
    movl  %r13d, %ecx
    movq  $1, %rdx
    shlq  %cl, %rdx
    testq %rdx, mem_ptr_mask(%rip)
    jz    711f
    testl %r12d, %r12d
    jnz   711f
    leaq  msg_m011(%rip), %rdi
    call  asff_saf_err
711:
    movl  %r13d, %ecx
    movq  $1, %rdx
    shlq  %cl, %rdx
    notq  %rdx
    andq  %rdx, mem_null_mask(%rip)
    andq  %rdx, mem_unchecked_mask(%rip)
    movslq %r13d, %rax
    leaq  mem_reg_imm(%rip), %rcx
    movq  $-1, (%rcx,%rax,8)
    # Update mem_reg_cap: if addq $K, %dst -> cap -= K (clamped >= 0); else clear cap
    cmpl  $1, %r15d
    jne   713f
    leaq  asff_saf_op1(%rip), %rdi
    call  asff_parse_imm
    testl %edx, %edx
    jz    713f
    movslq %r13d, %rcx
    leaq  mem_reg_cap(%rip), %rdx
    movq  (%rdx,%rcx,8), %rsi
    cmpq  $0, %rsi
    jl    72f
    subq  %rax, %rsi
    cmpq  $0, %rsi
    jge   712f
    xorq  %rsi, %rsi
712:
    movq  %rsi, (%rdx,%rcx,8)
    jmp   72f
713:
    movslq %r13d, %rcx
    leaq  mem_reg_cap(%rip), %rdx
    movq  $-1, (%rdx,%rcx,8)
72:
    movslq %r13d, %rax
    cmpq  $5, %rax
    je    73f
    cmpq  mem_rdi_alias(%rip), %rax
    jne   .Lmci_done
73:
    movq  $-1, mem_rdi_alias(%rip)
    jmp   .Lmci_done

75:
    # Any other 2-op instruction writing dst_reg (and xchg writing src_reg)
    movl  %r13d, %edi
    call  asff_mem_clear_reg
    cmpl  $0, %ebx
    jl    .Lmci_done
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_xchg(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    .Lmci_done
    movl  %ebx, %edi
    call  asff_mem_clear_reg
    jmp   .Lmci_done

    # ---- 1-operand instruction ----
.Lmci_one_op:
    # Check inc/dec/neg/not/set
    xorl  %r14d, %r14d        # 1 = inc/dec, 2 = neg/not, 3 = set*
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_inc(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   81f
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_dec(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   81f
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_neg(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   82f
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_not(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   82f
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_set(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   83f
    # div/idiv/mul
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_div(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   88f
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_idiv(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jnz   88f
    leaq  asff_saf_mnem(%rip), %rdi
    leaq  ms_mul(%rip), %rsi
    call  std_starts_with
    testl %eax, %eax
    jz    .Lmci_done
88:
    leaq  asff_saf_op1(%rip), %rdi
    call  asff_mem_parse_op
    xorl  %edi, %edi
    movl  %r12d, %esi
    call  asff_mem_check_deref
    movl  $0, %edi
    call  asff_mem_clear_reg
    movl  $3, %edi
    call  asff_mem_clear_reg
    jmp   .Lmci_done

81:
    movl  $1, %r14d
    jmp   84f
82:
    movl  $2, %r14d
    jmp   84f
83:
    movl  $3, %r14d
84:
    leaq  asff_saf_op1(%rip), %rdi
    call  asff_mem_parse_op
    cmpq  $0, mem_op_valid(%rip)
    je    86f
    cmpl  $3, %r14d
    je    85f
    xorl  %edi, %edi
    movl  %r12d, %esi
    call  asff_mem_check_deref
85:
    movl  $1, %edi
    movl  %r12d, %esi
    call  asff_mem_check_deref
    jmp   .Lmci_done
86:
    leaq  asff_saf_op1(%rip), %rdi
    call  asff_mem_reg_id
    cmpl  $0, %eax
    jl    .Lmci_done
    cmpl  $1, %r14d
    jne   87f
    # inc/dec reg: clear null, unchecked, imm, cap; preserve pointer masks
    movl  %eax, %ecx
    movq  $1, %rdx
    shlq  %cl, %rdx
    notq  %rdx
    andq  %rdx, mem_null_mask(%rip)
    andq  %rdx, mem_unchecked_mask(%rip)
    movslq %eax, %rdx
    leaq  mem_reg_imm(%rip), %rcx
    movq  $-1, (%rcx,%rdx,8)
    leaq  mem_reg_cap(%rip), %rcx
    movq  $-1, (%rcx,%rdx,8)
    cmpq  $5, %rdx
    je    862f
    cmpq  mem_rdi_alias(%rip), %rdx
    jne   .Lmci_done
862:
    movq  $-1, mem_rdi_alias(%rip)
    jmp   .Lmci_done
87:
    movl  %eax, %edi
    call  asff_mem_clear_reg

.Lmci_done:
    popq  %r15
    popq  %r14
    popq  %r13
    popq  %r12
    popq  %rbx
    popq  %rbp
    ret
