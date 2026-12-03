    .att_syntax
    .file	"function_fallthrough.a910c50f405aeb32-cgu.0"



    .text
    .globl	asff_fn_a
asff_fn_a:
    movq	$1, %rax
    retq
    .globl	asff_fn_b
asff_fn_b:
    movq	$2, %rax
    retq

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
