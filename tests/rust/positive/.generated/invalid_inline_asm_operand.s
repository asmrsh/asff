    .att_syntax
    .file	"invalid_inline_asm_operand.fa7c463738113f45-cgu.0"
    .section	.text.asff_invalid_inline_asm_operand,"ax",@progbits
    .globl	asff_invalid_inline_asm_operand
    .p2align 4
    .type	asff_invalid_inline_asm_operand,@function
asff_invalid_inline_asm_operand:
    .cfi_startproc
    #APP

    movq	%rdi, %rax

    #NO_APP
    retq
.Lfunc_end0:
    .size	asff_invalid_inline_asm_operand, .Lfunc_end0-asff_invalid_inline_asm_operand
    .cfi_endproc

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
