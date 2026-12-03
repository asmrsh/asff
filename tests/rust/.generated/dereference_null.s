    .att_syntax
    .file	"dereference_null.f222669aee22192-cgu.0"



    .text
    .globl	asff_dereference_null
asff_dereference_null:
    xorl	%eax, %eax
    movq	(%rax), %rdx
    retq

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
