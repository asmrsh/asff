    .att_syntax
    .file	"native_store_stack_pointer.8827d97b456d264d-cgu.0"
    .section	.text.asff_native_store_stack_pointer,"ax",@progbits
    .globl	asff_native_store_stack_pointer
    .p2align 4
    .type	asff_native_store_stack_pointer,@function
asff_native_store_stack_pointer:
    .cfi_startproc
    leaq	-8(%rsp), %rax
    movq	%rax, _RNvCsbGKI3bVharN_26native_store_stack_pointer15ESCAPED_POINTER(%rip)
    movl	$1, %eax
    retq
.Lfunc_end0:
    .size	asff_native_store_stack_pointer, .Lfunc_end0-asff_native_store_stack_pointer
    .cfi_endproc

    .type	_RNvCsbGKI3bVharN_26native_store_stack_pointer15ESCAPED_POINTER,@object
    .section	.bss._RNvCsbGKI3bVharN_26native_store_stack_pointer15ESCAPED_POINTER,"aw",@nobits
    .p2align	3, 0x0
_RNvCsbGKI3bVharN_26native_store_stack_pointer15ESCAPED_POINTER:
    .zero	8
    .size	_RNvCsbGKI3bVharN_26native_store_stack_pointer15ESCAPED_POINTER, 8

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
