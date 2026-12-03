    .att_syntax
    .file	"invalid_operand_width.79aed5108a0e0f9f-cgu.0"
    .section	.text.asff_invalid_operand_width,"ax",@progbits
    .globl	asff_invalid_operand_width
    .p2align 4
    .type	asff_invalid_operand_width,@function
asff_invalid_operand_width:
    .cfi_startproc
    #APP

    movl	%edi, %eax

    #NO_APP
    retq
.Lfunc_end0:
    .size	asff_invalid_operand_width, .Lfunc_end0-asff_invalid_operand_width
    .cfi_endproc

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
