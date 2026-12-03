    .att_syntax
    .file	"wrong_argument_count.36e491aba0d5c82d-cgu.0"
    .section	.text.asff_wrong_argument_count,"ax",@progbits
    .globl	asff_wrong_argument_count
    .p2align 4
    .type	asff_wrong_argument_count,@function
asff_wrong_argument_count:
    .cfi_startproc
    addb	$3, %dil
    movzbl	%dil, %ecx
    movl	$255, %eax
    cmovael	%ecx, %eax
    retq
.Lfunc_end0:
    .size	asff_wrong_argument_count, .Lfunc_end0-asff_wrong_argument_count
    .cfi_endproc

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
