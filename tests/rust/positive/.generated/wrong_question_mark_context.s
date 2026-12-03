    .att_syntax
    .file	"wrong_question_mark_context.d1381c854ef28a18-cgu.0"
    .section	.text.asff_wrong_question_mark_context,"ax",@progbits
    .globl	asff_wrong_question_mark_context
    .p2align 4
    .type	asff_wrong_question_mark_context,@function
asff_wrong_question_mark_context:
    .cfi_startproc
    movl	%esi, %edx
    incl	%edx
    setne	%al
    andb	%dil, %al
    movzbl	%al, %eax
    retq
.Lfunc_end0:
    .size	asff_wrong_question_mark_context, .Lfunc_end0-asff_wrong_question_mark_context
    .cfi_endproc

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
