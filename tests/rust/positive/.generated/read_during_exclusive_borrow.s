    .att_syntax
    .file	"read_during_exclusive_borrow.b2fc39297123ff5f-cgu.0"
    .section	.text.asff_read_during_exclusive_borrow,"ax",@progbits
    .globl	asff_read_during_exclusive_borrow
    .p2align 4
    .type	asff_read_during_exclusive_borrow,@function
asff_read_during_exclusive_borrow:
    .cfi_startproc
    movl	(%rdi), %eax
    incl	%eax
    movl	$2147483647, %ecx
    cmovnol	%eax, %ecx
    movl	%ecx, (%rdi)
    retq
.Lfunc_end0:
    .size	asff_read_during_exclusive_borrow, .Lfunc_end0-asff_read_during_exclusive_borrow
    .cfi_endproc

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
