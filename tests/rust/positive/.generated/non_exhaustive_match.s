    .att_syntax
    .file	"non_exhaustive_match.e64f8ff062053f83-cgu.0"
    .section	.text.asff_non_exhaustive_match,"ax",@progbits
    .globl	asff_non_exhaustive_match
    .p2align 4
    .type	asff_non_exhaustive_match,@function
asff_non_exhaustive_match:
    .cfi_startproc
    movl	%esi, %eax
    testl	%edi, %edi
    cmovel	%edi, %eax
    retq
.Lfunc_end0:
    .size	asff_non_exhaustive_match, .Lfunc_end0-asff_non_exhaustive_match
    .cfi_endproc

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
