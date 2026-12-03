    .att_syntax
    .file	"native_checked_index.912715eccb5ada99-cgu.0"
    .section	.text.asff_native_checked_index,"ax",@progbits
    .globl	asff_native_checked_index
    .p2align 4
    .type	asff_native_checked_index,@function
asff_native_checked_index:
    .cfi_startproc
    cmpq	%rsi, %rdx
    jae	.LBB0_2
    movq	(%rdi,%rdx,8), %rax
    retq
.LBB0_2:
    pushq	%rax
    .cfi_def_cfa_offset 16
    leaq	.Lanon.188ec2c37b6cc6698df280c5c6b03385.1(%rip), %rax
    movq	%rdx, %rdi
    movq	%rax, %rdx
    callq	*_RNvNtCs8uuN1nrGffB_4core9panicking18panic_bounds_check@GOTPCREL(%rip)
.Lfunc_end0:
    .size	asff_native_checked_index, .Lfunc_end0-asff_native_checked_index
    .cfi_endproc

    .type	.Lanon.188ec2c37b6cc6698df280c5c6b03385.0,@object
    .section	.rodata.str1.1,"aMS",@progbits,1
.Lanon.188ec2c37b6cc6698df280c5c6b03385.0:
    .asciz	"/home/lightjunction/Documents/GITHUB/asmrsh/asff/tests/rust/native.rs"
    .size	.Lanon.188ec2c37b6cc6698df280c5c6b03385.0, 70

    .type	.Lanon.188ec2c37b6cc6698df280c5c6b03385.1,@object
    .section	.data.rel.ro..Lanon.188ec2c37b6cc6698df280c5c6b03385.1,"aw",@progbits
    .p2align	3, 0x0
.Lanon.188ec2c37b6cc6698df280c5c6b03385.1:
    .quad	.Lanon.188ec2c37b6cc6698df280c5c6b03385.0
    .asciz	"E\000\000\000\000\000\000\000\017\000\000\000\005\000\000"
    .size	.Lanon.188ec2c37b6cc6698df280c5c6b03385.1, 24

    .ident	"rustc version 1.100.0 (0ef1bc386 2026-11-09)"
    .section	".note.GNU-stack","",@progbits
