    .att_syntax
    .file	"wrong_generic_arity.261eebab94293826-cgu.0"
    .section	.text.asff_wrong_generic_arity,"ax",@progbits
    .globl	asff_wrong_generic_arity
    .p2align 4
    .type	asff_wrong_generic_arity,@function
asff_wrong_generic_arity:
    .cfi_startproc
    pushq	%rbp
    .cfi_def_cfa_offset 16
    pushq	%rbx
    .cfi_def_cfa_offset 24
    pushq	%rax
    .cfi_def_cfa_offset 32
    .cfi_offset %rbx, -24
    .cfi_offset %rbp, -16
    movl	%esi, %ebp
    movq	%rdi, %rbx
    callq	*_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2@GOTPCREL(%rip)
    movl	$1, %edi
    movl	$1, %esi
    callq	*_RNvCs5WqGp7zLRnA_7___rustc12___rust_alloc@GOTPCREL(%rip)
    testq	%rax, %rax
    je	.LBB0_2
    movb	%bpl, (%rax)
    movq	$1, (%rbx)
    movq	%rax, 8(%rbx)
    movq	$1, 16(%rbx)
    movq	%rbx, %rax
    addq	$8, %rsp
    .cfi_def_cfa_offset 24
    popq	%rbx
    .cfi_def_cfa_offset 16
    popq	%rbp
    .cfi_def_cfa_offset 8
    retq
.LBB0_2:
    .cfi_def_cfa_offset 32
    movl	$1, %edi
    movl	$1, %esi
    callq	*_RNvNtCs3BN1jqgSbDf_5alloc5alloc18handle_alloc_error@GOTPCREL(%rip)
.Lfunc_end0:
    .size	asff_wrong_generic_arity, .Lfunc_end0-asff_wrong_generic_arity
    .cfi_endproc

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
