    .att_syntax
    .file	"return_with_wrong_type.eeade14cc2680771-cgu.0"
    .section	.text.asff_return_with_wrong_type,"ax",@progbits
    .globl	asff_return_with_wrong_type
    .p2align 4
    .type	asff_return_with_wrong_type,@function
asff_return_with_wrong_type:
    .cfi_startproc
    xorb	$1, %dil
    movzbl	%dil, %eax
    leal	1(,%rax,2), %eax
    retq
.Lfunc_end0:
    .size	asff_return_with_wrong_type, .Lfunc_end0-asff_return_with_wrong_type
    .cfi_endproc

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
