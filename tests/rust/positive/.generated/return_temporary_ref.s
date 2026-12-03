    .att_syntax
    .file	"return_temporary_ref.61d6e1b1fb15d9b0-cgu.0"
    .section	.text.asff_return_temporary_ref,"ax",@progbits
    .globl	asff_return_temporary_ref
    .p2align 4
    .type	asff_return_temporary_ref,@function
asff_return_temporary_ref:
    .cfi_startproc
    pushq	%rbx
    .cfi_def_cfa_offset 16
    .cfi_offset %rbx, -16
    movq	%rdi, %rbx
    callq	*_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2@GOTPCREL(%rip)
    movl	$12, %edi
    movl	$4, %esi
    callq	*_RNvCs5WqGp7zLRnA_7___rustc12___rust_alloc@GOTPCREL(%rip)
    testq	%rax, %rax
    je	.LBB0_2
    movabsq	$8589934593, %rcx
    movq	%rcx, (%rax)
    movl	$3, 8(%rax)
    movq	$3, (%rbx)
    movq	%rax, 8(%rbx)
    movq	$3, 16(%rbx)
    movq	%rbx, %rax
    popq	%rbx
    .cfi_def_cfa_offset 8
    retq
.LBB0_2:
    .cfi_def_cfa_offset 16
    movl	$4, %edi
    movl	$12, %esi
    callq	*_RNvNtCs3BN1jqgSbDf_5alloc5alloc18handle_alloc_error@GOTPCREL(%rip)
.Lfunc_end0:
    .size	asff_return_temporary_ref, .Lfunc_end0-asff_return_temporary_ref
    .cfi_endproc

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
