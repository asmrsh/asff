    .att_syntax
    .file	"bad_inline_asm_register.8ff246228f18f92e-cgu.0"
    .section	.text.asff_bad_inline_asm_register,"ax",@progbits
    .globl	asff_bad_inline_asm_register
    .p2align 4
    .type	asff_bad_inline_asm_register,@function
asff_bad_inline_asm_register:
    .cfi_startproc
    #APP

    movq	%rdi, %rax

    #NO_APP
    retq
.Lfunc_end0:
    .size	asff_bad_inline_asm_register, .Lfunc_end0-asff_bad_inline_asm_register
    .cfi_endproc

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
