    .att_syntax
    .file	"read_after_unmap.465d8527bcce9845-cgu.0"



    .text
    .globl	asff_read_after_unmap
asff_read_after_unmap:
    pushq	%r12
    movq	%rdi, %r12
    movq	%r12, %rdi
    movq	$4096, %rsi
    movq	$11, %rax
    syscall
    movq	8(%r12), %rax
    popq	%r12
    retq

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
