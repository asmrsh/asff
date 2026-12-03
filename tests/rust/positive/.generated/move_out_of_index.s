    .att_syntax
    .file	"move_out_of_index.95e0a4fd92df7f7e-cgu.0"
    .section	.text.asff_move_out_of_index,"ax",@progbits
    .globl	asff_move_out_of_index
    .p2align 4
    .type	asff_move_out_of_index,@function
asff_move_out_of_index:
    .cfi_startproc
    pushq	%rbp
    .cfi_def_cfa_offset 16
    pushq	%r15
    .cfi_def_cfa_offset 24
    pushq	%r14
    .cfi_def_cfa_offset 32
    pushq	%r13
    .cfi_def_cfa_offset 40
    pushq	%r12
    .cfi_def_cfa_offset 48
    pushq	%rbx
    .cfi_def_cfa_offset 56
    pushq	%rax
    .cfi_def_cfa_offset 64
    .cfi_offset %rbx, -56
    .cfi_offset %r12, -48
    .cfi_offset %r13, -40
    .cfi_offset %r14, -32
    .cfi_offset %r15, -24
    .cfi_offset %rbp, -16
    movq	%rdi, %rbx
    movq	8(%rsi), %r14
    movq	16(%rsi), %rax
    leaq	(%rax,%rax,2), %rcx
    leaq	(%r14,%rcx,8), %rcx
    testq	%rax, %rax
    je	.LBB0_2
    leaq	24(%r14), %r12
    movq	16(%r14), %rax
    movq	%rax, 16(%rbx)
    movups	(%r14), %xmm0
    movups	%xmm0, (%rbx)
    jmp	.LBB0_3
.LBB0_2:
    movq	$-1, (%rbx)
    movq	%r14, %r12
.LBB0_3:
    movq	(%rsi), %r13
    movq	%rcx, %rax
    subq	%r12, %rax
    movabsq	$-6148914691236517205, %rdx
    mulq	%rdx
    cmpq	%r12, %rcx
    je	.LBB0_8
    movq	%rdx, %r15
    shrq	$4, %r15
    addq	$8, %r12
    movq	_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc@GOTPCREL(%rip), %rbp
    jmp	.LBB0_5
    .p2align	4
.LBB0_7:
    addq	$24, %r12
    decq	%r15
    je	.LBB0_8
.LBB0_5:
    movq	-8(%r12), %rsi
    testq	%rsi, %rsi
    je	.LBB0_7
    movq	(%r12), %rdi
    movl	$1, %edx
    callq	*%rbp
    jmp	.LBB0_7
.LBB0_8:
    testq	%r13, %r13
    je	.LBB0_10
    shlq	$3, %r13
    leaq	(,%r13,2), %rsi
    addq	%r13, %rsi
    movl	$8, %edx
    movq	%r14, %rdi
    callq	*_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc@GOTPCREL(%rip)
.LBB0_10:
    movq	%rbx, %rax
    addq	$8, %rsp
    .cfi_def_cfa_offset 56
    popq	%rbx
    .cfi_def_cfa_offset 48
    popq	%r12
    .cfi_def_cfa_offset 40
    popq	%r13
    .cfi_def_cfa_offset 32
    popq	%r14
    .cfi_def_cfa_offset 24
    popq	%r15
    .cfi_def_cfa_offset 16
    popq	%rbp
    .cfi_def_cfa_offset 8
    retq
.Lfunc_end0:
    .size	asff_move_out_of_index, .Lfunc_end0-asff_move_out_of_index
    .cfi_endproc

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
