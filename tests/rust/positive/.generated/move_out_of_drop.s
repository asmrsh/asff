    .att_syntax
    .file	"move_out_of_drop.26a3e8bd5787703e-cgu.0"
    .section	.text.asff_move_out_of_drop,"ax",@progbits
    .globl	asff_move_out_of_drop
    .p2align 4
    .type	asff_move_out_of_drop,@function
asff_move_out_of_drop:
    .cfi_startproc
    movq	%rdi, %rax
    movq	16(%rsi), %rcx
    movq	%rcx, 16(%rdi)
    movups	(%rsi), %xmm0
    movups	%xmm0, (%rdi)
    retq
.Lfunc_end0:
    .size	asff_move_out_of_drop, .Lfunc_end0-asff_move_out_of_drop
    .cfi_endproc

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
