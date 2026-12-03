    .att_syntax
    .file	"writable_executable_mapping.a58e703b23b8a98b-cgu.0"



    .text
    .globl	asff_writable_executable_mapping
asff_writable_executable_mapping:
    xorl	%edi, %edi
    movq	$4096, %rsi
    movq	$7, %rdx
    movq	$34, %r10
    movq	$-1, %r8
    xorl	%r9d, %r9d
    movq	$9, %rax
    syscall
    retq

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
