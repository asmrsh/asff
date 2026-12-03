    .att_syntax
    .file	"callee_saved_clobber.50e4e0c91e4558da-cgu.0"



    .text
    .globl	asff_callee_saved_clobber
asff_callee_saved_clobber:
    pushq	%r12
    movl	$42, %r12d
    movl	%r12d, %eax
    popq	%r12
    retq

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
