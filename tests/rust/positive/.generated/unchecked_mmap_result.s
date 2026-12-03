    .att_syntax
    .file	"unchecked_mmap_result.603967317dcad6d2-cgu.0"



    .text
    .globl	asff_unchecked_mmap_result
asff_unchecked_mmap_result:
    xorl	%edi, %edi
    movl	$4096, %esi
    movl	$3, %edx
    movl	$34, %r10d
    movq	$-1, %r8
    xorl	%r9d, %r9d
    movl	$9, %eax
    syscall
    cmpq	$-4095, %rax
    jae	.Lmap_error
    movq	(%rax), %rdx
.Lmap_error:
    retq

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
