    .att_syntax
    .file	"ambiguous_collection.6790e75a0c82698c-cgu.0"
    .section	.text.asff_ambiguous_collection,"ax",@progbits
    .globl	asff_ambiguous_collection
    .p2align 4
    .type	asff_ambiguous_collection,@function
asff_ambiguous_collection:
    .cfi_startproc
    pushq	%r14
    .cfi_def_cfa_offset 16
    pushq	%rbx
    .cfi_def_cfa_offset 24
    pushq	%rax
    .cfi_def_cfa_offset 32
    .cfi_offset %rbx, -24
    .cfi_offset %r14, -16
    movl	%esi, %r14d
    movq	%rdi, %rbx
    callq	*_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2@GOTPCREL(%rip)
    movl	$12, %edi
    movl	$4, %esi
    callq	*_RNvCs5WqGp7zLRnA_7___rustc12___rust_alloc@GOTPCREL(%rip)
    testq	%rax, %rax
    je	.LBB0_2
    movl	%r14d, (%rax)
    leal	1(%r14), %ecx
    movl	%ecx, 4(%rax)
    addl	$2, %r14d
    movl	%r14d, 8(%rax)
    movq	$3, (%rbx)
    movq	%rax, 8(%rbx)
    movq	$3, 16(%rbx)
    movq	%rbx, %rax
    addq	$8, %rsp
    .cfi_def_cfa_offset 24
    popq	%rbx
    .cfi_def_cfa_offset 16
    popq	%r14
    .cfi_def_cfa_offset 8
    retq
.LBB0_2:
    .cfi_def_cfa_offset 32
    movl	$4, %edi
    movl	$12, %esi
    callq	*_RNvNtCs3BN1jqgSbDf_5alloc7raw_vec12handle_error@GOTPCREL(%rip)
.Lfunc_end0:
    .size	asff_ambiguous_collection, .Lfunc_end0-asff_ambiguous_collection
    .cfi_endproc

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
