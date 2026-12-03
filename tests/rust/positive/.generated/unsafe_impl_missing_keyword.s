    .att_syntax
    .file	"unsafe_impl_missing_keyword.a18f0ca647609043-cgu.0"
    .section	.text._RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtB4_4cell10UnsafeCellINtNtB4_6option6OptionINtNtB4_6result6ResulthINtNtCs3BN1jqgSbDf_5alloc5boxed3BoxDNtNtB4_3any3AnyNtNtB4_6marker4SendEL_EEEEECsdRYmDwuOIiB_27unsafe_impl_missing_keyword,"ax",@progbits
    .p2align 4
    .type	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtB4_4cell10UnsafeCellINtNtB4_6option6OptionINtNtB4_6result6ResulthINtNtCs3BN1jqgSbDf_5alloc5boxed3BoxDNtNtB4_3any3AnyNtNtB4_6marker4SendEL_EEEEECsdRYmDwuOIiB_27unsafe_impl_missing_keyword,@function
_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtB4_4cell10UnsafeCellINtNtB4_6option6OptionINtNtB4_6result6ResulthINtNtCs3BN1jqgSbDf_5alloc5boxed3BoxDNtNtB4_3any3AnyNtNtB4_6marker4SendEL_EEEEECsdRYmDwuOIiB_27unsafe_impl_missing_keyword:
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
    cmpq	$0, (%rdi)
    je	.LBB0_9
    movq	8(%rdi), %rbx
    testq	%rbx, %rbx
    je	.LBB0_9
    movq	16(%rdi), %r15
    movq	(%r15), %rax
    testq	%rax, %rax
    je	.LBB0_4
.Ltmp0:
    movq	%rbx, %rdi
    callq	*%rax
.Ltmp1:
.LBB0_4:
    movq	8(%r15), %rsi
    testq	%rsi, %rsi
    je	.LBB0_9
    movq	16(%r15), %rdx
    movq	%rbx, %rdi
    popq	%rbx
    .cfi_def_cfa_offset 24
    popq	%r14
    .cfi_def_cfa_offset 16
    popq	%r15
    .cfi_def_cfa_offset 8
    jmpq	*_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc@GOTPCREL(%rip)
.LBB0_9:
    .cfi_def_cfa_offset 32
    popq	%rbx
    .cfi_def_cfa_offset 24
    popq	%r14
    .cfi_def_cfa_offset 16
    popq	%r15
    .cfi_def_cfa_offset 8
    retq
.LBB0_6:
    .cfi_def_cfa_offset 32
.Ltmp2:
    movq	%rax, %r14
    movq	8(%r15), %rsi
    testq	%rsi, %rsi
    je	.LBB0_8
    movq	16(%r15), %rdx
    movq	%rbx, %rdi
    callq	*_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc@GOTPCREL(%rip)
.LBB0_8:
    movq	%r14, %rdi
    callq	_Unwind_Resume@PLT
.Lfunc_end0:
    .size	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtB4_4cell10UnsafeCellINtNtB4_6option6OptionINtNtB4_6result6ResulthINtNtCs3BN1jqgSbDf_5alloc5boxed3BoxDNtNtB4_3any3AnyNtNtB4_6marker4SendEL_EEEEECsdRYmDwuOIiB_27unsafe_impl_missing_keyword, .Lfunc_end0-_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtB4_4cell10UnsafeCellINtNtB4_6option6OptionINtNtB4_6result6ResulthINtNtCs3BN1jqgSbDf_5alloc5boxed3BoxDNtNtB4_3any3AnyNtNtB4_6marker4SendEL_EEEEECsdRYmDwuOIiB_27unsafe_impl_missing_keyword
    .cfi_endproc
    .section	.gcc_except_table._RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtB4_4cell10UnsafeCellINtNtB4_6option6OptionINtNtB4_6result6ResulthINtNtCs3BN1jqgSbDf_5alloc5boxed3BoxDNtNtB4_3any3AnyNtNtB4_6marker4SendEL_EEEEECsdRYmDwuOIiB_27unsafe_impl_missing_keyword,"a",@progbits
    .p2align	2, 0x0
GCC_except_table0:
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
    .uleb128 .Lfunc_end0-.Ltmp1
    .byte	0
    .byte	0
.Lcst_end0:
    .p2align	2, 0x0

    .section	.text._RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtB4_6result6ResultuINtNtCs3BN1jqgSbDf_5alloc5boxed3BoxDNtNtB4_3any3AnyNtNtB4_6marker4SendEL_EEECsdRYmDwuOIiB_27unsafe_impl_missing_keyword,"ax",@progbits
    .p2align 4
    .type	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtB4_6result6ResultuINtNtCs3BN1jqgSbDf_5alloc5boxed3BoxDNtNtB4_3any3AnyNtNtB4_6marker4SendEL_EEECsdRYmDwuOIiB_27unsafe_impl_missing_keyword,@function
_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtB4_6result6ResultuINtNtCs3BN1jqgSbDf_5alloc5boxed3BoxDNtNtB4_3any3AnyNtNtB4_6marker4SendEL_EEECsdRYmDwuOIiB_27unsafe_impl_missing_keyword:
.Lfunc_begin1:
    .cfi_startproc
    .cfi_personality 155, DW.ref.rust_eh_personality
    .cfi_lsda 27, .Lexception1
    pushq	%r15
    .cfi_def_cfa_offset 16
    pushq	%r14
    .cfi_def_cfa_offset 24
    pushq	%rbx
    .cfi_def_cfa_offset 32
    .cfi_offset %rbx, -32
    .cfi_offset %r14, -24
    .cfi_offset %r15, -16
    testq	%rdi, %rdi
    je	.LBB1_8
    movq	%rsi, %r14
    movq	%rdi, %rbx
    movq	(%rsi), %rax
    testq	%rax, %rax
    je	.LBB1_3
.Ltmp3:
    movq	%rbx, %rdi
    callq	*%rax
.Ltmp4:
.LBB1_3:
    movq	8(%r14), %rsi
    testq	%rsi, %rsi
    je	.LBB1_8
    movq	16(%r14), %rdx
    movq	%rbx, %rdi
    popq	%rbx
    .cfi_def_cfa_offset 24
    popq	%r14
    .cfi_def_cfa_offset 16
    popq	%r15
    .cfi_def_cfa_offset 8
    jmpq	*_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc@GOTPCREL(%rip)
.LBB1_8:
    .cfi_def_cfa_offset 32
    popq	%rbx
    .cfi_def_cfa_offset 24
    popq	%r14
    .cfi_def_cfa_offset 16
    popq	%r15
    .cfi_def_cfa_offset 8
    retq
.LBB1_5:
    .cfi_def_cfa_offset 32
.Ltmp5:
    movq	%rax, %r15
    movq	8(%r14), %rsi
    testq	%rsi, %rsi
    je	.LBB1_7
    movq	16(%r14), %rdx
    movq	%rbx, %rdi
    callq	*_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc@GOTPCREL(%rip)
.LBB1_7:
    movq	%r15, %rdi
    callq	_Unwind_Resume@PLT
.Lfunc_end1:
    .size	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtB4_6result6ResultuINtNtCs3BN1jqgSbDf_5alloc5boxed3BoxDNtNtB4_3any3AnyNtNtB4_6marker4SendEL_EEECsdRYmDwuOIiB_27unsafe_impl_missing_keyword, .Lfunc_end1-_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtB4_6result6ResultuINtNtCs3BN1jqgSbDf_5alloc5boxed3BoxDNtNtB4_3any3AnyNtNtB4_6marker4SendEL_EEECsdRYmDwuOIiB_27unsafe_impl_missing_keyword
    .cfi_endproc
    .section	.gcc_except_table._RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtB4_6result6ResultuINtNtCs3BN1jqgSbDf_5alloc5boxed3BoxDNtNtB4_3any3AnyNtNtB4_6marker4SendEL_EEECsdRYmDwuOIiB_27unsafe_impl_missing_keyword,"a",@progbits
    .p2align	2, 0x0
GCC_except_table1:
.Lexception1:
    .byte	255
    .byte	255
    .byte	1
    .uleb128 .Lcst_end1-.Lcst_begin1
.Lcst_begin1:
    .uleb128 .Ltmp3-.Lfunc_begin1
    .uleb128 .Ltmp4-.Ltmp3
    .uleb128 .Ltmp5-.Lfunc_begin1
    .byte	0
    .uleb128 .Ltmp4-.Lfunc_begin1
    .uleb128 .Lfunc_end1-.Ltmp4
    .byte	0
    .byte	0
.Lcst_end1:
    .p2align	2, 0x0

    .section	.text._RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtB4_6result6ResultuNtNtNtB4_2io5error5ErrorEECsdRYmDwuOIiB_27unsafe_impl_missing_keyword,"ax",@progbits
    .p2align 4
    .type	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtB4_6result6ResultuNtNtNtB4_2io5error5ErrorEECsdRYmDwuOIiB_27unsafe_impl_missing_keyword,@function
_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtB4_6result6ResultuNtNtNtB4_2io5error5ErrorEECsdRYmDwuOIiB_27unsafe_impl_missing_keyword:
    .cfi_startproc
    testq	%rdi, %rdi
    je	.LBB2_4
    movl	%edi, %eax
    andl	$3, %eax
    leal	-2(%rax), %ecx
    cmpl	$2, %ecx
    jb	.LBB2_4
    testq	%rax, %rax
    je	.LBB2_4
    subq	$24, %rsp
    .cfi_def_cfa_offset 32
    decq	%rdi
    leaq	16(%rsp), %rax
    movq	%rdi, 16(%rsp)
    movb	$3, 8(%rsp)
    movq	%rax, %rdi
    callq	*_RNvXsd_NtNtCs8uuN1nrGffB_4core2io5errorNtB5_11CustomOwnerNtNtNtB9_3ops4drop4Drop4drop@GOTPCREL(%rip)
    addq	$24, %rsp
    .cfi_def_cfa_offset 8
.LBB2_4:
    retq
.Lfunc_end2:
    .size	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtB4_6result6ResultuNtNtNtB4_2io5error5ErrorEECsdRYmDwuOIiB_27unsafe_impl_missing_keyword, .Lfunc_end2-_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtB4_6result6ResultuNtNtNtB4_2io5error5ErrorEECsdRYmDwuOIiB_27unsafe_impl_missing_keyword
    .cfi_endproc

    .section	.text._RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtCs3BN1jqgSbDf_5alloc3vec3VecINtNtBG_5boxed3BoxDINtNtNtB4_3ops8function6FnOnceuEp6OutputuNtNtB4_6marker4SendEL_EEECsdRYmDwuOIiB_27unsafe_impl_missing_keyword,"ax",@progbits
    .p2align 4
    .type	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtCs3BN1jqgSbDf_5alloc3vec3VecINtNtBG_5boxed3BoxDINtNtNtB4_3ops8function6FnOnceuEp6OutputuNtNtB4_6marker4SendEL_EEECsdRYmDwuOIiB_27unsafe_impl_missing_keyword,@function
_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtCs3BN1jqgSbDf_5alloc3vec3VecINtNtBG_5boxed3BoxDINtNtNtB4_3ops8function6FnOnceuEp6OutputuNtNtB4_6marker4SendEL_EEECsdRYmDwuOIiB_27unsafe_impl_missing_keyword:
.Lfunc_begin2:
    .cfi_startproc
    .cfi_personality 155, DW.ref.rust_eh_personality
    .cfi_lsda 27, .Lexception2
    pushq	%rbp
    .cfi_def_cfa_offset 16
    pushq	%r15
    .cfi_def_cfa_offset 24
    pushq	%r14
    .cfi_def_cfa_offset 32
    pushq	%r13
    .cfi_def_cfa_offset 40
    pushq	%r12
    .cfi_def_cfa_offset 48
    pushq	%rbx
    .cfi_def_cfa_offset 56
    pushq	%rax
    .cfi_def_cfa_offset 64
    .cfi_offset %rbx, -56
    .cfi_offset %r12, -48
    .cfi_offset %r13, -40
    .cfi_offset %r14, -32
    .cfi_offset %r15, -24
    .cfi_offset %rbp, -16
    movq	%rdi, %r14
    movq	8(%rdi), %rax
    movq	%rax, (%rsp)
    movq	16(%rdi), %rax
    testq	%rax, %rax
    je	.LBB3_7
    movq	(%rsp), %rcx
    leaq	24(%rcx), %r13
    movl	$1, %ebp
    subq	%rax, %rbp
    movq	_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc@GOTPCREL(%rip), %r15
    jmp	.LBB3_2
    .p2align	4
.LBB3_6:
    addq	$16, %r13
    incq	%rbp
    cmpq	$1, %rbp
    je	.LBB3_7
.LBB3_2:
    movq	-24(%r13), %r12
    movq	-16(%r13), %rbx
    movq	(%rbx), %rax
    testq	%rax, %rax
    je	.LBB3_4
.Ltmp6:
    movq	%r12, %rdi
    callq	*%rax
.Ltmp7:
.LBB3_4:
    movq	8(%rbx), %rsi
    testq	%rsi, %rsi
    je	.LBB3_6
    movq	16(%rbx), %rdx
    movq	%r12, %rdi
    callq	*%r15
    jmp	.LBB3_6
.LBB3_7:
    movq	(%r14), %rsi
    testq	%rsi, %rsi
    je	.LBB3_19
    shlq	$4, %rsi
    movl	$8, %edx
    movq	(%rsp), %rdi
    addq	$8, %rsp
    .cfi_def_cfa_offset 56
    popq	%rbx
    .cfi_def_cfa_offset 48
    popq	%r12
    .cfi_def_cfa_offset 40
    popq	%r13
    .cfi_def_cfa_offset 32
    popq	%r14
    .cfi_def_cfa_offset 24
    popq	%r15
    .cfi_def_cfa_offset 16
    popq	%rbp
    .cfi_def_cfa_offset 8
    jmpq	*_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc@GOTPCREL(%rip)
.LBB3_19:
    .cfi_def_cfa_offset 64
    addq	$8, %rsp
    .cfi_def_cfa_offset 56
    popq	%rbx
    .cfi_def_cfa_offset 48
    popq	%r12
    .cfi_def_cfa_offset 40
    popq	%r13
    .cfi_def_cfa_offset 32
    popq	%r14
    .cfi_def_cfa_offset 24
    popq	%r15
    .cfi_def_cfa_offset 16
    popq	%rbp
    .cfi_def_cfa_offset 8
    retq
.LBB3_9:
    .cfi_def_cfa_offset 64
.Ltmp8:
    movq	%rax, %r15
    movq	8(%rbx), %rsi
    testq	%rsi, %rsi
    je	.LBB3_11
    movq	16(%rbx), %rdx
    movq	%r12, %rdi
    callq	*_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc@GOTPCREL(%rip)
.LBB3_11:
    testq	%rbp, %rbp
    je	.LBB3_15
    negq	%rbp
    .p2align	4
.LBB3_13:
    movq	-8(%r13), %rdi
    movq	(%r13), %rsi
.Ltmp9:
    callq	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtCs3BN1jqgSbDf_5alloc5boxed3BoxDINtNtNtB4_3ops8function6FnOnceuEp6OutputuNtNtB4_6marker4SendEL_EECsdRYmDwuOIiB_27unsafe_impl_missing_keyword
.Ltmp10:
    addq	$16, %r13
    decq	%rbp
    jne	.LBB3_13
.LBB3_15:
    movq	(%r14), %rsi
    testq	%rsi, %rsi
    je	.LBB3_17
    shlq	$4, %rsi
    movl	$8, %edx
    movq	(%rsp), %rdi
    callq	*_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc@GOTPCREL(%rip)
.LBB3_17:
    movq	%r15, %rdi
    callq	_Unwind_Resume@PLT
.LBB3_18:
.Ltmp11:
    callq	*_RNvNtCs8uuN1nrGffB_4core9panicking16panic_in_cleanup@GOTPCREL(%rip)
.Lfunc_end3:
    .size	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtCs3BN1jqgSbDf_5alloc3vec3VecINtNtBG_5boxed3BoxDINtNtNtB4_3ops8function6FnOnceuEp6OutputuNtNtB4_6marker4SendEL_EEECsdRYmDwuOIiB_27unsafe_impl_missing_keyword, .Lfunc_end3-_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtCs3BN1jqgSbDf_5alloc3vec3VecINtNtBG_5boxed3BoxDINtNtNtB4_3ops8function6FnOnceuEp6OutputuNtNtB4_6marker4SendEL_EEECsdRYmDwuOIiB_27unsafe_impl_missing_keyword
    .cfi_endproc
    .section	.gcc_except_table._RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtCs3BN1jqgSbDf_5alloc3vec3VecINtNtBG_5boxed3BoxDINtNtNtB4_3ops8function6FnOnceuEp6OutputuNtNtB4_6marker4SendEL_EEECsdRYmDwuOIiB_27unsafe_impl_missing_keyword,"a",@progbits
    .p2align	2, 0x0
GCC_except_table3:
.Lexception2:
    .byte	255
    .byte	155
    .uleb128 .Lttbase0-.Lttbaseref0
.Lttbaseref0:
    .byte	1
    .uleb128 .Lcst_end2-.Lcst_begin2
.Lcst_begin2:
    .uleb128 .Ltmp6-.Lfunc_begin2
    .uleb128 .Ltmp7-.Ltmp6
    .uleb128 .Ltmp8-.Lfunc_begin2
    .byte	0
    .uleb128 .Ltmp7-.Lfunc_begin2
    .uleb128 .Ltmp9-.Ltmp7
    .byte	0
    .byte	0
    .uleb128 .Ltmp9-.Lfunc_begin2
    .uleb128 .Ltmp10-.Ltmp9
    .uleb128 .Ltmp11-.Lfunc_begin2
    .byte	1
    .uleb128 .Ltmp10-.Lfunc_begin2
    .uleb128 .Lfunc_end3-.Ltmp10
    .byte	0
    .byte	0
.Lcst_end2:
    .byte	127
    .byte	0
    .p2align	2, 0x0
.Lttbase0:
    .byte	0
    .p2align	2, 0x0

    .section	.text._RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtCs3BN1jqgSbDf_5alloc5boxed3BoxDINtNtNtB4_3ops8function6FnOnceuEp6OutputuNtNtB4_6marker4SendEL_EECsdRYmDwuOIiB_27unsafe_impl_missing_keyword,"ax",@progbits
    .p2align 4
    .type	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtCs3BN1jqgSbDf_5alloc5boxed3BoxDINtNtNtB4_3ops8function6FnOnceuEp6OutputuNtNtB4_6marker4SendEL_EECsdRYmDwuOIiB_27unsafe_impl_missing_keyword,@function
_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtCs3BN1jqgSbDf_5alloc5boxed3BoxDINtNtNtB4_3ops8function6FnOnceuEp6OutputuNtNtB4_6marker4SendEL_EECsdRYmDwuOIiB_27unsafe_impl_missing_keyword:
.Lfunc_begin3:
    .cfi_startproc
    .cfi_personality 155, DW.ref.rust_eh_personality
    .cfi_lsda 27, .Lexception3
    pushq	%r15
    .cfi_def_cfa_offset 16
    pushq	%r14
    .cfi_def_cfa_offset 24
    pushq	%rbx
    .cfi_def_cfa_offset 32
    .cfi_offset %rbx, -32
    .cfi_offset %r14, -24
    .cfi_offset %r15, -16
    movq	%rsi, %r14
    movq	%rdi, %rbx
    movq	(%rsi), %rax
    testq	%rax, %rax
    je	.LBB4_2
.Ltmp12:
    movq	%rbx, %rdi
    callq	*%rax
.Ltmp13:
.LBB4_2:
    movq	8(%r14), %rsi
    testq	%rsi, %rsi
    je	.LBB4_3
    movq	16(%r14), %rdx
    movq	%rbx, %rdi
    popq	%rbx
    .cfi_def_cfa_offset 24
    popq	%r14
    .cfi_def_cfa_offset 16
    popq	%r15
    .cfi_def_cfa_offset 8
    jmpq	*_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc@GOTPCREL(%rip)
.LBB4_3:
    .cfi_def_cfa_offset 32
    popq	%rbx
    .cfi_def_cfa_offset 24
    popq	%r14
    .cfi_def_cfa_offset 16
    popq	%r15
    .cfi_def_cfa_offset 8
    retq
.LBB4_4:
    .cfi_def_cfa_offset 32
.Ltmp14:
    movq	%rax, %r15
    movq	8(%r14), %rsi
    testq	%rsi, %rsi
    je	.LBB4_6
    movq	16(%r14), %rdx
    movq	%rbx, %rdi
    callq	*_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc@GOTPCREL(%rip)
.LBB4_6:
    movq	%r15, %rdi
    callq	_Unwind_Resume@PLT
.Lfunc_end4:
    .size	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtCs3BN1jqgSbDf_5alloc5boxed3BoxDINtNtNtB4_3ops8function6FnOnceuEp6OutputuNtNtB4_6marker4SendEL_EECsdRYmDwuOIiB_27unsafe_impl_missing_keyword, .Lfunc_end4-_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtCs3BN1jqgSbDf_5alloc5boxed3BoxDINtNtNtB4_3ops8function6FnOnceuEp6OutputuNtNtB4_6marker4SendEL_EECsdRYmDwuOIiB_27unsafe_impl_missing_keyword
    .cfi_endproc
    .section	.gcc_except_table._RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtCs3BN1jqgSbDf_5alloc5boxed3BoxDINtNtNtB4_3ops8function6FnOnceuEp6OutputuNtNtB4_6marker4SendEL_EECsdRYmDwuOIiB_27unsafe_impl_missing_keyword,"a",@progbits
    .p2align	2, 0x0
GCC_except_table4:
.Lexception3:
    .byte	255
    .byte	255
    .byte	1
    .uleb128 .Lcst_end3-.Lcst_begin3
.Lcst_begin3:
    .uleb128 .Ltmp12-.Lfunc_begin3
    .uleb128 .Ltmp13-.Ltmp12
    .uleb128 .Ltmp14-.Lfunc_begin3
    .byte	0
    .uleb128 .Ltmp13-.Lfunc_begin3
    .uleb128 .Lfunc_end4-.Ltmp13
    .byte	0
    .byte	0
.Lcst_end3:
    .p2align	2, 0x0

    .section	.text._RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtNtCsh0g7Hz38UNf_3std6thread9lifecycle6PackethEECsdRYmDwuOIiB_27unsafe_impl_missing_keyword,"ax",@progbits
    .p2align 4
    .type	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtNtCsh0g7Hz38UNf_3std6thread9lifecycle6PackethEECsdRYmDwuOIiB_27unsafe_impl_missing_keyword,@function
_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtNtCsh0g7Hz38UNf_3std6thread9lifecycle6PackethEECsdRYmDwuOIiB_27unsafe_impl_missing_keyword:
.Lfunc_begin4:
    .cfi_startproc
    .cfi_personality 155, DW.ref.rust_eh_personality
    .cfi_lsda 27, .Lexception4
    pushq	%rbp
    .cfi_def_cfa_offset 16
    pushq	%r15
    .cfi_def_cfa_offset 24
    pushq	%r14
    .cfi_def_cfa_offset 32
    pushq	%r13
    .cfi_def_cfa_offset 40
    pushq	%r12
    .cfi_def_cfa_offset 48
    pushq	%rbx
    .cfi_def_cfa_offset 56
    subq	$24, %rsp
    .cfi_def_cfa_offset 80
    .cfi_offset %rbx, -56
    .cfi_offset %r12, -48
    .cfi_offset %r13, -40
    .cfi_offset %r14, -32
    .cfi_offset %r15, -24
    .cfi_offset %rbp, -16
    movq	%rdi, %r14
    leaq	8(%rdi), %rbx
    movq	8(%rdi), %rbp
    movq	16(%rdi), %r15
    testq	%r15, %r15
    setne	%r13b
    testq	%rbp, %rbp
    je	.LBB5_6
    testq	%r15, %r15
    je	.LBB5_6
    movq	24(%r14), %r12
    movq	(%r12), %rax
    testq	%rax, %rax
    je	.LBB5_4
.Ltmp15:
    movq	%r15, %rdi
    callq	*%rax
.Ltmp16:
.LBB5_4:
    movq	8(%r12), %rsi
    testq	%rsi, %rsi
    je	.LBB5_6
    movq	16(%r12), %rdx
    movq	%r15, %rdi
    callq	*_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc@GOTPCREL(%rip)
.LBB5_6:
    movq	$0, (%rbx)
.LBB5_7:
    movq	(%r14), %r12
    testq	%r12, %r12
    je	.LBB5_11
    andb	%r13b, %bpl
    leaq	16(%r12), %rdi
.Ltmp31:
    movzbl	%bpl, %esi
    callq	*_RNvMNtNtCsh0g7Hz38UNf_3std6thread6scopedNtB2_9ScopeData29decrement_num_running_threads@GOTPCREL(%rip)
.Ltmp32:
    lock		decq	(%r12)
    jne	.LBB5_11
    #MEMBARRIER
.Ltmp36:
    movq	%r14, %rdi
    callq	*_RNvMsn_NtCs3BN1jqgSbDf_5alloc4syncINtB5_3ArcNtNtNtCsh0g7Hz38UNf_3std6thread6scoped9ScopeDataE9drop_slowCsdRYmDwuOIiB_27unsafe_impl_missing_keyword@GOTPCREL(%rip)
.Ltmp37:
.LBB5_11:
    addq	$24, %rsp
    .cfi_def_cfa_offset 56
    popq	%rbx
    .cfi_def_cfa_offset 48
    popq	%r12
    .cfi_def_cfa_offset 40
    popq	%r13
    .cfi_def_cfa_offset 32
    popq	%r14
    .cfi_def_cfa_offset 24
    popq	%r15
    .cfi_def_cfa_offset 16
    popq	%rbp
    .cfi_def_cfa_offset 8
    retq
.LBB5_12:
    .cfi_def_cfa_offset 80
.Ltmp17:
    movq	%rax, 16(%rsp)
    movq	8(%r12), %rsi
    testq	%rsi, %rsi
    je	.LBB5_14
    movq	16(%r12), %rdx
    movq	%r15, %rdi
    callq	*_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc@GOTPCREL(%rip)
.LBB5_14:
    movq	$0, (%rbx)
.Ltmp18:
    movq	16(%rsp), %rdi
    callq	*_RNvNvNtCsh0g7Hz38UNf_3std9panicking12catch_unwind7cleanup@GOTPCREL(%rip)
    movq	%rdx, 16(%rsp)
.Ltmp19:
    movq	%rax, %r12
    testq	%rax, %rax
    je	.LBB5_7
.Ltmp21:
    leaq	.Lanon.1075f1d9c3202aaad78da59ea75c9578.4(%rip), %rsi
    leaq	15(%rsp), %rdi
    movl	$62, %edx
    callq	_RNvYNtNtNtNtCsh0g7Hz38UNf_3std3sys5stdio4unix6StderrNtNtNtCs8uuN1nrGffB_4core2io5write5Write9write_allCsdRYmDwuOIiB_27unsafe_impl_missing_keyword
.Ltmp22:
.Ltmp23:
    movq	%rax, %rdi
    callq	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtB4_6result6ResultuNtNtNtB4_2io5error5ErrorEECsdRYmDwuOIiB_27unsafe_impl_missing_keyword
.Ltmp24:
.Ltmp25:
    callq	*_RNvNtCsh0g7Hz38UNf_3std7process5abort@GOTPCREL(%rip)
.Ltmp26:
    ud2
.LBB5_23:
.Ltmp27:
    movq	%rax, %r15
.Ltmp28:
    movq	%r12, %rdi
    movq	16(%rsp), %rsi
    callq	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtB4_6result6ResultuINtNtCs3BN1jqgSbDf_5alloc5boxed3BoxDNtNtB4_3any3AnyNtNtB4_6marker4SendEL_EEECsdRYmDwuOIiB_27unsafe_impl_missing_keyword
.Ltmp29:
    movq	(%r14), %r12
    testq	%r12, %r12
    jne	.LBB5_25
    jmp	.LBB5_27
.LBB5_21:
.Ltmp30:
    callq	*_RNvNtCs8uuN1nrGffB_4core9panicking16panic_in_cleanup@GOTPCREL(%rip)
.LBB5_20:
.Ltmp20:
    callq	*_RNvNtCs8uuN1nrGffB_4core9panicking19panic_cannot_unwind@GOTPCREL(%rip)
.LBB5_30:
.Ltmp38:
    movq	%rax, %r15
    jmp	.LBB5_27
.LBB5_22:
.Ltmp33:
    movq	%rax, %r15
.LBB5_25:
    lock		decq	(%r12)
    jne	.LBB5_27
    #MEMBARRIER
.Ltmp34:
    movq	%r14, %rdi
    callq	*_RNvMsn_NtCs3BN1jqgSbDf_5alloc4syncINtB5_3ArcNtNtNtCsh0g7Hz38UNf_3std6thread6scoped9ScopeDataE9drop_slowCsdRYmDwuOIiB_27unsafe_impl_missing_keyword@GOTPCREL(%rip)
.Ltmp35:
.LBB5_27:
.Ltmp39:
    movq	%rbx, %rdi
    callq	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtB4_4cell10UnsafeCellINtNtB4_6option6OptionINtNtB4_6result6ResulthINtNtCs3BN1jqgSbDf_5alloc5boxed3BoxDNtNtB4_3any3AnyNtNtB4_6marker4SendEL_EEEEECsdRYmDwuOIiB_27unsafe_impl_missing_keyword
.Ltmp40:
    movq	%r15, %rdi
    callq	_Unwind_Resume@PLT
.LBB5_29:
.Ltmp41:
    callq	*_RNvNtCs8uuN1nrGffB_4core9panicking16panic_in_cleanup@GOTPCREL(%rip)
.Lfunc_end5:
    .size	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtNtCsh0g7Hz38UNf_3std6thread9lifecycle6PackethEECsdRYmDwuOIiB_27unsafe_impl_missing_keyword, .Lfunc_end5-_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtNtCsh0g7Hz38UNf_3std6thread9lifecycle6PackethEECsdRYmDwuOIiB_27unsafe_impl_missing_keyword
    .cfi_endproc
    .section	.gcc_except_table._RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtNtCsh0g7Hz38UNf_3std6thread9lifecycle6PackethEECsdRYmDwuOIiB_27unsafe_impl_missing_keyword,"a",@progbits
    .p2align	2, 0x0
GCC_except_table5:
.Lexception4:
    .byte	255
    .byte	155
    .uleb128 .Lttbase1-.Lttbaseref1
.Lttbaseref1:
    .byte	1
    .uleb128 .Lcst_end4-.Lcst_begin4
.Lcst_begin4:
    .uleb128 .Ltmp15-.Lfunc_begin4
    .uleb128 .Ltmp16-.Ltmp15
    .uleb128 .Ltmp17-.Lfunc_begin4
    .byte	5
    .uleb128 .Ltmp31-.Lfunc_begin4
    .uleb128 .Ltmp32-.Ltmp31
    .uleb128 .Ltmp33-.Lfunc_begin4
    .byte	0
    .uleb128 .Ltmp36-.Lfunc_begin4
    .uleb128 .Ltmp37-.Ltmp36
    .uleb128 .Ltmp38-.Lfunc_begin4
    .byte	0
    .uleb128 .Ltmp18-.Lfunc_begin4
    .uleb128 .Ltmp19-.Ltmp18
    .uleb128 .Ltmp20-.Lfunc_begin4
    .byte	1
    .uleb128 .Ltmp21-.Lfunc_begin4
    .uleb128 .Ltmp26-.Ltmp21
    .uleb128 .Ltmp27-.Lfunc_begin4
    .byte	0
    .uleb128 .Ltmp28-.Lfunc_begin4
    .uleb128 .Ltmp29-.Ltmp28
    .uleb128 .Ltmp30-.Lfunc_begin4
    .byte	1
    .uleb128 .Ltmp34-.Lfunc_begin4
    .uleb128 .Ltmp40-.Ltmp34
    .uleb128 .Ltmp41-.Lfunc_begin4
    .byte	1
    .uleb128 .Ltmp40-.Lfunc_begin4
    .uleb128 .Lfunc_end5-.Ltmp40
    .byte	0
    .byte	0
.Lcst_end4:
    .byte	127
    .byte	0
    .byte	0
    .byte	0
    .byte	1
    .byte	125
    .p2align	2, 0x0
    .long	0
.Lttbase1:
    .byte	0
    .p2align	2, 0x0

    .section	.text._RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueNCINvNtNtCsh0g7Hz38UNf_3std6thread9lifecycle15spawn_uncheckedNCNvCsdRYmDwuOIiB_27unsafe_impl_missing_keyword32asff_unsafe_impl_missing_keyword0hEs_0EB1E_,"ax",@progbits
    .p2align 4
    .type	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueNCINvNtNtCsh0g7Hz38UNf_3std6thread9lifecycle15spawn_uncheckedNCNvCsdRYmDwuOIiB_27unsafe_impl_missing_keyword32asff_unsafe_impl_missing_keyword0hEs_0EB1E_,@function
_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueNCINvNtNtCsh0g7Hz38UNf_3std6thread9lifecycle15spawn_uncheckedNCNvCsdRYmDwuOIiB_27unsafe_impl_missing_keyword32asff_unsafe_impl_missing_keyword0hEs_0EB1E_:
.Lfunc_begin5:
    .cfi_startproc
    .cfi_personality 155, DW.ref.rust_eh_personality
    .cfi_lsda 27, .Lexception5
    pushq	%r14
    .cfi_def_cfa_offset 16
    pushq	%rbx
    .cfi_def_cfa_offset 24
    pushq	%rax
    .cfi_def_cfa_offset 32
    .cfi_offset %rbx, -24
    .cfi_offset %r14, -16
    movq	%rdi, %rbx
.Ltmp42:
    callq	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueNtNtNtCsh0g7Hz38UNf_3std6thread9spawnhook15ChildSpawnHooksECsdRYmDwuOIiB_27unsafe_impl_missing_keyword
.Ltmp43:
    movq	32(%rbx), %rax
    lock		decq	(%rax)
    jne	.LBB6_6
    addq	$32, %rbx
    #MEMBARRIER
    movq	%rbx, %rdi
    addq	$8, %rsp
    .cfi_def_cfa_offset 24
    popq	%rbx
    .cfi_def_cfa_offset 16
    popq	%r14
    .cfi_def_cfa_offset 8
    jmpq	*_RNvMsn_NtCs3BN1jqgSbDf_5alloc4syncINtB5_3ArcINtNtNtCsh0g7Hz38UNf_3std6thread9lifecycle6PackethEE9drop_slowCsdRYmDwuOIiB_27unsafe_impl_missing_keyword@GOTPCREL(%rip)
.LBB6_6:
    .cfi_def_cfa_offset 32
    addq	$8, %rsp
    .cfi_def_cfa_offset 24
    popq	%rbx
    .cfi_def_cfa_offset 16
    popq	%r14
    .cfi_def_cfa_offset 8
    retq
.LBB6_3:
    .cfi_def_cfa_offset 32
.Ltmp44:
    movq	%rax, %r14
    movq	32(%rbx), %rax
    lock		decq	(%rax)
    jne	.LBB6_5
    addq	$32, %rbx
    #MEMBARRIER
.Ltmp45:
    movq	%rbx, %rdi
    callq	*_RNvMsn_NtCs3BN1jqgSbDf_5alloc4syncINtB5_3ArcINtNtNtCsh0g7Hz38UNf_3std6thread9lifecycle6PackethEE9drop_slowCsdRYmDwuOIiB_27unsafe_impl_missing_keyword@GOTPCREL(%rip)
.Ltmp46:
.LBB6_5:
    movq	%r14, %rdi
    callq	_Unwind_Resume@PLT
.LBB6_7:
.Ltmp47:
    callq	*_RNvNtCs8uuN1nrGffB_4core9panicking16panic_in_cleanup@GOTPCREL(%rip)
.Lfunc_end6:
    .size	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueNCINvNtNtCsh0g7Hz38UNf_3std6thread9lifecycle15spawn_uncheckedNCNvCsdRYmDwuOIiB_27unsafe_impl_missing_keyword32asff_unsafe_impl_missing_keyword0hEs_0EB1E_, .Lfunc_end6-_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueNCINvNtNtCsh0g7Hz38UNf_3std6thread9lifecycle15spawn_uncheckedNCNvCsdRYmDwuOIiB_27unsafe_impl_missing_keyword32asff_unsafe_impl_missing_keyword0hEs_0EB1E_
    .cfi_endproc
    .section	.gcc_except_table._RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueNCINvNtNtCsh0g7Hz38UNf_3std6thread9lifecycle15spawn_uncheckedNCNvCsdRYmDwuOIiB_27unsafe_impl_missing_keyword32asff_unsafe_impl_missing_keyword0hEs_0EB1E_,"a",@progbits
    .p2align	2, 0x0
GCC_except_table6:
.Lexception5:
    .byte	255
    .byte	155
    .uleb128 .Lttbase2-.Lttbaseref2
.Lttbaseref2:
    .byte	1
    .uleb128 .Lcst_end5-.Lcst_begin5
.Lcst_begin5:
    .uleb128 .Ltmp42-.Lfunc_begin5
    .uleb128 .Ltmp43-.Ltmp42
    .uleb128 .Ltmp44-.Lfunc_begin5
    .byte	0
    .uleb128 .Ltmp43-.Lfunc_begin5
    .uleb128 .Ltmp45-.Ltmp43
    .byte	0
    .byte	0
    .uleb128 .Ltmp45-.Lfunc_begin5
    .uleb128 .Ltmp46-.Ltmp45
    .uleb128 .Ltmp47-.Lfunc_begin5
    .byte	1
    .uleb128 .Ltmp46-.Lfunc_begin5
    .uleb128 .Lfunc_end6-.Ltmp46
    .byte	0
    .byte	0
.Lcst_end5:
    .byte	127
    .byte	0
    .p2align	2, 0x0
.Lttbase2:
    .byte	0
    .p2align	2, 0x0

    .section	.text._RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueNtNtNtB4_2io5error5ErrorECsdRYmDwuOIiB_27unsafe_impl_missing_keyword,"ax",@progbits
    .p2align 4
    .type	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueNtNtNtB4_2io5error5ErrorECsdRYmDwuOIiB_27unsafe_impl_missing_keyword,@function
_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueNtNtNtB4_2io5error5ErrorECsdRYmDwuOIiB_27unsafe_impl_missing_keyword:
    .cfi_startproc
    movq	(%rdi), %rax
    movl	%eax, %ecx
    andl	$3, %ecx
    leal	-2(%rcx), %edx
    cmpl	$2, %edx
    jb	.LBB7_3
    testq	%rcx, %rcx
    je	.LBB7_3
    subq	$24, %rsp
    .cfi_def_cfa_offset 32
    decq	%rax
    leaq	16(%rsp), %rdi
    movq	%rax, 16(%rsp)
    movb	$3, 8(%rsp)
    callq	*_RNvXsd_NtNtCs8uuN1nrGffB_4core2io5errorNtB5_11CustomOwnerNtNtNtB9_3ops4drop4Drop4drop@GOTPCREL(%rip)
    addq	$24, %rsp
    .cfi_def_cfa_offset 8
.LBB7_3:
    retq
.Lfunc_end7:
    .size	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueNtNtNtB4_2io5error5ErrorECsdRYmDwuOIiB_27unsafe_impl_missing_keyword, .Lfunc_end7-_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueNtNtNtB4_2io5error5ErrorECsdRYmDwuOIiB_27unsafe_impl_missing_keyword
    .cfi_endproc

    .section	.text._RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueNtNtNtCsh0g7Hz38UNf_3std6thread9lifecycle10ThreadInitECsdRYmDwuOIiB_27unsafe_impl_missing_keyword,"ax",@progbits
    .p2align 4
    .type	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueNtNtNtCsh0g7Hz38UNf_3std6thread9lifecycle10ThreadInitECsdRYmDwuOIiB_27unsafe_impl_missing_keyword,@function
_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueNtNtNtCsh0g7Hz38UNf_3std6thread9lifecycle10ThreadInitECsdRYmDwuOIiB_27unsafe_impl_missing_keyword:
.Lfunc_begin6:
    .cfi_startproc
    .cfi_personality 155, DW.ref.rust_eh_personality
    .cfi_lsda 27, .Lexception6
    pushq	%r15
    .cfi_def_cfa_offset 16
    pushq	%r14
    .cfi_def_cfa_offset 24
    pushq	%rbx
    .cfi_def_cfa_offset 32
    .cfi_offset %rbx, -32
    .cfi_offset %r14, -24
    .cfi_offset %r15, -16
    movq	%rdi, %r15
    movq	(%rdi), %rax
    lock		decq	(%rax)
    jne	.LBB8_2
    #MEMBARRIER
.Ltmp48:
    movq	%r15, %rdi
    callq	*_RNvMsn_NtCs3BN1jqgSbDf_5alloc4syncINtB5_3ArcNtNtNtCsh0g7Hz38UNf_3std6thread6thread5InnerNtNtBM_5alloc6SystemE9drop_slowBM_@GOTPCREL(%rip)
.Ltmp49:
.LBB8_2:
    movq	8(%r15), %r14
    movq	16(%r15), %r15
    movq	(%r15), %rax
    testq	%rax, %rax
    je	.LBB8_4
.Ltmp54:
    movq	%r14, %rdi
    callq	*%rax
.Ltmp55:
.LBB8_4:
    movq	8(%r15), %rsi
    testq	%rsi, %rsi
    je	.LBB8_10
    movq	16(%r15), %rdx
    movq	%r14, %rdi
    popq	%rbx
    .cfi_def_cfa_offset 24
    popq	%r14
    .cfi_def_cfa_offset 16
    popq	%r15
    .cfi_def_cfa_offset 8
    jmpq	*_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc@GOTPCREL(%rip)
.LBB8_10:
    .cfi_def_cfa_offset 32
    popq	%rbx
    .cfi_def_cfa_offset 24
    popq	%r14
    .cfi_def_cfa_offset 16
    popq	%r15
    .cfi_def_cfa_offset 8
    retq
.LBB8_6:
    .cfi_def_cfa_offset 32
.Ltmp50:
    movq	%rax, %rbx
    movq	8(%r15), %rdi
    movq	16(%r15), %rsi
.Ltmp51:
    callq	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtCs3BN1jqgSbDf_5alloc5boxed3BoxDINtNtNtB4_3ops8function6FnOnceuEp6OutputuNtNtB4_6marker4SendEL_EECsdRYmDwuOIiB_27unsafe_impl_missing_keyword
.Ltmp52:
    jmp	.LBB8_9
.LBB8_11:
.Ltmp53:
    callq	*_RNvNtCs8uuN1nrGffB_4core9panicking16panic_in_cleanup@GOTPCREL(%rip)
.LBB8_7:
.Ltmp56:
    movq	%rax, %rbx
    movq	8(%r15), %rsi
    testq	%rsi, %rsi
    je	.LBB8_9
    movq	16(%r15), %rdx
    movq	%r14, %rdi
    callq	*_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc@GOTPCREL(%rip)
.LBB8_9:
    movq	%rbx, %rdi
    callq	_Unwind_Resume@PLT
.Lfunc_end8:
    .size	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueNtNtNtCsh0g7Hz38UNf_3std6thread9lifecycle10ThreadInitECsdRYmDwuOIiB_27unsafe_impl_missing_keyword, .Lfunc_end8-_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueNtNtNtCsh0g7Hz38UNf_3std6thread9lifecycle10ThreadInitECsdRYmDwuOIiB_27unsafe_impl_missing_keyword
    .cfi_endproc
    .section	.gcc_except_table._RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueNtNtNtCsh0g7Hz38UNf_3std6thread9lifecycle10ThreadInitECsdRYmDwuOIiB_27unsafe_impl_missing_keyword,"a",@progbits
    .p2align	2, 0x0
GCC_except_table8:
.Lexception6:
    .byte	255
    .byte	155
    .uleb128 .Lttbase3-.Lttbaseref3
.Lttbaseref3:
    .byte	1
    .uleb128 .Lcst_end6-.Lcst_begin6
.Lcst_begin6:
    .uleb128 .Ltmp48-.Lfunc_begin6
    .uleb128 .Ltmp49-.Ltmp48
    .uleb128 .Ltmp50-.Lfunc_begin6
    .byte	0
    .uleb128 .Ltmp54-.Lfunc_begin6
    .uleb128 .Ltmp55-.Ltmp54
    .uleb128 .Ltmp56-.Lfunc_begin6
    .byte	0
    .uleb128 .Ltmp51-.Lfunc_begin6
    .uleb128 .Ltmp52-.Ltmp51
    .uleb128 .Ltmp53-.Lfunc_begin6
    .byte	1
    .uleb128 .Ltmp52-.Lfunc_begin6
    .uleb128 .Lfunc_end8-.Ltmp52
    .byte	0
    .byte	0
.Lcst_end6:
    .byte	127
    .byte	0
    .p2align	2, 0x0
.Lttbase3:
    .byte	0
    .p2align	2, 0x0

    .section	.text._RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueNtNtNtCsh0g7Hz38UNf_3std6thread9spawnhook15ChildSpawnHooksECsdRYmDwuOIiB_27unsafe_impl_missing_keyword,"ax",@progbits
    .p2align 4
    .type	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueNtNtNtCsh0g7Hz38UNf_3std6thread9spawnhook15ChildSpawnHooksECsdRYmDwuOIiB_27unsafe_impl_missing_keyword,@function
_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueNtNtNtCsh0g7Hz38UNf_3std6thread9spawnhook15ChildSpawnHooksECsdRYmDwuOIiB_27unsafe_impl_missing_keyword:
.Lfunc_begin7:
    .cfi_startproc
    .cfi_personality 155, DW.ref.rust_eh_personality
    .cfi_lsda 27, .Lexception7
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
    leaq	24(%rdi), %r15
.Ltmp57:
    movq	%r15, %rdi
    callq	*_RNvXNtNtCsh0g7Hz38UNf_3std6thread9spawnhookNtB2_10SpawnHooksNtNtNtCs8uuN1nrGffB_4core3ops4drop4Drop4drop@GOTPCREL(%rip)
.Ltmp58:
    movq	(%r15), %rax
    testq	%rax, %rax
    je	.LBB9_4
    lock		decq	(%rax)
    jne	.LBB9_4
    #MEMBARRIER
.Ltmp63:
    movq	%r15, %rdi
    callq	*_RNvMsn_NtCs3BN1jqgSbDf_5alloc4syncINtB5_3ArcNtNtNtCsh0g7Hz38UNf_3std6thread9spawnhook9SpawnHookE9drop_slowBM_@GOTPCREL(%rip)
.Ltmp64:
.LBB9_4:
    movq	%rbx, %rdi
    popq	%rbx
    .cfi_def_cfa_offset 24
    popq	%r14
    .cfi_def_cfa_offset 16
    popq	%r15
    .cfi_def_cfa_offset 8
    jmp	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtCs3BN1jqgSbDf_5alloc3vec3VecINtNtBG_5boxed3BoxDINtNtNtB4_3ops8function6FnOnceuEp6OutputuNtNtB4_6marker4SendEL_EEECsdRYmDwuOIiB_27unsafe_impl_missing_keyword
.LBB9_9:
    .cfi_def_cfa_offset 32
.Ltmp65:
    movq	%rax, %r14
    jmp	.LBB9_10
.LBB9_5:
.Ltmp59:
    movq	%rax, %r14
    movq	(%r15), %rax
    testq	%rax, %rax
    je	.LBB9_10
    lock		decq	(%rax)
    jne	.LBB9_10
    #MEMBARRIER
.Ltmp60:
    movq	%r15, %rdi
    callq	*_RNvMsn_NtCs3BN1jqgSbDf_5alloc4syncINtB5_3ArcNtNtNtCsh0g7Hz38UNf_3std6thread9spawnhook9SpawnHookE9drop_slowBM_@GOTPCREL(%rip)
.Ltmp61:
.LBB9_10:
.Ltmp66:
    movq	%rbx, %rdi
    callq	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtCs3BN1jqgSbDf_5alloc3vec3VecINtNtBG_5boxed3BoxDINtNtNtB4_3ops8function6FnOnceuEp6OutputuNtNtB4_6marker4SendEL_EEECsdRYmDwuOIiB_27unsafe_impl_missing_keyword
.Ltmp67:
    movq	%r14, %rdi
    callq	_Unwind_Resume@PLT
.LBB9_8:
.Ltmp62:
    callq	*_RNvNtCs8uuN1nrGffB_4core9panicking16panic_in_cleanup@GOTPCREL(%rip)
.LBB9_12:
.Ltmp68:
    callq	*_RNvNtCs8uuN1nrGffB_4core9panicking16panic_in_cleanup@GOTPCREL(%rip)
.Lfunc_end9:
    .size	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueNtNtNtCsh0g7Hz38UNf_3std6thread9spawnhook15ChildSpawnHooksECsdRYmDwuOIiB_27unsafe_impl_missing_keyword, .Lfunc_end9-_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueNtNtNtCsh0g7Hz38UNf_3std6thread9spawnhook15ChildSpawnHooksECsdRYmDwuOIiB_27unsafe_impl_missing_keyword
    .cfi_endproc
    .section	.gcc_except_table._RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueNtNtNtCsh0g7Hz38UNf_3std6thread9spawnhook15ChildSpawnHooksECsdRYmDwuOIiB_27unsafe_impl_missing_keyword,"a",@progbits
    .p2align	2, 0x0
GCC_except_table9:
.Lexception7:
    .byte	255
    .byte	155
    .uleb128 .Lttbase4-.Lttbaseref4
.Lttbaseref4:
    .byte	1
    .uleb128 .Lcst_end7-.Lcst_begin7
.Lcst_begin7:
    .uleb128 .Ltmp57-.Lfunc_begin7
    .uleb128 .Ltmp58-.Ltmp57
    .uleb128 .Ltmp59-.Lfunc_begin7
    .byte	0
    .uleb128 .Ltmp63-.Lfunc_begin7
    .uleb128 .Ltmp64-.Ltmp63
    .uleb128 .Ltmp65-.Lfunc_begin7
    .byte	0
    .uleb128 .Ltmp64-.Lfunc_begin7
    .uleb128 .Ltmp60-.Ltmp64
    .byte	0
    .byte	0
    .uleb128 .Ltmp60-.Lfunc_begin7
    .uleb128 .Ltmp61-.Ltmp60
    .uleb128 .Ltmp62-.Lfunc_begin7
    .byte	1
    .uleb128 .Ltmp66-.Lfunc_begin7
    .uleb128 .Ltmp67-.Ltmp66
    .uleb128 .Ltmp68-.Lfunc_begin7
    .byte	1
    .uleb128 .Ltmp67-.Lfunc_begin7
    .uleb128 .Lfunc_end9-.Ltmp67
    .byte	0
    .byte	0
.Lcst_end7:
    .byte	127
    .byte	0
    .p2align	2, 0x0
.Lttbase4:
    .byte	0
    .p2align	2, 0x0

    .section	.text._RINvNtNtCsh0g7Hz38UNf_3std3sys9backtrace28___rust_begin_short_backtraceNCNCNCINvNtNtB6_6thread9lifecycle15spawn_uncheckedNCNvCsdRYmDwuOIiB_27unsafe_impl_missing_keyword32asff_unsafe_impl_missing_keyword0hEs_000uEB1Z_,"ax",@progbits
    .globl	_RINvNtNtCsh0g7Hz38UNf_3std3sys9backtrace28___rust_begin_short_backtraceNCNCNCINvNtNtB6_6thread9lifecycle15spawn_uncheckedNCNvCsdRYmDwuOIiB_27unsafe_impl_missing_keyword32asff_unsafe_impl_missing_keyword0hEs_000uEB1Z_
    .p2align 4
    .type	_RINvNtNtCsh0g7Hz38UNf_3std3sys9backtrace28___rust_begin_short_backtraceNCNCNCINvNtNtB6_6thread9lifecycle15spawn_uncheckedNCNvCsdRYmDwuOIiB_27unsafe_impl_missing_keyword32asff_unsafe_impl_missing_keyword0hEs_000uEB1Z_,@function
_RINvNtNtCsh0g7Hz38UNf_3std3sys9backtrace28___rust_begin_short_backtraceNCNCNCINvNtNtB6_6thread9lifecycle15spawn_uncheckedNCNvCsdRYmDwuOIiB_27unsafe_impl_missing_keyword32asff_unsafe_impl_missing_keyword0hEs_000uEB1Z_:
    .cfi_startproc
    subq	$40, %rsp
    .cfi_def_cfa_offset 48
    movups	(%rdi), %xmm0
    movups	16(%rdi), %xmm1
    movaps	%xmm1, 16(%rsp)
    movaps	%xmm0, (%rsp)
    movq	%rsp, %rdi
    callq	*_RNvMs_NtNtCsh0g7Hz38UNf_3std6thread9spawnhookNtB4_15ChildSpawnHooks15inherit_and_run@GOTPCREL(%rip)
    #APP
    #NO_APP
    addq	$40, %rsp
    .cfi_def_cfa_offset 8
    retq
.Lfunc_end10:
    .size	_RINvNtNtCsh0g7Hz38UNf_3std3sys9backtrace28___rust_begin_short_backtraceNCNCNCINvNtNtB6_6thread9lifecycle15spawn_uncheckedNCNvCsdRYmDwuOIiB_27unsafe_impl_missing_keyword32asff_unsafe_impl_missing_keyword0hEs_000uEB1Z_, .Lfunc_end10-_RINvNtNtCsh0g7Hz38UNf_3std3sys9backtrace28___rust_begin_short_backtraceNCNCNCINvNtNtB6_6thread9lifecycle15spawn_uncheckedNCNvCsdRYmDwuOIiB_27unsafe_impl_missing_keyword32asff_unsafe_impl_missing_keyword0hEs_000uEB1Z_
    .cfi_endproc

    .section	.text._RINvNtNtCsh0g7Hz38UNf_3std3sys9backtrace28___rust_begin_short_backtraceNCNvCsdRYmDwuOIiB_27unsafe_impl_missing_keyword32asff_unsafe_impl_missing_keyword0hEB1b_,"ax",@progbits
    .globl	_RINvNtNtCsh0g7Hz38UNf_3std3sys9backtrace28___rust_begin_short_backtraceNCNvCsdRYmDwuOIiB_27unsafe_impl_missing_keyword32asff_unsafe_impl_missing_keyword0hEB1b_
    .p2align 4
    .type	_RINvNtNtCsh0g7Hz38UNf_3std3sys9backtrace28___rust_begin_short_backtraceNCNvCsdRYmDwuOIiB_27unsafe_impl_missing_keyword32asff_unsafe_impl_missing_keyword0hEB1b_,@function
_RINvNtNtCsh0g7Hz38UNf_3std3sys9backtrace28___rust_begin_short_backtraceNCNvCsdRYmDwuOIiB_27unsafe_impl_missing_keyword32asff_unsafe_impl_missing_keyword0hEB1b_:
    .cfi_startproc
    movl	%edi, %eax
    #APP
    #NO_APP
    retq
.Lfunc_end11:
    .size	_RINvNtNtCsh0g7Hz38UNf_3std3sys9backtrace28___rust_begin_short_backtraceNCNvCsdRYmDwuOIiB_27unsafe_impl_missing_keyword32asff_unsafe_impl_missing_keyword0hEB1b_, .Lfunc_end11-_RINvNtNtCsh0g7Hz38UNf_3std3sys9backtrace28___rust_begin_short_backtraceNCNvCsdRYmDwuOIiB_27unsafe_impl_missing_keyword32asff_unsafe_impl_missing_keyword0hEB1b_
    .cfi_endproc

    .section	.text._RNSNvYNCINvNtNtCsh0g7Hz38UNf_3std6thread9lifecycle15spawn_uncheckedNCNvCsdRYmDwuOIiB_27unsafe_impl_missing_keyword32asff_unsafe_impl_missing_keyword0hEs_0INtNtNtCs8uuN1nrGffB_4core3ops8function6FnOnceuE9call_once6vtableB17_,"ax",@progbits
    .p2align 4
    .type	_RNSNvYNCINvNtNtCsh0g7Hz38UNf_3std6thread9lifecycle15spawn_uncheckedNCNvCsdRYmDwuOIiB_27unsafe_impl_missing_keyword32asff_unsafe_impl_missing_keyword0hEs_0INtNtNtCs8uuN1nrGffB_4core3ops8function6FnOnceuE9call_once6vtableB17_,@function
_RNSNvYNCINvNtNtCsh0g7Hz38UNf_3std6thread9lifecycle15spawn_uncheckedNCNvCsdRYmDwuOIiB_27unsafe_impl_missing_keyword32asff_unsafe_impl_missing_keyword0hEs_0INtNtNtCs8uuN1nrGffB_4core3ops8function6FnOnceuE9call_once6vtableB17_:
.Lfunc_begin8:
    .cfi_startproc
    .cfi_personality 155, DW.ref.rust_eh_personality
    .cfi_lsda 27, .Lexception8
    pushq	%rbp
    .cfi_def_cfa_offset 16
    pushq	%r15
    .cfi_def_cfa_offset 24
    pushq	%r14
    .cfi_def_cfa_offset 32
    pushq	%r13
    .cfi_def_cfa_offset 40
    pushq	%r12
    .cfi_def_cfa_offset 48
    pushq	%rbx
    .cfi_def_cfa_offset 56
    subq	$56, %rsp
    .cfi_def_cfa_offset 112
    .cfi_offset %rbx, -56
    .cfi_offset %r12, -48
    .cfi_offset %r13, -40
    .cfi_offset %r14, -32
    .cfi_offset %r15, -24
    .cfi_offset %rbp, -16
    movq	%rdi, %rbx
    movzbl	40(%rdi), %r14d
    movups	16(%rdi), %xmm0
    movaps	%xmm0, 32(%rsp)
    movups	(%rdi), %xmm0
    movaps	%xmm0, 16(%rsp)
    movb	%r14b, 48(%rsp)
.Ltmp69:
    leaq	16(%rsp), %rdi
    callq	*_RINvNtNtCsh0g7Hz38UNf_3std3sys9backtrace28___rust_begin_short_backtraceNCNCNCINvNtNtB6_6thread9lifecycle15spawn_uncheckedNCNvCsdRYmDwuOIiB_27unsafe_impl_missing_keyword32asff_unsafe_impl_missing_keyword0hEs_000uEB1Z_@GOTPCREL(%rip)
.Ltmp70:
    movl	%r14d, %edi
    callq	*_RINvNtNtCsh0g7Hz38UNf_3std3sys9backtrace28___rust_begin_short_backtraceNCNvCsdRYmDwuOIiB_27unsafe_impl_missing_keyword32asff_unsafe_impl_missing_keyword0hEB1b_@GOTPCREL(%rip)
    xorl	%r15d, %r15d
    movq	32(%rbx), %rbp
    cmpq	$0, 24(%rbp)
    je	.LBB12_10
.LBB12_5:
    movq	32(%rbp), %r12
    testq	%r12, %r12
    je	.LBB12_10
    movq	40(%rbp), %r13
    movq	(%r13), %rax
    testq	%rax, %rax
    je	.LBB12_8
.Ltmp75:
    addq	$32, %rbx
    movq	%r12, %rdi
    callq	*%rax
.Ltmp76:
.LBB12_8:
    movq	8(%r13), %rsi
    testq	%rsi, %rsi
    je	.LBB12_10
    movq	16(%r13), %rdx
    movq	%r12, %rdi
    callq	*_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc@GOTPCREL(%rip)
.LBB12_10:
    movq	$1, 24(%rbp)
    movq	%r15, 32(%rbp)
    movq	%r14, 40(%rbp)
    movq	%rbp, 8(%rsp)
    lock		decq	(%rbp)
    jne	.LBB12_12
    #MEMBARRIER
    leaq	8(%rsp), %rdi
    callq	*_RNvMsn_NtCs3BN1jqgSbDf_5alloc4syncINtB5_3ArcINtNtNtCsh0g7Hz38UNf_3std6thread9lifecycle6PackethEE9drop_slowCsdRYmDwuOIiB_27unsafe_impl_missing_keyword@GOTPCREL(%rip)
.LBB12_12:
    addq	$56, %rsp
    .cfi_def_cfa_offset 56
    popq	%rbx
    .cfi_def_cfa_offset 48
    popq	%r12
    .cfi_def_cfa_offset 40
    popq	%r13
    .cfi_def_cfa_offset 32
    popq	%r14
    .cfi_def_cfa_offset 24
    popq	%r15
    .cfi_def_cfa_offset 16
    popq	%rbp
    .cfi_def_cfa_offset 8
    retq
.LBB12_13:
    .cfi_def_cfa_offset 112
.Ltmp77:
    movq	%rax, (%rsp)
    movq	8(%r13), %rsi
    testq	%rsi, %rsi
    je	.LBB12_15
    movq	16(%r13), %rdx
    movq	%r12, %rdi
    callq	*_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc@GOTPCREL(%rip)
.LBB12_15:
    movq	$1, 24(%rbp)
    movq	%r15, 32(%rbp)
    movq	%r14, 40(%rbp)
    lock		decq	(%rbp)
    jne	.LBB12_17
    #MEMBARRIER
.Ltmp78:
    movq	%rbx, %rdi
    callq	*_RNvMsn_NtCs3BN1jqgSbDf_5alloc4syncINtB5_3ArcINtNtNtCsh0g7Hz38UNf_3std6thread9lifecycle6PackethEE9drop_slowCsdRYmDwuOIiB_27unsafe_impl_missing_keyword@GOTPCREL(%rip)
.Ltmp79:
.LBB12_17:
    movq	(%rsp), %rdi
    callq	_Unwind_Resume@PLT
.LBB12_18:
.Ltmp80:
    callq	*_RNvNtCs8uuN1nrGffB_4core9panicking16panic_in_cleanup@GOTPCREL(%rip)
.LBB12_2:
.Ltmp71:
.Ltmp72:
    movq	%rax, %rdi
    callq	*_RNvNvNtCsh0g7Hz38UNf_3std9panicking12catch_unwind7cleanup@GOTPCREL(%rip)
.Ltmp73:
    movq	%rax, %r15
    movq	%rdx, %r14
    movq	32(%rbx), %rbp
    cmpq	$0, 24(%rbp)
    jne	.LBB12_5
    jmp	.LBB12_10
.LBB12_19:
.Ltmp74:
    callq	*_RNvNtCs8uuN1nrGffB_4core9panicking19panic_cannot_unwind@GOTPCREL(%rip)
.Lfunc_end12:
    .size	_RNSNvYNCINvNtNtCsh0g7Hz38UNf_3std6thread9lifecycle15spawn_uncheckedNCNvCsdRYmDwuOIiB_27unsafe_impl_missing_keyword32asff_unsafe_impl_missing_keyword0hEs_0INtNtNtCs8uuN1nrGffB_4core3ops8function6FnOnceuE9call_once6vtableB17_, .Lfunc_end12-_RNSNvYNCINvNtNtCsh0g7Hz38UNf_3std6thread9lifecycle15spawn_uncheckedNCNvCsdRYmDwuOIiB_27unsafe_impl_missing_keyword32asff_unsafe_impl_missing_keyword0hEs_0INtNtNtCs8uuN1nrGffB_4core3ops8function6FnOnceuE9call_once6vtableB17_
    .cfi_endproc
    .section	.gcc_except_table._RNSNvYNCINvNtNtCsh0g7Hz38UNf_3std6thread9lifecycle15spawn_uncheckedNCNvCsdRYmDwuOIiB_27unsafe_impl_missing_keyword32asff_unsafe_impl_missing_keyword0hEs_0INtNtNtCs8uuN1nrGffB_4core3ops8function6FnOnceuE9call_once6vtableB17_,"a",@progbits
    .p2align	2, 0x0
GCC_except_table12:
.Lexception8:
    .byte	255
    .byte	155
    .uleb128 .Lttbase5-.Lttbaseref5
.Lttbaseref5:
    .byte	1
    .uleb128 .Lcst_end8-.Lcst_begin8
.Lcst_begin8:
    .uleb128 .Ltmp69-.Lfunc_begin8
    .uleb128 .Ltmp70-.Ltmp69
    .uleb128 .Ltmp71-.Lfunc_begin8
    .byte	3
    .uleb128 .Ltmp75-.Lfunc_begin8
    .uleb128 .Ltmp76-.Ltmp75
    .uleb128 .Ltmp77-.Lfunc_begin8
    .byte	0
    .uleb128 .Ltmp76-.Lfunc_begin8
    .uleb128 .Ltmp78-.Ltmp76
    .byte	0
    .byte	0
    .uleb128 .Ltmp78-.Lfunc_begin8
    .uleb128 .Ltmp79-.Ltmp78
    .uleb128 .Ltmp80-.Lfunc_begin8
    .byte	1
    .uleb128 .Ltmp79-.Lfunc_begin8
    .uleb128 .Ltmp72-.Ltmp79
    .byte	0
    .byte	0
    .uleb128 .Ltmp72-.Lfunc_begin8
    .uleb128 .Ltmp73-.Ltmp72
    .uleb128 .Ltmp74-.Lfunc_begin8
    .byte	1
.Lcst_end8:
    .byte	127
    .byte	0
    .byte	1
    .byte	0
    .p2align	2, 0x0
    .long	0
.Lttbase5:
    .byte	0
    .p2align	2, 0x0

    .section	.text._RNvMsn_NtCs3BN1jqgSbDf_5alloc4syncINtB5_3ArcINtNtNtCsh0g7Hz38UNf_3std6thread9lifecycle6PackethEE9drop_slowCsdRYmDwuOIiB_27unsafe_impl_missing_keyword,"ax",@progbits
    .globl	_RNvMsn_NtCs3BN1jqgSbDf_5alloc4syncINtB5_3ArcINtNtNtCsh0g7Hz38UNf_3std6thread9lifecycle6PackethEE9drop_slowCsdRYmDwuOIiB_27unsafe_impl_missing_keyword
    .p2align 4
    .type	_RNvMsn_NtCs3BN1jqgSbDf_5alloc4syncINtB5_3ArcINtNtNtCsh0g7Hz38UNf_3std6thread9lifecycle6PackethEE9drop_slowCsdRYmDwuOIiB_27unsafe_impl_missing_keyword,@function
_RNvMsn_NtCs3BN1jqgSbDf_5alloc4syncINtB5_3ArcINtNtNtCsh0g7Hz38UNf_3std6thread9lifecycle6PackethEE9drop_slowCsdRYmDwuOIiB_27unsafe_impl_missing_keyword:
.Lfunc_begin9:
    .cfi_startproc
    .cfi_personality 155, DW.ref.rust_eh_personality
    .cfi_lsda 27, .Lexception9
    pushq	%r14
    .cfi_def_cfa_offset 16
    pushq	%rbx
    .cfi_def_cfa_offset 24
    pushq	%rax
    .cfi_def_cfa_offset 32
    .cfi_offset %rbx, -24
    .cfi_offset %r14, -16
    movq	(%rdi), %rbx
    leaq	16(%rbx), %rdi
.Ltmp81:
    callq	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtNtCsh0g7Hz38UNf_3std6thread9lifecycle6PackethEECsdRYmDwuOIiB_27unsafe_impl_missing_keyword
.Ltmp82:
    cmpq	$-1, %rbx
    je	.LBB13_8
    lock		decq	8(%rbx)
    jne	.LBB13_8
    #MEMBARRIER
    movl	$48, %esi
    movl	$8, %edx
    movq	%rbx, %rdi
    addq	$8, %rsp
    .cfi_def_cfa_offset 24
    popq	%rbx
    .cfi_def_cfa_offset 16
    popq	%r14
    .cfi_def_cfa_offset 8
    jmpq	*_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc@GOTPCREL(%rip)
.LBB13_8:
    .cfi_def_cfa_offset 32
    addq	$8, %rsp
    .cfi_def_cfa_offset 24
    popq	%rbx
    .cfi_def_cfa_offset 16
    popq	%r14
    .cfi_def_cfa_offset 8
    retq
.LBB13_4:
    .cfi_def_cfa_offset 32
.Ltmp83:
    movq	%rax, %r14
    cmpq	$-1, %rbx
    je	.LBB13_7
    lock		decq	8(%rbx)
    jne	.LBB13_7
    #MEMBARRIER
    movl	$48, %esi
    movl	$8, %edx
    movq	%rbx, %rdi
    callq	*_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc@GOTPCREL(%rip)
.LBB13_7:
    movq	%r14, %rdi
    callq	_Unwind_Resume@PLT
.Lfunc_end13:
    .size	_RNvMsn_NtCs3BN1jqgSbDf_5alloc4syncINtB5_3ArcINtNtNtCsh0g7Hz38UNf_3std6thread9lifecycle6PackethEE9drop_slowCsdRYmDwuOIiB_27unsafe_impl_missing_keyword, .Lfunc_end13-_RNvMsn_NtCs3BN1jqgSbDf_5alloc4syncINtB5_3ArcINtNtNtCsh0g7Hz38UNf_3std6thread9lifecycle6PackethEE9drop_slowCsdRYmDwuOIiB_27unsafe_impl_missing_keyword
    .cfi_endproc
    .section	.gcc_except_table._RNvMsn_NtCs3BN1jqgSbDf_5alloc4syncINtB5_3ArcINtNtNtCsh0g7Hz38UNf_3std6thread9lifecycle6PackethEE9drop_slowCsdRYmDwuOIiB_27unsafe_impl_missing_keyword,"a",@progbits
    .p2align	2, 0x0
GCC_except_table13:
.Lexception9:
    .byte	255
    .byte	255
    .byte	1
    .uleb128 .Lcst_end9-.Lcst_begin9
.Lcst_begin9:
    .uleb128 .Ltmp81-.Lfunc_begin9
    .uleb128 .Ltmp82-.Ltmp81
    .uleb128 .Ltmp83-.Lfunc_begin9
    .byte	0
    .uleb128 .Ltmp82-.Lfunc_begin9
    .uleb128 .Lfunc_end13-.Ltmp82
    .byte	0
    .byte	0
.Lcst_end9:
    .p2align	2, 0x0

    .section	.text._RNvMsn_NtCs3BN1jqgSbDf_5alloc4syncINtB5_3ArcNtNtNtCsh0g7Hz38UNf_3std6thread6scoped9ScopeDataE9drop_slowCsdRYmDwuOIiB_27unsafe_impl_missing_keyword,"ax",@progbits
    .globl	_RNvMsn_NtCs3BN1jqgSbDf_5alloc4syncINtB5_3ArcNtNtNtCsh0g7Hz38UNf_3std6thread6scoped9ScopeDataE9drop_slowCsdRYmDwuOIiB_27unsafe_impl_missing_keyword
    .p2align 4
    .type	_RNvMsn_NtCs3BN1jqgSbDf_5alloc4syncINtB5_3ArcNtNtNtCsh0g7Hz38UNf_3std6thread6scoped9ScopeDataE9drop_slowCsdRYmDwuOIiB_27unsafe_impl_missing_keyword,@function
_RNvMsn_NtCs3BN1jqgSbDf_5alloc4syncINtB5_3ArcNtNtNtCsh0g7Hz38UNf_3std6thread6scoped9ScopeDataE9drop_slowCsdRYmDwuOIiB_27unsafe_impl_missing_keyword:
.Lfunc_begin10:
    .cfi_startproc
    .cfi_personality 155, DW.ref.rust_eh_personality
    .cfi_lsda 27, .Lexception10
    pushq	%r14
    .cfi_def_cfa_offset 16
    pushq	%rbx
    .cfi_def_cfa_offset 24
    pushq	%rax
    .cfi_def_cfa_offset 32
    .cfi_offset %rbx, -24
    .cfi_offset %r14, -16
    movq	(%rdi), %rbx
    movq	16(%rbx), %rax
    lock		decq	(%rax)
    jne	.LBB14_2
    leaq	16(%rbx), %rdi
    #MEMBARRIER
.Ltmp84:
    callq	*_RNvMsn_NtCs3BN1jqgSbDf_5alloc4syncINtB5_3ArcNtNtNtCsh0g7Hz38UNf_3std6thread6thread5InnerNtNtBM_5alloc6SystemE9drop_slowBM_@GOTPCREL(%rip)
.Ltmp85:
.LBB14_2:
    cmpq	$-1, %rbx
    je	.LBB14_9
    lock		decq	8(%rbx)
    jne	.LBB14_9
    #MEMBARRIER
    movl	$40, %esi
    movl	$8, %edx
    movq	%rbx, %rdi
    addq	$8, %rsp
    .cfi_def_cfa_offset 24
    popq	%rbx
    .cfi_def_cfa_offset 16
    popq	%r14
    .cfi_def_cfa_offset 8
    jmpq	*_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc@GOTPCREL(%rip)
.LBB14_9:
    .cfi_def_cfa_offset 32
    addq	$8, %rsp
    .cfi_def_cfa_offset 24
    popq	%rbx
    .cfi_def_cfa_offset 16
    popq	%r14
    .cfi_def_cfa_offset 8
    retq
.LBB14_5:
    .cfi_def_cfa_offset 32
.Ltmp86:
    movq	%rax, %r14
    cmpq	$-1, %rbx
    je	.LBB14_8
    lock		decq	8(%rbx)
    jne	.LBB14_8
    #MEMBARRIER
    movl	$40, %esi
    movl	$8, %edx
    movq	%rbx, %rdi
    callq	*_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc@GOTPCREL(%rip)
.LBB14_8:
    movq	%r14, %rdi
    callq	_Unwind_Resume@PLT
.Lfunc_end14:
    .size	_RNvMsn_NtCs3BN1jqgSbDf_5alloc4syncINtB5_3ArcNtNtNtCsh0g7Hz38UNf_3std6thread6scoped9ScopeDataE9drop_slowCsdRYmDwuOIiB_27unsafe_impl_missing_keyword, .Lfunc_end14-_RNvMsn_NtCs3BN1jqgSbDf_5alloc4syncINtB5_3ArcNtNtNtCsh0g7Hz38UNf_3std6thread6scoped9ScopeDataE9drop_slowCsdRYmDwuOIiB_27unsafe_impl_missing_keyword
    .cfi_endproc
    .section	.gcc_except_table._RNvMsn_NtCs3BN1jqgSbDf_5alloc4syncINtB5_3ArcNtNtNtCsh0g7Hz38UNf_3std6thread6scoped9ScopeDataE9drop_slowCsdRYmDwuOIiB_27unsafe_impl_missing_keyword,"a",@progbits
    .p2align	2, 0x0
GCC_except_table14:
.Lexception10:
    .byte	255
    .byte	255
    .byte	1
    .uleb128 .Lcst_end10-.Lcst_begin10
.Lcst_begin10:
    .uleb128 .Ltmp84-.Lfunc_begin10
    .uleb128 .Ltmp85-.Ltmp84
    .uleb128 .Ltmp86-.Lfunc_begin10
    .byte	0
    .uleb128 .Ltmp85-.Lfunc_begin10
    .uleb128 .Lfunc_end14-.Ltmp85
    .byte	0
    .byte	0
.Lcst_end10:
    .p2align	2, 0x0

    .section	.text._RNvYNtNtNtNtCsh0g7Hz38UNf_3std3sys5stdio4unix6StderrNtNtNtCs8uuN1nrGffB_4core2io5write5Write9write_allCsdRYmDwuOIiB_27unsafe_impl_missing_keyword,"ax",@progbits
    .p2align 4
    .type	_RNvYNtNtNtNtCsh0g7Hz38UNf_3std3sys5stdio4unix6StderrNtNtNtCs8uuN1nrGffB_4core2io5write5Write9write_allCsdRYmDwuOIiB_27unsafe_impl_missing_keyword,@function
_RNvYNtNtNtNtCsh0g7Hz38UNf_3std3sys5stdio4unix6StderrNtNtNtCs8uuN1nrGffB_4core2io5write5Write9write_allCsdRYmDwuOIiB_27unsafe_impl_missing_keyword:
.Lfunc_begin11:
    .cfi_startproc
    .cfi_personality 155, DW.ref.rust_eh_personality
    .cfi_lsda 27, .Lexception11
    pushq	%rbp
    .cfi_def_cfa_offset 16
    pushq	%r15
    .cfi_def_cfa_offset 24
    pushq	%r14
    .cfi_def_cfa_offset 32
    pushq	%r13
    .cfi_def_cfa_offset 40
    pushq	%r12
    .cfi_def_cfa_offset 48
    pushq	%rbx
    .cfi_def_cfa_offset 56
    subq	$40, %rsp
    .cfi_def_cfa_offset 96
    .cfi_offset %rbx, -56
    .cfi_offset %r12, -48
    .cfi_offset %r13, -40
    .cfi_offset %r14, -32
    .cfi_offset %r15, -24
    .cfi_offset %rbp, -16
    testq	%rdx, %rdx
    je	.LBB15_1
    movq	%rdx, %rbx
    movq	%rsi, %r14
    movq	%rdi, %r12
    movq	_RNvXs3_NtNtNtCsh0g7Hz38UNf_3std3sys5stdio4unixNtB5_6StderrNtNtNtCs8uuN1nrGffB_4core2io5write5Write5write@GOTPCREL(%rip), %r15
    leaq	.LJTI15_0(%rip), %r13
    jmp	.LBB15_4
.LBB15_11:
    movq	%rbp, %rax
    shrq	$32, %rax
    movabsq	$188978561024, %rcx
    cmpq	%rcx, %rbp
    movl	$255, %ecx
    cmovael	%ecx, %eax
    cmpb	$35, %al
    jne	.LBB15_2
    .p2align	4
.LBB15_18:
    testq	%rbx, %rbx
    je	.LBB15_1
.LBB15_4:
    movq	%r12, %rdi
    movq	%r14, %rsi
    movq	%rbx, %rdx
    callq	*%r15
    movq	%rdx, %rbp
    movq	%rax, 8(%rsp)
    movq	%rdx, 16(%rsp)
    cmpq	$1, %rax
    jne	.LBB15_9
    movl	%ebp, %eax
    andl	$3, %eax
    movslq	(%r13,%rax,4), %rax
    addq	%r13, %rax
    jmpq	*%rax
.LBB15_15:
    cmpb	$35, 16(%rbp)
    je	.LBB15_18
    jmp	.LBB15_2
    .p2align	4
.LBB15_9:
    testq	%rbp, %rbp
    je	.LBB15_10
    movq	%rbx, %rax
    subq	%rbp, %rax
    jb	.LBB15_12
    addq	%rbp, %r14
    movq	%rax, %rbx
    jmp	.LBB15_18
.LBB15_6:
.Ltmp87:
    callq	*_RNvNtNtNtCs8uuN1nrGffB_4core2io5error12os_functions16get_os_functions@GOTPCREL(%rip)
.Ltmp88:
    movq	%rbp, %rdi
    shrq	$32, %rdi
.Ltmp89:
    callq	*16(%rax)
.Ltmp90:
    testb	%al, %al
    jne	.LBB15_18
    jmp	.LBB15_2
.LBB15_16:
    cmpb	$35, 31(%rbp)
    jne	.LBB15_2
    decq	%rbp
    movq	%rbp, 32(%rsp)
    movb	$3, 24(%rsp)
    leaq	32(%rsp), %rdi
    callq	*_RNvXsd_NtNtCs8uuN1nrGffB_4core2io5errorNtB5_11CustomOwnerNtNtNtB9_3ops4drop4Drop4drop@GOTPCREL(%rip)
    jmp	.LBB15_18
.LBB15_1:
    xorl	%ebp, %ebp
.LBB15_2:
    movq	%rbp, %rax
    addq	$40, %rsp
    .cfi_def_cfa_offset 56
    popq	%rbx
    .cfi_def_cfa_offset 48
    popq	%r12
    .cfi_def_cfa_offset 40
    popq	%r13
    .cfi_def_cfa_offset 32
    popq	%r14
    .cfi_def_cfa_offset 24
    popq	%r15
    .cfi_def_cfa_offset 16
    popq	%rbp
    .cfi_def_cfa_offset 8
    retq
.LBB15_10:
    .cfi_def_cfa_offset 96
    leaq	.Lanon.1075f1d9c3202aaad78da59ea75c9578.6(%rip), %rbp
    jmp	.LBB15_2
.LBB15_12:
    leaq	.Lanon.1075f1d9c3202aaad78da59ea75c9578.7(%rip), %rcx
    movq	%rbp, %rdi
    movq	%rbx, %rsi
    movq	%rbx, %rdx
    callq	*_RNvNtNtCs8uuN1nrGffB_4core5slice5index16slice_index_fail@GOTPCREL(%rip)
.LBB15_19:
.Ltmp91:
    movq	%rax, %rbx
.Ltmp92:
    leaq	16(%rsp), %rdi
    callq	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueNtNtNtB4_2io5error5ErrorECsdRYmDwuOIiB_27unsafe_impl_missing_keyword
.Ltmp93:
    movq	%rbx, %rdi
    callq	_Unwind_Resume@PLT
.LBB15_21:
.Ltmp94:
    callq	*_RNvNtCs8uuN1nrGffB_4core9panicking16panic_in_cleanup@GOTPCREL(%rip)
.Lfunc_end15:
    .size	_RNvYNtNtNtNtCsh0g7Hz38UNf_3std3sys5stdio4unix6StderrNtNtNtCs8uuN1nrGffB_4core2io5write5Write9write_allCsdRYmDwuOIiB_27unsafe_impl_missing_keyword, .Lfunc_end15-_RNvYNtNtNtNtCsh0g7Hz38UNf_3std3sys5stdio4unix6StderrNtNtNtCs8uuN1nrGffB_4core2io5write5Write9write_allCsdRYmDwuOIiB_27unsafe_impl_missing_keyword
    .cfi_endproc
    .section	.rodata._RNvYNtNtNtNtCsh0g7Hz38UNf_3std3sys5stdio4unix6StderrNtNtNtCs8uuN1nrGffB_4core2io5write5Write9write_allCsdRYmDwuOIiB_27unsafe_impl_missing_keyword,"a",@progbits
    .p2align	2, 0x0
.LJTI15_0:
    .long	.LBB15_15-.LJTI15_0
    .long	.LBB15_16-.LJTI15_0
    .long	.LBB15_6-.LJTI15_0
    .long	.LBB15_11-.LJTI15_0
    .section	.gcc_except_table._RNvYNtNtNtNtCsh0g7Hz38UNf_3std3sys5stdio4unix6StderrNtNtNtCs8uuN1nrGffB_4core2io5write5Write9write_allCsdRYmDwuOIiB_27unsafe_impl_missing_keyword,"a",@progbits
    .p2align	2, 0x0
GCC_except_table15:
.Lexception11:
    .byte	255
    .byte	155
    .uleb128 .Lttbase6-.Lttbaseref6
.Lttbaseref6:
    .byte	1
    .uleb128 .Lcst_end11-.Lcst_begin11
.Lcst_begin11:
    .uleb128 .Lfunc_begin11-.Lfunc_begin11
    .uleb128 .Ltmp87-.Lfunc_begin11
    .byte	0
    .byte	0
    .uleb128 .Ltmp87-.Lfunc_begin11
    .uleb128 .Ltmp90-.Ltmp87
    .uleb128 .Ltmp91-.Lfunc_begin11
    .byte	0
    .uleb128 .Ltmp90-.Lfunc_begin11
    .uleb128 .Ltmp92-.Ltmp90
    .byte	0
    .byte	0
    .uleb128 .Ltmp92-.Lfunc_begin11
    .uleb128 .Ltmp93-.Ltmp92
    .uleb128 .Ltmp94-.Lfunc_begin11
    .byte	1
    .uleb128 .Ltmp93-.Lfunc_begin11
    .uleb128 .Lfunc_end15-.Ltmp93
    .byte	0
    .byte	0
.Lcst_end11:
    .byte	127
    .byte	0
    .p2align	2, 0x0
.Lttbase6:
    .byte	0
    .p2align	2, 0x0

    .section	.text.asff_unsafe_impl_missing_keyword,"ax",@progbits
    .globl	asff_unsafe_impl_missing_keyword
    .p2align 4
    .type	asff_unsafe_impl_missing_keyword,@function
asff_unsafe_impl_missing_keyword:
.Lfunc_begin12:
    .cfi_startproc
    .cfi_personality 155, DW.ref.rust_eh_personality
    .cfi_lsda 27, .Lexception12
    pushq	%rbp
    .cfi_def_cfa_offset 16
    pushq	%r15
    .cfi_def_cfa_offset 24
    pushq	%r14
    .cfi_def_cfa_offset 32
    pushq	%r13
    .cfi_def_cfa_offset 40
    pushq	%r12
    .cfi_def_cfa_offset 48
    pushq	%rbx
    .cfi_def_cfa_offset 56
    subq	$200, %rsp
    .cfi_def_cfa_offset 256
    .cfi_offset %rbx, -56
    .cfi_offset %r12, -48
    .cfi_offset %r13, -40
    .cfi_offset %r14, -32
    .cfi_offset %r15, -24
    .cfi_offset %rbp, -16
    movl	%esi, %ebp
    movq	%rdi, %rbx
    movq	$-1, 168(%rsp)
    movq	$0, 152(%rsp)
    movb	$0, 192(%rsp)
    movq	_RNvNCNvNtNtCsh0g7Hz38UNf_3std6thread9lifecycle15spawn_unchecked03MIN@GOTPCREL(%rip), %r13
    movq	(%r13), %r14
    testq	%r14, %r14
    je	.LBB16_2
    decq	%r14
    jmp	.LBB16_32
.LBB16_2:
    leaq	.Lanon.1075f1d9c3202aaad78da59ea75c9578.2(%rip), %rsi
    leaq	64(%rsp), %rdi
    movl	$14, %edx
    callq	*_RNvNtNtNtCsh0g7Hz38UNf_3std3sys3env4unix6getenv@GOTPCREL(%rip)
    movq	64(%rsp), %r15
    cmpq	$-1, %r15
    je	.LBB16_6
    movq	72(%rsp), %r12
    movq	80(%rsp), %rdx
.Ltmp95:
    leaq	16(%rsp), %rdi
    movq	%r12, %rsi
    callq	*_RNvNtNtCs8uuN1nrGffB_4core3str8converts9from_utf8@GOTPCREL(%rip)
.Ltmp96:
    cmpl	$1, 16(%rsp)
    je	.LBB16_5
    movq	32(%rsp), %rcx
    testq	%rcx, %rcx
    je	.LBB16_5
    movq	24(%rsp), %rsi
    cmpq	$1, %rcx
    jne	.LBB16_13
    movzbl	(%rsi), %eax
    cmpl	$43, %eax
    je	.LBB16_5
    cmpl	$45, %eax
    jne	.LBB16_14
.LBB16_5:
    movl	$2097152, %r14d
    testq	%r15, %r15
    jne	.LBB16_30
    jmp	.LBB16_31
.LBB16_6:
    movl	$2097152, %r14d
    jmp	.LBB16_31
.LBB16_13:
    movzbl	(%rsi), %eax
.LBB16_14:
    xorl	%edi, %edi
    cmpb	$43, %al
    sete	%dil
    movq	%rcx, %rdx
    subq	%rdi, %rdx
    addq	%rdi, %rsi
    movq	%rdi, %rax
    negq	%rax
    cmpq	$17, %rdx
    jae	.LBB16_19
    testq	%rdx, %rdx
    je	.LBB16_27
    addq	%rax, %rcx
    negq	%rcx
    xorl	%r14d, %r14d
    xorl	%eax, %eax
    .p2align	4
.LBB16_17:
    movzbl	(%rsi,%rax), %edx
    addl	$-48, %edx
    cmpl	$9, %edx
    ja	.LBB16_28
    leaq	(%r14,%r14,4), %rdi
    movl	%edx, %edx
    leaq	(%rdx,%rdi,2), %r14
    incq	%rax
    movq	%rcx, %rdx
    addq	%rax, %rdx
    jne	.LBB16_17
    jmp	.LBB16_29
.LBB16_19:
    addq	%rax, %rcx
    negq	%rcx
    xorl	%r14d, %r14d
    movl	$10, %edi
    xorl	%r8d, %r8d
.LBB16_20:
    movq	%r14, %rax
    mulq	%rdi
    jo	.LBB16_5
    movq	%rax, %r14
    movzbl	(%rsi,%r8), %edx
    addl	$-48, %edx
    addq	%rdx, %r14
    setb	%al
    cmpl	$9, %edx
    ja	.LBB16_5
    testb	%al, %al
    jne	.LBB16_5
    incq	%r8
    movq	%rcx, %rax
    addq	%r8, %rax
    jne	.LBB16_20
    jmp	.LBB16_29
.LBB16_27:
    xorl	%r14d, %r14d
    testq	%r15, %r15
    jne	.LBB16_30
    jmp	.LBB16_31
.LBB16_28:
    movl	$2097152, %r14d
.LBB16_29:
    testq	%r15, %r15
    je	.LBB16_31
.LBB16_30:
    movl	$1, %edx
    movq	%r12, %rdi
    movq	%r15, %rsi
    callq	*_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc@GOTPCREL(%rip)
.LBB16_31:
    leaq	1(%r14), %rax
    movq	%rax, (%r13)
.LBB16_32:
    leaq	168(%rsp), %r15
    callq	*_RNvMNtNtCsh0g7Hz38UNf_3std6thread2idNtB2_8ThreadId3new@GOTPCREL(%rip)
    movq	%rax, %rdi
    movq	%r15, %rsi
    callq	*_RNvMs_NtNtCsh0g7Hz38UNf_3std6thread6threadNtB4_6Thread3new@GOTPCREL(%rip)
    movq	%rax, 8(%rsp)
.Ltmp98:
    leaq	120(%rsp), %rdi
    leaq	8(%rsp), %rsi
    callq	*_RNvNtNtCsh0g7Hz38UNf_3std6thread9spawnhook15run_spawn_hooks@GOTPCREL(%rip)
.Ltmp99:
    movq	$1, 16(%rsp)
    movq	$1, 24(%rsp)
    xorps	%xmm0, %xmm0
    movups	%xmm0, 32(%rsp)
    callq	*_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2@GOTPCREL(%rip)
    movl	$48, %edi
    movl	$8, %esi
    callq	*_RNvCs5WqGp7zLRnA_7___rustc12___rust_alloc@GOTPCREL(%rip)
    testq	%rax, %rax
    je	.LBB16_43
    movq	%rax, %r15
    movups	16(%rsp), %xmm0
    movups	32(%rsp), %xmm1
    movups	48(%rsp), %xmm2
    movups	%xmm2, 32(%rax)
    movups	%xmm1, 16(%rax)
    movups	%xmm0, (%rax)
    movq	%rax, 112(%rsp)
    lock		incq	(%rax)
    jle	.LBB16_52
    movb	%bpl, 104(%rsp)
    movups	120(%rsp), %xmm0
    movups	136(%rsp), %xmm1
    movaps	%xmm1, 80(%rsp)
    movaps	%xmm0, 64(%rsp)
    movq	%r15, 96(%rsp)
    movq	16(%r15), %rdi
    testq	%rdi, %rdi
    je	.LBB16_37
    addq	$16, %rdi
.Ltmp101:
    callq	*_RNvMNtNtCsh0g7Hz38UNf_3std6thread6scopedNtB2_9ScopeData29increment_num_running_threads@GOTPCREL(%rip)
.Ltmp102:
.LBB16_37:
    movaps	64(%rsp), %xmm0
    movaps	80(%rsp), %xmm1
    movq	96(%rsp), %rax
    movq	%rax, 48(%rsp)
    movzbl	104(%rsp), %eax
    movb	%al, 56(%rsp)
    movl	105(%rsp), %eax
    movl	%eax, 57(%rsp)
    movzwl	109(%rsp), %eax
    movw	%ax, 61(%rsp)
    movzbl	111(%rsp), %eax
    movb	%al, 63(%rsp)
    movaps	%xmm1, 32(%rsp)
    movaps	%xmm0, 16(%rsp)
    callq	*_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2@GOTPCREL(%rip)
    movl	$48, %edi
    movl	$8, %esi
    callq	*_RNvCs5WqGp7zLRnA_7___rustc12___rust_alloc@GOTPCREL(%rip)
    testq	%rax, %rax
    je	.LBB16_44
    movaps	64(%rsp), %xmm0
    movaps	80(%rsp), %xmm1
    movaps	96(%rsp), %xmm2
    movups	%xmm2, 32(%rax)
    movups	%xmm1, 16(%rax)
    movups	%xmm0, (%rax)
    movq	8(%rsp), %rcx
    lock		incq	(%rcx)
    jle	.LBB16_52
    movq	8(%rsp), %rcx
    movq	%rcx, 16(%rsp)
    movq	%rax, 24(%rsp)
    leaq	.Lanon.1075f1d9c3202aaad78da59ea75c9578.1(%rip), %rax
    movq	%rax, 32(%rsp)
    callq	*_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2@GOTPCREL(%rip)
    movl	$24, %edi
    movl	$8, %esi
    callq	*_RNvCs5WqGp7zLRnA_7___rustc12___rust_alloc@GOTPCREL(%rip)
    testq	%rax, %rax
    je	.LBB16_45
    movq	32(%rsp), %rcx
    movq	%rcx, 16(%rax)
    movups	16(%rsp), %xmm0
    movups	%xmm0, (%rax)
.Ltmp106:
    movq	%r14, %rdi
    movq	%rax, %rsi
    callq	*_RNvMs0_NtNtNtCsh0g7Hz38UNf_3std3sys6thread4unixNtB5_6Thread3new@GOTPCREL(%rip)
.Ltmp107:
    cmpq	$1, %rax
    je	.LBB16_47
    movq	8(%rsp), %rax
    movq	%rax, (%rbx)
    movq	%r15, 8(%rbx)
    movq	%rdx, 16(%rbx)
    movq	%rbx, %rax
    addq	$200, %rsp
    .cfi_def_cfa_offset 56
    popq	%rbx
    .cfi_def_cfa_offset 48
    popq	%r12
    .cfi_def_cfa_offset 40
    popq	%r13
    .cfi_def_cfa_offset 32
    popq	%r14
    .cfi_def_cfa_offset 24
    popq	%r15
    .cfi_def_cfa_offset 16
    popq	%rbp
    .cfi_def_cfa_offset 8
    retq
.LBB16_43:
    .cfi_def_cfa_offset 256
.Ltmp132:
    leaq	32(%rsp), %r14
    movl	$8, %edi
    movl	$48, %esi
    callq	*_RNvNtCs3BN1jqgSbDf_5alloc5alloc18handle_alloc_error@GOTPCREL(%rip)
.Ltmp133:
    jmp	.LBB16_52
.LBB16_44:
.Ltmp124:
    movl	$8, %edi
    movl	$48, %esi
    callq	*_RNvNtCs3BN1jqgSbDf_5alloc5alloc18handle_alloc_error@GOTPCREL(%rip)
.Ltmp125:
    jmp	.LBB16_52
.LBB16_45:
.Ltmp118:
    movl	$8, %edi
    movl	$24, %esi
    callq	*_RNvNtCs3BN1jqgSbDf_5alloc5alloc18handle_alloc_error@GOTPCREL(%rip)
.Ltmp119:
    jmp	.LBB16_52
.LBB16_47:
    movq	%rdx, %rbx
    lock		decq	(%r15)
    jne	.LBB16_49
    #MEMBARRIER
.Ltmp109:
    leaq	112(%rsp), %rdi
    callq	*_RNvMsn_NtCs3BN1jqgSbDf_5alloc4syncINtB5_3ArcINtNtNtCsh0g7Hz38UNf_3std6thread9lifecycle6PackethEE9drop_slowCsdRYmDwuOIiB_27unsafe_impl_missing_keyword@GOTPCREL(%rip)
.Ltmp110:
.LBB16_49:
    movq	8(%rsp), %rax
    lock		decq	(%rax)
    jne	.LBB16_51
    #MEMBARRIER
    leaq	8(%rsp), %rdi
    callq	*_RNvMsn_NtCs3BN1jqgSbDf_5alloc4syncINtB5_3ArcNtNtNtCsh0g7Hz38UNf_3std6thread6thread5InnerNtNtBM_5alloc6SystemE9drop_slowBM_@GOTPCREL(%rip)
.LBB16_51:
    movq	%rbx, 16(%rsp)
.Ltmp112:
    leaq	.Lanon.1075f1d9c3202aaad78da59ea75c9578.8(%rip), %rdi
    leaq	.Lanon.1075f1d9c3202aaad78da59ea75c9578.3(%rip), %rcx
    leaq	.Lanon.1075f1d9c3202aaad78da59ea75c9578.10(%rip), %r8
    leaq	16(%rsp), %rdx
    movl	$22, %esi
    callq	*_RNvNtCs8uuN1nrGffB_4core6result13unwrap_failed@GOTPCREL(%rip)
.Ltmp113:
.LBB16_52:
    ud2
.LBB16_53:
.Ltmp97:
    movq	%rax, %rbx
    testq	%r15, %r15
    je	.LBB16_72
    movl	$1, %edx
    movq	%r12, %rdi
    movq	%r15, %rsi
    callq	*_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc@GOTPCREL(%rip)
    movq	%rbx, %rdi
    callq	_Unwind_Resume@PLT
.LBB16_55:
.Ltmp111:
    jmp	.LBB16_61
.LBB16_56:
.Ltmp103:
    movq	%rax, %rbx
.Ltmp104:
    leaq	64(%rsp), %rdi
    callq	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueNCINvNtNtCsh0g7Hz38UNf_3std6thread9lifecycle15spawn_uncheckedNCNvCsdRYmDwuOIiB_27unsafe_impl_missing_keyword32asff_unsafe_impl_missing_keyword0hEs_0EB1E_
.Ltmp105:
    jmp	.LBB16_65
.LBB16_57:
.Ltmp114:
    movq	%rax, %rbx
.Ltmp115:
    leaq	16(%rsp), %rdi
    callq	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueNtNtNtB4_2io5error5ErrorECsdRYmDwuOIiB_27unsafe_impl_missing_keyword
.Ltmp116:
    jmp	.LBB16_72
.LBB16_58:
.Ltmp117:
    callq	*_RNvNtCs8uuN1nrGffB_4core9panicking16panic_in_cleanup@GOTPCREL(%rip)
.LBB16_59:
.Ltmp108:
    movq	%rax, %rbx
    jmp	.LBB16_65
.LBB16_60:
.Ltmp100:
.LBB16_61:
    movq	%rax, %rbx
    jmp	.LBB16_70
.LBB16_62:
.Ltmp120:
    movq	%rax, %rbx
.Ltmp121:
    leaq	16(%rsp), %rdi
    callq	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueNtNtNtCsh0g7Hz38UNf_3std6thread9lifecycle10ThreadInitECsdRYmDwuOIiB_27unsafe_impl_missing_keyword
.Ltmp122:
    jmp	.LBB16_65
.LBB16_63:
.Ltmp123:
    callq	*_RNvNtCs8uuN1nrGffB_4core9panicking16panic_in_cleanup@GOTPCREL(%rip)
.LBB16_64:
.Ltmp126:
    movq	%rax, %rbx
.Ltmp127:
    leaq	16(%rsp), %rdi
    callq	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueNCINvNtNtCsh0g7Hz38UNf_3std6thread9lifecycle15spawn_uncheckedNCNvCsdRYmDwuOIiB_27unsafe_impl_missing_keyword32asff_unsafe_impl_missing_keyword0hEs_0EB1E_
.Ltmp128:
.LBB16_65:
    lock		decq	(%r15)
    jne	.LBB16_70
    #MEMBARRIER
.Ltmp130:
    leaq	112(%rsp), %rdi
    callq	*_RNvMsn_NtCs3BN1jqgSbDf_5alloc4syncINtB5_3ArcINtNtNtCsh0g7Hz38UNf_3std6thread9lifecycle6PackethEE9drop_slowCsdRYmDwuOIiB_27unsafe_impl_missing_keyword@GOTPCREL(%rip)
.Ltmp131:
    jmp	.LBB16_70
.LBB16_67:
.Ltmp129:
    callq	*_RNvNtCs8uuN1nrGffB_4core9panicking16panic_in_cleanup@GOTPCREL(%rip)
.LBB16_68:
.Ltmp134:
    movq	%rax, %rbx
.Ltmp135:
    movq	%r14, %rdi
    callq	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtNtCsh0g7Hz38UNf_3std6thread9lifecycle6PackethEECsdRYmDwuOIiB_27unsafe_impl_missing_keyword
.Ltmp136:
.Ltmp138:
    leaq	120(%rsp), %rdi
    callq	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueNtNtNtCsh0g7Hz38UNf_3std6thread9spawnhook15ChildSpawnHooksECsdRYmDwuOIiB_27unsafe_impl_missing_keyword
.Ltmp139:
.LBB16_70:
    movq	8(%rsp), %rax
    lock		decq	(%rax)
    jne	.LBB16_72
    #MEMBARRIER
.Ltmp140:
    leaq	8(%rsp), %rdi
    callq	*_RNvMsn_NtCs3BN1jqgSbDf_5alloc4syncINtB5_3ArcNtNtNtCsh0g7Hz38UNf_3std6thread6thread5InnerNtNtBM_5alloc6SystemE9drop_slowBM_@GOTPCREL(%rip)
.Ltmp141:
.LBB16_72:
    movq	%rbx, %rdi
    callq	_Unwind_Resume@PLT
.LBB16_73:
.Ltmp137:
    callq	*_RNvNtCs8uuN1nrGffB_4core9panicking16panic_in_cleanup@GOTPCREL(%rip)
.LBB16_74:
.Ltmp142:
    callq	*_RNvNtCs8uuN1nrGffB_4core9panicking16panic_in_cleanup@GOTPCREL(%rip)
.Lfunc_end16:
    .size	asff_unsafe_impl_missing_keyword, .Lfunc_end16-asff_unsafe_impl_missing_keyword
    .cfi_endproc
    .section	.gcc_except_table.asff_unsafe_impl_missing_keyword,"a",@progbits
    .p2align	2, 0x0
GCC_except_table16:
.Lexception12:
    .byte	255
    .byte	155
    .uleb128 .Lttbase7-.Lttbaseref7
.Lttbaseref7:
    .byte	1
    .uleb128 .Lcst_end12-.Lcst_begin12
.Lcst_begin12:
    .uleb128 .Lfunc_begin12-.Lfunc_begin12
    .uleb128 .Ltmp95-.Lfunc_begin12
    .byte	0
    .byte	0
    .uleb128 .Ltmp95-.Lfunc_begin12
    .uleb128 .Ltmp96-.Ltmp95
    .uleb128 .Ltmp97-.Lfunc_begin12
    .byte	0
    .uleb128 .Ltmp96-.Lfunc_begin12
    .uleb128 .Ltmp98-.Ltmp96
    .byte	0
    .byte	0
    .uleb128 .Ltmp98-.Lfunc_begin12
    .uleb128 .Ltmp99-.Ltmp98
    .uleb128 .Ltmp100-.Lfunc_begin12
    .byte	0
    .uleb128 .Ltmp101-.Lfunc_begin12
    .uleb128 .Ltmp102-.Ltmp101
    .uleb128 .Ltmp103-.Lfunc_begin12
    .byte	0
    .uleb128 .Ltmp106-.Lfunc_begin12
    .uleb128 .Ltmp107-.Ltmp106
    .uleb128 .Ltmp108-.Lfunc_begin12
    .byte	0
    .uleb128 .Ltmp132-.Lfunc_begin12
    .uleb128 .Ltmp133-.Ltmp132
    .uleb128 .Ltmp134-.Lfunc_begin12
    .byte	0
    .uleb128 .Ltmp124-.Lfunc_begin12
    .uleb128 .Ltmp125-.Ltmp124
    .uleb128 .Ltmp126-.Lfunc_begin12
    .byte	0
    .uleb128 .Ltmp118-.Lfunc_begin12
    .uleb128 .Ltmp119-.Ltmp118
    .uleb128 .Ltmp120-.Lfunc_begin12
    .byte	0
    .uleb128 .Ltmp109-.Lfunc_begin12
    .uleb128 .Ltmp110-.Ltmp109
    .uleb128 .Ltmp111-.Lfunc_begin12
    .byte	0
    .uleb128 .Ltmp110-.Lfunc_begin12
    .uleb128 .Ltmp112-.Ltmp110
    .byte	0
    .byte	0
    .uleb128 .Ltmp112-.Lfunc_begin12
    .uleb128 .Ltmp113-.Ltmp112
    .uleb128 .Ltmp114-.Lfunc_begin12
    .byte	0
    .uleb128 .Ltmp113-.Lfunc_begin12
    .uleb128 .Ltmp104-.Ltmp113
    .byte	0
    .byte	0
    .uleb128 .Ltmp104-.Lfunc_begin12
    .uleb128 .Ltmp105-.Ltmp104
    .uleb128 .Ltmp142-.Lfunc_begin12
    .byte	1
    .uleb128 .Ltmp115-.Lfunc_begin12
    .uleb128 .Ltmp116-.Ltmp115
    .uleb128 .Ltmp117-.Lfunc_begin12
    .byte	1
    .uleb128 .Ltmp121-.Lfunc_begin12
    .uleb128 .Ltmp122-.Ltmp121
    .uleb128 .Ltmp123-.Lfunc_begin12
    .byte	1
    .uleb128 .Ltmp127-.Lfunc_begin12
    .uleb128 .Ltmp128-.Ltmp127
    .uleb128 .Ltmp129-.Lfunc_begin12
    .byte	1
    .uleb128 .Ltmp130-.Lfunc_begin12
    .uleb128 .Ltmp131-.Ltmp130
    .uleb128 .Ltmp142-.Lfunc_begin12
    .byte	1
    .uleb128 .Ltmp135-.Lfunc_begin12
    .uleb128 .Ltmp136-.Ltmp135
    .uleb128 .Ltmp137-.Lfunc_begin12
    .byte	1
    .uleb128 .Ltmp138-.Lfunc_begin12
    .uleb128 .Ltmp141-.Ltmp138
    .uleb128 .Ltmp142-.Lfunc_begin12
    .byte	1
    .uleb128 .Ltmp141-.Lfunc_begin12
    .uleb128 .Lfunc_end16-.Ltmp141
    .byte	0
    .byte	0
.Lcst_end12:
    .byte	127
    .byte	0
    .p2align	2, 0x0
.Lttbase7:
    .byte	0
    .p2align	2, 0x0

    .type	.Lanon.1075f1d9c3202aaad78da59ea75c9578.0,@object
    .section	.rodata.str1.1,"aMS",@progbits,1
.Lanon.1075f1d9c3202aaad78da59ea75c9578.0:
    .asciz	"/home/lightjunction/.rustup/toolchains/stable-x86_64-unknown-linux-gnu/lib/rustlib/src/rust/library/core/src/io/write.rs"
    .size	.Lanon.1075f1d9c3202aaad78da59ea75c9578.0, 121

    .type	.Lanon.1075f1d9c3202aaad78da59ea75c9578.1,@object
    .section	.data.rel.ro..Lanon.1075f1d9c3202aaad78da59ea75c9578.1,"aw",@progbits
    .p2align	3, 0x0
.Lanon.1075f1d9c3202aaad78da59ea75c9578.1:
    .quad	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueNCINvNtNtCsh0g7Hz38UNf_3std6thread9lifecycle15spawn_uncheckedNCNvCsdRYmDwuOIiB_27unsafe_impl_missing_keyword32asff_unsafe_impl_missing_keyword0hEs_0EB1E_
    .asciz	"0\000\000\000\000\000\000\000\b\000\000\000\000\000\000"
    .quad	_RNSNvYNCINvNtNtCsh0g7Hz38UNf_3std6thread9lifecycle15spawn_uncheckedNCNvCsdRYmDwuOIiB_27unsafe_impl_missing_keyword32asff_unsafe_impl_missing_keyword0hEs_0INtNtNtCs8uuN1nrGffB_4core3ops8function6FnOnceuE9call_once6vtableB17_
    .size	.Lanon.1075f1d9c3202aaad78da59ea75c9578.1, 32

    .type	.Lanon.1075f1d9c3202aaad78da59ea75c9578.2,@object
    .section	.rodata..Lanon.1075f1d9c3202aaad78da59ea75c9578.2,"a",@progbits
.Lanon.1075f1d9c3202aaad78da59ea75c9578.2:
    .ascii	"RUST_MIN_STACK"
    .size	.Lanon.1075f1d9c3202aaad78da59ea75c9578.2, 14

    .type	.Lanon.1075f1d9c3202aaad78da59ea75c9578.3,@object
    .section	.data.rel.ro..Lanon.1075f1d9c3202aaad78da59ea75c9578.3,"aw",@progbits
    .p2align	3, 0x0
.Lanon.1075f1d9c3202aaad78da59ea75c9578.3:
    .quad	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueNtNtNtB4_2io5error5ErrorECsdRYmDwuOIiB_27unsafe_impl_missing_keyword
    .asciz	"\b\000\000\000\000\000\000\000\b\000\000\000\000\000\000"
    .quad	_RNvXNtNtCs8uuN1nrGffB_4core2io5errorNtB2_5ErrorNtNtB6_3fmt5Debug3fmt
    .size	.Lanon.1075f1d9c3202aaad78da59ea75c9578.3, 32

    .type	.Lanon.1075f1d9c3202aaad78da59ea75c9578.4,@object
    .section	.rodata..Lanon.1075f1d9c3202aaad78da59ea75c9578.4,"a",@progbits
.Lanon.1075f1d9c3202aaad78da59ea75c9578.4:
    .ascii	"fatal runtime error: thread result panicked on drop, aborting\n"
    .size	.Lanon.1075f1d9c3202aaad78da59ea75c9578.4, 62

    .type	.Lanon.1075f1d9c3202aaad78da59ea75c9578.5,@object
    .section	.rodata..Lanon.1075f1d9c3202aaad78da59ea75c9578.5,"a",@progbits
.Lanon.1075f1d9c3202aaad78da59ea75c9578.5:
    .ascii	"failed to write whole buffer"
    .size	.Lanon.1075f1d9c3202aaad78da59ea75c9578.5, 28

    .type	.Lanon.1075f1d9c3202aaad78da59ea75c9578.6,@object
    .section	.data.rel.ro..Lanon.1075f1d9c3202aaad78da59ea75c9578.6,"aw",@progbits
    .p2align	3, 0x0
.Lanon.1075f1d9c3202aaad78da59ea75c9578.6:
    .quad	.Lanon.1075f1d9c3202aaad78da59ea75c9578.5
    .ascii	"\034\000\000\000\000\000\000\000\027"
    .zero	7
    .size	.Lanon.1075f1d9c3202aaad78da59ea75c9578.6, 24

    .type	.Lanon.1075f1d9c3202aaad78da59ea75c9578.7,@object
    .section	.data.rel.ro..Lanon.1075f1d9c3202aaad78da59ea75c9578.7,"aw",@progbits
    .p2align	3, 0x0
.Lanon.1075f1d9c3202aaad78da59ea75c9578.7:
    .quad	.Lanon.1075f1d9c3202aaad78da59ea75c9578.0
    .asciz	"x\000\000\000\000\000\000\000\334\000\000\000$\000\000"
    .size	.Lanon.1075f1d9c3202aaad78da59ea75c9578.7, 24

    .type	.Lanon.1075f1d9c3202aaad78da59ea75c9578.8,@object
    .section	.rodata..Lanon.1075f1d9c3202aaad78da59ea75c9578.8,"a",@progbits
.Lanon.1075f1d9c3202aaad78da59ea75c9578.8:
    .ascii	"failed to spawn thread"
    .size	.Lanon.1075f1d9c3202aaad78da59ea75c9578.8, 22

    .type	.Lanon.1075f1d9c3202aaad78da59ea75c9578.9,@object
    .section	.rodata.str1.1,"aMS",@progbits,1
.Lanon.1075f1d9c3202aaad78da59ea75c9578.9:
    .asciz	"/home/lightjunction/.rustup/toolchains/stable-x86_64-unknown-linux-gnu/lib/rustlib/src/rust/library/std/src/thread/functions.rs"
    .size	.Lanon.1075f1d9c3202aaad78da59ea75c9578.9, 128

    .type	.Lanon.1075f1d9c3202aaad78da59ea75c9578.10,@object
    .section	.data.rel.ro..Lanon.1075f1d9c3202aaad78da59ea75c9578.10,"aw",@progbits
    .p2align	3, 0x0
.Lanon.1075f1d9c3202aaad78da59ea75c9578.10:
    .quad	.Lanon.1075f1d9c3202aaad78da59ea75c9578.9
    .asciz	"\177\000\000\000\000\000\000\000\203\000\000\000\035\000\000"
    .size	.Lanon.1075f1d9c3202aaad78da59ea75c9578.10, 24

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
