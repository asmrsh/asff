    .att_syntax
    .file	"two_mutable_borrows.56917760be642342-cgu.0"
    .section	.text.asff_two_mutable_borrows,"ax",@progbits
    .globl	asff_two_mutable_borrows
    .p2align 4
    .type	asff_two_mutable_borrows,@function
asff_two_mutable_borrows:
    .cfi_startproc
    movl	(%rdi), %eax
    movl	4(%rdi), %ecx
    leal	(%rax,%rcx), %edx
    sarl	$31, %edx
    addl	$-2147483648, %edx
    addl	%ecx, %eax
    cmovol	%edx, %eax
    movl	%eax, (%rdi)
    retq
.Lfunc_end0:
    .size	asff_two_mutable_borrows, .Lfunc_end0-asff_two_mutable_borrows
    .cfi_endproc

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
