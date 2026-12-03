    .att_syntax
    .file	"unclosed_conditional.5e82de0b76b8fec7-cgu.0"


ASFF_FIXTURE_MARKER = 1


    .section	.text.asff_unclosed_conditional,"ax",@progbits
    .globl	asff_unclosed_conditional
    .p2align 4
    .type	asff_unclosed_conditional,@function
asff_unclosed_conditional:
    .cfi_startproc
    movb	$1, %al
    retq
.Lfunc_end0:
    .size	asff_unclosed_conditional, .Lfunc_end0-asff_unclosed_conditional
    .cfi_endproc

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
