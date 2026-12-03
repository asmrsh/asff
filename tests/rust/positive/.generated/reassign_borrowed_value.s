    .att_syntax
    .file	"reassign_borrowed_value.85f2f6a7714b6a87-cgu.0"
    .section	.text.unlikely._RINvNvMs5_NtCs3BN1jqgSbDf_5alloc7raw_vecINtB8_11RawVecInnerpE7reserve21do_reserve_and_handleNtNtBa_5alloc6GlobalECsbv0tWnGY4aF_23reassign_borrowed_value,"ax",@progbits
    .p2align 4
    .type	_RINvNvMs5_NtCs3BN1jqgSbDf_5alloc7raw_vecINtB8_11RawVecInnerpE7reserve21do_reserve_and_handleNtNtBa_5alloc6GlobalECsbv0tWnGY4aF_23reassign_borrowed_value,@function
_RINvNvMs5_NtCs3BN1jqgSbDf_5alloc7raw_vecINtB8_11RawVecInnerpE7reserve21do_reserve_and_handleNtNtBa_5alloc6GlobalECsbv0tWnGY4aF_23reassign_borrowed_value:
    .cfi_startproc
    pushq	%r14
    .cfi_def_cfa_offset 16
    pushq	%rbx
    .cfi_def_cfa_offset 24
    subq	$24, %rsp
    .cfi_def_cfa_offset 48
    .cfi_offset %rbx, -24
    .cfi_offset %r14, -16
    cmpq	$-4, %rsi
    ja	.LBB0_1
    movq	%rdi, %rbx
    addq	$3, %rsi
    movq	(%rdi), %rax
    leaq	(%rax,%rax), %rcx
    cmpq	%rsi, %rcx
    cmovaq	%rcx, %rsi
    cmpq	$9, %rsi
    movl	$8, %r14d
    cmovaeq	%rsi, %r14
    movq	8(%rdi), %rdx
    movq	%rsp, %rdi
    movq	%rax, %rsi
    movq	%r14, %rcx
    callq	_RNvMs8_NtCs3BN1jqgSbDf_5alloc7raw_vecNtB5_11RawVecInner11finish_growCsbv0tWnGY4aF_23reassign_borrowed_value
    cmpl	$1, (%rsp)
    je	.LBB0_3
    movq	8(%rsp), %rax
    movq	%rax, 8(%rbx)
    movq	%r14, (%rbx)
    addq	$24, %rsp
    .cfi_def_cfa_offset 24
    popq	%rbx
    .cfi_def_cfa_offset 16
    popq	%r14
    .cfi_def_cfa_offset 8
    retq
.LBB0_1:
    .cfi_def_cfa_offset 48
    xorl	%edi, %edi
    callq	*_RNvNtCs3BN1jqgSbDf_5alloc7raw_vec12handle_error@GOTPCREL(%rip)
.LBB0_3:
    movq	8(%rsp), %rdi
    movq	16(%rsp), %rsi
    callq	*_RNvNtCs3BN1jqgSbDf_5alloc7raw_vec12handle_error@GOTPCREL(%rip)
.Lfunc_end0:
    .size	_RINvNvMs5_NtCs3BN1jqgSbDf_5alloc7raw_vecINtB8_11RawVecInnerpE7reserve21do_reserve_and_handleNtNtBa_5alloc6GlobalECsbv0tWnGY4aF_23reassign_borrowed_value, .Lfunc_end0-_RINvNvMs5_NtCs3BN1jqgSbDf_5alloc7raw_vecINtB8_11RawVecInnerpE7reserve21do_reserve_and_handleNtNtBa_5alloc6GlobalECsbv0tWnGY4aF_23reassign_borrowed_value
    .cfi_endproc

    .section	.text.unlikely._RNvMs8_NtCs3BN1jqgSbDf_5alloc7raw_vecNtB5_11RawVecInner11finish_growCsbv0tWnGY4aF_23reassign_borrowed_value,"ax",@progbits
    .p2align 4
    .type	_RNvMs8_NtCs3BN1jqgSbDf_5alloc7raw_vecNtB5_11RawVecInner11finish_growCsbv0tWnGY4aF_23reassign_borrowed_value,@function
_RNvMs8_NtCs3BN1jqgSbDf_5alloc7raw_vecNtB5_11RawVecInner11finish_growCsbv0tWnGY4aF_23reassign_borrowed_value:
    .cfi_startproc
    pushq	%r14
    .cfi_def_cfa_offset 16
    pushq	%rbx
    .cfi_def_cfa_offset 24
    pushq	%rax
    .cfi_def_cfa_offset 32
    .cfi_offset %rbx, -24
    .cfi_offset %r14, -16
    movq	%rdi, %rbx
    testq	%rcx, %rcx
    js	.LBB1_4
    movq	%rcx, %r14
    testq	%rsi, %rsi
    je	.LBB1_5
    movq	%rdx, %rax
    movl	$1, %edx
    movq	%rax, %rdi
    movq	%r14, %rcx
    callq	*_RNvCs5WqGp7zLRnA_7___rustc14___rust_realloc@GOTPCREL(%rip)
    testq	%rax, %rax
    je	.LBB1_6
.LBB1_3:
    movq	%rax, 8(%rbx)
    movq	%r14, 16(%rbx)
    xorl	%eax, %eax
    jmp	.LBB1_8
.LBB1_4:
    movq	$0, 8(%rbx)
    jmp	.LBB1_7
.LBB1_5:
    callq	*_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2@GOTPCREL(%rip)
    movl	$1, %esi
    movq	%r14, %rdi
    callq	*_RNvCs5WqGp7zLRnA_7___rustc12___rust_alloc@GOTPCREL(%rip)
    testq	%rax, %rax
    jne	.LBB1_3
.LBB1_6:
    movq	$1, 8(%rbx)
    movq	%r14, 16(%rbx)
.LBB1_7:
    movl	$1, %eax
.LBB1_8:
    movq	%rax, (%rbx)
    addq	$8, %rsp
    .cfi_def_cfa_offset 24
    popq	%rbx
    .cfi_def_cfa_offset 16
    popq	%r14
    .cfi_def_cfa_offset 8
    retq
.Lfunc_end1:
    .size	_RNvMs8_NtCs3BN1jqgSbDf_5alloc7raw_vecNtB5_11RawVecInner11finish_growCsbv0tWnGY4aF_23reassign_borrowed_value, .Lfunc_end1-_RNvMs8_NtCs3BN1jqgSbDf_5alloc7raw_vecNtB5_11RawVecInner11finish_growCsbv0tWnGY4aF_23reassign_borrowed_value
    .cfi_endproc

    .section	.text.asff_reassign_borrowed_value,"ax",@progbits
    .globl	asff_reassign_borrowed_value
    .p2align 4
    .type	asff_reassign_borrowed_value,@function
asff_reassign_borrowed_value:
.Lfunc_begin0:
    .cfi_startproc
    .cfi_personality 155, DW.ref.rust_eh_personality
    .cfi_lsda 27, .Lexception0
    pushq	%r15
    .cfi_def_cfa_offset 16
    pushq	%r14
    .cfi_def_cfa_offset 24
    pushq	%rbx
    .cfi_def_cfa_offset 32
    .cfi_offset %rbx, -32
    .cfi_offset %r14, -24
    .cfi_offset %r15, -16
    movq	%rdi, %rbx
    movq	(%rsi), %rax
    movq	16(%rsi), %r14
    movq	$0, 16(%rsi)
    cmpq	$2, %rax
    jbe	.LBB2_2
    xorl	%eax, %eax
.LBB2_4:
    movq	8(%rsi), %rcx
    movb	$119, 2(%rcx,%rax)
    movw	$25966, (%rcx,%rax)
    addq	$3, %rax
    movq	%rax, 16(%rsi)
    movq	%rax, 24(%rbx)
    movups	(%rsi), %xmm0
    movups	%xmm0, 8(%rbx)
    movq	%r14, (%rbx)
    movq	%rbx, %rax
    popq	%rbx
    .cfi_def_cfa_offset 24
    popq	%r14
    .cfi_def_cfa_offset 16
    popq	%r15
    .cfi_def_cfa_offset 8
    retq
.LBB2_2:
    .cfi_def_cfa_offset 32
.Ltmp0:
    movq	%rsi, %r15
    movq	%rsi, %rdi
    xorl	%esi, %esi
    callq	_RINvNvMs5_NtCs3BN1jqgSbDf_5alloc7raw_vecINtB8_11RawVecInnerpE7reserve21do_reserve_and_handleNtNtBa_5alloc6GlobalECsbv0tWnGY4aF_23reassign_borrowed_value
.Ltmp1:
    movq	%r15, %rsi
    movq	16(%r15), %rax
    jmp	.LBB2_4
.LBB2_5:
.Ltmp2:
    movq	%rax, %rbx
    movq	(%r15), %rsi
    testq	%rsi, %rsi
    je	.LBB2_7
    movq	8(%r15), %rdi
    movl	$1, %edx
    callq	*_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc@GOTPCREL(%rip)
.LBB2_7:
    movq	%rbx, %rdi
    callq	_Unwind_Resume@PLT
.Lfunc_end2:
    .size	asff_reassign_borrowed_value, .Lfunc_end2-asff_reassign_borrowed_value
    .cfi_endproc
    .section	.gcc_except_table.asff_reassign_borrowed_value,"a",@progbits
    .p2align	2, 0x0
GCC_except_table2:
.Lexception0:
    .byte	255
    .byte	255
    .byte	1
    .uleb128 .Lcst_end0-.Lcst_begin0
.Lcst_begin0:
    .uleb128 .Ltmp0-.Lfunc_begin0
    .uleb128 .Ltmp1-.Ltmp0
    .uleb128 .Ltmp2-.Lfunc_begin0
    .byte	0
    .uleb128 .Ltmp1-.Lfunc_begin0
    .uleb128 .Lfunc_end2-.Ltmp1
    .byte	0
    .byte	0
.Lcst_end0:
    .p2align	2, 0x0

    .type	.Lanon.45858edefc2af580d043778808058ebf.0,@object
    .section	.rodata..Lanon.45858edefc2af580d043778808058ebf.0,"a",@progbits
.Lanon.45858edefc2af580d043778808058ebf.0:
    .ascii	"new"
    .size	.Lanon.45858edefc2af580d043778808058ebf.0, 3

    .hidden	DW.ref.rust_eh_personality
    .weak	DW.ref.rust_eh_personality
    .section	.data.DW.ref.rust_eh_personality,"awG",@progbits,DW.ref.rust_eh_personality,comdat
    .p2align	3, 0x0
    .type	DW.ref.rust_eh_personality,@object
    .size	DW.ref.rust_eh_personality, 8
DW.ref.rust_eh_personality:
    .quad	rust_eh_personality
    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
