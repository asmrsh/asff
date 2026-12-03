    .att_syntax
    .file	"native_non_escaping_local.88ab2d2f9f9c264c-cgu.0"
    .section	.text.asff_native_non_escaping_local,"ax",@progbits
    .globl	asff_native_non_escaping_local
    .p2align 4
    .type	asff_native_non_escaping_local,@function
asff_native_non_escaping_local:
    .cfi_startproc
    movq	%rdi, -8(%rsp)
    leaq	-8(%rsp), %rax
    movq	%rax, -16(%rsp)
    leaq	-16(%rsp), %rax
    #APP
    #NO_APP
    movq	-16(%rsp), %rax
    movq	(%rax), %rax
    retq
.Lfunc_end0:
    .size	asff_native_non_escaping_local, .Lfunc_end0-asff_native_non_escaping_local
    .cfi_endproc

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
