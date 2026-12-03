    .att_syntax
    .file	"orphan_impl.7e752d779f09b7e9-cgu.0"
    .section	.text._RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueNtNtCs3BN1jqgSbDf_5alloc6string6StringECsaR89uQcNGPJ_11orphan_impl,"ax",@progbits
    .p2align 4
    .type	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueNtNtCs3BN1jqgSbDf_5alloc6string6StringECsaR89uQcNGPJ_11orphan_impl,@function
_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueNtNtCs3BN1jqgSbDf_5alloc6string6StringECsaR89uQcNGPJ_11orphan_impl:
    .cfi_startproc
    movq	(%rdi), %rsi
    testq	%rsi, %rsi
    je	.LBB0_1
    movq	8(%rdi), %rdi
    movl	$1, %edx
    jmpq	*_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc@GOTPCREL(%rip)
.LBB0_1:
    retq
.Lfunc_end0:
    .size	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueNtNtCs3BN1jqgSbDf_5alloc6string6StringECsaR89uQcNGPJ_11orphan_impl, .Lfunc_end0-_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueNtNtCs3BN1jqgSbDf_5alloc6string6StringECsaR89uQcNGPJ_11orphan_impl
    .cfi_endproc

    .section	.text.unlikely._RINvNvMs5_NtCs3BN1jqgSbDf_5alloc7raw_vecINtB8_11RawVecInnerpE7reserve21do_reserve_and_handleNtNtBa_5alloc6GlobalECsaR89uQcNGPJ_11orphan_impl,"ax",@progbits
    .p2align 4
    .type	_RINvNvMs5_NtCs3BN1jqgSbDf_5alloc7raw_vecINtB8_11RawVecInnerpE7reserve21do_reserve_and_handleNtNtBa_5alloc6GlobalECsaR89uQcNGPJ_11orphan_impl,@function
_RINvNvMs5_NtCs3BN1jqgSbDf_5alloc7raw_vecINtB8_11RawVecInnerpE7reserve21do_reserve_and_handleNtNtBa_5alloc6GlobalECsaR89uQcNGPJ_11orphan_impl:
    .cfi_startproc
    pushq	%r14
    .cfi_def_cfa_offset 16
    pushq	%rbx
    .cfi_def_cfa_offset 24
    subq	$24, %rsp
    .cfi_def_cfa_offset 48
    .cfi_offset %rbx, -24
    .cfi_offset %r14, -16
    addq	%rdx, %rsi
    jb	.LBB1_1
    movq	%rdi, %rbx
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
    callq	_RNvMs8_NtCs3BN1jqgSbDf_5alloc7raw_vecNtB5_11RawVecInner11finish_growCsaR89uQcNGPJ_11orphan_impl
    cmpl	$1, (%rsp)
    je	.LBB1_3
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
.LBB1_1:
    .cfi_def_cfa_offset 48
    xorl	%edi, %edi
    callq	*_RNvNtCs3BN1jqgSbDf_5alloc7raw_vec12handle_error@GOTPCREL(%rip)
.LBB1_3:
    movq	8(%rsp), %rdi
    movq	16(%rsp), %rsi
    callq	*_RNvNtCs3BN1jqgSbDf_5alloc7raw_vec12handle_error@GOTPCREL(%rip)
.Lfunc_end1:
    .size	_RINvNvMs5_NtCs3BN1jqgSbDf_5alloc7raw_vecINtB8_11RawVecInnerpE7reserve21do_reserve_and_handleNtNtBa_5alloc6GlobalECsaR89uQcNGPJ_11orphan_impl, .Lfunc_end1-_RINvNvMs5_NtCs3BN1jqgSbDf_5alloc7raw_vecINtB8_11RawVecInnerpE7reserve21do_reserve_and_handleNtNtBa_5alloc6GlobalECsaR89uQcNGPJ_11orphan_impl
    .cfi_endproc

    .section	.text.unlikely._RNvMs8_NtCs3BN1jqgSbDf_5alloc7raw_vecNtB5_11RawVecInner11finish_growCsaR89uQcNGPJ_11orphan_impl,"ax",@progbits
    .p2align 4
    .type	_RNvMs8_NtCs3BN1jqgSbDf_5alloc7raw_vecNtB5_11RawVecInner11finish_growCsaR89uQcNGPJ_11orphan_impl,@function
_RNvMs8_NtCs3BN1jqgSbDf_5alloc7raw_vecNtB5_11RawVecInner11finish_growCsaR89uQcNGPJ_11orphan_impl:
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
    js	.LBB2_4
    movq	%rcx, %r14
    testq	%rsi, %rsi
    je	.LBB2_5
    movq	%rdx, %rax
    movl	$1, %edx
    movq	%rax, %rdi
    movq	%r14, %rcx
    callq	*_RNvCs5WqGp7zLRnA_7___rustc14___rust_realloc@GOTPCREL(%rip)
    testq	%rax, %rax
    je	.LBB2_6
.LBB2_3:
    movq	%rax, 8(%rbx)
    movq	%r14, 16(%rbx)
    xorl	%eax, %eax
    jmp	.LBB2_8
.LBB2_4:
    movq	$0, 8(%rbx)
    jmp	.LBB2_7
.LBB2_5:
    callq	*_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2@GOTPCREL(%rip)
    movl	$1, %esi
    movq	%r14, %rdi
    callq	*_RNvCs5WqGp7zLRnA_7___rustc12___rust_alloc@GOTPCREL(%rip)
    testq	%rax, %rax
    jne	.LBB2_3
.LBB2_6:
    movq	$1, 8(%rbx)
    movq	%r14, 16(%rbx)
.LBB2_7:
    movl	$1, %eax
.LBB2_8:
    movq	%rax, (%rbx)
    addq	$8, %rsp
    .cfi_def_cfa_offset 24
    popq	%rbx
    .cfi_def_cfa_offset 16
    popq	%r14
    .cfi_def_cfa_offset 8
    retq
.Lfunc_end2:
    .size	_RNvMs8_NtCs3BN1jqgSbDf_5alloc7raw_vecNtB5_11RawVecInner11finish_growCsaR89uQcNGPJ_11orphan_impl, .Lfunc_end2-_RNvMs8_NtCs3BN1jqgSbDf_5alloc7raw_vecNtB5_11RawVecInner11finish_growCsaR89uQcNGPJ_11orphan_impl
    .cfi_endproc

    .section	.text._RNvXCsaR89uQcNGPJ_11orphan_implNtB2_5BytesNtNtCs8uuN1nrGffB_4core3fmt7Display3fmt,"ax",@progbits
    .globl	_RNvXCsaR89uQcNGPJ_11orphan_implNtB2_5BytesNtNtCs8uuN1nrGffB_4core3fmt7Display3fmt
    .p2align 4
    .type	_RNvXCsaR89uQcNGPJ_11orphan_implNtB2_5BytesNtNtCs8uuN1nrGffB_4core3fmt7Display3fmt,@function
_RNvXCsaR89uQcNGPJ_11orphan_implNtB2_5BytesNtNtCs8uuN1nrGffB_4core3fmt7Display3fmt:
    .cfi_startproc
    subq	$24, %rsp
    .cfi_def_cfa_offset 32
    movq	%rdi, 8(%rsp)
    leaq	_RNvXsr_NtCs3BN1jqgSbDf_5alloc3vecINtB5_3VechENtNtCs8uuN1nrGffB_4core3fmt5Debug3fmtCsaR89uQcNGPJ_11orphan_impl(%rip), %rax
    movq	%rax, 16(%rsp)
    movq	(%rsi), %rdi
    movq	8(%rsi), %rsi
    leaq	.Lanon.1e4eb9f19b36da488848a69f1510fa3a.2(%rip), %rdx
    leaq	8(%rsp), %rcx
    callq	*_RNvNtCs8uuN1nrGffB_4core3fmt5write@GOTPCREL(%rip)
    addq	$24, %rsp
    .cfi_def_cfa_offset 8
    retq
.Lfunc_end3:
    .size	_RNvXCsaR89uQcNGPJ_11orphan_implNtB2_5BytesNtNtCs8uuN1nrGffB_4core3fmt7Display3fmt, .Lfunc_end3-_RNvXCsaR89uQcNGPJ_11orphan_implNtB2_5BytesNtNtCs8uuN1nrGffB_4core3fmt7Display3fmt
    .cfi_endproc

    .section	.text._RNvXs1g_NtCs8uuN1nrGffB_4core3fmtRhNtB6_5Debug3fmtCsaR89uQcNGPJ_11orphan_impl,"ax",@progbits
    .p2align 4
    .type	_RNvXs1g_NtCs8uuN1nrGffB_4core3fmtRhNtB6_5Debug3fmtCsaR89uQcNGPJ_11orphan_impl,@function
_RNvXs1g_NtCs8uuN1nrGffB_4core3fmtRhNtB6_5Debug3fmtCsaR89uQcNGPJ_11orphan_impl:
    .cfi_startproc
    movq	(%rdi), %rdi
    movl	16(%rsi), %eax
    testl	$33554432, %eax
    jne	.LBB4_3
    testl	$67108864, %eax
    jne	.LBB4_2
    jmpq	*_RNvXNtNtNtCs8uuN1nrGffB_4core3fmt3num3imphNtB6_7Display3fmt@GOTPCREL(%rip)
.LBB4_3:
    jmpq	*_RNvXse_NtNtCs8uuN1nrGffB_4core3fmt3numhNtB7_8LowerHex3fmt@GOTPCREL(%rip)
.LBB4_2:
    jmpq	*_RNvXsg_NtNtCs8uuN1nrGffB_4core3fmt3numhNtB7_8UpperHex3fmt@GOTPCREL(%rip)
.Lfunc_end4:
    .size	_RNvXs1g_NtCs8uuN1nrGffB_4core3fmtRhNtB6_5Debug3fmtCsaR89uQcNGPJ_11orphan_impl, .Lfunc_end4-_RNvXs1g_NtCs8uuN1nrGffB_4core3fmtRhNtB6_5Debug3fmtCsaR89uQcNGPJ_11orphan_impl
    .cfi_endproc

    .section	.text._RNvXsK_NtCs8uuN1nrGffB_4core3fmtNtB5_5ErrorNtB5_5Debug3fmt,"ax",@progbits
    .p2align 4
    .type	_RNvXsK_NtCs8uuN1nrGffB_4core3fmtNtB5_5ErrorNtB5_5Debug3fmt,@function
_RNvXsK_NtCs8uuN1nrGffB_4core3fmtNtB5_5ErrorNtB5_5Debug3fmt:
    .cfi_startproc
    movq	%rsi, %rdi
    leaq	.Lanon.1e4eb9f19b36da488848a69f1510fa3a.7(%rip), %rsi
    movl	$5, %edx
    jmpq	*_RNvMsa_NtCs8uuN1nrGffB_4core3fmtNtB5_9Formatter9write_str@GOTPCREL(%rip)
.Lfunc_end5:
    .size	_RNvXsK_NtCs8uuN1nrGffB_4core3fmtNtB5_5ErrorNtB5_5Debug3fmt, .Lfunc_end5-_RNvXsK_NtCs8uuN1nrGffB_4core3fmtNtB5_5ErrorNtB5_5Debug3fmt
    .cfi_endproc

    .section	.text._RNvXsZ_NtCs3BN1jqgSbDf_5alloc6stringNtB5_6StringNtNtCs8uuN1nrGffB_4core3fmt5Write10write_char,"ax",@progbits
    .p2align 4
    .type	_RNvXsZ_NtCs3BN1jqgSbDf_5alloc6stringNtB5_6StringNtNtCs8uuN1nrGffB_4core3fmt5Write10write_char,@function
_RNvXsZ_NtCs3BN1jqgSbDf_5alloc6stringNtB5_6StringNtNtCs8uuN1nrGffB_4core3fmt5Write10write_char:
    .cfi_startproc
    pushq	%rbp
    .cfi_def_cfa_offset 16
    pushq	%r15
    .cfi_def_cfa_offset 24
    pushq	%r14
    .cfi_def_cfa_offset 32
    pushq	%rbx
    .cfi_def_cfa_offset 40
    pushq	%rax
    .cfi_def_cfa_offset 48
    .cfi_offset %rbx, -40
    .cfi_offset %r14, -32
    .cfi_offset %r15, -24
    .cfi_offset %rbp, -16
    movq	16(%rdi), %rbx
    movl	$1, %r14d
    cmpl	$128, %esi
    jb	.LBB6_3
    movl	$2, %r14d
    cmpl	$2048, %esi
    jb	.LBB6_3
    cmpl	$65536, %esi
    movl	$4, %r14d
    sbbq	$0, %r14
.LBB6_3:
    movq	(%rdi), %rax
    subq	%rbx, %rax
    cmpq	%rax, %r14
    ja	.LBB6_4
    movq	8(%rdi), %rax
    cmpl	$128, %esi
    jae	.LBB6_6
.LBB6_12:
    movb	%sil, (%rax,%rbx)
    jmp	.LBB6_11
.LBB6_4:
    movq	%rdi, %r15
    movl	%esi, %ebp
    movq	%rbx, %rsi
    movq	%r14, %rdx
    callq	_RINvNvMs5_NtCs3BN1jqgSbDf_5alloc7raw_vecINtB8_11RawVecInnerpE7reserve21do_reserve_and_handleNtNtBa_5alloc6GlobalECsaR89uQcNGPJ_11orphan_impl
    movl	%ebp, %esi
    movq	%r15, %rdi
    movq	8(%rdi), %rax
    cmpl	$128, %esi
    jb	.LBB6_12
.LBB6_6:
    movl	%esi, %ecx
    andb	$63, %cl
    orb	$-128, %cl
    movl	%esi, %edx
    shrl	$6, %edx
    cmpl	$2048, %esi
    jae	.LBB6_8
    orb	$-64, %dl
    movb	%dl, (%rax,%rbx)
    movb	%cl, 1(%rax,%rbx)
    jmp	.LBB6_11
.LBB6_8:
    andb	$63, %dl
    orb	$-128, %dl
    movl	%esi, %r8d
    shrl	$12, %r8d
    cmpl	$65535, %esi
    ja	.LBB6_10
    orb	$-32, %r8b
    movb	%r8b, (%rax,%rbx)
    movb	%dl, 1(%rax,%rbx)
    movb	%cl, 2(%rax,%rbx)
    jmp	.LBB6_11
.LBB6_10:
    andb	$63, %r8b
    orb	$-128, %r8b
    shrl	$18, %esi
    orb	$-16, %sil
    movb	%sil, (%rax,%rbx)
    movb	%r8b, 1(%rax,%rbx)
    movb	%dl, 2(%rax,%rbx)
    movb	%cl, 3(%rax,%rbx)
.LBB6_11:
    addq	%rbx, %r14
    movq	%r14, 16(%rdi)
    xorl	%eax, %eax
    addq	$8, %rsp
    .cfi_def_cfa_offset 40
    popq	%rbx
    .cfi_def_cfa_offset 32
    popq	%r14
    .cfi_def_cfa_offset 24
    popq	%r15
    .cfi_def_cfa_offset 16
    popq	%rbp
    .cfi_def_cfa_offset 8
    retq
.Lfunc_end6:
    .size	_RNvXsZ_NtCs3BN1jqgSbDf_5alloc6stringNtB5_6StringNtNtCs8uuN1nrGffB_4core3fmt5Write10write_char, .Lfunc_end6-_RNvXsZ_NtCs3BN1jqgSbDf_5alloc6stringNtB5_6StringNtNtCs8uuN1nrGffB_4core3fmt5Write10write_char
    .cfi_endproc

    .section	.text._RNvXsZ_NtCs3BN1jqgSbDf_5alloc6stringNtB5_6StringNtNtCs8uuN1nrGffB_4core3fmt5Write9write_str,"ax",@progbits
    .p2align 4
    .type	_RNvXsZ_NtCs3BN1jqgSbDf_5alloc6stringNtB5_6StringNtNtCs8uuN1nrGffB_4core3fmt5Write9write_str,@function
_RNvXsZ_NtCs3BN1jqgSbDf_5alloc6stringNtB5_6StringNtNtCs8uuN1nrGffB_4core3fmt5Write9write_str:
    .cfi_startproc
    pushq	%r15
    .cfi_def_cfa_offset 16
    pushq	%r14
    .cfi_def_cfa_offset 24
    pushq	%r12
    .cfi_def_cfa_offset 32
    pushq	%rbx
    .cfi_def_cfa_offset 40
    pushq	%rax
    .cfi_def_cfa_offset 48
    .cfi_offset %rbx, -40
    .cfi_offset %r12, -32
    .cfi_offset %r14, -24
    .cfi_offset %r15, -16
    movq	%rdx, %rbx
    movq	%rdi, %r14
    movq	(%rdi), %rax
    movq	16(%rdi), %r15
    subq	%r15, %rax
    cmpq	%rax, %rdx
    ja	.LBB7_1
    testq	%rbx, %rbx
    je	.LBB7_4
.LBB7_3:
    movq	8(%r14), %rdi
    addq	%r15, %rdi
    movq	%rbx, %rdx
    callq	*memcpy@GOTPCREL(%rip)
.LBB7_4:
    addq	%rbx, %r15
    movq	%r15, 16(%r14)
    xorl	%eax, %eax
    addq	$8, %rsp
    .cfi_def_cfa_offset 40
    popq	%rbx
    .cfi_def_cfa_offset 32
    popq	%r12
    .cfi_def_cfa_offset 24
    popq	%r14
    .cfi_def_cfa_offset 16
    popq	%r15
    .cfi_def_cfa_offset 8
    retq
.LBB7_1:
    .cfi_def_cfa_offset 48
    movq	%r14, %rdi
    movq	%rsi, %r12
    movq	%r15, %rsi
    movq	%rbx, %rdx
    callq	_RINvNvMs5_NtCs3BN1jqgSbDf_5alloc7raw_vecINtB8_11RawVecInnerpE7reserve21do_reserve_and_handleNtNtBa_5alloc6GlobalECsaR89uQcNGPJ_11orphan_impl
    movq	%r12, %rsi
    movq	16(%r14), %r15
    jmp	.LBB7_3
.Lfunc_end7:
    .size	_RNvXsZ_NtCs3BN1jqgSbDf_5alloc6stringNtB5_6StringNtNtCs8uuN1nrGffB_4core3fmt5Write9write_str, .Lfunc_end7-_RNvXsZ_NtCs3BN1jqgSbDf_5alloc6stringNtB5_6StringNtNtCs8uuN1nrGffB_4core3fmt5Write9write_str
    .cfi_endproc

    .section	.text._RNvXsr_NtCs3BN1jqgSbDf_5alloc3vecINtB5_3VechENtNtCs8uuN1nrGffB_4core3fmt5Debug3fmtCsaR89uQcNGPJ_11orphan_impl,"ax",@progbits
    .p2align 4
    .type	_RNvXsr_NtCs3BN1jqgSbDf_5alloc3vecINtB5_3VechENtNtCs8uuN1nrGffB_4core3fmt5Debug3fmtCsaR89uQcNGPJ_11orphan_impl,@function
_RNvXsr_NtCs3BN1jqgSbDf_5alloc3vecINtB5_3VechENtNtCs8uuN1nrGffB_4core3fmt5Debug3fmtCsaR89uQcNGPJ_11orphan_impl:
    .cfi_startproc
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
    movq	8(%rdi), %r12
    movq	16(%rdi), %r13
    leaq	8(%rsp), %rdi
    callq	*_RNvMsa_NtCs8uuN1nrGffB_4core3fmtNtB5_9Formatter10debug_list@GOTPCREL(%rip)
    testq	%r13, %r13
    je	.LBB8_3
    leaq	.Lanon.1e4eb9f19b36da488848a69f1510fa3a.0(%rip), %rbx
    leaq	8(%rsp), %r14
    movq	%rsp, %r15
    movq	_RNvMs6_NtNtCs8uuN1nrGffB_4core3fmt8buildersNtB5_9DebugList5entry@GOTPCREL(%rip), %rbp
    .p2align	4
.LBB8_2:
    movq	%r12, (%rsp)
    incq	%r12
    movq	%r14, %rdi
    movq	%r15, %rsi
    movq	%rbx, %rdx
    callq	*%rbp
    decq	%r13
    jne	.LBB8_2
.LBB8_3:
    leaq	8(%rsp), %rdi
    callq	*_RNvMs6_NtNtCs8uuN1nrGffB_4core3fmt8buildersNtB5_9DebugList6finish@GOTPCREL(%rip)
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
.Lfunc_end8:
    .size	_RNvXsr_NtCs3BN1jqgSbDf_5alloc3vecINtB5_3VechENtNtCs8uuN1nrGffB_4core3fmt5Debug3fmtCsaR89uQcNGPJ_11orphan_impl, .Lfunc_end8-_RNvXsr_NtCs3BN1jqgSbDf_5alloc3vecINtB5_3VechENtNtCs8uuN1nrGffB_4core3fmt5Debug3fmtCsaR89uQcNGPJ_11orphan_impl
    .cfi_endproc

    .section	.text._RNvYNtNtCs3BN1jqgSbDf_5alloc6string6StringNtNtCs8uuN1nrGffB_4core3fmt5Write9write_fmtCsaR89uQcNGPJ_11orphan_impl,"ax",@progbits
    .p2align 4
    .type	_RNvYNtNtCs3BN1jqgSbDf_5alloc6string6StringNtNtCs8uuN1nrGffB_4core3fmt5Write9write_fmtCsaR89uQcNGPJ_11orphan_impl,@function
_RNvYNtNtCs3BN1jqgSbDf_5alloc6string6StringNtNtCs8uuN1nrGffB_4core3fmt5Write9write_fmtCsaR89uQcNGPJ_11orphan_impl:
    .cfi_startproc
    movq	%rdx, %rcx
    movq	%rsi, %rdx
    leaq	.Lanon.1e4eb9f19b36da488848a69f1510fa3a.3(%rip), %rsi
    jmpq	*_RNvNtCs8uuN1nrGffB_4core3fmt5write@GOTPCREL(%rip)
.Lfunc_end9:
    .size	_RNvYNtNtCs3BN1jqgSbDf_5alloc6string6StringNtNtCs8uuN1nrGffB_4core3fmt5Write9write_fmtCsaR89uQcNGPJ_11orphan_impl, .Lfunc_end9-_RNvYNtNtCs3BN1jqgSbDf_5alloc6string6StringNtNtCs8uuN1nrGffB_4core3fmt5Write9write_fmtCsaR89uQcNGPJ_11orphan_impl
    .cfi_endproc

    .section	.text.asff_orphan_impl,"ax",@progbits
    .globl	asff_orphan_impl
    .p2align 4
    .type	asff_orphan_impl,@function
asff_orphan_impl:
.Lfunc_begin0:
    .cfi_startproc
    .cfi_personality 155, DW.ref.rust_eh_personality
    .cfi_lsda 27, .Lexception0
    pushq	%rbx
    .cfi_def_cfa_offset 16
    subq	$80, %rsp
    .cfi_def_cfa_offset 96
    .cfi_offset %rbx, -16
    movq	%rdi, %rbx
    movq	16(%rsi), %rax
    movq	%rax, 48(%rsp)
    movups	(%rsi), %xmm0
    movaps	%xmm0, 32(%rsp)
    movq	$0, 8(%rsp)
    movq	$1, 16(%rsp)
    movq	$0, 24(%rsp)
    leaq	32(%rsp), %rax
    movq	%rax, 64(%rsp)
    leaq	_RNvXsr_NtCs3BN1jqgSbDf_5alloc3vecINtB5_3VechENtNtCs8uuN1nrGffB_4core3fmt5Debug3fmtCsaR89uQcNGPJ_11orphan_impl(%rip), %rax
    movq	%rax, 72(%rsp)
.Ltmp0:
    leaq	.Lanon.1e4eb9f19b36da488848a69f1510fa3a.3(%rip), %rsi
    leaq	.Lanon.1e4eb9f19b36da488848a69f1510fa3a.2(%rip), %rdx
    leaq	8(%rsp), %rdi
    leaq	64(%rsp), %rcx
    callq	*_RNvNtCs8uuN1nrGffB_4core3fmt5write@GOTPCREL(%rip)
.Ltmp1:
    testb	%al, %al
    jne	.LBB10_2
    movq	24(%rsp), %rax
    movq	%rax, 16(%rbx)
    movups	8(%rsp), %xmm0
    movups	%xmm0, (%rbx)
    movq	32(%rsp), %rsi
    testq	%rsi, %rsi
    je	.LBB10_11
    movq	40(%rsp), %rdi
    movl	$1, %edx
    callq	*_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc@GOTPCREL(%rip)
.LBB10_11:
    movq	%rbx, %rax
    addq	$80, %rsp
    .cfi_def_cfa_offset 16
    popq	%rbx
    .cfi_def_cfa_offset 8
    retq
.LBB10_2:
    .cfi_def_cfa_offset 96
.Ltmp2:
    leaq	.Lanon.1e4eb9f19b36da488848a69f1510fa3a.4(%rip), %rdi
    leaq	.Lanon.1e4eb9f19b36da488848a69f1510fa3a.1(%rip), %rcx
    leaq	.Lanon.1e4eb9f19b36da488848a69f1510fa3a.6(%rip), %r8
    leaq	7(%rsp), %rdx
    movl	$55, %esi
    callq	*_RNvNtCs8uuN1nrGffB_4core6result13unwrap_failed@GOTPCREL(%rip)
.Ltmp3:
    ud2
.LBB10_4:
.Ltmp4:
    movq	%rax, %rbx
    movq	8(%rsp), %rsi
    testq	%rsi, %rsi
    jne	.LBB10_5
    movq	32(%rsp), %rsi
    testq	%rsi, %rsi
    jne	.LBB10_7
.LBB10_8:
    movq	%rbx, %rdi
    callq	_Unwind_Resume@PLT
.LBB10_5:
    movq	16(%rsp), %rdi
    movl	$1, %edx
    callq	*_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc@GOTPCREL(%rip)
    movq	32(%rsp), %rsi
    testq	%rsi, %rsi
    je	.LBB10_8
.LBB10_7:
    movq	40(%rsp), %rdi
    movl	$1, %edx
    callq	*_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc@GOTPCREL(%rip)
    movq	%rbx, %rdi
    callq	_Unwind_Resume@PLT
.Lfunc_end10:
    .size	asff_orphan_impl, .Lfunc_end10-asff_orphan_impl
    .cfi_endproc
    .section	.gcc_except_table.asff_orphan_impl,"a",@progbits
    .p2align	2, 0x0
GCC_except_table10:
.Lexception0:
    .byte	255
    .byte	255
    .byte	1
    .uleb128 .Lcst_end0-.Lcst_begin0
.Lcst_begin0:
    .uleb128 .Ltmp0-.Lfunc_begin0
    .uleb128 .Ltmp3-.Ltmp0
    .uleb128 .Ltmp4-.Lfunc_begin0
    .byte	0
    .uleb128 .Ltmp3-.Lfunc_begin0
    .uleb128 .Lfunc_end10-.Ltmp3
    .byte	0
    .byte	0
.Lcst_end0:
    .p2align	2, 0x0

    .type	.Lanon.1e4eb9f19b36da488848a69f1510fa3a.0,@object
    .section	.data.rel.ro..Lanon.1e4eb9f19b36da488848a69f1510fa3a.0,"aw",@progbits
    .p2align	3, 0x0
.Lanon.1e4eb9f19b36da488848a69f1510fa3a.0:
    .asciz	"\000\000\000\000\000\000\000\000\b\000\000\000\000\000\000\000\b\000\000\000\000\000\000"
    .quad	_RNvXs1g_NtCs8uuN1nrGffB_4core3fmtRhNtB6_5Debug3fmtCsaR89uQcNGPJ_11orphan_impl
    .size	.Lanon.1e4eb9f19b36da488848a69f1510fa3a.0, 32

    .type	.Lanon.1e4eb9f19b36da488848a69f1510fa3a.1,@object
    .section	.data.rel.ro..Lanon.1e4eb9f19b36da488848a69f1510fa3a.1,"aw",@progbits
    .p2align	3, 0x0
.Lanon.1e4eb9f19b36da488848a69f1510fa3a.1:
    .asciz	"\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\001\000\000\000\000\000\000"
    .quad	_RNvXsK_NtCs8uuN1nrGffB_4core3fmtNtB5_5ErrorNtB5_5Debug3fmt
    .size	.Lanon.1e4eb9f19b36da488848a69f1510fa3a.1, 32

    .type	.Lanon.1e4eb9f19b36da488848a69f1510fa3a.2,@object
    .section	.rodata.str1.1,"aMS",@progbits,1
.Lanon.1e4eb9f19b36da488848a69f1510fa3a.2:
    .asciz	"\300"
    .size	.Lanon.1e4eb9f19b36da488848a69f1510fa3a.2, 2

    .type	.Lanon.1e4eb9f19b36da488848a69f1510fa3a.3,@object
    .section	.data.rel.ro..Lanon.1e4eb9f19b36da488848a69f1510fa3a.3,"aw",@progbits
    .p2align	3, 0x0
.Lanon.1e4eb9f19b36da488848a69f1510fa3a.3:
    .quad	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueNtNtCs3BN1jqgSbDf_5alloc6string6StringECsaR89uQcNGPJ_11orphan_impl
    .asciz	"\030\000\000\000\000\000\000\000\b\000\000\000\000\000\000"
    .quad	_RNvXsZ_NtCs3BN1jqgSbDf_5alloc6stringNtB5_6StringNtNtCs8uuN1nrGffB_4core3fmt5Write9write_str
    .quad	_RNvXsZ_NtCs3BN1jqgSbDf_5alloc6stringNtB5_6StringNtNtCs8uuN1nrGffB_4core3fmt5Write10write_char
    .quad	_RNvYNtNtCs3BN1jqgSbDf_5alloc6string6StringNtNtCs8uuN1nrGffB_4core3fmt5Write9write_fmtCsaR89uQcNGPJ_11orphan_impl
    .size	.Lanon.1e4eb9f19b36da488848a69f1510fa3a.3, 48

    .type	.Lanon.1e4eb9f19b36da488848a69f1510fa3a.4,@object
    .section	.rodata..Lanon.1e4eb9f19b36da488848a69f1510fa3a.4,"a",@progbits
.Lanon.1e4eb9f19b36da488848a69f1510fa3a.4:
    .ascii	"a Display implementation returned an error unexpectedly"
    .size	.Lanon.1e4eb9f19b36da488848a69f1510fa3a.4, 55

    .type	.Lanon.1e4eb9f19b36da488848a69f1510fa3a.5,@object
    .section	.rodata.str1.1,"aMS",@progbits,1
.Lanon.1e4eb9f19b36da488848a69f1510fa3a.5:
    .asciz	"/home/lightjunction/.rustup/toolchains/stable-x86_64-unknown-linux-gnu/lib/rustlib/src/rust/library/alloc/src/string.rs"
    .size	.Lanon.1e4eb9f19b36da488848a69f1510fa3a.5, 120

    .type	.Lanon.1e4eb9f19b36da488848a69f1510fa3a.6,@object
    .section	.data.rel.ro..Lanon.1e4eb9f19b36da488848a69f1510fa3a.6,"aw",@progbits
    .p2align	3, 0x0
.Lanon.1e4eb9f19b36da488848a69f1510fa3a.6:
    .quad	.Lanon.1e4eb9f19b36da488848a69f1510fa3a.5
    .asciz	"w\000\000\000\000\000\000\000\260\013\000\000\016\000\000"
    .size	.Lanon.1e4eb9f19b36da488848a69f1510fa3a.6, 24

    .type	.Lanon.1e4eb9f19b36da488848a69f1510fa3a.7,@object
    .section	.rodata..Lanon.1e4eb9f19b36da488848a69f1510fa3a.7,"a",@progbits
.Lanon.1e4eb9f19b36da488848a69f1510fa3a.7:
    .ascii	"Error"
    .size	.Lanon.1e4eb9f19b36da488848a69f1510fa3a.7, 5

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
