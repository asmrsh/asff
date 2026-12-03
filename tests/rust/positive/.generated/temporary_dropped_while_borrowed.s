    .att_syntax
    .file	"temporary_dropped_while_borrowed.464f87c26f963b66-cgu.0"
    .section	.text.asff_temporary_dropped_while_borrowed,"ax",@progbits
    .globl	asff_temporary_dropped_while_borrowed
    .p2align 4
    .type	asff_temporary_dropped_while_borrowed,@function
asff_temporary_dropped_while_borrowed:
    .cfi_startproc
    pushq	%rbx
    .cfi_def_cfa_offset 16
    subq	$16, %rsp
    .cfi_def_cfa_offset 32
    .cfi_offset %rbx, -16
    callq	*_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2@GOTPCREL(%rip)
    movl	$11, %edi
    movl	$1, %esi
    callq	*_RNvCs5WqGp7zLRnA_7___rustc12___rust_alloc@GOTPCREL(%rip)
    testq	%rax, %rax
    je	.LBB0_2
    movabsq	$7596496649626544243, %rcx
    movq	%rcx, (%rax)
    movl	$1684371049, 7(%rax)
    movq	%rax, (%rsp)
    movq	$11, 8(%rsp)
    movq	%rsp, %rcx
    #APP
    #NO_APP
    movq	8(%rsp), %rbx
    movl	$11, %esi
    movl	$1, %edx
    movq	%rax, %rdi
    callq	*_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc@GOTPCREL(%rip)
    movq	%rbx, %rax
    addq	$16, %rsp
    .cfi_def_cfa_offset 16
    popq	%rbx
    .cfi_def_cfa_offset 8
    retq
.LBB0_2:
    .cfi_def_cfa_offset 32
    movl	$1, %edi
    movl	$11, %esi
    callq	*_RNvNtCs3BN1jqgSbDf_5alloc7raw_vec12handle_error@GOTPCREL(%rip)
.Lfunc_end0:
    .size	asff_temporary_dropped_while_borrowed, .Lfunc_end0-asff_temporary_dropped_while_borrowed
    .cfi_endproc

    .type	.Lanon.86d522d45e97b4d8957ac1b877826b23.0,@object
    .section	.rodata..Lanon.86d522d45e97b4d8957ac1b877826b23.0,"a",@progbits
.Lanon.86d522d45e97b4d8957ac1b877826b23.0:
    .ascii	"short-lived"
    .size	.Lanon.86d522d45e97b4d8957ac1b877826b23.0, 11

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
