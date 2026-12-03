    .att_syntax
    .file	"stack_copy_then_read.d64ebd48a043e815-cgu.0"



    .text
    .globl	asff_stack_copy_then_read
asff_stack_copy_then_read:
    subq	$16, %rsp
    movq	%rsi, 8(%rsp)
    movq	8(%rsp), %rcx
    movq	%rcx, (%rdi)
    cmpb	$1, %cl
    addq	$16, %rsp
    retq

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
