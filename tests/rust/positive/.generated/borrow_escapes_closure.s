    .att_syntax
    .file	"borrow_escapes_closure.defe1e11ac4d2438-cgu.0"
    .section	.text._RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtCs3BN1jqgSbDf_5alloc3vec3VecNtNtBG_6string6StringEECsj8Z2TqqewVU_22borrow_escapes_closure,"ax",@progbits
    .p2align 4
    .type	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtCs3BN1jqgSbDf_5alloc3vec3VecNtNtBG_6string6StringEECsj8Z2TqqewVU_22borrow_escapes_closure,@function
_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtCs3BN1jqgSbDf_5alloc3vec3VecNtNtBG_6string6StringEECsj8Z2TqqewVU_22borrow_escapes_closure:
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
    .cfi_offset %rbx, -48
    .cfi_offset %r12, -40
    .cfi_offset %r13, -32
    .cfi_offset %r14, -24
    .cfi_offset %r15, -16
    movq	%rdi, %r14
    movq	8(%rdi), %rbx
    movq	16(%rdi), %r15
    testq	%r15, %r15
    je	.LBB0_5
    leaq	8(%rbx), %r12
    movq	_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc@GOTPCREL(%rip), %r13
    jmp	.LBB0_2
    .p2align	4
.LBB0_4:
    addq	$24, %r12
    decq	%r15
    je	.LBB0_5
.LBB0_2:
    movq	-8(%r12), %rsi
    testq	%rsi, %rsi
    je	.LBB0_4
    movq	(%r12), %rdi
    movl	$1, %edx
    callq	*%r13
    jmp	.LBB0_4
.LBB0_5:
    movq	(%r14), %rax
    testq	%rax, %rax
    je	.LBB0_6
    shlq	$3, %rax
    leaq	(%rax,%rax,2), %rsi
    movl	$8, %edx
    movq	%rbx, %rdi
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
    jmpq	*_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc@GOTPCREL(%rip)
.LBB0_6:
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
.Lfunc_end0:
    .size	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtCs3BN1jqgSbDf_5alloc3vec3VecNtNtBG_6string6StringEECsj8Z2TqqewVU_22borrow_escapes_closure, .Lfunc_end0-_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtCs3BN1jqgSbDf_5alloc3vec3VecNtNtBG_6string6StringEECsj8Z2TqqewVU_22borrow_escapes_closure
    .cfi_endproc

    .section	.text.asff_borrow_escapes_closure,"ax",@progbits
    .globl	asff_borrow_escapes_closure
    .p2align 4
    .type	asff_borrow_escapes_closure,@function
asff_borrow_escapes_closure:
.Lfunc_begin0:
    .cfi_startproc
    .cfi_personality 155, DW.ref.rust_eh_personality
    .cfi_lsda 27, .Lexception0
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
    subq	$32, %rsp
    .cfi_def_cfa_offset 80
    .cfi_offset %rbx, -48
    .cfi_offset %r12, -40
    .cfi_offset %r13, -32
    .cfi_offset %r14, -24
    .cfi_offset %r15, -16
    movq	%rdx, %rbx
    movq	$0, 8(%rsp)
    movq	$8, 16(%rsp)
    movq	$0, 24(%rsp)
    testq	%rdx, %rdx
    js	.LBB1_1
    movq	%rdi, %r14
    je	.LBB1_3
    movq	%rsi, %r12
    callq	*_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2@GOTPCREL(%rip)
    movl	$1, %r13d
    movl	$1, %esi
    movq	%rbx, %rdi
    callq	*_RNvCs5WqGp7zLRnA_7___rustc12___rust_alloc@GOTPCREL(%rip)
    testq	%rax, %rax
    je	.LBB1_5
    movq	%rax, %r15
    movq	%rax, %rdi
    movq	%r12, %rsi
    movq	%rbx, %rdx
    callq	*memcpy@GOTPCREL(%rip)
    jmp	.LBB1_10
.LBB1_3:
    movl	$1, %r15d
.LBB1_10:
.Ltmp3:
    leaq	8(%rsp), %rdi
    callq	*_RNvMs7_NtCs3BN1jqgSbDf_5alloc7raw_vecINtB5_6RawVecNtNtB7_6string6StringE8grow_oneCsh0g7Hz38UNf_3std@GOTPCREL(%rip)
.Ltmp4:
    movq	16(%rsp), %rax
    movq	%rbx, (%rax)
    movq	%r15, 8(%rax)
    movq	%rbx, 16(%rax)
    movq	$1, 24(%rsp)
    movups	8(%rsp), %xmm0
    movups	%xmm0, (%r14)
    movq	$1, 16(%r14)
    movq	%r14, %rax
    addq	$32, %rsp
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
.LBB1_1:
    .cfi_def_cfa_offset 80
    xorl	%r13d, %r13d
.LBB1_5:
.Ltmp0:
    movq	%r13, %rdi
    movq	%rbx, %rsi
    callq	*_RNvNtCs3BN1jqgSbDf_5alloc7raw_vec12handle_error@GOTPCREL(%rip)
.Ltmp1:
    ud2
.LBB1_7:
.Ltmp5:
    movq	%rax, %r14
    testq	%rbx, %rbx
    je	.LBB1_13
    movl	$1, %edx
    movq	%r15, %rdi
    movq	%rbx, %rsi
    callq	*_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc@GOTPCREL(%rip)
    leaq	8(%rsp), %rdi
    callq	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtCs3BN1jqgSbDf_5alloc3vec3VecNtNtBG_6string6StringEECsj8Z2TqqewVU_22borrow_escapes_closure
    movq	%r14, %rdi
    callq	_Unwind_Resume@PLT
.LBB1_12:
.Ltmp2:
    movq	%rax, %r14
.LBB1_13:
    leaq	8(%rsp), %rdi
    callq	_RINvNtCs8uuN1nrGffB_4core3ptr9drop_glueINtNtCs3BN1jqgSbDf_5alloc3vec3VecNtNtBG_6string6StringEECsj8Z2TqqewVU_22borrow_escapes_closure
    movq	%r14, %rdi
    callq	_Unwind_Resume@PLT
.Lfunc_end1:
    .size	asff_borrow_escapes_closure, .Lfunc_end1-asff_borrow_escapes_closure
    .cfi_endproc
    .section	.gcc_except_table.asff_borrow_escapes_closure,"a",@progbits
    .p2align	2, 0x0
GCC_except_table1:
.Lexception0:
    .byte	255
    .byte	255
    .byte	1
    .uleb128 .Lcst_end0-.Lcst_begin0
.Lcst_begin0:
    .uleb128 .Lfunc_begin0-.Lfunc_begin0
    .uleb128 .Ltmp3-.Lfunc_begin0
    .byte	0
    .byte	0
    .uleb128 .Ltmp3-.Lfunc_begin0
    .uleb128 .Ltmp4-.Ltmp3
    .uleb128 .Ltmp5-.Lfunc_begin0
    .byte	0
    .uleb128 .Ltmp0-.Lfunc_begin0
    .uleb128 .Ltmp1-.Ltmp0
    .uleb128 .Ltmp2-.Lfunc_begin0
    .byte	0
    .uleb128 .Ltmp1-.Lfunc_begin0
    .uleb128 .Lfunc_end1-.Ltmp1
    .byte	0
    .byte	0
.Lcst_end0:
    .p2align	2, 0x0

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
