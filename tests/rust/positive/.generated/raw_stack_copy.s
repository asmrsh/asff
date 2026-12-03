    .att_syntax
    .file	"raw_stack_copy.fc62f1398944281e-cgu.0"



    .text
    .globl	asff_raw_stack_copy
asff_raw_stack_copy:
    subq	$16, %rsp
    movq	%rsi, 8(%rsp)
    movq	8(%rsp), %rcx
    movq	%rcx, (%rdi)
    addq	$16, %rsp
    retq

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
