    .att_syntax
    .file	"move_while_borrowed.25b7fed5d1719c95-cgu.0"
    .section	.text.asff_move_while_borrowed,"ax",@progbits
    .globl	asff_move_while_borrowed
    .p2align 4
    .type	asff_move_while_borrowed,@function
asff_move_while_borrowed:
    .cfi_startproc
    pushq	%rbx
    .cfi_def_cfa_offset 16
    .cfi_offset %rbx, -16
    movq	(%rdi), %rsi
    movq	16(%rdi), %rbx
    testq	%rsi, %rsi
    je	.LBB0_2
    movq	8(%rdi), %rdi
    movl	$1, %edx
    callq	*_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc@GOTPCREL(%rip)
.LBB0_2:
    movq	%rbx, %rax
    popq	%rbx
    .cfi_def_cfa_offset 8
    retq
.Lfunc_end0:
    .size	asff_move_while_borrowed, .Lfunc_end0-asff_move_while_borrowed
    .cfi_endproc

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
