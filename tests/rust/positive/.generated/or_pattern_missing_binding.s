    .att_syntax
    .file	"or_pattern_missing_binding.145036bd041a4298-cgu.0"
    .section	.text.asff_or_pattern_missing_binding,"ax",@progbits
    .globl	asff_or_pattern_missing_binding
    .p2align 4
    .type	asff_or_pattern_missing_binding,@function
asff_or_pattern_missing_binding:
    .cfi_startproc
    testb	%sil, %sil
    setne	%al
    andb	%dil, %al
    retq
.Lfunc_end0:
    .size	asff_or_pattern_missing_binding, .Lfunc_end0-asff_or_pattern_missing_binding
    .cfi_endproc

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
