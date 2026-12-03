    .att_syntax
    .file	"copy_with_owned_field.ff86470a7a8dfffa-cgu.0"
    .section	.text.asff_copy_with_owned_field,"ax",@progbits
    .globl	asff_copy_with_owned_field
    .p2align 4
    .type	asff_copy_with_owned_field,@function
asff_copy_with_owned_field:
    .cfi_startproc
    movq	%rdi, %rax
    movq	%rsi, (%rdi)
    movq	%rdx, 8(%rdi)
    movq	%rdx, 16(%rdi)
    retq
.Lfunc_end0:
    .size	asff_copy_with_owned_field, .Lfunc_end0-asff_copy_with_owned_field
    .cfi_endproc

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
