.ifndef ASFF_SCAN_OPS_INC
.equ ASFF_SCAN_OPS_INC, 1

# Spaces jump to space. Tabs fall through. Other bytes jump to other.
.macro scan_space_tab_branch width, value, space, other
    cmp\width\() $' ', \value
    je \space
    cmp\width\() $'\t', \value
    jne \other
.endm

# Compare the scanner token in %rdi. ZF is set if the comparison fails.
.macro scan_test literal
    leaq  \literal(%rip), %rsi
    call  asff_scan_streq
    testl %eax, %eax
.endm

.macro scan_prefix literal
    leaq  \literal(%rip), %rsi
    call  asff_scan_starts_with
    testl %eax, %eax
.endm

# Compare two static strings. Returns a boolean in %eax.
.macro scan_equal left, right
    leaq  \left(%rip), %rdi
    leaq  \right(%rip), %rsi
    call  asff_scan_streq
.endm

# Reset named scan state without touching registers or flags.
.macro clear_qwords symbols:vararg
    .irp symbol, \symbols
        movq  $0, \symbol(%rip)
    .endr
.endm

# Run the named string predicate on two literals and set ZF from its result.
.macro scan_test_pair predicate, left, right
    leaq  \left(%rip), %rdi
    leaq  \right(%rip), %rsi
    call  \predicate
    testl %eax, %eax
.endm


# Copy a static C string and return its end pointer in %rax.
.macro scan_copy_text destination, text
    leaq  \destination(%rip), %rdi
    leaq  \text(%rip), %rsi
    call  mem_strcpy
.endm

# Append a static C string at the end pointer in %rax.
.macro scan_append_text text
    movq  %rax, %rdi
    leaq  \text(%rip), %rsi
    call  mem_strcpy
.endm

.endif
