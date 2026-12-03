    .att_syntax
    .file	"unsized_nonfinal_field.26c8f5ada047f54e-cgu.0"
    .section	.text.asff_unsized_nonfinal_field,"ax",@progbits
    .globl	asff_unsized_nonfinal_field
    .p2align 4
    .type	asff_unsized_nonfinal_field,@function
asff_unsized_nonfinal_field:
    .cfi_startproc
    movq	%rsi, %rdx
    movzbl	(%rdi), %eax
    retq
.Lfunc_end0:
    .size	asff_unsized_nonfinal_field, .Lfunc_end0-asff_unsized_nonfinal_field
    .cfi_endproc

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
