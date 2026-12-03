    .att_syntax
    .file	"guard_across_await.f4a41c8e5e0b9672-cgu.0"
    .section	.text.asff_guard_across_await,"ax",@progbits
    .globl	asff_guard_across_await
    .p2align 4
    .type	asff_guard_across_await,@function
asff_guard_across_await:
    .cfi_startproc
    movq	%rdi, %rax
    movq	%rsi, (%rdi)
    movb	$0, 9(%rdi)
    retq
.Lfunc_end0:
    .size	asff_guard_across_await, .Lfunc_end0-asff_guard_across_await
    .cfi_endproc

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
