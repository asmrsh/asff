    .att_syntax
    .file	"break_outside_loop.e09362e120635f23-cgu.0"
    .section	.text.asff_break_outside_loop,"ax",@progbits
    .globl	asff_break_outside_loop
    .p2align 4
    .type	asff_break_outside_loop,@function
asff_break_outside_loop:
    .cfi_startproc
    xorl	%eax, %eax
    testq	%rsi, %rsi
    je	.LBB0_4
    .p2align	4
.LBB0_1:
    cmpb	$0, (%rdi,%rax)
    je	.LBB0_4
    incq	%rax
    cmpq	%rax, %rsi
    jne	.LBB0_1
    movq	%rsi, %rax
.LBB0_4:
    retq
.Lfunc_end0:
    .size	asff_break_outside_loop, .Lfunc_end0-asff_break_outside_loop
    .cfi_endproc

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
