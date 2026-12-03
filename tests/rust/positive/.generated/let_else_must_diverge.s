    .att_syntax
    .file	"let_else_must_diverge.41c2d1829b6219bd-cgu.0"
    .section	.text.asff_let_else_must_diverge,"ax",@progbits
    .globl	asff_let_else_must_diverge
    .p2align 4
    .type	asff_let_else_must_diverge,@function
asff_let_else_must_diverge:
    .cfi_startproc
    movl	%esi, %eax
    testl	%edi, %edi
    cmovel	%edi, %eax
    retq
.Lfunc_end0:
    .size	asff_let_else_must_diverge, .Lfunc_end0-asff_let_else_must_diverge
    .cfi_endproc

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
