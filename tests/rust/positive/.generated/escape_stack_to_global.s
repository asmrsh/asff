    .att_syntax
    .file	"escape_stack_to_global.d3ee35acae665e6d-cgu.0"



    .bss
g_ptr:
    .zero	8
    .text
    .globl	asff_escape_stack_to_global
asff_escape_stack_to_global:
    subq	$16, %rsp
    movq	%rdi, 8(%rsp)
    movq	8(%rsp), %rax
    movq	%rax, g_ptr(%rip)
    movl	$1, %eax
    addq	$16, %rsp
    retq

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
