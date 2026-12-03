    .att_syntax
    .file	"short_lived_borrow.70daee2666dca858-cgu.0"
    .section	.text.asff_short_lived_borrow,"ax",@progbits
    .globl	asff_short_lived_borrow
    .p2align 4
    .type	asff_short_lived_borrow,@function
asff_short_lived_borrow:
    .cfi_startproc
    movl	%edi, -12(%rsp)
    leaq	-12(%rsp), %rax
    movq	%rax, -8(%rsp)
    leaq	-8(%rsp), %rax
    #APP
    #NO_APP
    movq	-8(%rsp), %rax
    movl	(%rax), %eax
    retq
.Lfunc_end0:
    .size	asff_short_lived_borrow, .Lfunc_end0-asff_short_lived_borrow
    .cfi_endproc

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
