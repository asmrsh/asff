    .att_syntax
    .file	"unprepared_dividend.92bbda7717f84d44-cgu.0"



    .text
    .globl	asff_unprepared_dividend
asff_unprepared_dividend:
    movq	%rdi, %rax
    testq	%rsi, %rsi
    je	.Lzero_divisor
    xorl	%edx, %edx
    divq	%rsi
    retq
.Lzero_divisor:
    xorl	%eax, %eax
    retq

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
