    .att_syntax
    .file	"or_pattern_wrong_binding_type.474213e588d1c67d-cgu.0"
    .section	.text.asff_or_pattern_wrong_binding_type,"ax",@progbits
    .globl	asff_or_pattern_wrong_binding_type
    .p2align 4
    .type	asff_or_pattern_wrong_binding_type,@function
asff_or_pattern_wrong_binding_type:
    .cfi_startproc
    movl	%edi, %ecx
    movl	%edi, %edx
    shrl	$16, %edx
    movzbl	%ch, %eax
    testb	$1, %cl
    cmovnel	%edx, %eax
    retq
.Lfunc_end0:
    .size	asff_or_pattern_wrong_binding_type, .Lfunc_end0-asff_or_pattern_wrong_binding_type
    .cfi_endproc

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
