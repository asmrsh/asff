    .att_syntax
    .file	"unsafe_function_body_op.b8af17f3ac8e5575-cgu.0"
    .section	.text.asff_unsafe_function_body_op,"ax",@progbits
    .globl	asff_unsafe_function_body_op
    .p2align 4
    .type	asff_unsafe_function_body_op,@function
asff_unsafe_function_body_op:
    .cfi_startproc
    movzbl	(%rdi), %eax
    retq
.Lfunc_end0:
    .size	asff_unsafe_function_body_op, .Lfunc_end0-asff_unsafe_function_body_op
    .cfi_endproc

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
