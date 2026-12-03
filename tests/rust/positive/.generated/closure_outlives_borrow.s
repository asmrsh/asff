    .att_syntax
    .file	"closure_outlives_borrow.2f5f938cae2f292c-cgu.0"
    .section	.text.asff_closure_outlives_borrow,"ax",@progbits
    .globl	asff_closure_outlives_borrow
    .p2align 4
    .type	asff_closure_outlives_borrow,@function
asff_closure_outlives_borrow:
    .cfi_startproc
    movq	%rdi, %rax
    movq	16(%rsi), %rcx
    movq	%rcx, 16(%rdi)
    movups	(%rsi), %xmm0
    movups	%xmm0, (%rdi)
    retq
.Lfunc_end0:
    .size	asff_closure_outlives_borrow, .Lfunc_end0-asff_closure_outlives_borrow
    .cfi_endproc

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
