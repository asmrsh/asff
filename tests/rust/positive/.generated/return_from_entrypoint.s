    .att_syntax
    .file	"return_from_entrypoint.206cbb5468112748-cgu.0"



    .text
    .globl	_start
_start:
    xorl	%edi, %edi
    movl	$60, %eax
    syscall
    ud2

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
