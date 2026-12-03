    .att_syntax
    .file	"mutate_during_shared_borrow.5abd7933d38d0672-cgu.0"
    .section	.text.unlikely._RNvMs7_NtCs3BN1jqgSbDf_5alloc7raw_vecINtB5_6RawVecjE8grow_oneCs7N0ta0UR4LC_27mutate_during_shared_borrow,"ax",@progbits
    .globl	_RNvMs7_NtCs3BN1jqgSbDf_5alloc7raw_vecINtB5_6RawVecjE8grow_oneCs7N0ta0UR4LC_27mutate_during_shared_borrow
    .p2align 4
    .type	_RNvMs7_NtCs3BN1jqgSbDf_5alloc7raw_vecINtB5_6RawVecjE8grow_oneCs7N0ta0UR4LC_27mutate_during_shared_borrow,@function
_RNvMs7_NtCs3BN1jqgSbDf_5alloc7raw_vecINtB5_6RawVecjE8grow_oneCs7N0ta0UR4LC_27mutate_during_shared_borrow:
    .cfi_startproc
    pushq	%rax
    .cfi_def_cfa_offset 16
    movq	(%rdi), %rsi
    callq	_RNvMs8_NtCs3BN1jqgSbDf_5alloc7raw_vecNtB5_11RawVecInner14grow_amortizedCs7N0ta0UR4LC_27mutate_during_shared_borrow
    cmpq	$-1, %rax
    jne	.LBB0_2
    popq	%rax
    .cfi_def_cfa_offset 8
    retq
.LBB0_2:
    .cfi_def_cfa_offset 16
    movq	%rax, %rdi
    movq	%rdx, %rsi
    callq	*_RNvNtCs3BN1jqgSbDf_5alloc7raw_vec12handle_error@GOTPCREL(%rip)
.Lfunc_end0:
    .size	_RNvMs7_NtCs3BN1jqgSbDf_5alloc7raw_vecINtB5_6RawVecjE8grow_oneCs7N0ta0UR4LC_27mutate_during_shared_borrow, .Lfunc_end0-_RNvMs7_NtCs3BN1jqgSbDf_5alloc7raw_vecINtB5_6RawVecjE8grow_oneCs7N0ta0UR4LC_27mutate_during_shared_borrow
    .cfi_endproc

    .section	.text.unlikely._RNvMs8_NtCs3BN1jqgSbDf_5alloc7raw_vecNtB5_11RawVecInner11finish_growCs7N0ta0UR4LC_27mutate_during_shared_borrow,"ax",@progbits
    .p2align 4
    .type	_RNvMs8_NtCs3BN1jqgSbDf_5alloc7raw_vecNtB5_11RawVecInner11finish_growCs7N0ta0UR4LC_27mutate_during_shared_borrow,@function
_RNvMs8_NtCs3BN1jqgSbDf_5alloc7raw_vecNtB5_11RawVecInner11finish_growCs7N0ta0UR4LC_27mutate_during_shared_borrow:
    .cfi_startproc
    pushq	%r14
    .cfi_def_cfa_offset 16
    pushq	%rbx
    .cfi_def_cfa_offset 24
    pushq	%rax
    .cfi_def_cfa_offset 32
    .cfi_offset %rbx, -24
    .cfi_offset %r14, -16
    movq	%rdi, %rbx
    leaq	(,%rcx,8), %r14
    shrq	$61, %rcx
    setne	%al
    movabsq	$9223372036854775800, %rcx
    cmpq	%rcx, %r14
    seta	%cl
    orb	%al, %cl
    je	.LBB1_2
    movq	$0, 8(%rbx)
    jmp	.LBB1_7
.LBB1_2:
    testq	%rsi, %rsi
    je	.LBB1_5
    shlq	$3, %rsi
    movq	%rdx, %rdi
    movl	$8, %edx
    movq	%r14, %rcx
    callq	*_RNvCs5WqGp7zLRnA_7___rustc14___rust_realloc@GOTPCREL(%rip)
    testq	%rax, %rax
    je	.LBB1_6
.LBB1_4:
    movq	%rax, 8(%rbx)
    movq	%r14, 16(%rbx)
    xorl	%eax, %eax
    jmp	.LBB1_8
.LBB1_5:
    callq	*_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2@GOTPCREL(%rip)
    movl	$8, %esi
    movq	%r14, %rdi
    callq	*_RNvCs5WqGp7zLRnA_7___rustc12___rust_alloc@GOTPCREL(%rip)
    testq	%rax, %rax
    jne	.LBB1_4
.LBB1_6:
    movq	$8, 8(%rbx)
    movq	%r14, 16(%rbx)
.LBB1_7:
    movl	$1, %eax
.LBB1_8:
    movq	%rax, (%rbx)
    addq	$8, %rsp
    .cfi_def_cfa_offset 24
    popq	%rbx
    .cfi_def_cfa_offset 16
    popq	%r14
    .cfi_def_cfa_offset 8
    retq
.Lfunc_end1:
    .size	_RNvMs8_NtCs3BN1jqgSbDf_5alloc7raw_vecNtB5_11RawVecInner11finish_growCs7N0ta0UR4LC_27mutate_during_shared_borrow, .Lfunc_end1-_RNvMs8_NtCs3BN1jqgSbDf_5alloc7raw_vecNtB5_11RawVecInner11finish_growCs7N0ta0UR4LC_27mutate_during_shared_borrow
    .cfi_endproc

    .section	.text.unlikely._RNvMs8_NtCs3BN1jqgSbDf_5alloc7raw_vecNtB5_11RawVecInner14grow_amortizedCs7N0ta0UR4LC_27mutate_during_shared_borrow,"ax",@progbits
    .p2align 4
    .type	_RNvMs8_NtCs3BN1jqgSbDf_5alloc7raw_vecNtB5_11RawVecInner14grow_amortizedCs7N0ta0UR4LC_27mutate_during_shared_borrow,@function
_RNvMs8_NtCs3BN1jqgSbDf_5alloc7raw_vecNtB5_11RawVecInner14grow_amortizedCs7N0ta0UR4LC_27mutate_during_shared_borrow:
    .cfi_startproc
    pushq	%r14
    .cfi_def_cfa_offset 16
    pushq	%rbx
    .cfi_def_cfa_offset 24
    subq	$24, %rsp
    .cfi_def_cfa_offset 48
    .cfi_offset %rbx, -24
    .cfi_offset %r14, -16
    movq	%rdi, %rbx
    incq	%rsi
    movq	(%rdi), %rax
    leaq	(%rax,%rax), %rcx
    cmpq	%rsi, %rcx
    cmovaq	%rcx, %rsi
    cmpq	$5, %rsi
    movl	$4, %r14d
    cmovaeq	%rsi, %r14
    movq	8(%rdi), %rdx
    movq	%rsp, %rdi
    movq	%rax, %rsi
    movq	%r14, %rcx
    callq	_RNvMs8_NtCs3BN1jqgSbDf_5alloc7raw_vecNtB5_11RawVecInner11finish_growCs7N0ta0UR4LC_27mutate_during_shared_borrow
    cmpb	$0, (%rsp)
    je	.LBB2_2
    movq	8(%rsp), %rax
    movq	16(%rsp), %rdx
    addq	$24, %rsp
    .cfi_def_cfa_offset 24
    popq	%rbx
    .cfi_def_cfa_offset 16
    popq	%r14
    .cfi_def_cfa_offset 8
    retq
.LBB2_2:
    .cfi_def_cfa_offset 48
    movq	8(%rsp), %rax
    movq	%rax, 8(%rbx)
    movq	%r14, (%rbx)
    movq	$-1, %rax
    addq	$24, %rsp
    .cfi_def_cfa_offset 24
    popq	%rbx
    .cfi_def_cfa_offset 16
    popq	%r14
    .cfi_def_cfa_offset 8
    retq
.Lfunc_end2:
    .size	_RNvMs8_NtCs3BN1jqgSbDf_5alloc7raw_vecNtB5_11RawVecInner14grow_amortizedCs7N0ta0UR4LC_27mutate_during_shared_borrow, .Lfunc_end2-_RNvMs8_NtCs3BN1jqgSbDf_5alloc7raw_vecNtB5_11RawVecInner14grow_amortizedCs7N0ta0UR4LC_27mutate_during_shared_borrow
    .cfi_endproc

    .section	.text.asff_mutate_during_shared_borrow,"ax",@progbits
    .globl	asff_mutate_during_shared_borrow
    .p2align 4
    .type	asff_mutate_during_shared_borrow,@function
asff_mutate_during_shared_borrow:
.Lfunc_begin0:
    .cfi_startproc
    .cfi_personality 155, DW.ref.rust_eh_personality
    .cfi_lsda 27, .Lexception0
    pushq	%r15
    .cfi_def_cfa_offset 16
    pushq	%r14
    .cfi_def_cfa_offset 24
    pushq	%r12
    .cfi_def_cfa_offset 32
    pushq	%rbx
    .cfi_def_cfa_offset 40
    pushq	%rax
    .cfi_def_cfa_offset 48
    .cfi_offset %rbx, -40
    .cfi_offset %r12, -32
    .cfi_offset %r14, -24
    .cfi_offset %r15, -16
    movq	%rdi, %rbx
    movq	16(%rdi), %r12
    testq	%r12, %r12
    je	.LBB3_1
    movq	8(%rbx), %rax
    movq	(%rax), %r14
    movl	$1, %r15d
    movq	(%rbx), %rsi
    cmpq	%rsi, %r12
    je	.LBB3_4
    jmp	.LBB3_6
.LBB3_1:
    xorl	%r15d, %r15d
    movq	(%rbx), %rsi
    cmpq	%rsi, %r12
    jne	.LBB3_6
.LBB3_4:
.Ltmp0:
    movq	%rbx, %rdi
    callq	*_RNvMs7_NtCs3BN1jqgSbDf_5alloc7raw_vecINtB5_6RawVecjE8grow_oneCs7N0ta0UR4LC_27mutate_during_shared_borrow@GOTPCREL(%rip)
.Ltmp1:
    movq	(%rbx), %rsi
.LBB3_6:
    movq	8(%rbx), %rdi
    movq	$2, (%rdi,%r12,8)
    testq	%rsi, %rsi
    je	.LBB3_8
    shlq	$3, %rsi
    movl	$8, %edx
    callq	*_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc@GOTPCREL(%rip)
.LBB3_8:
    movq	%r15, %rax
    movq	%r14, %rdx
    addq	$8, %rsp
    .cfi_def_cfa_offset 40
    popq	%rbx
    .cfi_def_cfa_offset 32
    popq	%r12
    .cfi_def_cfa_offset 24
    popq	%r14
    .cfi_def_cfa_offset 16
    popq	%r15
    .cfi_def_cfa_offset 8
    retq
.LBB3_9:
    .cfi_def_cfa_offset 48
.Ltmp2:
    movq	%rax, %r14
    movq	(%rbx), %rsi
    testq	%rsi, %rsi
    je	.LBB3_11
    movq	8(%rbx), %rdi
    shlq	$3, %rsi
    movl	$8, %edx
    callq	*_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc@GOTPCREL(%rip)
.LBB3_11:
    movq	%r14, %rdi
    callq	_Unwind_Resume@PLT
.Lfunc_end3:
    .size	asff_mutate_during_shared_borrow, .Lfunc_end3-asff_mutate_during_shared_borrow
    .cfi_endproc
    .section	.gcc_except_table.asff_mutate_during_shared_borrow,"a",@progbits
    .p2align	2, 0x0
GCC_except_table3:
.Lexception0:
    .byte	255
    .byte	255
    .byte	1
    .uleb128 .Lcst_end0-.Lcst_begin0
.Lcst_begin0:
    .uleb128 .Ltmp0-.Lfunc_begin0
    .uleb128 .Ltmp1-.Ltmp0
    .uleb128 .Ltmp2-.Lfunc_begin0
    .byte	0
    .uleb128 .Ltmp1-.Lfunc_begin0
    .uleb128 .Lfunc_end3-.Ltmp1
    .byte	0
    .byte	0
.Lcst_end0:
    .p2align	2, 0x0

    .hidden	DW.ref.rust_eh_personality
    .weak	DW.ref.rust_eh_personality
    .section	.data.DW.ref.rust_eh_personality,"awG",@progbits,DW.ref.rust_eh_personality,comdat
    .p2align	3, 0x0
    .type	DW.ref.rust_eh_personality,@object
    .size	DW.ref.rust_eh_personality, 8
DW.ref.rust_eh_personality:
    .quad	rust_eh_personality
    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
