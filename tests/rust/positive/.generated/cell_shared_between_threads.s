    .att_syntax
    .file	"cell_shared_between_threads.c2e41737dcad85ac-cgu.0"
    .section	.text.asff_cell_shared_between_threads,"ax",@progbits
    .globl	asff_cell_shared_between_threads
    .p2align 4
    .type	asff_cell_shared_between_threads,@function
asff_cell_shared_between_threads:
    .cfi_startproc
    pushq	%rax
    .cfi_def_cfa_offset 16
    callq	*_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2@GOTPCREL(%rip)
    movl	$24, %edi
    movl	$8, %esi
    callq	*_RNvCs5WqGp7zLRnA_7___rustc12___rust_alloc@GOTPCREL(%rip)
    testq	%rax, %rax
    je	.LBB0_2
    movq	$1, (%rax)
    movq	$1, 8(%rax)
    movl	$0, 16(%rax)
    popq	%rcx
    .cfi_def_cfa_offset 8
    retq
.LBB0_2:
    .cfi_def_cfa_offset 16
    movl	$8, %edi
    movl	$24, %esi
    callq	*_RNvNtCs3BN1jqgSbDf_5alloc5alloc18handle_alloc_error@GOTPCREL(%rip)
.Lfunc_end0:
    .size	asff_cell_shared_between_threads, .Lfunc_end0-asff_cell_shared_between_threads
    .cfi_endproc

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
