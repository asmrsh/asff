#!/usr/bin/env bash
set -euo pipefail

ASFF="${1:-$(pwd)/build/asff}"
TMP="$(mktemp -d /tmp/asff-torture-XXXXXX)"
trap 'rm -rf "$TMP"' EXIT

PASS=0
FAIL=0

expect_rule() {
    local id="$1"
    local rule="$2"
    local file="$3"
    local extra="${4:-}"
    local out rc=0
    out=$("$ASFF" check $extra "$file" 2>&1) || rc=$?
    if [ "$rc" -ne 0 ] && printf '%s\n' "$out" | grep -q "$rule"; then
        printf "  \033[32mPASS\033[0m [%s] caught %s\n" "$id" "$rule"
        PASS=$((PASS + 1))
    else
        printf "  \033[31mFAIL\033[0m [%s] expected %s (rc=%d)\n%s\n" "$id" "$rule" "$rc" "$out"
        FAIL=$((FAIL + 1))
    fi
}

expect_clean() {
    local id="$1"
    local file="$2"
    local extra="${3:-}"
    local out rc=0
    out=$("$ASFF" check $extra "$file" 2>&1) || rc=$?
    if [ "$rc" -eq 0 ]; then
        printf "  \033[32mPASS\033[0m [%s] clean (0 false positives)\n" "$id"
        PASS=$((PASS + 1))
    else
        printf "  \033[31mFAIL\033[0m [%s] unexpected error (rc=%d)\n%s\n" "$id" "$rc" "$out"
        FAIL=$((FAIL + 1))
    fi
}

echo "=== Adversarial Safety Torture Suite for asff ==="

# T01: Stack leak by 8 bytes (unbalanced push/pop)
cat > "$TMP/t01.s" <<'EOF'
.text
.globl asff_t01
asff_t01:
    pushq %rbx
    pushq %r12
    popq  %r12
    ret
EOF
expect_rule "T01-stack-leak" "S001" "$TMP/t01.s"

# T02: Stack sub/add mismatch (subq $32 vs addq $24)
cat > "$TMP/t02.s" <<'EOF'
.text
.globl asff_t02
asff_t02:
    subq  $32, %rsp
    addq  $24, %rsp
    ret
EOF
expect_rule "T02-rsp-mismatch" "S001" "$TMP/t02.s"

# T03: Multi-exit function where error branch forgets popq %rbx
cat > "$TMP/t03.s" <<'EOF'
.text
.globl asff_t03
asff_t03:
    pushq %rbx
    testq %rdi, %rdi
    jz    .Lerr
    movq  %rdi, %rbx
    movq  %rbx, %rax
    popq  %rbx
    ret
.Lerr:
    movq  $-1, %rax
    ret
EOF
expect_rule "T03-multi-exit-leak" "S001" "$TMP/t03.s"

# T04: Swapped callee-saved pop order (silently swaps caller's rbx & r12!)
cat > "$TMP/t04.s" <<'EOF'
.text
.globl asff_t04
asff_t04:
    pushq %rbx
    pushq %r12
    movq  $1, %rbx
    movq  $2, %r12
    popq  %rbx
    popq  %r12
    ret
EOF
expect_rule "T04-swapped-pop" "S002" "$TMP/t04.s"

# T05: Sneaky 32-bit/8-bit subregister clobber of callee-saved reg (%r12d / %bl)
cat > "$TMP/t05.s" <<'EOF'
.text
.globl asff_t05
asff_t05:
    movl  $42, %r12d
    ret
EOF
expect_rule "T05-subreg-clobber" "S002" "$TMP/t05.s"

# T06: _start returning with ret (guaranteed SIGSEGV in -nostdlib)
cat > "$TMP/t06.s" <<'EOF'
.text
.globl _start
_start:
    xorl  %eax, %eax
    ret
EOF
expect_rule "T06-start-ret" "S003" "$TMP/t06.s"

# T07: Reading %rcx after syscall without reload
cat > "$TMP/t07.s" <<'EOF'
.text
.globl asff_t07
asff_t07:
    movq  $39, %rax
    syscall
    movq  %rcx, %rax
    ret
EOF
expect_rule "T07-syscall-rcx" "S004" "$TMP/t07.s"

# T08: Sneaky memory-index read (%rdi,%r11,8) after syscall
cat > "$TMP/t08.s" <<'EOF'
.text
.globl asff_t08
asff_t08:
    movq  $39, %rax
    syscall
    movq  (%rdi,%r11,8), %rax
    ret
EOF
expect_rule "T08-syscall-r11-mem" "S004" "$TMP/t08.s"

# T09: Missing `$` immediate prefix (movq 60, %rax -> dereferences NULL+60!)
cat > "$TMP/t09.s" <<'EOF'
.text
.globl asff_t09
asff_t09:
    movq  60, %rax
    ret
EOF
expect_rule "T09-missing-dollar-dec" "S005" "$TMP/t09.s"

# T10: Missing `$` on hex immediate (addq 0x10, %rsp)
cat > "$TMP/t10.s" <<'EOF'
.text
.globl asff_t10
asff_t10:
    addq  0x10, %rsp
    ret
EOF
expect_rule "T10-missing-dollar-hex" "S005" "$TMP/t10.s"

# T11: divq without zeroing %rdx
cat > "$TMP/t11.s" <<'EOF'
.text
.globl asff_t11
asff_t11:
    movq  %rdi, %rax
    divq  %rsi
    ret
EOF
expect_rule "T11-div-dirty-rdx" "S006" "$TMP/t11.s"

# T12: idivq after call clobbered %rdx
cat > "$TMP/t12.s" <<'EOF'
.text
.globl asff_t12
asff_t12:
    cqto
    call  asff_helper
    idivq %rsi
    ret
EOF
expect_rule "T12-idiv-after-call" "S006" "$TMP/t12.s"

# T13: W^X violation (.section .text.evil,"awx")
cat > "$TMP/t13.s" <<'EOF'
.section .text.evil,"awx",@progbits
.globl asff_t13
asff_t13:
    ret
EOF
expect_rule "T13-wx-section" "S007" "$TMP/t13.s"

# T14: 32-bit int $0x80 syscall on x86_64
cat > "$TMP/t14.s" <<'EOF'
.text
.globl asff_t14
asff_t14:
    movl  $1, %eax
    int   $0x80
    ret
EOF
expect_rule "T14-int-0x80" "S008" "$TMP/t14.s"

# T15: Privileged ring-0 instruction (hlt)
cat > "$TMP/t15.s" <<'EOF'
.text
.globl asff_t15
asff_t15:
    hlt
    ret
EOF
expect_rule "T15-privileged-hlt" "S008" "$TMP/t15.s"

# T16: Silent fallthrough from global function into next global function
cat > "$TMP/t16.s" <<'EOF'
.text
.globl asff_fn_a
asff_fn_a:
    movq  $1, %rax
.globl asff_fn_b
asff_fn_b:
    movq  $2, %rax
    ret
EOF
expect_rule "T16-fn-fallthrough" "S009" "$TMP/t16.s"

# T17: Undefined local .L* branch target
cat > "$TMP/t17.s" <<'EOF'
.text
.globl asff_t17
asff_t17:
    testq %rdi, %rdi
    jz    .Ldoes_not_exist
    ret
EOF
expect_rule "T17-undef-local-label" "S010" "$TMP/t17.s" "--no-asm"

# T18: syscall without initializing %rax in block (stale %rax after call)
cat > "$TMP/t18.s" <<'EOF'
.text
.globl asff_t18
asff_t18:
    call  asff_helper
    syscall
    ret
EOF
expect_rule "T18-syscall-no-rax" "S011" "$TMP/t18.s"

# T19: Unclosed .ifndef at EOF
cat > "$TMP/t19.s" <<'EOF'
.ifndef MY_GUARD
.text
.globl asff_t19
asff_t19:
    ret
EOF
expect_rule "T19-unclosed-ifndef" "S012" "$TMP/t19.s" "--no-asm"

# T20: Extra .endm with no matching .macro
cat > "$TMP/t20.s" <<'EOF'
.text
.endm
EOF
expect_rule "T20-extra-endm" "S012" "$TMP/t20.s" "--no-asm"

# T21: Invalid register width / encoding (A001 via `as --fatal-warnings`)
cat > "$TMP/t21.s" <<'EOF'
.text
.globl asff_t21
asff_t21:
    movq  %eax, %rbx
    ret
EOF
expect_rule "T21-as-bad-width" "A001" "$TMP/t21.s"

# T22: Namespace violation (N001)
cat > "$TMP/t22.s" <<'EOF'
.text
.globl memcpy
memcpy:
    ret
EOF
expect_rule "T22-namespace-n001" "N001" "$TMP/t22.s"

# T23: Missing .ifndef include guard in .inc (I001)
cat > "$TMP/t23.inc" <<'EOF'
.equ ASFF_FOO, 1
EOF
expect_rule "T23-inc-guard-i001" "I001" "$TMP/t23.inc"

# T24: Trailing whitespace + tab + CRLF + missing EOF newline (W001-W004)
printf '\tmovq $1, %%rax   \r\n.text' > "$TMP/t24.s"
expect_rule "T24-style-w001" "W001" "$TMP/t24.s" "--no-asm"
expect_rule "T24-style-w002" "W002" "$TMP/t24.s" "--no-asm"
expect_rule "T24-style-w003" "W003" "$TMP/t24.s" "--no-asm"
expect_rule "T24-style-w004" "W004" "$TMP/t24.s" "--no-asm"

# T25 (Red-Team): Inline label + dangerous instruction on the SAME line!
cat > "$TMP/t25.s" <<'EOF'
.text
.globl asff_t25
asff_t25: movq 60, %rax
    ret
EOF
expect_rule "T25-inline-label-s005" "S005" "$TMP/t25.s"

# T26 (Red-Team): Semicolon-separated instructions hiding hlt on the same line!
cat > "$TMP/t26.s" <<'EOF'
.text
.globl asff_t26
asff_t26:
    nop; hlt; ret
EOF
expect_rule "T26-semicolon-hidden-hlt" "S008" "$TMP/t26.s"

# T27 (Red-Team): Semicolon-separated syscall + %rcx read on ONE line!
cat > "$TMP/t27.s" <<'EOF'
.text
.globl asff_t27
asff_t27:
    movq $39, %rax; syscall; movq %rcx, %rax; ret
EOF
expect_rule "T27-semicolon-syscall-rcx" "S004" "$TMP/t27.s"

# T28 (Red-Team): Implicit %rcx reader (rep movsb) after syscall!
cat > "$TMP/t28.s" <<'EOF'
.text
.globl asff_t28
asff_t28:
    movq  $39, %rax
    syscall
    rep   movsb
    ret
EOF
expect_rule "T28-rep-after-syscall" "S004" "$TMP/t28.s"

# T29 (Red-Team): xchg clobbering callee-saved %rbx in op1!
cat > "$TMP/t29.s" <<'EOF'
.text
.globl asff_t29
asff_t29:
    xchgq %rbx, %rax
    ret
EOF
expect_rule "T29-xchg-clobber-op1" "S002" "$TMP/t29.s"

echo "=== Rust-Grade Memory Safety Torture Cases (M001-M008) ==="

# T30 (M001): Returning pointer to local stack buffer via %rsp
cat > "$TMP/t30.s" <<'EOF'
.text
.globl asff_t30
asff_t30:
    subq  $16, %rsp
    leaq  (%rsp), %rax
    addq  $16, %rsp
    ret
EOF
expect_rule "T30-dangling-stack-ptr-rsp" "M001" "$TMP/t30.s"

# T31 (M001): Returning local stack pointer via -N(%rbp) copied through another reg
cat > "$TMP/t31.s" <<'EOF'
.text
.globl asff_t31
asff_t31:
    pushq %rbp
    movq  %rsp, %rbp
    subq  $16, %rsp
    leaq  -16(%rbp), %rdi
    movq  %rdi, %rax
    leave
    ret
EOF
expect_rule "T31-dangling-stack-ptr-rbp" "M001" "$TMP/t31.s"

# T32 (M002): Stack red-zone write below %rsp
cat > "$TMP/t32.s" <<'EOF'
.text
.globl asff_t32
asff_t32:
    movq  %rdi, -8(%rsp)
    ret
EOF
expect_rule "T32-stack-red-zone-write" "M002" "$TMP/t32.s"

# T33 (M002): Stack buffer out-of-bounds write clobbering return address
cat > "$TMP/t33.s" <<'EOF'
.text
.globl asff_t33
asff_t33:
    pushq %rbx
    subq  $16, %rsp
    movq  %rdi, 24(%rsp)
    addq  $16, %rsp
    popq  %rbx
    ret
EOF
expect_rule "T33-stack-oob-retaddr" "M002" "$TMP/t33.s"

# T34 (M003): Direct write to immutable .rodata symbol
cat > "$TMP/t34.s" <<'EOF'
.section .rodata
ro_str: .asciz "hello"
.text
.globl asff_t34
asff_t34:
    movb  $0, ro_str(%rip)
    ret
EOF
expect_rule "T34-rodata-direct-write" "M003" "$TMP/t34.s"

# T35 (M003): Indirect write through .rodata-tainted pointer + offset
cat > "$TMP/t35.s" <<'EOF'
.section .rodata
ro_buf: .asciz "immutable"
.text
.globl asff_t35
asff_t35:
    leaq  ro_buf(%rip), %rdi
    addq  $2, %rdi
    movb  $'X', (%rdi)
    ret
EOF
expect_rule "T35-rodata-indirect-write" "M003" "$TMP/t35.s"

# T36 (M004): Null pointer dereference after xorl %eax, %eax
cat > "$TMP/t36.s" <<'EOF'
.text
.globl asff_t36
asff_t36:
    xorl  %eax, %eax
    movq  (%rax), %rdx
    ret
EOF
expect_rule "T36-null-deref-xor" "M004" "$TMP/t36.s"

# T37 (M004): Null pointer dereference propagated via mov $0 -> copy
cat > "$TMP/t37.s" <<'EOF'
.text
.globl asff_t37
asff_t37:
    movq  $0, %rdi
    movq  %rdi, %rsi
    movb  $1, (%rsi)
    ret
EOF
expect_rule "T37-null-deref-copy" "M004" "$TMP/t37.s"

# T38 (M005): Use-after-free dereferencing %rdi after munmap syscall
cat > "$TMP/t38.s" <<'EOF'
.text
.globl asff_t38
asff_t38:
    movq  $4096, %rsi
    movq  $11, %rax
    syscall
    movq  (%rdi), %rax
    ret
EOF
expect_rule "T38-uaf-munmap-direct" "M005" "$TMP/t38.s"

# T39 (M005): Use-after-free through callee-saved alias %r12 copied to %rdi
cat > "$TMP/t39.s" <<'EOF'
.text
.globl asff_t39
asff_t39:
    pushq %r12
    movq  %rdi, %r12
    movq  %r12, %rdi
    movq  $4096, %rsi
    movq  $11, %rax
    syscall
    movq  8(%r12), %rax
    popq  %r12
    ret
EOF
expect_rule "T39-uaf-munmap-alias" "M005" "$TMP/t39.s"

# T40 (M005): Double-free calling munmap twice on same pointer
cat > "$TMP/t40.s" <<'EOF'
.text
.globl asff_t40
asff_t40:
    movq  $4096, %rsi
    movq  $11, %rax
    syscall
    movq  $11, %rax
    syscall
    ret
EOF
expect_rule "T40-double-free-munmap" "M005" "$TMP/t40.s"

# T41 (M006): Unchecked mmap syscall return pointer dereference
cat > "$TMP/t41.s" <<'EOF'
.text
.globl asff_t41
asff_t41:
    movq  $9, %rax
    syscall
    movq  (%rax), %rdx
    ret
EOF
expect_rule "T41-unchecked-mmap-deref" "M006" "$TMP/t41.s"

# T42 (M006): Unchecked mmap return copied to %r12 and dereferenced
cat > "$TMP/t42.s" <<'EOF'
.text
.globl asff_t42
asff_t42:
    pushq %r12
    movq  $9, %rax
    syscall
    movq  %rax, %r12
    movq  $1, (%r12)
    popq  %r12
    ret
EOF
expect_rule "T42-unchecked-mmap-copy" "M006" "$TMP/t42.s"

# T43 (M007): Reading uninitialized stack slot
cat > "$TMP/t43.s" <<'EOF'
.text
.globl asff_t43
asff_t43:
    subq  $16, %rsp
    movq  8(%rsp), %rax
    addq  $16, %rsp
    ret
EOF
expect_rule "T43-uninit-stack-read" "M007" "$TMP/t43.s"

# T44 (M007): Read-modify-write (incq) on uninitialized stack slot
cat > "$TMP/t44.s" <<'EOF'
.text
.globl asff_t44
asff_t44:
    subq  $16, %rsp
    incq  0(%rsp)
    addq  $16, %rsp
    ret
EOF
expect_rule "T44-uninit-stack-rmw" "M007" "$TMP/t44.s"

# T45 (M008): Direction flag (std) left set across ret
cat > "$TMP/t45.s" <<'EOF'
.text
.globl asff_t45
asff_t45:
    std
    rep   movsb
    ret
EOF
expect_rule "T45-df-set-ret" "M008" "$TMP/t45.s"

# T46 (M008): Direction flag (std) left set across call
cat > "$TMP/t46.s" <<'EOF'
.text
.globl asff_t46
asff_t46:
    std
    call  asff_helper
    cld
    ret
EOF
expect_rule "T46-df-set-call" "M008" "$TMP/t46.s"

echo "=== Adversarial False-Positive Torture Cases (MUST PASS CLEAN) ==="

# P01: Self-xor %ecx after syscall is write-only zeroing, NOT tainted read!
cat > "$TMP/p01.s" <<'EOF'
.text
.globl asff_p01
asff_p01:
    movq  $39, %rax
    syscall
    xorl  %ecx, %ecx
    movq  %rcx, %rax
    ret
EOF
expect_clean "P01-self-xor-after-syscall" "$TMP/p01.s"

# P02: Multi-exit function with balanced stack on EVERY branch
cat > "$TMP/p02.s" <<'EOF'
.text
.globl asff_p02
asff_p02:
    pushq %rbx
    pushq %r12
    testq %rdi, %rdi
    jz    .Lerr
    movq  %rdi, %rbx
    movq  %rsi, %r12
    leaq  (%rbx,%r12,1), %rax
    popq  %r12
    popq  %rbx
    ret
.Lerr:
    movq  $-1, %rax
    popq  %r12
    popq  %rbx
    ret
EOF
expect_clean "P02-multi-exit-balanced" "$TMP/p02.s"

# P03: Memory offsets (8(%rsp), -16(%rbp)) and numeric local labels (1f)
cat > "$TMP/p03.s" <<'EOF'
.text
.globl asff_p03
asff_p03:
    pushq %rbp
    movq  %rsp, %rbp
    subq  $16, %rsp
    movq  %rdi, -8(%rbp)
    movq  8(%rsp), %rax
    jmp   1f
1:
    leave
    ret
EOF
expect_clean "P03-mem-offsets-and-leave" "$TMP/p03.s"

# P04: Strings in .rodata containing scary keywords ("awx", hlt, ret, int $0x80)
cat > "$TMP/p04.s" <<'EOF'
.section .rodata
msg_scary: .asciz "hlt; int $0x80; .section .text,\"awx\" # not a comment"
.text
.globl asff_p04
asff_p04:
    leaq  msg_scary(%rip), %rax
    ret
EOF
expect_clean "P04-rodata-scary-strings" "$TMP/p04.s"

# P05: Intentional `# asff: allow` escape hatch
cat > "$TMP/p05.s" <<'EOF'
.text
.globl asff_p05
asff_p05:
    movq  $1, %r12   # asff: allow(S002) intentional trampoline
    ret
EOF
expect_clean "P05-inline-allow-escape" "$TMP/p05.s"

# P06: Proper divq with xorl %edx, %edx and idivq with cqto
cat > "$TMP/p06.s" <<'EOF'
.text
.globl asff_p06
asff_p06:
    movq  %rdi, %rax
    xorl  %edx, %edx
    divq  %rsi
    cqto
    idivq %rsi
    ret
EOF
expect_clean "P06-div-idiv-safe" "$TMP/p06.s"

# P07: Properly checked mmap syscall return before dereference
cat > "$TMP/p07.s" <<'EOF'
.text
.globl asff_p07
asff_p07:
    movq  $9, %rax
    syscall
    cmpq  $-4095, %rax
    jae   .Lerr
    movq  (%rax), %rax
    ret
.Lerr:
    xorl  %eax, %eax
    ret
EOF
expect_clean "P07-checked-mmap-deref" "$TMP/p07.s"

# P08: Reading .rodata and writing .bss is completely safe
cat > "$TMP/p08.s" <<'EOF'
.section .rodata
ro_msg: .asciz "ok"
.section .bss
rw_buf: .space 16
.text
.globl asff_p08
asff_p08:
    leaq  ro_msg(%rip), %rsi
    movzbl (%rsi), %eax
    leaq  rw_buf(%rip), %rdi
    movb  %al, (%rdi)
    ret
EOF
expect_clean "P08-rodata-read-bss-write" "$TMP/p08.s"

# P09: Stack slots initialized by direct write or address-escape (leaq)
cat > "$TMP/p09.s" <<'EOF'
.text
.globl asff_p09
asff_p09:
    subq  $24, %rsp
    movq  %rdi, 0(%rsp)
    leaq  8(%rsp), %rsi
    call  asff_fill
    movq  0(%rsp), %rax
    addq  16(%rsp), %rax
    addq  $24, %rsp
    ret
EOF
expect_clean "P09-stack-init-write-and-lea" "$TMP/p09.s"

# P10: Zeroed register reloaded before dereference
cat > "$TMP/p10.s" <<'EOF'
.text
.globl asff_p10
asff_p10:
    xorl  %eax, %eax
    movq  %rdi, %rax
    movq  (%rax), %rax
    ret
EOF
expect_clean "P10-null-reloaded" "$TMP/p10.s"

# P11: Pointer reloaded after munmap before dereference
cat > "$TMP/p11.s" <<'EOF'
.text
.globl asff_p11
asff_p11:
    movq  $4096, %rsi
    movq  $11, %rax
    syscall
    movq  %rdx, %rdi
    movq  (%rdi), %rax
    ret
EOF
expect_clean "P11-munmap-reloaded" "$TMP/p11.s"

# P12: std properly paired with cld before ret
cat > "$TMP/p12.s" <<'EOF'
.text
.globl asff_p12
asff_p12:
    std
    rep   movsb
    cld
    ret
EOF
expect_clean "P12-std-cld-balanced" "$TMP/p12.s"

# P13: Dynamic stack allocation (VLA via subq %reg, %rsp) with %rbp frame pointer
cat > "$TMP/p13.s" <<'EOF'
.text
.globl asff_p13
asff_p13:
    pushq %rbp
    movq  %rsp, %rbp
    subq  %rdi, %rsp
    movq  %rsi, 16(%rsp)
    movq  %rbp, %rsp
    popq  %rbp
    ret
EOF
expect_clean "P13-vla-dynamic-rsp" "$TMP/p13.s"

echo "=== Paranoid Memory Safety Torture Cases (M009-M012 & Deep Hardening) ==="

# T47: M009 — Direct RIP-relative OOB write on .bss symbol
cat > "$TMP/t47.s" <<'EOF'
.section .bss
small_buf: .space 16
.text
.globl asff_t47
asff_t47:
    movq  %rdi, small_buf+12(%rip)
    ret
EOF
expect_rule "T47-bss-direct-oob" "M009" "$TMP/t47.s"

# T48: M009 — Bounded pointer OOB read after leaq + addq
cat > "$TMP/t48.s" <<'EOF'
.section .bss
arr_buf: .space 32
.text
.globl asff_t48
asff_t48:
    leaq  arr_buf(%rip), %rdi
    addq  $28, %rdi
    movq  0(%rdi), %rax
    ret
EOF
expect_rule "T48-bounded-ptr-oob" "M009" "$TMP/t48.s"

# T49: M009 — rep stosb overflows stack buffer
cat > "$TMP/t49.s" <<'EOF'
.text
.globl asff_t49
asff_t49:
    subq  $32, %rsp
    movq  %rsp, %rdi
    xorl  %eax, %eax
    movq  $64, %rcx
    rep   stosb
    addq  $32, %rsp
    ret
EOF
expect_rule "T49-rep-stosb-stack-overflow" "M009" "$TMP/t49.s"

# T50: M009 — rep movsq overflows destination .bss buffer
cat > "$TMP/t50.s" <<'EOF'
.section .bss
dst16: .space 16
src64: .space 64
.text
.globl asff_t50
asff_t50:
    leaq  dst16(%rip), %rdi
    leaq  src64(%rip), %rsi
    movq  $4, %rcx
    rep   movsq
    ret
EOF
expect_rule "T50-rep-movsq-bss-overflow" "M009" "$TMP/t50.s"

# T51: M009 — SYS_READ overflows stack buffer (%rdx > frame)
cat > "$TMP/t51.s" <<'EOF'
.text
.globl asff_t51
asff_t51:
    subq  $32, %rsp
    xorl  %edi, %edi
    movq  %rsp, %rsi
    movq  $128, %rdx
    movq  $0, %rax
    syscall
    addq  $32, %rsp
    ret
EOF
expect_rule "T51-sys-read-stack-overflow" "M009" "$TMP/t51.s"

# T52: M010 — Stack pointer escapes into global .bss variable
cat > "$TMP/t52.s" <<'EOF'
.section .bss
g_ptr: .space 8
.text
.globl asff_t52
asff_t52:
    subq  $16, %rsp
    leaq  0(%rsp), %rax
    movq  %rax, g_ptr(%rip)
    addq  $16, %rsp
    ret
EOF
expect_rule "T52-stack-escape-global" "M010" "$TMP/t52.s"

# T53: M011 — 32-bit movl truncates 64-bit pointer
cat > "$TMP/t53.s" <<'EOF'
.section .bss
buf_t53: .space 64
.text
.globl asff_t53
asff_t53:
    leaq  buf_t53(%rip), %rax
    movl  %eax, %edi
    ret
EOF
expect_rule "T53-ptr-trunc-movl" "M011" "$TMP/t53.s"

# T54: M011 — 32-bit addl truncates 64-bit stack pointer
cat > "$TMP/t54.s" <<'EOF'
.text
.globl asff_t54
asff_t54:
    subq  $32, %rsp
    leaq  0(%rsp), %rdi
    addl  $8, %edi
    addq  $32, %rsp
    ret
EOF
expect_rule "T54-ptr-trunc-addl" "M011" "$TMP/t54.s"

# T55: M012 — Runtime W^X violation in mmap (PROT_READ|PROT_WRITE|PROT_EXEC = 7)
cat > "$TMP/t55.s" <<'EOF'
.text
.globl asff_t55
asff_t55:
    xorl  %edi, %edi
    movq  $4096, %rsi
    movq  $7, %rdx
    movq  $0x22, %r10
    movq  $-1, %r8
    xorl  %r9d, %r9d
    movq  $9, %rax
    syscall
    ret
EOF
expect_rule "T55-runtime-wx-mmap" "M012" "$TMP/t55.s"

# T56: M012 — Runtime W^X violation in mprotect (PROT_WRITE|PROT_EXEC = 6)
cat > "$TMP/t56.s" <<'EOF'
.text
.globl asff_t56
asff_t56:
    movq  $4096, %rsi
    movq  $6, %rdx
    movq  $10, %rax
    syscall
    ret
EOF
expect_rule "T56-runtime-wx-mprotect" "M012" "$TMP/t56.s"

# T57: M002 (width-aware) — Partial overlap write smashing return address (movq at 4(%rsp) in 8-byte frame)
cat > "$TMP/t57.s" <<'EOF'
.text
.globl asff_t57
asff_t57:
    subq  $8, %rsp
    movq  %rdi, 4(%rsp)
    addq  $8, %rsp
    ret
EOF
expect_rule "T57-stack-partial-retaddr-smash" "M002" "$TMP/t57.s"

# T58: M003 — Direct write to immutable .text code section
cat > "$TMP/t58.s" <<'EOF'
.text
.globl asff_t58
asff_t58:
    movb  $0x90, asff_t58(%rip)
    ret
EOF
expect_rule "T58-text-code-write" "M003" "$TMP/t58.s"

# T59: M003 — SYS_READ writing into immutable .rodata buffer
cat > "$TMP/t59.s" <<'EOF'
.section .rodata
const_str: .asciz "immutable"
.text
.globl asff_t59
asff_t59:
    xorl  %edi, %edi
    leaq  const_str(%rip), %rsi
    movq  $4, %rdx
    movq  $0, %rax
    syscall
    ret
EOF
expect_rule "T59-sys-read-into-rodata" "M003" "$TMP/t59.s"

# T60: M004 — Implicit NULL dereference in rep movsb (%rsi is NULL)
cat > "$TMP/t60.s" <<'EOF'
.text
.globl asff_t60
asff_t60:
    xorl  %esi, %esi
    movq  $8, %rcx
    rep   movsb
    ret
EOF
expect_rule "T60-rep-movsb-null-src" "M004" "$TMP/t60.s"

# T61: M005 — Use-after-free passed to SYS_WRITE
cat > "$TMP/t61.s" <<'EOF'
.text
.globl asff_t61
asff_t61:
    movq  $4096, %rsi
    movq  $11, %rax
    syscall
    movq  %rdi, %rsi
    movq  $1, %rdi
    movq  $16, %rdx
    movq  $1, %rax
    syscall
    ret
EOF
expect_rule "T61-sys-write-uaf" "M005" "$TMP/t61.s"

# T62: M006 — Unchecked mmap return passed to rep stosb
cat > "$TMP/t62.s" <<'EOF'
.text
.globl asff_t62
asff_t62:
    movq  $9, %rax
    syscall
    movq  %rax, %rdi
    xorl  %eax, %eax
    movq  $16, %rcx
    rep   stosb
    ret
EOF
expect_rule "T62-rep-stosb-unchecked-mmap" "M006" "$TMP/t62.s"

# P14: In-bounds .bss, bounded ptr, rep stosb, and SYS_READ
cat > "$TMP/p14.s" <<'EOF'
.section .bss
ok_buf: .space 32
.text
.globl asff_p14
asff_p14:
    movq  %rdi, ok_buf+24(%rip)
    leaq  ok_buf(%rip), %rdi
    xorl  %eax, %eax
    movq  $32, %rcx
    rep   stosb
    xorl  %edi, %edi
    leaq  ok_buf(%rip), %rsi
    movq  $32, %rdx
    movq  $0, %rax
    syscall
    ret
EOF
expect_clean "P14-inbounds-bss-rep-syscall" "$TMP/p14.s"

# P15: _start storing %rsp into global (process lifetime, NOT M010)
cat > "$TMP/p15.s" <<'EOF'
.section .bss
saved_argv: .space 8
.text
.globl _start
_start:
    movq  %rsp, saved_argv(%rip)
    movq  $60, %rax
    xorl  %edi, %edi
    syscall
EOF
expect_clean "P15-start-global-rsp-ok" "$TMP/p15.s"

# P16: Proper W^X sequence (mmap RW=3 -> mprotect RX=5)
cat > "$TMP/p16.s" <<'EOF'
.text
.globl asff_p16
asff_p16:
    xorl  %edi, %edi
    movq  $4096, %rsi
    movq  $3, %rdx
    movq  $0x22, %r10
    movq  $-1, %r8
    xorl  %r9d, %r9d
    movq  $9, %rax
    syscall
    cmpq  $-4095, %rax
    jae   .Lp16_err
    movq  %rax, %rdi
    movq  $4096, %rsi
    movq  $5, %rdx
    movq  $10, %rax
    syscall
.Lp16_err:
    ret
EOF
expect_clean "P16-wx-proper-rw-then-rx" "$TMP/p16.s"

# P17: Expression size `.space 8 * 4` does not false-positive M009
cat > "$TMP/p17.s" <<'EOF'
.section .bss
expr_buf: .space 8 * 4
.text
.globl asff_p17
asff_p17:
    leaq  expr_buf(%rip), %rcx
    movl  $1, 28(%rcx)
    ret
EOF
expect_clean "P17-space-expr-no-fp" "$TMP/p17.s"

# P18: Reading 32-bit int FROM a 64-bit pointer (NOT M011 truncation)
cat > "$TMP/p18.s" <<'EOF'
.section .bss
val_buf: .space 16
.text
.globl asff_p18
asff_p18:
    leaq  val_buf(%rip), %rax
    movl  0(%rax), %edi
    ret
EOF
expect_clean "P18-movl-from-ptr-mem-ok" "$TMP/p18.s"

# P19: Exact-fit 8-byte write at 0(%rsp) in 8-byte frame (NOT M002)
cat > "$TMP/p19.s" <<'EOF'
.text
.globl asff_p19
asff_p19:
    subq  $8, %rsp
    movq  %rdi, 0(%rsp)
    movq  0(%rsp), %rax
    addq  $8, %rsp
    ret
EOF
expect_clean "P19-exact-fit-stack-write" "$TMP/p19.s"

echo "=== Diagnostic Compression, Default Path, .gitignore, Regex & Dialect Tests ==="

# C01: Contiguous line-range RLE compression (lines 3-6 -> `3-6 (4x)`)
printf ".text\nasff_c01:\n\tnop\n\tnop\n\tnop\n\tnop\n    ret\n" > "$TMP/c01.s"
out=$("$ASFF" check --no-asm "$TMP/c01.s" 2>&1 || true)
if printf '%s\n' "$out" | grep -q ":3-6 (4x):"; then
    printf "  \033[32mPASS\033[0m [C01-rle-contiguous-range] compressed 3-6 (4x)\n"
    PASS=$((PASS + 1))
else
    printf "  \033[31mFAIL\033[0m [C01-rle-contiguous-range]\n%s\n" "$out"
    FAIL=$((FAIL + 1))
fi

# C02: Multi-range + (+N more) overflow cap
printf ".text\n\tnop\n    nop\n\tnop\n    nop\n\tnop\n    nop\n\tnop\n    nop\n\tnop\n    nop\n\tnop\n    nop\n\tnop\n" > "$TMP/c02.s"
out=$("$ASFF" check --no-asm "$TMP/c02.s" 2>&1 || true)
if printf '%s\n' "$out" | grep -q "(+2 more):"; then
    printf "  \033[32mPASS\033[0m [C02-rle-overflow-cap] compressed with (+2 more)\n"
    PASS=$((PASS + 1))
else
    printf "  \033[31mFAIL\033[0m [C02-rle-overflow-cap]\n%s\n" "$out"
    FAIL=$((FAIL + 1))
fi

# C03: Cross-file template folding (7 files with W002 -> 5 shown + `... and 2 more file(s)`)
mkdir -p "$TMP/c03dir"
for i in 1 2 3 4 5 6 7; do
    printf ".text\n\tnop\n" > "$TMP/c03dir/f$i.s"
done
out=$("$ASFF" check --no-asm "$TMP/c03dir" 2>&1 || true)
if printf '%s\n' "$out" | grep -q "and 2 more file(s) (2x):"; then
    printf "  \033[32mPASS\033[0m [C03-cross-file-folding] folded 2 extra files\n"
    PASS=$((PASS + 1))
else
    printf "  \033[31mFAIL\033[0m [C03-cross-file-folding]\n%s\n" "$out"
    FAIL=$((FAIL + 1))
fi

# C04: Default `.` path with no CLI arguments
mkdir -p "$TMP/c04dir"
printf ".text\nasff_c04:\n    ret\n" > "$TMP/c04dir/ok.s"
out=$(cd "$TMP/c04dir" && "$ASFF" check --no-asm 2>&1)
if printf '%s\n' "$out" | grep -q "(1 file(s) checked)"; then
    printf "  \033[32mPASS\033[0m [C04-default-dot-path] checked 1 file in .\n"
    PASS=$((PASS + 1))
else
    printf "  \033[31mFAIL\033[0m [C04-default-dot-path]\n%s\n" "$out"
    FAIL=$((FAIL + 1))
fi

# G01: Respect .gitignore by default (skips ignored files & dirs, respects !negation)
mkdir -p "$TMP/gdir/ignored_dir" "$TMP/gdir/keep_dir"
cat > "$TMP/gdir/.gitignore" <<'EOF'
# comment
ignored_dir/
*.gen.s
!keep.gen.s
EOF
printf ".text\n\tnop\n" > "$TMP/gdir/ignored_dir/bad.s"
printf ".text\n\tnop\n" > "$TMP/gdir/skip.gen.s"
printf ".text\nasff_keep:\n    ret\n" > "$TMP/gdir/keep.gen.s"
printf ".text\nasff_ok:\n    ret\n" > "$TMP/gdir/keep_dir/ok.s"
out=$(cd "$TMP/gdir" && "$ASFF" check --no-asm 2>&1)
rc=$?
if [ "$rc" -eq 0 ] && printf '%s\n' "$out" | grep -q "(2 file(s) checked)"; then
    printf "  \033[32mPASS\033[0m [G01-gitignore-default] respected .gitignore & !negation\n"
    PASS=$((PASS + 1))
else
    printf "  \033[31mFAIL\033[0m [G01-gitignore-default] (rc=%d)\n%s\n" "$rc" "$out"
    FAIL=$((FAIL + 1))
fi

# G02: --no-ignore ignores .gitignore and catches errors in ignored files
out=$(cd "$TMP/gdir" && "$ASFF" check --no-asm --no-ignore 2>&1 || true)
if printf '%s\n' "$out" | grep -q "W002" && printf '%s\n' "$out" | grep -q "in 4 file(s)"; then
    printf "  \033[32mPASS\033[0m [G02-no-ignore-flag] scanned all 4 files with --no-ignore\n"
    PASS=$((PASS + 1))
else
    printf "  \033[31mFAIL\033[0m [G02-no-ignore-flag]\n%s\n" "$out"
    FAIL=$((FAIL + 1))
fi

# G03: --match <regex> filters to matching files only
out=$(cd "$TMP/gdir" && "$ASFF" check --no-asm --no-ignore --match "keep_dir/.*\.s$" 2>&1)
rc=$?
if [ "$rc" -eq 0 ] && printf '%s\n' "$out" | grep -q "(1 file(s) checked)"; then
    printf "  \033[32mPASS\033[0m [G03-regex-match] matched 1 file via --match\n"
    PASS=$((PASS + 1))
else
    printf "  \033[31mFAIL\033[0m [G03-regex-match] (rc=%d)\n%s\n" "$rc" "$out"
    FAIL=$((FAIL + 1))
fi

# G04: --exclude <regex> skips matching files/dirs
out=$(cd "$TMP/gdir" && "$ASFF" check --no-asm --no-ignore -e "ignored_dir|skip\.gen" 2>&1)
rc=$?
if [ "$rc" -eq 0 ] && printf '%s\n' "$out" | grep -q "(2 file(s) checked)"; then
    printf "  \033[32mPASS\033[0m [G04-regex-exclude] excluded via -e regex alternation\n"
    PASS=$((PASS + 1))
else
    printf "  \033[31mFAIL\033[0m [G04-regex-exclude] (rc=%d)\n%s\n" "$rc" "$out"
    FAIL=$((FAIL + 1))
fi

# D01: Issue #1 — RGBDS Game Boy .asm does not emit false x86-64 S001/S005/S010 diagnostics
cat > "$TMP/d01.asm" <<'EOF'
; RGBDS Game Boy assembly (Issue #1 regression test)
SECTION "Test", ROM0
VermilionDock::
    push hl
    ld b, 100
    jp .LoopTrainerData
.LoopTrainerData
    ret
EOF
out=$("$ASFF" check "$TMP/d01.asm" 2>&1)
rc=$?
if [ "$rc" -eq 0 ] && printf '%s\n' "$out" | grep -q "skipped 1 non-x86_64/non-GAS"; then
    printf "  \033[32mPASS\033[0m [D01-rgbds-asm-issue1] skipped unsupported RGBDS .asm cleanly\n"
    PASS=$((PASS + 1))
else
    printf "  \033[31mFAIL\033[0m [D01-rgbds-asm-issue1] (rc=%d)\n%s\n" "$rc" "$out"
    FAIL=$((FAIL + 1))
fi

# D02: Issue #1 — RGBDS Game Boy .inc with `if !def(...)` does not emit false I001
cat > "$TMP/d02.inc" <<'EOF'
; Hardware definitions
if !def(HARDWARE_INC)
DEF HARDWARE_INC EQU 1
DEF rLCDC EQU $ff40
ENDC
EOF
out=$("$ASFF" check "$TMP/d02.inc" 2>&1)
rc=$?
if [ "$rc" -eq 0 ] && printf '%s\n' "$out" | grep -q "skipped 1 non-x86_64/non-GAS"; then
    printf "  \033[32mPASS\033[0m [D02-rgbds-inc-issue1] skipped unsupported RGBDS .inc cleanly\n"
    PASS=$((PASS + 1))
else
    printf "  \033[31mFAIL\033[0m [D02-rgbds-inc-issue1] (rc=%d)\n%s\n" "$rc" "$out"
    FAIL=$((FAIL + 1))
fi

echo "=== Result: $PASS passed, $FAIL failed ==="
[ "$FAIL" -eq 0 ]
