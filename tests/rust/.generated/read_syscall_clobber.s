    .att_syntax
    .file	"read_syscall_clobber.3253fe3dffdcc52a-cgu.0"



    .text
    .globl	asff_read_syscall_clobber
asff_read_syscall_clobber:
    movq	$39, %rax
    syscall
    movq	%rcx, %rax
    retq

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
