    .att_syntax
    .file	"mutate_shared_reference.a06f8d2c45e3da5-cgu.0"
    .section	.text.unlikely._RINvNvMs5_NtCs3BN1jqgSbDf_5alloc7raw_vecINtB8_11RawVecInnerpE7reserve21do_reserve_and_handleNtNtBa_5alloc6GlobalECsRnetgyA8SL_23mutate_shared_reference,"ax",@progbits
    .p2align 4
    .type	_RINvNvMs5_NtCs3BN1jqgSbDf_5alloc7raw_vecINtB8_11RawVecInnerpE7reserve21do_reserve_and_handleNtNtBa_5alloc6GlobalECsRnetgyA8SL_23mutate_shared_reference,@function
_RINvNvMs5_NtCs3BN1jqgSbDf_5alloc7raw_vecINtB8_11RawVecInnerpE7reserve21do_reserve_and_handleNtNtBa_5alloc6GlobalECsRnetgyA8SL_23mutate_shared_reference:
    .cfi_startproc
    pushq	%r14
    .cfi_def_cfa_offset 16
    pushq	%rbx
    .cfi_def_cfa_offset 24
    subq	$24, %rsp
    .cfi_def_cfa_offset 48
    .cfi_offset %rbx, -24
    .cfi_offset %r14, -16
    cmpq	$-7, %rsi
    ja	.LBB0_1
    movq	%rdi, %rbx
    addq	$6, %rsi
    movq	(%rdi), %rax
    leaq	(%rax,%rax), %rcx
    cmpq	%rsi, %rcx
    cmovaq	%rcx, %rsi
    cmpq	$9, %rsi
    movl	$8, %r14d
    cmovaeq	%rsi, %r14
    movq	8(%rdi), %rdx
    movq	%rsp, %rdi
    movq	%rax, %rsi
    movq	%r14, %rcx
    callq	_RNvMs8_NtCs3BN1jqgSbDf_5alloc7raw_vecNtB5_11RawVecInner11finish_growCsRnetgyA8SL_23mutate_shared_reference
    cmpl	$1, (%rsp)
    je	.LBB0_3
    movq	8(%rsp), %rax
    movq	%rax, 8(%rbx)
    movq	%r14, (%rbx)
    addq	$24, %rsp
    .cfi_def_cfa_offset 24
    popq	%rbx
    .cfi_def_cfa_offset 16
    popq	%r14
    .cfi_def_cfa_offset 8
    retq
.LBB0_1:
    .cfi_def_cfa_offset 48
    xorl	%edi, %edi
    callq	*_RNvNtCs3BN1jqgSbDf_5alloc7raw_vec12handle_error@GOTPCREL(%rip)
.LBB0_3:
    movq	8(%rsp), %rdi
    movq	16(%rsp), %rsi
    callq	*_RNvNtCs3BN1jqgSbDf_5alloc7raw_vec12handle_error@GOTPCREL(%rip)
.Lfunc_end0:
    .size	_RINvNvMs5_NtCs3BN1jqgSbDf_5alloc7raw_vecINtB8_11RawVecInnerpE7reserve21do_reserve_and_handleNtNtBa_5alloc6GlobalECsRnetgyA8SL_23mutate_shared_reference, .Lfunc_end0-_RINvNvMs5_NtCs3BN1jqgSbDf_5alloc7raw_vecINtB8_11RawVecInnerpE7reserve21do_reserve_and_handleNtNtBa_5alloc6GlobalECsRnetgyA8SL_23mutate_shared_reference
    .cfi_endproc

    .section	.text.unlikely._RNvMs8_NtCs3BN1jqgSbDf_5alloc7raw_vecNtB5_11RawVecInner11finish_growCsRnetgyA8SL_23mutate_shared_reference,"ax",@progbits
    .p2align 4
    .type	_RNvMs8_NtCs3BN1jqgSbDf_5alloc7raw_vecNtB5_11RawVecInner11finish_growCsRnetgyA8SL_23mutate_shared_reference,@function
_RNvMs8_NtCs3BN1jqgSbDf_5alloc7raw_vecNtB5_11RawVecInner11finish_growCsRnetgyA8SL_23mutate_shared_reference:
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
    testq	%rcx, %rcx
    js	.LBB1_4
    movq	%rcx, %r14
    testq	%rsi, %rsi
    je	.LBB1_5
    movq	%rdx, %rax
    movl	$1, %edx
    movq	%rax, %rdi
    movq	%r14, %rcx
    callq	*_RNvCs5WqGp7zLRnA_7___rustc14___rust_realloc@GOTPCREL(%rip)
    testq	%rax, %rax
    je	.LBB1_6
.LBB1_3:
    movq	%rax, 8(%rbx)
    movq	%r14, 16(%rbx)
    xorl	%eax, %eax
    jmp	.LBB1_8
.LBB1_4:
    movq	$0, 8(%rbx)
    jmp	.LBB1_7
.LBB1_5:
    callq	*_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2@GOTPCREL(%rip)
    movl	$1, %esi
    movq	%r14, %rdi
    callq	*_RNvCs5WqGp7zLRnA_7___rustc12___rust_alloc@GOTPCREL(%rip)
    testq	%rax, %rax
    jne	.LBB1_3
.LBB1_6:
    movq	$1, 8(%rbx)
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
    .size	_RNvMs8_NtCs3BN1jqgSbDf_5alloc7raw_vecNtB5_11RawVecInner11finish_growCsRnetgyA8SL_23mutate_shared_reference, .Lfunc_end1-_RNvMs8_NtCs3BN1jqgSbDf_5alloc7raw_vecNtB5_11RawVecInner11finish_growCsRnetgyA8SL_23mutate_shared_reference
    .cfi_endproc

    .section	.text.asff_mutate_shared_reference,"ax",@progbits
    .globl	asff_mutate_shared_reference
    .p2align 4
    .type	asff_mutate_shared_reference,@function
asff_mutate_shared_reference:
    .cfi_startproc
    pushq	%rbx
    .cfi_def_cfa_offset 16
    .cfi_offset %rbx, -16
    movq	(%rdi), %rax
    movq	16(%rdi), %rsi
    subq	%rsi, %rax
    cmpq	$5, %rax
    jbe	.LBB2_1
.LBB2_2:
    movq	8(%rdi), %rax
    movw	$30825, 4(%rax,%rsi)
    movl	$1717990771, (%rax,%rsi)
    addq	$6, %rsi
    movq	%rsi, 16(%rdi)
    popq	%rbx
    .cfi_def_cfa_offset 8
    retq
.LBB2_1:
    .cfi_def_cfa_offset 16
    movq	%rdi, %rbx
    callq	_RINvNvMs5_NtCs3BN1jqgSbDf_5alloc7raw_vecINtB8_11RawVecInnerpE7reserve21do_reserve_and_handleNtNtBa_5alloc6GlobalECsRnetgyA8SL_23mutate_shared_reference
    movq	%rbx, %rdi
    movq	16(%rbx), %rsi
    jmp	.LBB2_2
.Lfunc_end2:
    .size	asff_mutate_shared_reference, .Lfunc_end2-asff_mutate_shared_reference
    .cfi_endproc

    .type	.Lanon.3451c55d172e70c3f917479a61f73868.0,@object
    .section	.rodata..Lanon.3451c55d172e70c3f917479a61f73868.0,"a",@progbits
.Lanon.3451c55d172e70c3f917479a61f73868.0:
    .ascii	"suffix"
    .size	.Lanon.3451c55d172e70c3f917479a61f73868.0, 6

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
