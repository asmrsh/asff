    .att_syntax
    .file	"write_readonly_data.8b25c26ccb5af606-cgu.0"



    .data
writable_byte:
    .byte	0
    .text
    .globl	asff_write_readonly_data
asff_write_readonly_data:
    movb	$144, writable_byte(%rip)
    retq

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
