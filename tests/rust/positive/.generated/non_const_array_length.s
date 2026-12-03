    .att_syntax
    .file	"non_const_array_length.60edd09442a9b0c7-cgu.0"
    .section	.text.asff_non_const_array_length,"ax",@progbits
    .globl	asff_non_const_array_length
    .p2align 4
    .type	asff_non_const_array_length,@function
asff_non_const_array_length:
    .cfi_startproc
    pushq	%r15
    .cfi_def_cfa_offset 16
    pushq	%r14
    .cfi_def_cfa_offset 24
    pushq	%rbx
    .cfi_def_cfa_offset 32
    .cfi_offset %rbx, -32
    .cfi_offset %r14, -24
    .cfi_offset %r15, -16
    movq	%rsi, %rbx
    testq	%rsi, %rsi
    js	.LBB0_1
    movq	%rdi, %r14
    je	.LBB0_4
    callq	*_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2@GOTPCREL(%rip)
    movl	$1, %r15d
    movl	$1, %esi
    movq	%rbx, %rdi
    callq	*_RNvCs5WqGp7zLRnA_7___rustc19___rust_alloc_zeroed@GOTPCREL(%rip)
    testq	%rax, %rax
    jne	.LBB0_6
    jmp	.LBB0_2
.LBB0_4:
    movl	$1, %eax
.LBB0_6:
    movq	%rbx, (%r14)
    movq	%rax, 8(%r14)
    movq	%rbx, 16(%r14)
    movq	%r14, %rax
    popq	%rbx
    .cfi_def_cfa_offset 24
    popq	%r14
    .cfi_def_cfa_offset 16
    popq	%r15
    .cfi_def_cfa_offset 8
    retq
.LBB0_1:
    .cfi_def_cfa_offset 32
    xorl	%r15d, %r15d
.LBB0_2:
    movq	%r15, %rdi
    movq	%rbx, %rsi
    callq	*_RNvNtCs3BN1jqgSbDf_5alloc7raw_vec12handle_error@GOTPCREL(%rip)
.Lfunc_end0:
    .size	asff_non_const_array_length, .Lfunc_end0-asff_non_const_array_length
    .cfi_endproc

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
