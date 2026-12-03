    .att_syntax
    .file	"write_past_stack_frame.dcb4a8f08f9d7258-cgu.0"



    .text
    .globl	asff_write_past_stack_frame
asff_write_past_stack_frame:
    subq	$8, %rsp
    movq	%rdi, 4(%rsp)
    addq	$8, %rsp
    retq

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
