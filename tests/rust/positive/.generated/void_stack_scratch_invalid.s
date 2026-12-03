    .att_syntax
    .file	"void_stack_scratch_invalid.87a51d3614f3c8af-cgu.0"
    .section	.text.asff_void_stack_scratch,"ax",@progbits
    .globl	asff_void_stack_scratch
    .p2align 4
    .type	asff_void_stack_scratch,@function
asff_void_stack_scratch:
    .cfi_startproc
    movq	%rdi, -8(%rsp)
    leaq	-8(%rsp), %rax
    movq	%rax, -16(%rsp)
    leaq	-16(%rsp), %rax
    #APP
    #NO_APP
    movq	-16(%rsp), %rax
    retq
.Lfunc_end0:
    .size	asff_void_stack_scratch, .Lfunc_end0-asff_void_stack_scratch
    .cfi_endproc

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
