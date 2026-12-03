    .att_syntax
    .file	"let_else_requires_semicolon.8c7e884618a30256-cgu.0"
    .section	.text.asff_let_else_requires_semicolon,"ax",@progbits
    .globl	asff_let_else_requires_semicolon
    .p2align 4
    .type	asff_let_else_requires_semicolon,@function
asff_let_else_requires_semicolon:
    .cfi_startproc
    movl	%esi, %eax
    testl	%edi, %edi
    cmovel	%edi, %eax
    retq
.Lfunc_end0:
    .size	asff_let_else_requires_semicolon, .Lfunc_end0-asff_let_else_requires_semicolon
    .cfi_endproc

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
