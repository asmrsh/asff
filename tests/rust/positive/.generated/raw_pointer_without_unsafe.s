    .att_syntax
    .file	"raw_pointer_without_unsafe.9231c3c937909054-cgu.0"
    .section	.text.asff_raw_pointer_without_unsafe,"ax",@progbits
    .globl	asff_raw_pointer_without_unsafe
    .p2align 4
    .type	asff_raw_pointer_without_unsafe,@function
asff_raw_pointer_without_unsafe:
    .cfi_startproc
    movzbl	(%rdi), %eax
    retq
.Lfunc_end0:
    .size	asff_raw_pointer_without_unsafe, .Lfunc_end0-asff_raw_pointer_without_unsafe
    .cfi_endproc

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
