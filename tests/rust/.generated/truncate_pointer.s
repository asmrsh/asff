    .att_syntax
    .file	"truncate_pointer.2dfa8d8cae0ca225-cgu.0"



    .bss
buf_t53:
    .zero	64
    .text
    .globl	asff_truncate_pointer
asff_truncate_pointer:
    leaq	buf_t53(%rip), %rax
    movl	%eax, %edi
    movq	(%rdi), %rax
    retq

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
