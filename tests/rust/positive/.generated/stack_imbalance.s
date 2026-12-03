    .att_syntax
    .file	"stack_imbalance.452353babe63ada3-cgu.0"



    .text
    .globl	asff_stack_imbalance
asff_stack_imbalance:
    subq	$32, %rsp
    addq	$32, %rsp
    retq

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
