    .att_syntax
    .file	"non_primitive_cast.87de01a2a2edc865-cgu.0"
    .section	.text.asff_non_primitive_cast,"ax",@progbits
    .globl	asff_non_primitive_cast
    .p2align 4
    .type	asff_non_primitive_cast,@function
asff_non_primitive_cast:
    .cfi_startproc
    pushq	%r15
    .cfi_def_cfa_offset 16
    pushq	%r14
    .cfi_def_cfa_offset 24
    pushq	%r13
    .cfi_def_cfa_offset 32
    pushq	%r12
    .cfi_def_cfa_offset 40
    pushq	%rbx
    .cfi_def_cfa_offset 48
    subq	$16, %rsp
    .cfi_def_cfa_offset 64
    .cfi_offset %rbx, -48
    .cfi_offset %r12, -40
    .cfi_offset %r13, -32
    .cfi_offset %r14, -24
    .cfi_offset %r15, -16
    movl	%esi, %eax
    movq	%rdi, %rbx
    leaq	13(%rsp), %rsi
    movl	$3, %edx
    movl	%eax, %edi
    callq	*_RNvMs0_NtNtNtCs8uuN1nrGffB_4core3fmt3num3imph4__fmt@GOTPCREL(%rip)
    movq	%rdx, %r14
    testq	%rdx, %rdx
    js	.LBB0_1
    je	.LBB0_4
    movq	%rax, %r15
    callq	*_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2@GOTPCREL(%rip)
    movl	$1, %r13d
    movl	$1, %esi
    movq	%r14, %rdi
    callq	*_RNvCs5WqGp7zLRnA_7___rustc12___rust_alloc@GOTPCREL(%rip)
    testq	%rax, %rax
    je	.LBB0_2
    movq	%rax, %r12
    movq	%rax, %rdi
    movq	%r15, %rsi
    movq	%r14, %rdx
    callq	*memcpy@GOTPCREL(%rip)
    jmp	.LBB0_7
.LBB0_4:
    movl	$1, %r12d
.LBB0_7:
    movq	%r14, (%rbx)
    movq	%r12, 8(%rbx)
    movq	%r14, 16(%rbx)
    movq	%rbx, %rax
    addq	$16, %rsp
    .cfi_def_cfa_offset 48
    popq	%rbx
    .cfi_def_cfa_offset 40
    popq	%r12
    .cfi_def_cfa_offset 32
    popq	%r13
    .cfi_def_cfa_offset 24
    popq	%r14
    .cfi_def_cfa_offset 16
    popq	%r15
    .cfi_def_cfa_offset 8
    retq
.LBB0_1:
    .cfi_def_cfa_offset 64
    xorl	%r13d, %r13d
.LBB0_2:
    movq	%r13, %rdi
    movq	%r14, %rsi
    callq	*_RNvNtCs3BN1jqgSbDf_5alloc7raw_vec12handle_error@GOTPCREL(%rip)
.Lfunc_end0:
    .size	asff_non_primitive_cast, .Lfunc_end0-asff_non_primitive_cast
    .cfi_endproc

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
