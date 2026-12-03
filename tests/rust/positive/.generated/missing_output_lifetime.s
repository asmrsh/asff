    .att_syntax
    .file	"missing_output_lifetime.83c6567472702db9-cgu.0"
    .section	.text.asff_missing_output_lifetime,"ax",@progbits
    .globl	asff_missing_output_lifetime
    .p2align 4
    .type	asff_missing_output_lifetime,@function
asff_missing_output_lifetime:
    .cfi_startproc
    movq	%rdi, %rax
    testq	%rsi, %rsi
    cmovneq	%rsi, %rcx
    cmoveq	%rdx, %rax
    movq	%rcx, %rdx
    retq
.Lfunc_end0:
    .size	asff_missing_output_lifetime, .Lfunc_end0-asff_missing_output_lifetime
    .cfi_endproc

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
