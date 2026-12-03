    .att_syntax
    .file	"native_wrapping_arithmetic.a5899fced469786a-cgu.0"
    .section	.text.asff_native_wrapping_arithmetic,"ax",@progbits
    .globl	asff_native_wrapping_arithmetic
    .p2align 4
    .type	asff_native_wrapping_arithmetic,@function
asff_native_wrapping_arithmetic:
    .cfi_startproc
    leaq	(%rdi,%rsi), %rax
    retq
.Lfunc_end0:
    .size	asff_native_wrapping_arithmetic, .Lfunc_end0-asff_native_wrapping_arithmetic
    .cfi_endproc

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
