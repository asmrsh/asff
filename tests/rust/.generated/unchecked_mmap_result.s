    .att_syntax
    .file	"unchecked_mmap_result.603967317dcad6d2-cgu.0"



    .text
    .globl	asff_unchecked_mmap_result
asff_unchecked_mmap_result:
    movq	$9, %rax
    syscall
    movq	(%rax), %rdx
    retq

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
