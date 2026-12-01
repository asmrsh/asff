#!/usr/bin/env bash
set -euo pipefail

ASFF="${1:-$(pwd)/.asmr/build/asff}"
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

echo "=== Result: $PASS passed, $FAIL failed ==="
[ "$FAIL" -eq 0 ]
