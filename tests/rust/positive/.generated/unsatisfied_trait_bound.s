    .att_syntax
    .file	"unsatisfied_trait_bound.80f819aeef72d332-cgu.0"
    .section	.text.asff_unsatisfied_trait_bound,"ax",@progbits
    .globl	asff_unsatisfied_trait_bound
    .p2align 4
    .type	asff_unsatisfied_trait_bound,@function
asff_unsatisfied_trait_bound:
    .cfi_startproc
    movq	%rdi, %rax
    movq	%rsi, (%rdi)
    movq	%rdx, 8(%rdi)
    movq	%rsi, 16(%rdi)
    movq	%rdx, 24(%rdi)
    retq
.Lfunc_end0:
    .size	asff_unsatisfied_trait_bound, .Lfunc_end0-asff_unsatisfied_trait_bound
    .cfi_endproc

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
