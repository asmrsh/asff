    .att_syntax
    .file	"missing_syscall_number.b077f68e918438e7-cgu.0"



    .text
    .globl	asff_missing_syscall_number
asff_missing_syscall_number:
    callq	asff_helper
    syscall
    retq

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
