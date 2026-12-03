    .att_syntax
    .file	"partial_move.7099bb499b32d6e3-cgu.0"
    .section	.text.asff_partial_move,"ax",@progbits
    .globl	asff_partial_move
    .p2align 4
    .type	asff_partial_move,@function
asff_partial_move:
    .cfi_startproc
    pushq	%rbx
    .cfi_def_cfa_offset 16
    .cfi_offset %rbx, -16
    movq	%rdi, %rbx
    movq	(%rdi), %rsi
    testq	%rsi, %rsi
    je	.LBB0_2
    movq	8(%rbx), %rdi
    movl	$1, %edx
    callq	*_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc@GOTPCREL(%rip)
.LBB0_2:
    movzbl	24(%rbx), %eax
    popq	%rbx
    .cfi_def_cfa_offset 8
    retq
.Lfunc_end0:
    .size	asff_partial_move, .Lfunc_end0-asff_partial_move
    .cfi_endproc

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
