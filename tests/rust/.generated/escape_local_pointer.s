    .att_syntax
    .file	"escape_local_pointer.5c433aaef1eceaaf-cgu.0"



    .text
    .globl	asff_escape_local_pointer
asff_escape_local_pointer:
    subq	$16, %rsp
    leaq	8(%rsp), %rax
    addq	$16, %rsp
    retq

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
