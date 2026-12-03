    .att_syntax
    .file	"move_out_of_shared_ref.3b53e68a4668c57a-cgu.0"
    .section	.text.asff_move_out_of_shared_ref,"ax",@progbits
    .globl	asff_move_out_of_shared_ref
    .p2align 4
    .type	asff_move_out_of_shared_ref,@function
asff_move_out_of_shared_ref:
    .cfi_startproc
    movq	8(%rdi), %rax
    movq	16(%rdi), %rdx
    retq
.Lfunc_end0:
    .size	asff_move_out_of_shared_ref, .Lfunc_end0-asff_move_out_of_shared_ref
    .cfi_endproc

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
