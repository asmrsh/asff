    .att_syntax
    .file	"uncleared_direction_flag.214a50899cf2d836-cgu.0"



    .text
    .globl	asff_uncleared_direction_flag
asff_uncleared_direction_flag:
    std
    rep		movsb	(%rsi), %es:(%rdi)
    cld
    retq

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
