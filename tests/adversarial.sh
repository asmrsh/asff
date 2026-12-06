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
sed 's/ret$/ret # ordinary comment/' "$TMP/t01.s" > "$TMP/t01-comment.s"
expect_rule "T01-comment-keeps-stack-check" "S001" "$TMP/t01-comment.s"

cat > "$TMP/global-list.s" <<'EOF'
.text
.global asff_one,asff_two, asff_three # three public entry points
asff_one:
    ret
asff_two:
    ret
asff_three:
    pushq %rbx
    ret
EOF
expect_rule "global-list-checks-last-function" "S001" "$TMP/global-list.s"
sed '/pushq/d' "$TMP/global-list.s" > "$TMP/global-list-clean.s"
expect_clean "global-list-balanced-functions" "$TMP/global-list-clean.s"

mkdir "$TMP/prefix"
cat > "$TMP/prefix/asmr.toml" <<'EOF'
[package]
name = "example"
kind = "bin"
symbol_prefix = "example_"
EOF
cat > "$TMP/prefix/prefixed.s" <<'EOF'
.text
.global _start,example_first, example_second # the comment is not an export
EOF
sed 's/example_second/wrong_name/' "$TMP/prefix/prefixed.s" > "$TMP/prefix/global.s"
sed 's/\.global/.globl/' "$TMP/prefix/global.s" > "$TMP/prefix/globl.s"
sed 's/# the comment is not an export/# asff: allow/' "$TMP/prefix/global.s" > "$TMP/prefix/allowed.s"
printf '.global still_wrong\n' >> "$TMP/prefix/allowed.s"
pushd "$TMP/prefix" >/dev/null
expect_clean "prefix-applies-to-grouped-globals" prefixed.s --no-asm
expect_rule "prefix-checks-later-global" 'global symbol `wrong_name`' global.s --no-asm
expect_rule "prefix-checks-later-globl" 'global symbol `wrong_name`' globl.s --no-asm
expect_rule "prefix-allow-stays-on-its-line" 'global symbol `still_wrong`' allowed.s --no-asm
sed '$d' allowed.s > only-allowed.s
expect_clean "prefix-respects-inline-allow" only-allowed.s --no-asm
popd >/dev/null

cat > "$TMP/std-exit.s" <<'EOF'
.text
.globl _start
_start:
    call test_exit_code
    std_exit code=$0
test_exit_code:
    xorl %eax, %eax
    ret
EOF
expect_clean "std-exit-before-local-function" "$TMP/std-exit.s" --no-asm
sed 's/call test_exit_code/movq $39, %rax; syscall/; s/code=\$0/code=%rcx/' \
    "$TMP/std-exit.s" > "$TMP/std-exit-tainted.s"
expect_rule "std-exit-checks-status-read" "S004" "$TMP/std-exit-tainted.s" --no-asm

cat > "$TMP/linux-syscall-macros.s" <<'EOF'
.text
.globl asff_syscall_macros
asff_syscall_macros:
    linux_syscall0 $39
    linux_syscall1 nr=$39, a1=%r8
    linux_syscall2 $39, %r8, %r9
    linux_syscall3 a3=%r10, nr=$39, a2=%r9, a1=%r8
    ret
EOF
expect_clean "linux-syscall-all-argument-counts" "$TMP/linux-syscall-macros.s" --no-asm
sed '/linux_syscall0/a\    movq %rcx, %rax' \
    "$TMP/linux-syscall-macros.s" > "$TMP/linux-syscall-taint.s"
expect_rule "linux-syscall-clobbers-rcx" "S004" "$TMP/linux-syscall-taint.s" --no-asm
sed 's/a2=%r9/a2=%r11/' "$TMP/linux-syscall-macros.s" > "$TMP/linux-syscall-argument-taint.s"
expect_rule "linux-syscall-checks-keyword-argument-read" "S004" "$TMP/linux-syscall-argument-taint.s" --no-asm
sed 's/^    linux_syscall3.*/    linux_syscall3 $10, %r8, $4096, $7/' \
    "$TMP/linux-syscall-macros.s" > "$TMP/linux-syscall-wx.s"
expect_rule "linux-syscall-checks-mprotect-wx" "M012" "$TMP/linux-syscall-wx.s" --no-asm
sed 's/linux_syscall0 \$39/linux_sysl nr=$39/' \
    "$TMP/linux-syscall-macros.s" > "$TMP/linux-syscall32.s"
expect_clean "linux-syscall32-loads-eax" "$TMP/linux-syscall32.s" --no-asm
sed '/linux_sysl/a\    movq %rcx, %rax' \
    "$TMP/linux-syscall32.s" > "$TMP/linux-syscall32-taint.s"
expect_rule "linux-syscall32-clobbers-rcx" "S004" "$TMP/linux-syscall32-taint.s" --no-asm

cat > "$TMP/cmp-jne.s" <<'EOF'
.text
.globl asff_cmp_jne
asff_cmp_jne:
    subq $8, %rsp
    gas_raxne 4, .Lmismatch
    addq $8, %rsp
    ret
.Lmismatch:
    addq $8, %rsp
    ret
EOF
expect_clean "compare-inequality-tracks-stack-on-both-edges" "$TMP/cmp-jne.s" --no-asm
sed 's/\.Lmismatch$/.Lmissing/' "$TMP/cmp-jne.s" > "$TMP/cmp-jne-missing.s"
expect_rule "compare-inequality-checks-target" "S010" "$TMP/cmp-jne-missing.s" --no-asm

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

cat > "$TMP/stack-macro.s" <<'EOF'
.include "gas-macros/stack.inc"
.text
.globl asff_stack_macro
asff_stack_macro:
    gas_push rbx, r12, r13
    movq  $1, %rbx
    movq  $2, %r12
    movq  $3, %r13
    testq %rdi, %rdi
    je    .Lstack_fail
    gas_pop r13, r12, rbx
    ret
.Lstack_fail:
    popq  %r13
    gas_pop r12 rbx
    ret
EOF
expect_clean "stack-macro-balanced-mixed-branches" "$TMP/stack-macro.s"
sed 's/gas_pop r12 rbx/gas_pop r12/' "$TMP/stack-macro.s" > "$TMP/stack-macro-leak.s"
expect_rule "stack-macro-leak" "S001" "$TMP/stack-macro-leak.s"
sed 's/gas_pop r12 rbx/gas_pop rbx, r12/' "$TMP/stack-macro.s" > "$TMP/stack-macro-order.s"
expect_rule "stack-macro-pop-order" "S002" "$TMP/stack-macro-order.s"
sed -E 's/gas_push /gas_cfi_push 16, /g; s/gas_pop /gas_cfi_pop 16, /g' "$TMP/stack-macro.s" > "$TMP/cfi-stack.s"
expect_clean "cfi-stack-list-instruction-order" "$TMP/cfi-stack.s" --no-asm
sed 's/16, /16 /g' "$TMP/cfi-stack.s" > "$TMP/cfi-stack-spaces.s"
expect_clean "cfi-stack-list-space-separated-operands" "$TMP/cfi-stack-spaces.s" --no-asm
sed 's/gas_cfi_pop 16, r12 rbx/gas_cfi_pop 16, r12/' "$TMP/cfi-stack.s" > "$TMP/cfi-stack-leak.s"
expect_rule "cfi-stack-list-missing-pop" "S001" "$TMP/cfi-stack-leak.s" --no-asm
cat > "$TMP/stack-macro-syscall.s" <<'EOF'
.include "gas-macros/stack.inc"
.text
.globl asff_stack_macro_syscall
asff_stack_macro_syscall:
    movq  $39, %rax
    syscall
    gas_push rcx, r11
    gas_pop r11, rcx
    ret
EOF
expect_rule "stack-macro-tainted-push" "S004" "$TMP/stack-macro-syscall.s"

cat > "$TMP/clear-macro.s" <<'EOF'
.macro gas_clear_qwords addresses:vararg
    .irp address, \addresses
        movq $0, \address
    .endr
.endm
.section .rodata
clear_const: .quad 1
.text
.globl asff_clear_macro
asff_clear_macro:
    subq $16, %rsp
    gas_clear_qwords (%rsp), 8(%rsp); addq $16, %rsp
    ret
EOF
expect_clean "clear-macro-stack-and-next-statement" "$TMP/clear-macro.s"
sed 's/8(%rsp);/16(%rsp);/' "$TMP/clear-macro.s" > "$TMP/clear-macro-stack.s"
expect_rule "clear-macro-second-stack-operand" "M002" "$TMP/clear-macro-stack.s"
sed 's/8(%rsp);/8(%rsp), clear_const(%rip);/' "$TMP/clear-macro.s" > "$TMP/clear-macro-rodata.s"
expect_rule "clear-macro-third-rodata-operand" "M003" "$TMP/clear-macro-rodata.s"
sed 's/gas_clear_qwords (%rsp), 8(%rsp);/gas_clear_qwords addresses = "clear_const(%rip)";/' \
    "$TMP/clear-macro.s" > "$TMP/clear-macro-keyword.s"
expect_rule "clear-macro-keyword-rodata-operand" "M003" "$TMP/clear-macro-keyword.s"
sed -e '/subq.*16/a\    movq $39, %rax\n    syscall' -e 's/8(%rsp);/(%rcx);/' \
    "$TMP/clear-macro.s" > "$TMP/clear-macro-taint.s"
expect_rule "clear-macro-tainted-address" "S004" "$TMP/clear-macro-taint.s"

cat > "$TMP/save-args.s" <<'EOF'
.macro gas_save_args first:req, second:req, third=, fourth=, fifth=, sixth=
    movq %rdi, %\first
    movq %rsi, %\second
    .ifnb \third
        movq %rdx, %\third
    .endif
    .ifnb \fourth
        movq %rcx, %\fourth
    .endif
    .ifnb \fifth
        movq %r8, %\fifth
    .endif
    .ifnb \sixth
        movq %r9, %\sixth
    .endif
.endm
.text
.globl asff_save_args
asff_save_args:
    movq $39, %rax
    syscall
    gas_save_args rcx, r8,, r10, r11, rax
    ret
EOF
expect_clean "save-args-positional-gap-and-copy-order" "$TMP/save-args.s"
sed 's/rcx, r8,, r10, r11, rax/fourth = r10, first = "rcx", second = r8, third = , sixth = rax/' \
    "$TMP/save-args.s" > "$TMP/save-args-keywords.s"
expect_clean "save-args-keywords-execute-in-formal-order" "$TMP/save-args-keywords.s"
sed 's/rcx, r8,, r10, r11, rax/rax, r8,, r10, r11, r12/' "$TMP/save-args.s" > "$TMP/save-args-clobbers.s"
expect_rule "save-args-fourth-reads-tainted-register" "S004" "$TMP/save-args-clobbers.s"
expect_rule "save-args-sixth-clobbers-callee-saved-register" "S002" "$TMP/save-args-clobbers.s"
sed 's/rcx, r8,, r10, r11, rax/third = r10, first = rax, second = r8/' \
    "$TMP/save-args.s" > "$TMP/save-args-omit-fourth.s"
expect_clean "save-args-no-read-for-omitted-fourth" "$TMP/save-args-omit-fourth.s"

sed -E 's/gas_save_args/gas_pass_args/g; s/movq (%[a-z0-9]+), (%\\[a-z]+)/movq \2, \1/; s/rcx, r8,, r10, r11, rax/fourth = rdi, first = rsi, second = rdi/' \
    "$TMP/save-args.s" > "$TMP/pass-args.s"
expect_clean "pass-args-reads-and-writes-in-abi-order" "$TMP/pass-args.s" --no-asm
sed 's/first = rsi/first = rcx/' "$TMP/pass-args.s" > "$TMP/pass-args-taint.s"
expect_rule "pass-args-reads-tainted-source" "S004" "$TMP/pass-args-taint.s" --no-asm

cat > "$TMP/space-tab-branch.s" <<'EOF'
.macro gas_space_tab_branch width, value, space, other
    cmp\width\() $' ', \value
    je \space
    cmp\width\() $'\t', \value
    jne \other
.endm
.text
.globl asff_space_tab_branch
asff_space_tab_branch:
    subq $16, %rsp
    gas_space_tab_branch other=2f, width=b, space=1f, value=%dil
    addq $16, %rsp
    ret
1:
    addq $16, %rsp
    ret
2:
    addq $16, %rsp
    ret
EOF
expect_clean "space-tab-branch-balanced-keyword-targets" "$TMP/space-tab-branch.s"
sed '/^1:$/ {n; d;}' "$TMP/space-tab-branch.s" > "$TMP/space-tab-space-leak.s"
expect_rule "space-tab-branch-space-stack-leak" "S001" "$TMP/space-tab-space-leak.s"
sed '/^2:$/ {n; d;}' "$TMP/space-tab-branch.s" > "$TMP/space-tab-other-leak.s"
expect_rule "space-tab-branch-other-stack-leak" "S001" "$TMP/space-tab-other-leak.s"
sed 's/other=2f/other=.Lmissing/' "$TMP/space-tab-branch.s" > "$TMP/space-tab-missing.s"
expect_rule "space-tab-branch-missing-local-target" "S010" "$TMP/space-tab-missing.s" --no-asm
sed -e '/subq.*16/a\    movq $39, %rax\n    syscall' -e 's/value=%dil/value=%cl/' \
    "$TMP/space-tab-branch.s" > "$TMP/space-tab-taint.s"
expect_rule "space-tab-branch-tainted-comparison" "S004" "$TMP/space-tab-taint.s"

for jump in jz jnz js jl jle; do
    cat > "$TMP/test-$jump.s" <<EOF
.text
.globl asff_test_branch
asff_test_branch:
    subq \$16, %rsp
    gas_test_$jump target=.Lbranch, width=b, value=%dil
    addq \$16, %rsp
    ret
.Lbranch:
    addq \$16, %rsp
    ret
EOF
    expect_clean "test-$jump-balanced-keyword-target" "$TMP/test-$jump.s" --no-asm
    sed '/^\.Lbranch:$/ {n; d;}' "$TMP/test-$jump.s" > "$TMP/test-$jump-leak.s"
    expect_rule "test-$jump-stack-leak" "S001" "$TMP/test-$jump-leak.s" --no-asm
done
sed -e '/subq.*16/a\    movq $39, %rax\n    syscall' -e 's/value=%dil/value=%cl/' \
    "$TMP/test-jz.s" > "$TMP/test-jz-taint.s"
expect_rule "test-jz-tainted-register" "S004" "$TMP/test-jz-taint.s" --no-asm

cat > "$TMP/loop-limit.s" <<'EOF'
.text
.globl asff_loop_limit
asff_loop_limit:
    subq $16, %rsp
    gas_inc_jae target=.Ldone, limit="8(%rsi,%rdx,2)", cursor=%rdi
    addq $16, %rsp
    ret
.Ldone:
    addq $16, %rsp
    ret
EOF
expect_clean "loop-limit-balanced-keyword-target" "$TMP/loop-limit.s" --no-asm
sed '/^\.Ldone:$/ {n; d;}' "$TMP/loop-limit.s" > "$TMP/loop-limit-leak.s"
expect_rule "loop-limit-taken-edge-stack-leak" "S001" "$TMP/loop-limit-leak.s" --no-asm
sed 's/target=\.Ldone/target=.Lmissing/' "$TMP/loop-limit.s" > "$TMP/loop-limit-missing.s"
expect_rule "loop-limit-missing-target" "S010" "$TMP/loop-limit-missing.s" --no-asm
sed 's/cursor=%rdi/cursor=%r12/' "$TMP/loop-limit.s" > "$TMP/loop-limit-clobber.s"
expect_rule "loop-limit-cursor-clobber" "S002" "$TMP/loop-limit-clobber.s" --no-asm
sed -e '/subq.*16/a\    movq $39, %rax\n    syscall' -e 's/%rdx,2/%rcx,2/' \
    "$TMP/loop-limit.s" > "$TMP/loop-limit-taint.s"
expect_rule "loop-limit-tainted-index" "S004" "$TMP/loop-limit-taint.s" --no-asm

cat > "$TMP/increment-pair.s" <<'EOF'
.text
.globl asff_increment_pair
asff_increment_pair:
    subq $16, %rsp
    gas_next2 target=.Ldone, second=%rsi, first=%rdi
    addq $16, %rsp
    ret
.Ldone:
    addq $16, %rsp
    ret
EOF
expect_clean "increment-pair-balanced-keyword-target" "$TMP/increment-pair.s" --no-asm
sed '/^\.Ldone:$/ {n; d;}' "$TMP/increment-pair.s" > "$TMP/increment-pair-leak.s"
expect_rule "increment-pair-taken-edge-stack-leak" "S001" "$TMP/increment-pair-leak.s" --no-asm
sed 's/second=%rsi/second=%r12/' "$TMP/increment-pair.s" > "$TMP/increment-pair-clobber.s"
expect_rule "increment-pair-second-cursor-clobber" "S002" "$TMP/increment-pair-clobber.s" --no-asm

sed 's/gas_next2 target=.Ldone, second=%rsi, first=%rdi/gas_next target=.Ldone, cursor=%rdi/' \
    "$TMP/increment-pair.s" > "$TMP/increment.s"
expect_clean "increment-balanced-keyword-target" "$TMP/increment.s" --no-asm
sed '/^\.Ldone:$/ {n; d;}' "$TMP/increment.s" > "$TMP/increment-leak.s"
expect_rule "increment-jump-stack-leak" "S001" "$TMP/increment-leak.s" --no-asm
sed 's/cursor=%rdi/cursor=%r12/' "$TMP/increment.s" > "$TMP/increment-clobber.s"
expect_rule "increment-cursor-clobber" "S002" "$TMP/increment-clobber.s" --no-asm

cat > "$TMP/digit.s" <<'EOF'
.text
.globl asff_digit
asff_digit:
    subq $16, %rsp
    gas_digit .Linvalid
    addq $16, %rsp
    ret
.Linvalid:
    addq $16, %rsp
    ret
EOF
expect_clean "digit-balanced-default-register" "$TMP/digit.s" --no-asm
sed '/^\.Linvalid:$/ {n; d;}' "$TMP/digit.s" > "$TMP/digit-leak.s"
expect_rule "digit-invalid-edge-stack-leak" "S001" "$TMP/digit-leak.s" --no-asm
sed 's/gas_digit \.Linvalid/gas_digit value=%r12d, target=.Linvalid/' "$TMP/digit.s" > "$TMP/digit-clobber.s"
expect_rule "digit-clobbers-explicit-register" "S002" "$TMP/digit-clobber.s" --no-asm

cat > "$TMP/increment-backward.s" <<'EOF'
.text
.globl asff_increment_backward
asff_increment_backward:
    subq $16, %rsp
    jmp .Linit
.Lread:
    movq 0(%rsp), %rax
    addq $16, %rsp
    ret
.Linit:
    movq $1, 0(%rsp)
    gas_next target=.Lread, cursor=%rdi
EOF
expect_clean "increment-backward-target-initializes-slot" "$TMP/increment-backward.s" --no-asm

cat > "$TMP/tail-wrapper.s" <<'EOF'
.rodata
.globl asff_tail
gas_tail target=.Ltail_target, symbol=asff_tail
    nop
.Ltail_target:
    ret
EOF
expect_clean "tail-wrapper-checks-text-section" "$TMP/tail-wrapper.s" --no-asm
sed 's/target=\.Ltail_target/target=.Lmissing/' "$TMP/tail-wrapper.s" > "$TMP/tail-wrapper-missing.s"
expect_rule "tail-wrapper-missing-target" "S010" "$TMP/tail-wrapper-missing.s" --no-asm
cat > "$TMP/tail-wrapper-local.s" <<'EOF'
.text
.globl asff_tail
asff_tail:
    jmp .Ltail_wrapper
gas_tail .Ltail_wrapper, external_implementation
EOF
expect_clean "tail-wrapper-defines-local-target" "$TMP/tail-wrapper-local.s" --no-asm
sed 's/target=\.Ldone/target=.Lmissing/' "$TMP/increment-pair.s" > "$TMP/increment-pair-missing.s"
expect_rule "increment-pair-missing-target" "S010" "$TMP/increment-pair-missing.s" --no-asm

cat > "$TMP/branch-cases.s" <<'EOF'
.text
.globl asff_branch_cases
asff_branch_cases:
    subq $16, %rsp
    gas_je_cases b, "%dil", $' ', .Lfirst, $'\t', .Lsecond, $3, .Lthird
    addq $16, %rsp
    ret
.Lfirst:
    addq $16, %rsp
    ret
.Lsecond:
    addq $16, %rsp
    ret
.Lthird:
    addq $16, %rsp
    ret
EOF
expect_clean "branch-cases-balanced-targets" "$TMP/branch-cases.s" --no-asm
for label in first second third; do
    sed "/^\\.L$label:\$/ {n; d;}" "$TMP/branch-cases.s" > "$TMP/branch-cases-leak.s"
    expect_rule "branch-cases-$label-stack-leak" "S001" "$TMP/branch-cases-leak.s" --no-asm
done
sed 's/, \$3, \.Lthird/, \$3, .Lmissing/' "$TMP/branch-cases.s" > "$TMP/branch-cases-missing.s"
expect_rule "branch-cases-missing-target" "S010" "$TMP/branch-cases-missing.s" --no-asm
sed -e '/subq.*16/a\    movq $39, %rax\n    syscall' -e 's/"%dil"/"%cl"/' \
    "$TMP/branch-cases.s" > "$TMP/branch-cases-taint.s"
expect_rule "branch-cases-tainted-input" "S004" "$TMP/branch-cases-taint.s" --no-asm

cat > "$TMP/branch-any.s" <<'EOF'
.text
.globl asff_branch_any
asff_branch_any:
    subq $16, %rsp
    gas_je_any q, %rdi, .Ltarget, $1, $' ', $3
    addq $16, %rsp
    ret
.Ltarget:
    addq $16, %rsp
    ret
EOF
expect_clean "branch-any-balanced-target" "$TMP/branch-any.s" --no-asm
sed '/^\.Ltarget:$/ {n; d;}' "$TMP/branch-any.s" > "$TMP/branch-any-leak.s"
expect_rule "branch-any-stack-leak" "S001" "$TMP/branch-any-leak.s" --no-asm
sed 's/, \.Ltarget,/, .Lmissing,/' "$TMP/branch-any.s" > "$TMP/branch-any-missing.s"
expect_rule "branch-any-missing-target" "S010" "$TMP/branch-any-missing.s" --no-asm
sed -e '/subq.*16/a\    movq $39, %rax\n    syscall' -e 's/, \$3$/, %rcx/' \
    "$TMP/branch-any.s" > "$TMP/branch-any-taint.s"
expect_rule "branch-any-tainted-later-operand" "S004" "$TMP/branch-any-taint.s" --no-asm

cat > "$TMP/index-address.s" <<'EOF'
.text
.globl asff_index_address
asff_index_address:
    gas_index_addr table, $3, %rdi, %rax
    gas_index_addr_copy result=%rax, scratch=%rdx, index=%rsi, shift=$3, table=table
    ret
EOF
expect_clean "index-address-positional-and-keyword" "$TMP/index-address.s" --no-asm
sed -e '/^asff_index_address:$/a\    movq $39, %rax\n    syscall' -e 's/\$3, %rdi/\$3, %rcx/' \
    "$TMP/index-address.s" > "$TMP/index-address-taint.s"
expect_rule "index-address-checks-index-read" "S004" "$TMP/index-address-taint.s" --no-asm
sed -e '/^asff_index_address:$/a\    movq $39, %rax\n    syscall' -e 's/shift=\$3/shift=%cl/' \
    "$TMP/index-address.s" > "$TMP/index-address-shift-taint.s"
expect_rule "index-address-copy-checks-shift-read" "S004" "$TMP/index-address-shift-taint.s" --no-asm
sed -e '/^asff_index_address:$/a\    movq $39, %rax\n    syscall' -e 's/scratch=%rdx/scratch=%rcx/' \
    "$TMP/index-address.s" > "$TMP/index-address-scratch-overwrite.s"
expect_clean "index-address-copy-writes-scratch-before-read" "$TMP/index-address-scratch-overwrite.s" --no-asm

cat > "$TMP/span.s" <<'EOF'
.text
.globl asff_span
asff_span:
    movq $39, %rax
    syscall
    gas_span "%rsi", buffer, 4096
    gas_span32 source=%r8, label=buffer, length=4096
    ret
EOF
expect_clean "span-positional-and-keyword" "$TMP/span.s" --no-asm
sed 's/source=%r8/source="8(%rdi,%rcx,8)"/' "$TMP/span.s" > "$TMP/span-taint.s"
expect_rule "span-checks-source-address-before-writes" "S004" "$TMP/span-taint.s" --no-asm
sed 's/gas_span "%rsi"/gas_span "%rcx"/' "$TMP/span.s" > "$TMP/span64-taint.s"
expect_rule "span-checks-register-before-writes" "S004" "$TMP/span64-taint.s" --no-asm

cat > "$TMP/address-call.s" <<'EOF'
.macro gas_call_addr address, callee
    leaq \address(%rip), %rdi
    call \callee
.endm
.section .rodata
message: .asciz "ok"
.text
.globl asff_address_call
asff_address_call:
    subq $8, %rsp
    gas_call_addr message, .Lcallee
    gas_call_addr callee=.Lcallee, address=message
    addq $8, %rsp
    ret
.Lcallee:
    ret
EOF
expect_clean "address-call-positional-and-keyword" "$TMP/address-call.s"
sed 's/callee=\.Lcallee/callee=.Lmissing/' \
    "$TMP/address-call.s" > "$TMP/address-call-missing.s"
expect_rule "address-call-missing-local-target" "S010" "$TMP/address-call-missing.s" --no-asm
sed -e '/gas_call_addr message/i\    std' -e '/gas_call_addr message/a\    cld' \
    "$TMP/address-call.s" > "$TMP/address-call-df.s"
expect_rule "address-call-checks-direction-flag" "M008" "$TMP/address-call-df.s"

sed -e 's/gas_call_addr/gas_test_cstr/g' -e 's/(%rip), %rdi/(%rip), %rsi/' \
    -e '/^    call \\callee/a\    testl %eax, %eax' \
    "$TMP/address-call.s" > "$TMP/test-cstr.s"
expect_clean "test-cstr-positional-and-keyword" "$TMP/test-cstr.s"
sed 's/callee=\.Lcallee/callee=.Lmissing/' "$TMP/test-cstr.s" > "$TMP/test-cstr-missing.s"
expect_rule "test-cstr-missing-local-target" "S010" "$TMP/test-cstr-missing.s" --no-asm

cat > "$TMP/branch-str-any.s" <<'EOF'
.text
.globl asff_branch_str_any
asff_branch_str_any:
    pushq %r12
    pushq %r13
    pushq %rdi
    branch_str_any (%rsp), .Lmatched, first, second
    popq %rdi
    popq %r13
    popq %r12
    ret
.Lmatched:
    popq %rdi
    popq %r13
    popq %r12
    ret
EOF
expect_clean "branch-str-any-balanced" "$TMP/branch-str-any.s" --no-asm
sed '/^\.Lmatched:$/ {n; d;}' "$TMP/branch-str-any.s" > "$TMP/branch-str-any-leak.s"
expect_rule "branch-str-any-taken-path-stack-leak" "S001" "$TMP/branch-str-any-leak.s" --no-asm
sed 's/\.Lmatched, first/\.Lmissing, first/' "$TMP/branch-str-any.s" > "$TMP/branch-str-any-missing.s"
expect_rule "branch-str-any-missing-target" "S010" "$TMP/branch-str-any-missing.s" --no-asm
sed -e '/branch_str_any (%rsp)/i\    movq $39, %rax\n    syscall' \
    -e 's/branch_str_any (%rsp)/branch_str_any %rcx/' \
    "$TMP/branch-str-any.s" > "$TMP/branch-str-any-taint.s"
expect_rule "branch-str-any-tainted-input" "S004" "$TMP/branch-str-any-taint.s" --no-asm

cat > "$TMP/comdat.s" <<'EOF'
.include "gas-macros/elf.inc"
.data
.gas_rodata_comdat comdat_const
comdat_const: .quad 1
.data
.gas_comdat asff_comdat_test
.globl asff_comdat_test
asff_comdat_test:
    movq $0, comdat_const(%rip)
    movq $1, %r12
    ret
EOF
expect_rule "comdat-rodata-remains-readonly" "M003" "$TMP/comdat.s"
expect_rule "comdat-text-restarts-function-checks" "S002" "$TMP/comdat.s"
sed -e 's/^\.gas_rodata_comdat /gas_rodata_comdat /' -e 's/^\.gas_comdat /gas_comdat /' \
    "$TMP/comdat.s" > "$TMP/comdat-alias.s"
expect_rule "comdat-rodata-alias-remains-readonly" "M003" "$TMP/comdat-alias.s" --no-asm
expect_rule "comdat-text-alias-restarts-function-checks" "S002" "$TMP/comdat-alias.s" --no-asm
sed 's/^\.gas_comdat /gas_rust_section /' "$TMP/comdat.s" > "$TMP/compiler-section.s"
expect_rule "compiler-section-still-checks-callee-saved-registers" "S002" "$TMP/compiler-section.s" --no-asm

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

# Optional GAS macro operands use blank/non-blank conditionals.
cat > "$TMP/t20-optional.s" <<'EOF'
.text
.macro optional_register dst=
    .ifb \dst
        nop
    .endif
    .ifnb \dst
        movq %rdi, %\dst
    .endif
.endm
optional_register
optional_register r12
EOF
expect_clean "T20-balanced-ifb-ifnb" "$TMP/t20-optional.s"

cat > "$TMP/t20-unclosed-ifnb.s" <<'EOF'
.text
.macro optional_register dst=
    .ifnb \dst
        movq %rdi, %\dst
.endm
EOF
expect_rule "T20-unclosed-ifnb" "S012" "$TMP/t20-unclosed-ifnb.s" "--no-asm"

cat > "$TMP/t20-string-conditions.s" <<'EOF'
.macro emit register
    .ifc \register,rax
        .ascii "rax"
    .endif
    .ifnc \register,rax
        .ascii "other"
    .endif
.endm
.section .rodata
emit rax
emit rsi
EOF
expect_clean "T20-balanced-ifc-ifnc" "$TMP/t20-string-conditions.s"
sed '/\.ifnc/{n; n; d;}' "$TMP/t20-string-conditions.s" > "$TMP/t20-unclosed-ifnc.s"
expect_rule "T20-unclosed-ifnc" "S012" "$TMP/t20-unclosed-ifnc.s" "--no-asm"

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

# T32: A leaf may write anywhere within the SysV red zone.
cat > "$TMP/t32.s" <<'EOF'
.text
.globl asff_t32
asff_t32:
    movq  %rdi, -128(%rsp)
    movq  -128(%rsp), %rax
    ret
EOF
expect_clean "T32-legal-leaf-red-zone" "$TMP/t32.s"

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

# T53: M011 — A narrowed register copy is subsequently dereferenced.
cat > "$TMP/t53.s" <<'EOF'
.section .bss
buf_t53: .space 64
.text
.globl asff_t53
asff_t53:
    leaq  buf_t53(%rip), %rax
    movl  %eax, %edi
    movq  (%rdi), %rax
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
    xorl  %eax, %eax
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

echo "=== Performance Linter (P001-P008) & Safe Auto-Fix (--fix) Tests ==="

# P001: movq/movl $0, %reg
cat > "$TMP/perf_p001.s" <<'EOF'
.text
.globl pf_p001
pf_p001:
    movq  $0, %rax
    ret
EOF
expect_rule "PF-P001-mov-zero" "P001" "$TMP/perf_p001.s"

# P002: cmp $0, %reg
cat > "$TMP/perf_p002.s" <<'EOF'
.text
.globl pf_p002
pf_p002:
    cmpq  $0, %rdi
    jz    1f
    movq  $1, %rax
    ret
1:
    xorl  %eax, %eax
    ret
EOF
expect_rule "PF-P002-cmp-zero" "P002" "$TMP/perf_p002.s"

# P003: movq %r64, %r64
cat > "$TMP/perf_p003.s" <<'EOF'
.text
.globl pf_p003
pf_p003:
    movq  %rax, %rax
    ret
EOF
expect_rule "PF-P003-self-mov" "P003" "$TMP/perf_p003.s"

# P004: addq/shlq $0, %r64
cat > "$TMP/perf_p004.s" <<'EOF'
.text
.globl pf_p004
pf_p004:
    addq  $0, %rax
    ret
EOF
expect_rule "PF-P004-add-zero" "P004" "$TMP/perf_p004.s"

# P005: imulq $2^k, %r64
cat > "$TMP/perf_p005.s" <<'EOF'
.text
.globl pf_p005
pf_p005:
    imulq $16, %rdi
    movq  %rdi, %rax
    ret
EOF
expect_rule "PF-P005-imul-pow2" "P005" "$TMP/perf_p005.s"

# P006: slow legacy instructions (loop, enter, jrcxz, mem xchg)
cat > "$TMP/perf_p006a.s" <<'EOF'
.text
.globl pf_p006a
pf_p006a:
1:
    loop  1b
    ret
EOF
expect_rule "PF-P006-loop" "P006" "$TMP/perf_p006a.s"

cat > "$TMP/perf_p006b.s" <<'EOF'
.text
.globl pf_p006b
pf_p006b:
    xchgq %rax, (%rdi)
    ret
EOF
expect_rule "PF-P006-xchg-mem" "P006" "$TMP/perf_p006b.s"

# P007: zero-offset leaq (%r64), %r64
cat > "$TMP/perf_p007.s" <<'EOF'
.text
.globl pf_p007
pf_p007:
    leaq  (%rsi), %rdi
    movq  %rdi, %rax
    ret
EOF
expect_rule "PF-P007-zero-lea" "P007" "$TMP/perf_p007.s"

# P008: redundant jmp to immediately following label
cat > "$TMP/perf_p008.s" <<'EOF'
.text
.globl pf_p008
pf_p008:
    jmp   .Lnext
.Lnext:
    xorl  %eax, %eax
    ret
EOF
expect_rule "PF-P008-redundant-jmp" "P008" "$TMP/perf_p008.s"

# False-positive guards for P001-P008 (MUST PASS CLEAN)
cat > "$TMP/perf_clean.s" <<'EOF'
.text
.globl asff_pf_clean
asff_pf_clean:
    # Live flags across movq $0: must NOT trigger P001
    cmpq  %rsi, %rdi
    movq  $0, %rax
    cmove %rdx, %rax
    # 32-bit self-move zero-extends upper 32 bits: must NOT trigger P003
    movl  %eax, %eax
    # 3-operand imulq and non-pow2 imulq: must NOT trigger P005
    imulq $8, %rsi, %rdi
    imulq $3, %rax
    # reg-reg xchg has no implicit LOCK: must NOT trigger P006
    xchgq %rax, %rdx
    # non-zero offset leaq: must NOT trigger P007
    leaq  8(%rsi), %rdi
    ret
EOF
expect_clean "PF-CLEAN-false-positive-guards" "$TMP/perf_clean.s"

# FX01: --fix fixes W001-W004 + P001/P002/P003/P004/P005/P007/P008 cleanly,
# preserves comments, # asff: allow, and live-flag movq $0
printf '.text\r\n.globl asff_fx_all\r\nasff_fx_all:\r\n\tmovq  $0, %%rax   # zero ret\r\n    cmpq  $0, %%rdi   \r\n    jz    .Lend\r\n    movq  %%rdi, %%rdi\r\n    addq  $0, %%rdi\r\n    imulq $8, %%rdi   # scale\r\n    leaq  (%%rdi), %%rax\r\n    movq  $0, %%rcx   # asff: allow\r\n    cmpq  %%rsi, %%rdi\r\n    movq  $0, %%rdx\r\n    cmove %%rax, %%rdx\r\n    jmp   .Lend\r\n.Lend:\r\n    ret' > "$TMP/fx01.s"
out=$("$ASFF" check --fix "$TMP/fx01.s" 2>&1)
rc=$?
if [ "$rc" -eq 0 ] \
   && printf '%s\n' "$out" | grep -q "Fixed " \
   && grep -q "xorl  %eax, %eax  # zero ret" "$TMP/fx01.s" \
   && grep -q "testq %rdi, %rdi" "$TMP/fx01.s" \
   && grep -q "shlq  \$3, %rdi  # scale" "$TMP/fx01.s" \
   && grep -q "movq  %rdi, %rax" "$TMP/fx01.s" \
   && grep -q "movq  \$0, %rcx   # asff: allow" "$TMP/fx01.s" \
   && grep -q "movq  \$0, %rdx" "$TMP/fx01.s" \
   && ! grep -q "movq  %rdi, %rdi" "$TMP/fx01.s" \
   && ! grep -q "addq  \$0, %rdi" "$TMP/fx01.s" \
   && ! grep -q "jmp   .Lend" "$TMP/fx01.s"; then
    printf "  \033[32mPASS\033[0m [FX01-fix-all-safe-rules] fixed W001-W004 + P001-P005/P007/P008 & verified with as\n"
    PASS=$((PASS + 1))
else
    printf "  \033[31mFAIL\033[0m [FX01-fix-all-safe-rules] (rc=%d)\n%s\n--- file ---\n%s\n" "$rc" "$out" "$(cat "$TMP/fx01.s")"
    FAIL=$((FAIL + 1))
fi

# FX02: --fix wraps .inc header missing .ifndef guard (I001)
cat > "$TMP/my_hdr.inc" <<'EOF'
.equ MY_CONST, 42
EOF
out=$("$ASFF" check --fix "$TMP/my_hdr.inc" 2>&1)
rc=$?
if [ "$rc" -eq 0 ] \
   && grep -q "^\.ifndef MY_HDR_INC$" "$TMP/my_hdr.inc" \
   && grep -q "^\.equ MY_HDR_INC, 1$" "$TMP/my_hdr.inc" \
   && grep -q "^\.endif$" "$TMP/my_hdr.inc"; then
    printf "  \033[32mPASS\033[0m [FX02-fix-inc-guard-i001] added .ifndef MY_HDR_INC guard\n"
    PASS=$((PASS + 1))
else
    printf "  \033[31mFAIL\033[0m [FX02-fix-inc-guard-i001] (rc=%d)\n%s\n--- file ---\n%s\n" "$rc" "$out" "$(cat "$TMP/my_hdr.inc")"
    FAIL=$((FAIL + 1))
fi

# FX03: --fix with mixed fixable (P002) + unfixable (P006) fixes P002 and still reports P006
cat > "$TMP/fx03.s" <<'EOF'
.text
.globl asff_fx_mixed
asff_fx_mixed:
    cmpq  $0, %rdi
    jz    1f
1:
    loop  1b
    ret
EOF
rc=0
out=$("$ASFF" check --fix "$TMP/fx03.s" 2>&1) || rc=$?
if [ "$rc" -eq 1 ] \
   && printf '%s\n' "$out" | grep -q "P006" \
   && printf '%s\n' "$out" | grep -q "Fixed 1 issue(s)" \
   && grep -q "testq %rdi, %rdi" "$TMP/fx03.s"; then
    printf "  \033[32mPASS\033[0m [FX03-fix-mixed-unfixable] fixed P002, preserved & reported unfixable P006\n"
    PASS=$((PASS + 1))
else
    printf "  \033[31mFAIL\033[0m [FX03-fix-mixed-unfixable] (rc=%d)\n%s\n" "$rc" "$out"
    FAIL=$((FAIL + 1))
fi

echo "=== Large File, S010 Dedup & Compiler-Generated CFG Tests ==="

# LG01: Large file (>256 KB) with >600 local .L labels must not truncate (no false W004/S010)
python3 - "$TMP/lg01.s" <<'PYEOF'
import sys
with open(sys.argv[1], "w") as f:
    f.write(".text\n.globl asff_lg01\nasff_lg01:\n")
    for i in range(700):
        f.write(f"    je    .Lblk_{i}\n")
        f.write("    nop\n" * 40)
        f.write(f".Lblk_{i}:\n")
    f.write("    ret\n")
PYEOF
expect_clean "LG01-large-file-mmap" "$TMP/lg01.s"

# Fixing a large input may also grow it beyond the original mapping.
python3 - "$TMP/large-fix.s" <<'PYEOF'
import sys
with open(sys.argv[1], "w") as f:
    f.write(".text\n.globl asff_large_fix\nasff_large_fix:\n")
    f.write("\tnop\n" * 55000)
    f.write("    movl $0, %eax\n    ret\n")
PYEOF
expect_clean "large-fix-output-grows" "$TMP/large-fix.s" "--fix"
if ! grep -Fq 'xorl  %eax, %eax' "$TMP/large-fix.s" ||
   [ "$(grep -c '^    nop$' "$TMP/large-fix.s")" -ne 55000 ]; then
    printf '  FAIL [large-fix-complete-output] missing rewritten code\n'
    FAIL=$((FAIL + 1))
fi

# LG02: Multiple S010 undefined local branch targets must be deduplicated into one diagnostic line
cat > "$TMP/lg02.s" <<'EOF'
.text
.globl asff_lg02
asff_lg02:
    je    .Lmissing_1
    je    .Lmissing_2
    je    .Lmissing_3
    ret
EOF
out=$("$ASFF" check --no-asm "$TMP/lg02.s" 2>&1 || true)
s010_lines=$(printf '%s\n' "$out" | grep -c "S010" || true)
if [ "$s010_lines" -eq 1 ] && printf '%s\n' "$out" | grep -q ":4-6 (3x):"; then
    printf "  \033[32mPASS\033[0m [LG02-s010-dedup] deduplicated 3 S010 errors into 1 line\n"
    PASS=$((PASS + 1))
else
    printf "  \033[31mFAIL\033[0m [LG02-s010-dedup]\n%s\n" "$out"
    FAIL=$((FAIL + 1))
fi

# LG03: LLVM/GCC multi-epilogue + .cfi_startproc/.cfi_endproc + jmpq tail-call + pushq arg + movq spill
cat > "$TMP/lg03.s" <<'EOF'
.section .text.fn_a,"ax",@progbits
fn_a:
.Lfunc_begin0:
    .cfi_startproc
    pushq %r14
    pushq %rbx
    subq  $8, %rsp
    testq %rdi, %rdi
    je    .LBB0_2
    movq  %rdi, %rbx
    pushq %rbx
    call  ext_fn
    addq  $8, %rsp
    addq  $8, %rsp
    popq  %rbx
    popq  %r14
    jmpq  *ext_tail@GOTPCREL(%rip)
.LBB0_2:
    addq  $8, %rsp
    popq  %rbx
    popq  %r14
    retq
.Lfunc_end0:
    .cfi_endproc

.section .text.fn_b,"ax",@progbits
fn_b:
    .cfi_startproc
    subq  $24, %rsp
    movq  %r12, 8(%rsp)
    movq  %rdi, %r12
    movq  8(%rsp), %r12
    addq  $24, %rsp
    retq
    .cfi_endproc
EOF
out=$("$ASFF" check --no-asm "$TMP/lg03.s" 2>&1)
rc=$?
if [ "$rc" -eq 0 ]; then
    printf "  \033[32mPASS\033[0m [LG03-llvm-cfg-cfi] clean (0 false positives)\n"
    PASS=$((PASS + 1))
else
    printf "  \033[31mFAIL\033[0m [LG03-llvm-cfg-cfi]\n%s\n" "$out"
    FAIL=$((FAIL + 1))
fi

cat > "$TMP/numeric-forward.s" <<'EOF'
.text
.globl asff_numeric_forward
asff_numeric_forward:
    pushq %rbx
    testq %rdi, %rdi
    je 12f
    popq %rbx
    ret
12:
    popq %rbx
    pushq %r12
    testq %rsi, %rsi
    je 12f
    popq %r12
    ret
12:
    popq %r12
    ret
EOF
expect_clean "reused-numeric-forward-branches" "$TMP/numeric-forward.s"

# Compiler block layout can place the loop's latch before its header.
cat > "$TMP/branch-frame.s" <<'EOF'
.text
.globl asff_branch_frame
asff_branch_frame:
    .cfi_startproc
    testq %rdi, %rdi
    je    .Lempty
    pushq %rbx
    .cfi_def_cfa_offset 16
    jmp   .Lhead
.Llatch:
    decq  %rdi
    je    .Lleave
.Lhead:
    movq  %rdi, %rbx
    testq %rbx, %rbx
    jne   .Llatch
.Lleave:
    popq  %rbx
    .cfi_def_cfa_offset 8
.Lempty:
    retq
    .cfi_endproc
EOF
expect_clean "compiler-loop-and-shrink-wrapped-save" "$TMP/branch-frame.s"

cat > "$TMP/vector-store.s" <<'EOF'
.text
.globl asff_vector_store
asff_vector_store:
    subq   $32, %rsp
    movups %xmm0, 8(%rsp)
    movq   16(%rsp), %rax
    leaq   16(%rsp), %rdx
    movq   -8(%rdx), %rcx
    addq   $32, %rsp
    ret
EOF
expect_clean "vector-store-and-stack-interior-pointer" "$TMP/vector-store.s"

cat > "$TMP/vector-oob.s" <<'EOF'
.text
.globl asff_vector_oob
asff_vector_oob:
    subq   $16, %rsp
    movups %xmm0, 8(%rsp)
    addq   $16, %rsp
    ret
EOF
expect_rule "vector-store-crosses-frame-end" "M002" "$TMP/vector-oob.s"

cat > "$TMP/redzone-oob.s" <<'EOF'
.text
.globl asff_redzone_oob
asff_redzone_oob:
    movq %rdi, -129(%rsp)
    ret
EOF
expect_rule "red-zone-lower-bound" "M002" "$TMP/redzone-oob.s"

cat > "$TMP/redzone-overlap.s" <<'EOF'
.text
.globl asff_redzone_overlap
asff_redzone_overlap:
    movq %rdi, -1(%rsp)
    ret
EOF
expect_rule "red-zone-overlaps-return-address" "M002" "$TMP/redzone-overlap.s"

cat > "$TMP/redzone-call.s" <<'EOF'
.text
.globl asff_redzone_call
asff_redzone_call:
    subq $8, %rsp
    movq %rdi, -16(%rsp)
    call other_function
    movq -16(%rsp), %rax
    addq $8, %rsp
    ret
EOF
expect_rule "red-zone-clobbered-across-call" "M002" "$TMP/redzone-call.s"

cat > "$TMP/cpuid.s" <<'EOF'
.text
.globl asff_cpuid_saved
asff_cpuid_saved:
    movq %rbx, %rdi
    cpuid
    xchgq %rbx, %rdi
    ret
EOF
expect_clean "cpuid-restores-rbx-from-scratch" "$TMP/cpuid.s"
sed 's/xchgq %rbx, %rdi/xchgq %rbx, %rsi/' "$TMP/cpuid.s" > "$TMP/cpuid-bad.s"
expect_rule "cpuid-wrong-restore" "S002" "$TMP/cpuid-bad.s"

cat > "$TMP/flag-flow.s" <<'EOF'
.text
.globl asff_flag_flow
asff_flag_flow:
    .cfi_startproc
    testq %rdi, %rdi
    movl $0, %eax
    .cfi_def_cfa_offset 8
    subss %xmm0, %xmm1
    jmp .Luse_flags
    nop
.Luse_flags:
    setne %al
    ret
    .cfi_endproc
EOF
expect_clean "flags-survive-directive-simd-and-jump" "$TMP/flag-flow.s" "--fix"
if ! grep -Fq 'movl $0, %eax' "$TMP/flag-flow.s"; then
    printf '  FAIL [flags-live-move-preserved] --fix replaced the flag-preserving move\n'
    FAIL=$((FAIL + 1))
fi

# A million-line compiler file can exceed the first hash table without
# invalidating backward edges or suppressing real undefined targets.
python3 - "$TMP/grown-label-table.s" <<'PYEOF'
import sys
with open(sys.argv[1], "w") as f:
    f.write(".text\n")
    for i in range(100000):
        f.write(f".Lentry{i}:\n")
    f.write("    jne .Lentry99999\n    jne .Lmissing_label\n    ret\n")
PYEOF
out=$("$ASFF" check --no-asm "$TMP/grown-label-table.s" 2>&1) || true
if printf '%s\n' "$out" | grep -q ':100003:.*S010' &&
   printf '%s\n' "$out" | grep -q 'Found 1 error(s), 0 warning(s)'; then
    printf '  PASS [grown-label-table-keeps-undefined-check]\n'
    PASS=$((PASS + 1))
else
    printf '  FAIL [grown-label-table-keeps-undefined-check]\n%s\n' "$out"
    FAIL=$((FAIL + 1))
fi

cat > "$TMP/jump-table-slots.s" <<'EOF'
.text
.globl asff_jump_table_slots
asff_jump_table_slots:
    .cfi_startproc
    subq  $8, %rsp
    testl %edi, %edi
    je .Ldispatch
    leaq .LJTI_test(%rip), %rdx
    movq %rsi, (%rsp)
    movslq (%rdx), %rax
    addq %rdx, %rax
    jmp *%rax
.Ldispatch:
    movq $5, (%rsp)
    jmp .Ldone
.Lreturn:
    movq (%rsp), %rsi
.Ldone:
    movq %rsi, %rax
    addq $8, %rsp
    ret
    .cfi_endproc
.section .rodata
.LJTI_test:
    .long .Lreturn-.LJTI_test
EOF
expect_clean "compiler-jump-table-stack-input" "$TMP/jump-table-slots.s"

cat > "$TMP/temp-push.s" <<'EOF'
.text
.globl asff_temp_push
asff_temp_push:
    pushq %r15
    pushq %rbx
    pushq $1
    popq %r15
    pushq %rax
    leaq 8(%rsp), %rsp
    popq %rbx
    popq %r15
    ret
EOF
expect_clean "temporary-push-and-lea-frame-adjustment" "$TMP/temp-push.s"

cat > "$TMP/address-bits.s" <<'EOF'
.section .bss
bits_target: .space 8
.text
.globl asff_address_bits
asff_address_bits:
    leaq bits_target(%rip), %rax
    movl %eax, %edx
    shrl $8, %edx
    movl %edx, %eax
    ret
EOF
expect_clean "intentional-address-bit-extraction" "$TMP/address-bits.s"
sed 's/movl %eax, %edx/movl %eax, %edx; movb (%rdx), %cl/' "$TMP/address-bits.s" > "$TMP/address-bits-deref.s"
expect_rule "truncated-address-used-before-shift" "M011" "$TMP/address-bits-deref.s"

cat > "$TMP/page-probe.s" <<'EOF'
.text
.globl asff_page_probe
asff_page_probe:
    .cfi_startproc
    pushq %rbx
    .cfi_def_cfa_offset 16
    movq %rsp, %r11
    subq $8192, %r11
    .cfi_def_cfa_register %r11
    .cfi_adjust_cfa_offset 8192
.Lprobe:
    subq $4096, %rsp
    movq $0, (%rsp)
    cmpq %r11, %rsp
    jne .Lprobe
    .cfi_def_cfa_register %rsp
    .cfi_def_cfa_offset 8208
    movq %rdi, 8000(%rsp)
    addq $8192, %rsp
    popq %rbx
    ret
    .cfi_endproc
EOF
expect_clean "compiler-page-probe-frame" "$TMP/page-probe.s"
sed 's/8000(%rsp)/8200(%rsp)/' "$TMP/page-probe.s" > "$TMP/page-probe-oob.s"
expect_rule "compiler-page-probe-frame-oob" "M002" "$TMP/page-probe-oob.s"

cat > "$TMP/syscall-setcc.s" <<'EOF'
.text
.globl asff_syscall_setcc
asff_syscall_setcc:
    xorl %eax, %eax
    syscall
    testq %rax, %rax
    setne %cl
    movzbl %cl, %eax
    ret
EOF
expect_clean "syscall-setcc-redefines-only-low-byte" "$TMP/syscall-setcc.s"
sed 's/movzbl %cl, %eax/movq %rcx, %rax/' "$TMP/syscall-setcc.s" > "$TMP/syscall-setcc-wide.s"
expect_rule "syscall-setcc-does-not-restore-wide-register" "S004" "$TMP/syscall-setcc-wide.s"

cat > "$TMP/cas-state.s" <<'EOF'
.text
.globl asff_cas_state
asff_cas_state:
    xorl %eax, %eax
    lock cmpxchgq %rsi, (%rdi)
    je .Ldone
    movq (%rax), %rax
.Ldone:
    ret
EOF
expect_clean "cmpxchg-result-replaces-accumulator" "$TMP/cas-state.s"

cat > "$TMP/imul-source.s" <<'EOF'
.text
.globl asff_imul_source
asff_imul_source:
    imulq $24, 8(%rsp), %rax
    ret
EOF
expect_clean "imul-three-operands-reads-stack-argument" "$TMP/imul-source.s"

cat > "$TMP/vex-store.s" <<'EOF'
.text
.globl asff_vex_store
asff_vex_store:
    subq $48, %rsp
    vmovdqu %ymm0, 8(%rsp)
    movq 32(%rsp), %rax
    addq $48, %rsp
    ret
EOF
expect_clean "vex-store-initializes-full-vector" "$TMP/vex-store.s"
sed 's/8(%rsp)/24(%rsp)/' "$TMP/vex-store.s" > "$TMP/vex-oob.s"
expect_rule "vex-store-width-detects-frame-overlap" "M002" "$TMP/vex-oob.s"

cat > "$TMP/exception-stack-input.s" <<'EOF'
.text
.globl asff_exception_stack_input
asff_exception_stack_input:
.Lfunc_begin0:
    .cfi_startproc
    subq $8, %rsp
    testq %rdi, %rdi
    jne .Lpayload
    call abort
.Llanding:
    movq (%rsp), %rax
    addq $8, %rsp
    ret
.Lpayload:
    movq %rsi, (%rsp)
.Lcall_start:
    call may_throw
.Lcall_end:
    addq $8, %rsp
    ret
    .cfi_endproc
.section .gcc_except_table,"a",@progbits
.Lcst_begin0:
    .uleb128 .Lcall_start-.Lfunc_begin0
    .uleb128 .Lcall_end-.Lcall_start
    .uleb128 .Llanding-.Lfunc_begin0
    .byte 0
.Lcst_end0:
EOF
expect_clean "exception-landing-pad-stack-input" "$TMP/exception-stack-input.s"

# Verify both the suggested rewrite and the actual flag-dependent result.
cat > "$TMP/flags-through-syscall.s" <<'EOF'
.text
.globl _start
_start:
    movl $39, %eax
    stc
    movl $0, %edi
    syscall
    setc %dil
    movl $60, %eax
    syscall
EOF
expect_clean "p001-preserves-flags-across-syscall" "$TMP/flags-through-syscall.s" "--fix"
as --fatal-warnings -o "$TMP/flags-through-syscall.o" "$TMP/flags-through-syscall.s"
ld -o "$TMP/flags-through-syscall" "$TMP/flags-through-syscall.o"
rc=0
"$TMP/flags-through-syscall" || rc=$?
if [ "$rc" -ne 1 ] || ! grep -Fq 'movl $0, %edi' "$TMP/flags-through-syscall.s"; then
    printf '  FAIL [syscall-preserves-carry] expected exit status 1, got %d\n' "$rc"
    FAIL=$((FAIL + 1))
fi

cat > "$TMP/flags-through-adox.s" <<'EOF'
.text
.globl _start
_start:
    movl $2147483647, %eax
    addl $1, %eax
    movl $0, %edx
    movl $1, %ecx
    adoxl %ecx, %edx
    testl %eax, %eax
    movl %edx, %edi
    movl $60, %eax
    syscall
EOF
expect_clean "p001-preserves-overflow-for-adox" "$TMP/flags-through-adox.s" "--fix"
if ! grep -Fq 'movl $0, %edx' "$TMP/flags-through-adox.s"; then
    printf '  FAIL [adox-keeps-flag-preserving-move]\n'
    FAIL=$((FAIL + 1))
fi
if grep -qw adx /proc/cpuinfo; then
    as --fatal-warnings -o "$TMP/flags-through-adox.o" "$TMP/flags-through-adox.s"
    ld -o "$TMP/flags-through-adox" "$TMP/flags-through-adox.o"
    rc=0
    "$TMP/flags-through-adox" || rc=$?
    if [ "$rc" -ne 2 ]; then
        printf '  FAIL [adox-consumes-overflow] expected exit status 2, got %d\n' "$rc"
        FAIL=$((FAIL + 1))
    fi
fi

cat > "$TMP/flags-through-fcmov.s" <<'EOF'
.text
.globl _start
_start:
    subq $8, %rsp
    fld1
    fldz
    stc
    movl $0, %edi
    fcmovb %st(1), %st
    testl %eax, %eax
    fistpl (%rsp)
    movl (%rsp), %edi
    addq $8, %rsp
    movl $60, %eax
    syscall
EOF
expect_clean "p001-preserves-carry-for-x87-fcmov" "$TMP/flags-through-fcmov.s" "--fix"
as --fatal-warnings -o "$TMP/flags-through-fcmov.o" "$TMP/flags-through-fcmov.s"
ld -o "$TMP/flags-through-fcmov" "$TMP/flags-through-fcmov.o"
rc=0
"$TMP/flags-through-fcmov" || rc=$?
if [ "$rc" -ne 1 ] || ! grep -Fq 'movl $0, %edi' "$TMP/flags-through-fcmov.s"; then
    printf '  FAIL [x87-fcmov-consumes-carry] expected exit status 1, got %d\n' "$rc"
    FAIL=$((FAIL + 1))
fi

cat > "$TMP/narrow-reassemble.s" <<'EOF'
.section .bss
packed_address_target: .space 32
.text
.globl asff_narrow_reassemble
asff_narrow_reassemble:
    leaq packed_address_target(%rip), %rax
    movl %eax, %edx
    shrq $32, %rax
    shlq $32, %rax
    orq  %rdx, %rax
    movq (%rax), %rax
    ret
EOF
expect_clean "narrow-copy-reassembled-with-full-address" "$TMP/narrow-reassemble.s"

cat > "$TMP/narrow-branch.s" <<'EOF'
.section .bss
narrow_branch_target: .space 32
.text
.globl asff_narrow_branch
asff_narrow_branch:
    leaq narrow_branch_target(%rip), %rax
    movl %eax, %edx
    testl %esi, %esi
    jne .Laccess
    ret
.Laccess:
    movq %rdx, %rcx
    leaq 8(%rcx), %rcx
    movq (%rcx), %rax
    ret
EOF
expect_rule "narrow-copy-dereferenced-after-branch" "M011" "$TMP/narrow-branch.s"
sed '/    movq %rdx, %rcx/a\    movq %rax, %rcx' "$TMP/narrow-branch.s" > "$TMP/narrow-overwritten.s"
expect_clean "full-width-overwrite-clears-narrow-copy-state" "$TMP/narrow-overwritten.s"

cat > "$TMP/narrow-indirect.s" <<'EOF'
.text
.globl asff_narrow_indirect
asff_narrow_indirect:
    leaq .Lcallee(%rip), %rax
    movl %eax, %edi
    jmp *%rdi
.Lcallee:
    ret
EOF
expect_rule "narrow-copy-used-for-indirect-jump" "M011" "$TMP/narrow-indirect.s"

cat > "$TMP/narrow-index.s" <<'EOF'
.section .bss
narrow_index_target: .space 32
.text
.globl asff_narrow_index
asff_narrow_index:
    leaq narrow_index_target(%rip), %rax
    movl %eax, %edx
    movzbl (%rsi,%rdx), %eax
    ret
EOF
expect_clean "narrow-copy-used-as-integer-index" "$TMP/narrow-index.s"

cat > "$TMP/narrow-stack-pointer.s" <<'EOF'
.text
.globl asff_narrow_stack_pointer
asff_narrow_stack_pointer:
    leaq (%rsp), %rax
    movl %eax, %esp
    ret
EOF
expect_rule "narrow-copy-written-to-stack-pointer" "M011" "$TMP/narrow-stack-pointer.s"

cat > "$TMP/narrow-join.s" <<'EOF'
.section .bss
narrow_join_table: .space 32
.text
.globl asff_narrow_join
asff_narrow_join:
    leaq narrow_join_table(%rip), %rax
    movl %eax, %edx
    testl %edi, %edi
    jne .Ljoin
    movq %rax, %rdx
.Ljoin:
    movq (%rdx), %rax
    ret
EOF
# At an unresolved join, an incoming full-width value prevents a definite finding.
expect_clean "narrow-copy-mixed-join-is-inconclusive" "$TMP/narrow-join.s"

cat > "$TMP/unsuffixed-mov.s" <<'EOF'
.text
.globl asff_unsuffixed_mov
asff_unsuffixed_mov:
    subq $24, %rsp
    mov  %rax, 4(%rsp)
    movl 8(%rsp), %eax
    addq $24, %rsp
    ret
EOF
expect_clean "unsuffixed-mov-initializes-both-stack-slots" "$TMP/unsuffixed-mov.s"
sed 's/%rax, 4(%rsp)/%rax, 20(%rsp)/' "$TMP/unsuffixed-mov.s" > "$TMP/unsuffixed-mov-oob.s"
expect_rule "unsuffixed-mov-detects-return-address-overlap" "M002" "$TMP/unsuffixed-mov-oob.s"

cat > "$TMP/unsuffixed-mov-load.s" <<'EOF'
.text
.globl asff_unsuffixed_mov_load
asff_unsuffixed_mov_load:
    subq $24, %rsp
    movl %eax, 4(%rsp)
    movl %edx, 8(%rsp)
    mov  4(%rsp), %rax
    addq $24, %rsp
    ret
EOF
expect_clean "unsuffixed-load-uses-register-width" "$TMP/unsuffixed-mov-load.s"

cat > "$TMP/m007-copy.s" <<'EOF'
.text
.globl asff_m007_copy
asff_m007_copy:
    subq $40, %rsp
    movq $1, (%rsp)
    movq 8(%rsp), %rcx
    movups 16(%rsp), %xmm2
    movb %al, (%rdi)
    movq %rcx, 8(%rdi)
    movaps %xmm2, 16(%rdi)
    addq $40, %rsp
    ret
EOF
out=$("$ASFF" check "$TMP/m007-copy.s" 2>&1) || :
if [[ "$out" == *"uninitialized stack bytes copied to memory"* &&
      "$out" == *"0 error(s), 2 warning(s)"* ]]; then
    printf "  PASS [m007-raw-copies-still-warn]\n"
    PASS=$((PASS + 1))
else
    printf "  FAIL [m007-raw-copies-still-warn]\n%s\n" "$out"
    FAIL=$((FAIL + 1))
fi

sed '/movq %rcx, 8(%rdi)/i\    testl %ecx, %ecx' "$TMP/m007-copy.s" > "$TMP/m007-copy-used.s"
expect_rule "m007-register-alias-used-as-value" "read from uninitialized stack slot" "$TMP/m007-copy-used.s"

sed 's/8(%rdi)/8(%rcx)/' "$TMP/m007-copy.s" > "$TMP/m007-copy-address.s"
expect_rule "m007-copy-register-used-as-address" "read from uninitialized stack slot" "$TMP/m007-copy-address.s"

sed '/movq %rcx, 8(%rdi)/i\.Lother_path:' "$TMP/m007-copy.s" > "$TMP/m007-copy-label.s"
expect_rule "m007-copy-cannot-cross-a-label" "read from uninitialized stack slot" "$TMP/m007-copy-label.s"

sed '/movq %rcx, 8(%rdi)/i\    movq %rsp, %rdi' "$TMP/m007-copy.s" > "$TMP/m007-copy-changed-base.s"
expect_rule "m007-copy-base-changed-before-store" "read from uninitialized stack slot" "$TMP/m007-copy-changed-base.s"

sed 's/movq 8(%rsp), %rcx/movzbl 8(%rsp), %ecx/; s/movq %rcx, 8(%rdi)/movb %cl, 8(%rdi)/' "$TMP/m007-copy.s" > "$TMP/m007-copy-low-byte.s"
out=$("$ASFF" check "$TMP/m007-copy-low-byte.s" 2>&1) || :
if [[ "$out" == *"uninitialized stack bytes copied to memory"* &&
      "$out" == *"0 error(s), 2 warning(s)"* ]]; then
    printf "  PASS [m007-zero-extended-low-byte-copy]\n"
    PASS=$((PASS + 1))
else
    printf "  FAIL [m007-zero-extended-low-byte-copy]\n%s\n" "$out"
    FAIL=$((FAIL + 1))
fi

sed 's/movb %cl/movb %ch/' "$TMP/m007-copy-low-byte.s" > "$TMP/m007-copy-high-byte.s"
expect_rule "m007-zero-extended-high-byte-is-not-a-copy" "read from uninitialized stack slot" "$TMP/m007-copy-high-byte.s"

sed 's/movb %cl/movl %ecx/' "$TMP/m007-copy-low-byte.s" > "$TMP/m007-copy-expanded.s"
expect_rule "m007-zero-extended-wider-store-is-not-a-byte-copy" "read from uninitialized stack slot" "$TMP/m007-copy-expanded.s"

cat > "$TMP/m007-stack-copy.s" <<'EOF'
.text
.globl asff_m007_stack_copy
asff_m007_stack_copy:
    subq $40, %rsp
    movq $1, 16(%rsp)
    movq 8(%rsp), %rcx
    # Preserve the state of the bytes through the store.
    movq %rcx, 16(%rsp)
    cmpq $0, 16(%rsp)
    addq $40, %rsp
    ret
EOF
out=$("$ASFF" check "$TMP/m007-stack-copy.s" 2>&1) || :
if [[ "$out" == *"uninitialized stack bytes copied to memory"* &&
      "$out" == *"read from uninitialized stack slot"* &&
      "$out" == *"1 error(s), 1 warning(s)"* ]]; then
    printf "  PASS [m007-stack-copy-preserves-uninitialized-state]\n"
    PASS=$((PASS + 1))
else
    printf "  FAIL [m007-stack-copy-preserves-uninitialized-state]\n%s\n" "$out"
    FAIL=$((FAIL + 1))
fi

cat > "$TMP/m007-copy-diamond.s" <<'EOF'
.text
.globl asff_m007_copy_diamond
asff_m007_copy_diamond:
    subq $24, %rsp
    movq 8(%rsp), %rcx
    testl %esi, %esi
    je .Lzero
    movq (%rdi), %rax
    jmp .Ljoin
.Lzero:
    xorl %eax, %eax
.Ljoin:
    movq %rcx, 8(%rdi)
    addq $24, %rsp
    ret
EOF
out=$("$ASFF" check "$TMP/m007-copy-diamond.s" 2>&1) || :
if [[ "$out" == *"uninitialized stack bytes copied to memory"* &&
      "$out" == *"0 error(s), 1 warning(s)"* ]]; then
    printf "  PASS [m007-both-branch-arms-copy]\n"
    PASS=$((PASS + 1))
else
    printf "  FAIL [m007-both-branch-arms-copy]\n%s\n" "$out"
    FAIL=$((FAIL + 1))
fi

sed '/^\.Ljoin:/i\    testl %ecx, %ecx' "$TMP/m007-copy-diamond.s" > "$TMP/m007-branch-value-use.s"
expect_rule "m007-taken-branch-uses-value" "read from uninitialized stack slot" "$TMP/m007-branch-value-use.s"
sed '/jmp .Ljoin/i\    testl %ecx, %ecx' "$TMP/m007-copy-diamond.s" > "$TMP/m007-fallthrough-value-use.s"
expect_rule "m007-fallthrough-branch-uses-value" "read from uninitialized stack slot" "$TMP/m007-fallthrough-value-use.s"
sed 's/%rcx, 8(%rdi)/%rcx, 16(%rsp)/' "$TMP/m007-copy-diamond.s" > "$TMP/m007-branch-stack-copy.s"
expect_rule "m007-branch-stack-copy-remains-unproven" "read from uninitialized stack slot" "$TMP/m007-branch-stack-copy.s"

cat > "$TMP/m007-post-copy-use.s" <<'EOF'
.text
.globl asff_m007_post_copy_use
asff_m007_post_copy_use:
    subq $24, %rsp
    movq 8(%rsp), %rcx
    movq %rcx, (%rdi)
    movl %esi, %eax
    cmpb $1, %cl
    addq $24, %rsp
    ret
EOF
expect_rule "m007-copy-followed-by-value-read" "read from uninitialized stack slot" "$TMP/m007-post-copy-use.s"

sed 's/cmpb \$1, %cl/movq (%rcx), %rcx/' "$TMP/m007-post-copy-use.s" > "$TMP/m007-post-copy-address.s"
expect_rule "m007-copy-followed-by-address-read" "read from uninitialized stack slot" "$TMP/m007-post-copy-address.s"

sed '/cmpb/i\    xorl %ecx, %ecx' "$TMP/m007-post-copy-use.s" > "$TMP/m007-post-copy-overwrite.s"
out=$("$ASFF" check "$TMP/m007-post-copy-overwrite.s" 2>&1) || :
if [[ "$out" == *"uninitialized stack bytes copied to memory"* &&
      "$out" == *"0 error(s), 1 warning(s)"* ]]; then
    printf "  PASS [m007-register-defined-before-later-use]\n"
    PASS=$((PASS + 1))
else
    printf "  FAIL [m007-register-defined-before-later-use]\n%s\n" "$out"
    FAIL=$((FAIL + 1))
fi

cat > "$TMP/m001-spill.s" <<'EOF'
.text
.globl asff_spill_return
asff_spill_return:
    leaq -8(%rsp), %rcx
    movq %rcx, -16(%rsp)
    movq -16(%rsp), %rax
    ret
EOF
expect_rule "m001-stack-address-spilled-and-reloaded" "M001" "$TMP/m001-spill.s"
sed 's/movq /mov /g' "$TMP/m001-spill.s" > "$TMP/m001-spill-unsuffixed.s"
expect_rule "m001-unsuffixed-qword-spill" "M001" "$TMP/m001-spill-unsuffixed.s"
sed '/movq -16/i\    movq $1, -16(%rsp)' "$TMP/m001-spill.s" > "$TMP/m001-spill-overwritten.s"
expect_clean "m001-overwritten-spill-is-a-scalar" "$TMP/m001-spill-overwritten.s"
sed '/movq -16/i\    movb $1, -9(%rsp)' "$TMP/m001-spill.s" > "$TMP/m001-spill-overlapped.s"
expect_clean "m001-overlapping-write-kills-spill-fact" "$TMP/m001-spill-overlapped.s"
sed '/movq -16/i\    leaq -16(%rsp), %rdx\n    movq $1, (%rdx)' "$TMP/m001-spill.s" > "$TMP/m001-spill-indirect.s"
expect_clean "m001-stack-alias-write-kills-spill-fact" "$TMP/m001-spill-indirect.s"

cat > "$TMP/m001-void.s" <<'EOF'
.text
.globl asff_void_scratch
asff_void_scratch:
    .cfi_startproc # asff: returns-void
    leaq -8(%rsp), %rax
    ret
    .cfi_endproc
EOF
expect_clean "m001-explicit-void-return" "$TMP/m001-void.s"
sed 's/returns-void/returns-void-placeholder/' "$TMP/m001-void.s" > "$TMP/m001-void-unknown.s"
expect_rule "m001-unrecognized-return-comment" "M001" "$TMP/m001-void-unknown.s"
sed '/^    ret/i\    std' "$TMP/m001-void.s" > "$TMP/m001-void-df.s"
expect_rule "m001-void-annotation-preserves-m008" "M008" "$TMP/m001-void-df.s"

cat "$TMP/m001-void.s" "$TMP/m001-spill.s" > "$TMP/m001-void-scope.s"
expect_rule "m001-void-annotation-stays-in-function" "M001" "$TMP/m001-void-scope.s"

echo "=== Result: $PASS passed, $FAIL failed ==="
[ "$FAIL" -eq 0 ]
