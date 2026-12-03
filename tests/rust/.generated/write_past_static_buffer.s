    .att_syntax
    .file	"write_past_static_buffer.e6f1a8b1ed38237-cgu.0"



    .bss
small_buf:
    .zero	16
    .text
    .globl	asff_write_past_static_buffer
asff_write_past_static_buffer:
    movq	%rdi, small_buf+12(%rip)
    retq

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
