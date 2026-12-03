    .att_syntax
    .file	"native_escape_local_pointer.fd600f4dd6bdb599-cgu.0"
    .section	.text.asff_native_escape_local_pointer,"ax",@progbits
    .globl	asff_native_escape_local_pointer
    .p2align 4
    .type	asff_native_escape_local_pointer,@function
asff_native_escape_local_pointer:
    .cfi_startproc
    movq	$7, -8(%rsp)
    leaq	-8(%rsp), %rax
    movq	%rax, -16(%rsp)
    leaq	-16(%rsp), %rax
    #APP
    #NO_APP
    movq	-16(%rsp), %rax
    movq	(%rax), %rax
    retq
.Lfunc_end0:
    .size	asff_native_escape_local_pointer, .Lfunc_end0-asff_native_escape_local_pointer
    .cfi_endproc

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
