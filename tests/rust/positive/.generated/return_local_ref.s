    .att_syntax
    .file	"return_local_ref.671438f13a751807-cgu.0"
    .section	.text.asff_return_local_ref,"ax",@progbits
    .globl	asff_return_local_ref
    .p2align 4
    .type	asff_return_local_ref,@function
asff_return_local_ref:
    .cfi_startproc
    pushq	%rbx
    .cfi_def_cfa_offset 16
    .cfi_offset %rbx, -16
    movq	%rdi, %rbx
    callq	*_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2@GOTPCREL(%rip)
    movl	$5, %edi
    movl	$1, %esi
    callq	*_RNvCs5WqGp7zLRnA_7___rustc12___rust_alloc@GOTPCREL(%rip)
    testq	%rax, %rax
    je	.LBB0_2
    movb	$100, 4(%rax)
    movl	$1701738351, (%rax)
    movq	$5, (%rbx)
    movq	%rax, 8(%rbx)
    movq	$5, 16(%rbx)
    #APP
    #NO_APP
    movq	%rbx, %rax
    popq	%rbx
    .cfi_def_cfa_offset 8
    retq
.LBB0_2:
    .cfi_def_cfa_offset 16
    movl	$1, %edi
    movl	$5, %esi
    callq	*_RNvNtCs3BN1jqgSbDf_5alloc7raw_vec12handle_error@GOTPCREL(%rip)
.Lfunc_end0:
    .size	asff_return_local_ref, .Lfunc_end0-asff_return_local_ref
    .cfi_endproc

    .type	.Lanon.40d1d3c2fe083d65858a69e871fed513.0,@object
    .section	.rodata..Lanon.40d1d3c2fe083d65858a69e871fed513.0,"a",@progbits
.Lanon.40d1d3c2fe083d65858a69e871fed513.0:
    .ascii	"owned"
    .size	.Lanon.40d1d3c2fe083d65858a69e871fed513.0, 5

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
