//! Valid counterparts of the embedded-assembly cases.

use std::arch::global_asm;

// pair: stack_imbalance
#[cfg(stack_imbalance)]
global_asm!(
    r#"
.text
.globl asff_stack_imbalance
asff_stack_imbalance:
    subq  $32, %rsp
    addq  $32, %rsp
    ret
"#,
    options(att_syntax)
);

// pair: callee_saved_clobber
#[cfg(callee_saved_clobber)]
global_asm!(
    r#"
.text
.globl asff_callee_saved_clobber
asff_callee_saved_clobber:
    pushq %r12
    movl  $42, %r12d
    movl  %r12d, %eax
    popq  %r12
    ret
"#,
    options(att_syntax)
);

// pair: return_from_entrypoint
#[cfg(return_from_entrypoint)]
global_asm!(
    r#"
.text
.globl _start
_start:
    xorl  %edi, %edi
    movl  $60, %eax
    syscall
    ud2
"#,
    options(att_syntax)
);

// pair: read_syscall_clobber
#[cfg(read_syscall_clobber)]
global_asm!(
    r#"
.text
.globl asff_read_syscall_clobber
asff_read_syscall_clobber:
    movq  $39, %rax
    syscall
    ret
"#,
    options(att_syntax)
);

// pair: absolute_instead_of_immediate
#[cfg(absolute_instead_of_immediate)]
global_asm!(
    r#"
.text
.globl asff_absolute_instead_of_immediate
asff_absolute_instead_of_immediate:
    movq  $60, %rax
    ret
"#,
    options(att_syntax)
);

// pair: unprepared_dividend
#[cfg(unprepared_dividend)]
global_asm!(
    r#"
.text
.globl asff_unprepared_dividend
asff_unprepared_dividend:
    movq  %rdi, %rax
    testq %rsi, %rsi
    je    .Lzero_divisor
    xorl  %edx, %edx
    divq  %rsi
    ret
.Lzero_divisor:
    xorl  %eax, %eax
    ret
"#,
    options(att_syntax)
);

// pair: writable_text
#[cfg(writable_text)]
global_asm!(
    r#"
.section .text.asff_fixture_rx,"ax",@progbits
.globl asff_writable_text
asff_writable_text:
    ret
"#,
    options(att_syntax)
);

// pair: privileged_instruction
#[cfg(privileged_instruction)]
global_asm!(
    r#"
.text
.globl asff_privileged_instruction
asff_privileged_instruction:
    pause
    ret
"#,
    options(att_syntax)
);

// pair: function_fallthrough
#[cfg(function_fallthrough)]
global_asm!(
    r#"
.text
.globl asff_fn_a
asff_fn_a:
    movq  $1, %rax
    ret
.globl asff_fn_b
asff_fn_b:
    movq  $2, %rax
    ret
"#,
    options(att_syntax)
);

// pair: missing_local_label
#[cfg(missing_local_label)]
global_asm!(
    r#"
.text
.globl asff_missing_local_label
asff_missing_local_label:
    testq %rdi, %rdi
    jz    .Lzero
    movq  %rdi, %rax
    ret
.Lzero:
    xorl  %eax, %eax
    ret
"#,
    options(att_syntax)
);

// pair: missing_syscall_number
#[cfg(missing_syscall_number)]
global_asm!(
    r#"
.text
.globl asff_missing_syscall_number
asff_missing_syscall_number:
    subq  $8, %rsp
    call  asff_helper
    addq  $8, %rsp
    movl  $39, %eax
    syscall
    ret
"#,
    options(att_syntax)
);

// pair: escape_local_pointer
#[cfg(escape_local_pointer)]
global_asm!(
    r#"
.text
.globl asff_escape_local_pointer
asff_escape_local_pointer:
    subq  $16, %rsp
    movq  %rdi, 8(%rsp)
    movq  8(%rsp), %rax
    addq  $16, %rsp
    ret
"#,
    options(att_syntax)
);

// pair: write_past_stack_frame
#[cfg(write_past_stack_frame)]
global_asm!(
    r#"
.text
.globl asff_write_past_stack_frame
asff_write_past_stack_frame:
    subq  $8, %rsp
    movq  %rdi, (%rsp)
    addq  $8, %rsp
    ret
"#,
    options(att_syntax)
);

// pair: write_readonly_data
#[cfg(write_readonly_data)]
global_asm!(
    r#"
.data
writable_byte: .byte 0
.text
.globl asff_write_readonly_data
asff_write_readonly_data:
    movb  $0x90, writable_byte(%rip)
    ret
"#,
    options(att_syntax)
);

// pair: dereference_null
#[cfg(dereference_null)]
global_asm!(
    r#"
.text
.globl asff_dereference_null
asff_dereference_null:
    xorl  %eax, %eax
    testq %rdi, %rdi
    je    .Lnull
    movq  (%rdi), %rax
.Lnull:
    ret
"#,
    options(att_syntax)
);

// pair: read_after_unmap
#[cfg(read_after_unmap)]
global_asm!(
    r#"
.text
.globl asff_read_after_unmap
asff_read_after_unmap:
    pushq %r12
    movq  %rdi, %r12
    movq  8(%r12), %rdx
    movq  %r12, %rdi
    movq  $4096, %rsi
    movq  $11, %rax
    syscall
    movq  %rdx, %rax
    popq  %r12
    ret
"#,
    options(att_syntax)
);

// pair: unchecked_mmap_result
#[cfg(unchecked_mmap_result)]
global_asm!(
    r#"
.text
.globl asff_unchecked_mmap_result
asff_unchecked_mmap_result:
    xorl  %edi, %edi
    movl  $4096, %esi
    movl  $3, %edx
    movl  $0x22, %r10d
    movq  $-1, %r8
    xorl  %r9d, %r9d
    movl  $9, %eax
    syscall
    cmpq  $-4095, %rax
    jae   .Lmap_error
    movq  (%rax), %rdx
.Lmap_error:
    ret
"#,
    options(att_syntax)
);

// pair: uninitialized_stack_read
#[cfg(uninitialized_stack_read)]
global_asm!(
    r#"
.text
.globl asff_uninitialized_stack_read
asff_uninitialized_stack_read:
    subq  $16, %rsp
    movq  %rdi, 8(%rsp)
    movq  8(%rsp), %rax
    addq  $16, %rsp
    ret
"#,
    options(att_syntax)
);

// pair: uninitialized_stack_rmw
#[cfg(uninitialized_stack_rmw)]
global_asm!(
    r#"
.text
.globl asff_uninitialized_stack_rmw
asff_uninitialized_stack_rmw:
    subq  $16, %rsp
    movq  %rdi, 0(%rsp)
    incq  0(%rsp)
    movq  0(%rsp), %rax
    addq  $16, %rsp
    ret
"#,
    options(att_syntax)
);

// pair: uncleared_direction_flag
#[cfg(uncleared_direction_flag)]
global_asm!(
    r#"
.text
.globl asff_uncleared_direction_flag
asff_uncleared_direction_flag:
    std
    rep   movsb
    cld
    ret
"#,
    options(att_syntax)
);

// pair: write_past_static_buffer
#[cfg(write_past_static_buffer)]
global_asm!(
    r#"
.section .bss
small_buf: .space 16
.text
.globl asff_write_past_static_buffer
asff_write_past_static_buffer:
    movq  %rdi, small_buf+8(%rip)
    ret
"#,
    options(att_syntax)
);

// pair: escape_stack_to_global
#[cfg(escape_stack_to_global)]
global_asm!(
    r#"
.section .bss
g_ptr: .space 8
.text
.globl asff_escape_stack_to_global
asff_escape_stack_to_global:
    subq  $16, %rsp
    movq  %rdi, 8(%rsp)
    movq  8(%rsp), %rax
    movq  %rax, g_ptr(%rip)
    movl  $1, %eax
    addq  $16, %rsp
    ret
"#,
    options(att_syntax)
);

// pair: truncate_pointer
#[cfg(truncate_pointer)]
global_asm!(
    r#"
.section .bss
buf_t53: .space 64
.text
.globl asff_truncate_pointer
asff_truncate_pointer:
    leaq  buf_t53(%rip), %rax
    movq  %rax, %rdi
    movq  (%rdi), %rax
    ret
"#,
    options(att_syntax)
);

// pair: writable_executable_mapping
#[cfg(writable_executable_mapping)]
global_asm!(
    r#"
.text
.globl asff_writable_executable_mapping
asff_writable_executable_mapping:
    xorl  %edi, %edi
    movq  $4096, %rsi
    movq  $3, %rdx
    movq  $0x22, %r10
    movq  $-1, %r8
    xorl  %r9d, %r9d
    movq  $9, %rax
    syscall
    ret
"#,
    options(att_syntax)
);

// pair: raw_stack_copy
#[cfg(raw_stack_copy)]
global_asm!(
    r#"
.text
.globl asff_raw_stack_copy
asff_raw_stack_copy:
    subq $16, %rsp
    movq %rsi, 8(%rsp)
    movq 8(%rsp), %rcx
    movq %rcx, (%rdi)
    addq $16, %rsp
    ret
"#,
    options(att_syntax)
);

// pair: stack_copy_then_read
#[cfg(stack_copy_then_read)]
global_asm!(
    r#"
.text
.globl asff_stack_copy_then_read
asff_stack_copy_then_read:
    subq $16, %rsp
    movq %rsi, 8(%rsp)
    movq 8(%rsp), %rcx
    movq %rcx, (%rdi)
    cmpb $1, %cl
    addq $16, %rsp
    ret
"#,
    options(att_syntax)
);
