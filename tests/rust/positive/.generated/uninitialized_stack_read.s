    .att_syntax
    .file	"uninitialized_stack_read.ac416ca2571de0c9-cgu.0"



    .text
    .globl	asff_uninitialized_stack_read
asff_uninitialized_stack_read:
    subq	$16, %rsp
    movq	%rdi, 8(%rsp)
    movq	8(%rsp), %rax
    addq	$16, %rsp
    retq

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
