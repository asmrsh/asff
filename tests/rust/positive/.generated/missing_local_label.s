    .att_syntax
    .file	"missing_local_label.a96d645cc8f15ab9-cgu.0"



    .text
    .globl	asff_missing_local_label
asff_missing_local_label:
    testq	%rdi, %rdi
    je	.Lzero
    movq	%rdi, %rax
    retq
.Lzero:
    xorl	%eax, %eax
    retq

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
