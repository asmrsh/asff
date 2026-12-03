    .att_syntax
    .file	"refutable_let_pattern.f216f243861c3aa7-cgu.0"
    .section	.text.asff_refutable_let_pattern,"ax",@progbits
    .globl	asff_refutable_let_pattern
    .p2align 4
    .type	asff_refutable_let_pattern,@function
asff_refutable_let_pattern:
    .cfi_startproc
    movl	%esi, %eax
    testl	%edi, %edi
    cmovel	%edi, %eax
    retq
.Lfunc_end0:
    .size	asff_refutable_let_pattern, .Lfunc_end0-asff_refutable_let_pattern
    .cfi_endproc

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
