    .att_syntax
    .file	"uninitialized_stack_rmw.e88e7c84cb037f9b-cgu.0"



    .text
    .globl	asff_uninitialized_stack_rmw
asff_uninitialized_stack_rmw:
    subq	$16, %rsp
    movq	%rdi, (%rsp)
    incq	(%rsp)
    movq	(%rsp), %rax
    addq	$16, %rsp
    retq

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
