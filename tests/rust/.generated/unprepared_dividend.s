    .att_syntax
    .file	"unprepared_dividend.92bbda7717f84d44-cgu.0"



    .text
    .globl	asff_unprepared_dividend
asff_unprepared_dividend:
    movq	%rdi, %rax
    divq	%rsi
    retq

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
