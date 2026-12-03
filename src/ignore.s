# src/ignore.s — Pure x86_64 `.gitignore` + Regex file matcher for asff
# Zero libc, zero heap allocation, SysV AMD64 ABI compliant.

.include "gas-macros/branch.inc"
.include "std/syscall.inc"
.include "std/mem.inc"
.include "std/io.inc"

# Rule flags:
#   bit 0 (1): negated (`!`)
#   bit 1 (2): dir_only (trailing `/`)
#   bit 2 (4): anchored (contains `/` other than trailing `/`)

.section .rodata
ign_filename:    .asciz ".gitignore"
ign_slash:       .asciz "/"

.section .bss
ign_text_buf:    .space 65536       # pooled NUL-terminated pattern strings
ign_text_len:    .space 8           # current bump offset in ign_text_buf
ign_read_buf:    .space 16384       # temporary buffer for reading one .gitignore
# Rule table: 256 rules * 24 bytes = 6144 bytes
#   +0: pat_ptr (8B)
#   +8: flags (8B)
#   +16: base_len (8B)
ign_rules:       .space 6144
ign_rule_cnt:    .space 8
ign_path_buf:    .space 1024

.text

# ============================================================================
# Reset ignore state (called once per run)
# ============================================================================
.globl asff_ignore_reset
asff_ignore_reset:
    movq  $0, ign_text_len(%rip)
    movq  $0, ign_rule_cnt(%rip)
    ret

# Return current state packed: rax = (ign_text_len << 32) | ign_rule_cnt
.globl asff_ignore_save
asff_ignore_save:
    movq  ign_text_len(%rip), %rax
    shlq  $32, %rax
    orq   ign_rule_cnt(%rip), %rax
    ret

# Restore state from rdi = packed saved value
.globl asff_ignore_restore
asff_ignore_restore:
    movl  %edi, %eax
    movq  %rax, ign_rule_cnt(%rip)
    shrq  $32, %rdi
    movq  %rdi, ign_text_len(%rip)
    ret

# ============================================================================
# Load `<dir>/.gitignore` if present: rdi = dir_path
# ============================================================================
.globl asff_ignore_load_dir
asff_ignore_load_dir:
    pushq %rbp
    pushq %rbx
    pushq %r12
    pushq %r13
    pushq %r14
    pushq %r15
    subq  $24, %rsp
    movq  %rdi, %r12           # dir_path

    # Compute normalized base_len (strip leading "./" or ".")
    movq  %r12, %rax
    cmpb  $'.', 0(%rax)
    jne   1f
    cmpb  $0, 1(%rax)
    jne   2f
    movq  $0, 0(%rsp)          # dir is "." -> base_len = 0
    jmp   3f
2:
    cmpb  $'/', 1(%rax)
    jne   1f
    addq  $2, %rax
1:
    movq  %rax, %rdi
    call  std_strlen
    movq  %rax, 0(%rsp)        # base_len
3:
    # Build "<dir>/.gitignore" in ign_path_buf
    leaq  ign_path_buf(%rip), %rdi
    movq  %r12, %rsi
    call  std_strcpy
    movq  %rax, %rdi
    leaq  ign_slash(%rip), %rsi
    call  std_strcpy
    movq  %rax, %rdi
    leaq  ign_filename(%rip), %rsi
    call  std_strcpy

    leaq  ign_path_buf(%rip), %rdi
    leaq  ign_read_buf(%rip), %rsi
    movq  $16383, %rdx
    call  std_read_file
    testq %rax, %rax
    jle   .Lign_load_done

    leaq  ign_read_buf(%rip), %r14
    leaq  (%r14,%rax,1), %r15
    movb  $0, (%r15)

.Lign_line:
    cmpq  %r15, %r14
    jge   .Lign_load_done

    # Find end of line -> %rbx
    movq  %r14, %rbx
4:
    cmpq  %r15, %rbx
    jge   5f
    cmpb  $'\n', (%rbx)
    je    5f
    incq  %rbx
    jmp   4b
5:
    # Trim trailing \r, space, tab -> %r13 = trimmed end
    movq  %rbx, %r13
6:
    cmpq  %r14, %r13
    jle   7f
    movzbl -1(%r13), %eax
    gas_je_any l, %eax, 61f, $'\r', $' '
    cmpl  $'\t', %eax
    jne   7f
61:
    decq  %r13
    jmp   6b
7:
    # Skip blank lines and '#' comments
    cmpq  %r14, %r13
    jle   .Lign_next_line
    cmpb  $'#', (%r14)
    je    .Lign_next_line

    # Parse rule flags in %rbp, start in %rcx, end in %r13
    xorq  %rbp, %rbp
    movq  %r14, %rcx
    cmpb  $'!', (%rcx)
    jne   8f
    orq   $1, %rbp             # negated
    incq  %rcx
    cmpq  %rcx, %r13
    jle   .Lign_next_line
8:
    # Trailing '/' -> dir_only
    cmpb  $'/', -1(%r13)
    jne   9f
    orq   $2, %rbp             # dir_only
    decq  %r13
    cmpq  %rcx, %r13
    jle   .Lign_next_line
9:
    # Leading '/' -> anchored
    cmpb  $'/', (%rcx)
    jne   10f
    orq   $4, %rbp             # anchored
    incq  %rcx
    cmpq  %rcx, %r13
    jle   .Lign_next_line
10:
    # Any internal '/' -> anchored
    movq  %rcx, %rdx
11:
    cmpq  %r13, %rdx
    jge   12f
    cmpb  $'/', (%rdx)
    jne   111f
    orq   $4, %rbp
    jmp   12f
111:
    incq  %rdx
    jmp   11b
12:
    # Check table capacity
    movq  ign_rule_cnt(%rip), %rax
    cmpq  $256, %rax
    jge   .Lign_load_done

    # Check text pool capacity
    movq  %r13, %rdx
    subq  %rcx, %rdx           # pat_len
    movq  ign_text_len(%rip), %r8
    leaq  1(%r8,%rdx,1), %r9
    cmpq  $65536, %r9
    jge   .Lign_load_done

    # Copy pattern into ign_text_buf + %r8
    leaq  ign_text_buf(%rip), %rdi
    addq  %r8, %rdi
    movq  %rdi, 8(%rsp)        # pat_ptr
    xorq  %r10, %r10
13:
    cmpq  %rdx, %r10
    jge   14f
    movzbl (%rcx,%r10,1), %eax
    movb  %al, (%rdi,%r10,1)
    incq  %r10
    jmp   13b
14:
    movb  $0, (%rdi,%rdx,1)
    movq  %r9, ign_text_len(%rip)

    # Append rule entry
    movq  ign_rule_cnt(%rip), %rax
    imulq $24, %rax, %rdx
    leaq  ign_rules(%rip), %rdi
    addq  %rdx, %rdi
    movq  8(%rsp), %r8
    movq  %r8, 0(%rdi)         # pat_ptr
    movq  %rbp, 8(%rdi)        # flags
    movq  0(%rsp), %r8
    movq  %r8, 16(%rdi)        # base_len
    incq  ign_rule_cnt(%rip)

.Lign_next_line:
    movq  %rbx, %r14
    cmpq  %r15, %r14
    jge   .Lign_load_done
    incq  %r14
    jmp   .Lign_line

.Lign_load_done:
    addq  $24, %rsp
    popq  %r15
    popq  %r14
    popq  %r13
    popq  %r12
    popq  %rbx
    popq  %rbp
    ret

# ============================================================================
# Glob matcher for .gitignore patterns:
#   rdi = pattern, rsi = text -> rax = 1 (match) / 0 (no match)
# Supports: * (non-/), ** (any incl. /), ? (non-/), [a-z]/[!a-z], \x
# ============================================================================
asff_glob_match:
    pushq %rbx
    pushq %r12
    pushq %r13
    movq  %rdi, %r12           # pat
    movq  %rsi, %r13           # txt

.Lgm_loop:
    movzbl (%r12), %eax
    testl %eax, %eax
    jnz   .Lgm_not_end
    # Pattern ended: match iff text ended
    cmpb  $0, (%r13)
    sete  %al
    movzbl %al, %eax
    jmp   .Lgm_ret

.Lgm_not_end:
    # Check '**'
    cmpl  $'*', %eax
    jne   .Lgm_chk_q
    cmpb  $'*', 1(%r12)
    jne   .Lgm_star_single

    # '**': skip consecutive '*'
1:
    incq  %r12
    cmpb  $'*', (%r12)
    je    1b
    # Optional '/' after '**' (allows '**/foo' to match 'foo' too)
    cmpb  $'/', (%r12)
    jne   2f
    # Try matching after '**/' at current pos first
    leaq  1(%r12), %rdi
    movq  %r13, %rsi
    call  asff_glob_match
    testl %eax, %eax
    jnz   .Lgm_ret
2:
    # Try matching rest of pattern at current txt, then advance txt
    movq  %r13, %rbx
3:
    movq  %r12, %rdi
    movq  %rbx, %rsi
    call  asff_glob_match
    testl %eax, %eax
    jnz   .Lgm_ret
    cmpb  $0, (%rbx)
    je    .Lgm_fail
    incq  %rbx
    jmp   3b

.Lgm_star_single:
    # Single '*': match 0 or more non-'/' characters
    incq  %r12
    movq  %r13, %rbx
4:
    movq  %r12, %rdi
    movq  %rbx, %rsi
    call  asff_glob_match
    testl %eax, %eax
    jnz   .Lgm_ret
    movzbl (%rbx), %eax
    testl %eax, %eax
    jz    .Lgm_fail
    cmpl  $'/', %eax
    je    .Lgm_fail
    incq  %rbx
    jmp   4b

.Lgm_chk_q:
    cmpl  $'?', %eax
    jne   .Lgm_chk_cls
    movzbl (%r13), %edx
    testl %edx, %edx
    jz    .Lgm_fail
    cmpl  $'/', %edx
    je    .Lgm_fail
    incq  %r12
    incq  %r13
    jmp   .Lgm_loop

.Lgm_chk_cls:
    cmpl  $'[', %eax
    jne   .Lgm_chk_esc
    movzbl (%r13), %edx
    testl %edx, %edx
    jz    .Lgm_fail
    cmpl  $'/', %edx
    je    .Lgm_fail
    movq  %r12, %rdi
    movq  %rdx, %rsi
    call  asff_match_char_class
    testq %rax, %rax
    jz    .Lgm_fail
    movq  %rax, %r12
    incq  %r13
    jmp   .Lgm_loop

.Lgm_chk_esc:
    cmpl  $'\\', %eax
    jne   .Lgm_lit
    cmpb  $0, 1(%r12)
    je    .Lgm_lit
    incq  %r12
    movzbl (%r12), %eax
.Lgm_lit:
    movzbl (%r13), %edx
    cmpl  %edx, %eax
    jne   .Lgm_fail
    incq  %r12
    incq  %r13
    jmp   .Lgm_loop

.Lgm_fail:
    xorl  %eax, %eax
.Lgm_ret:
    popq  %r13
    popq  %r12
    popq  %rbx
    ret

# Shared char-class matcher: rdi = ptr to '[', rsi = char to test
# Returns rax = ptr right after ']' if matched, else 0
asff_match_char_class:
    incq  %rdi                 # skip '['
    xorl  %ecx, %ecx           # negate = 0
    movzbl (%rdi), %eax
    cmpl  $'^', %eax
    je    1f
    cmpl  $'!', %eax
    jne   2f
1:
    movl  $1, %ecx
    incq  %rdi
2:
    xorl  %r8d, %r8d           # matched = 0
3:
    movzbl (%rdi), %eax
    testl %eax, %eax
    jz    .Lmcc_fail
    cmpl  $']', %eax
    je    .Lmcc_end
    # Check range a-b
    cmpb  $'-', 1(%rdi)
    jne   4f
    movzbl 2(%rdi), %r9d
    testl %r9d, %r9d
    jz    4f
    cmpl  $']', %r9d
    je    4f
    cmpl  %eax, %esi
    jl    31f
    cmpl  %r9d, %esi
    jg    31f
    movl  $1, %r8d
31:
    addq  $3, %rdi
    jmp   3b
4:
    cmpl  %eax, %esi
    jne   41f
    movl  $1, %r8d
41:
    incq  %rdi
    jmp   3b

.Lmcc_end:
    xorl  %ecx, %r8d           # matched ^= negate
    testl %r8d, %r8d
    jz    .Lmcc_fail
    leaq  1(%rdi), %rax
    ret
.Lmcc_fail:
    xorq  %rax, %rax
    ret

# ============================================================================
# Check if path is ignored by loaded .gitignore rules:
#   rdi = path, rsi = is_dir (0/1) -> rax = 1 (ignored) / 0 (keep)
# ============================================================================
.globl asff_ignore_match
asff_ignore_match:
    pushq %rbp
    pushq %rbx
    pushq %r12
    pushq %r13
    pushq %r14
    pushq %r15
    subq  $24, %rsp

    cmpq  $0, ign_rule_cnt(%rip)
    je    .Lim_keep

    # Normalize path: strip leading "./"
    movq  %rdi, %r12
    cmpb  $'.', 0(%r12)
    jne   1f
    cmpb  $'/', 1(%r12)
    jne   1f
    addq  $2, %r12
1:
    movq  %rsi, 0(%rsp)        # is_dir
    # Find basename pointer -> 8(%rsp)
    movq  %r12, %rax
    movq  %r12, %rcx
2:
    movzbl (%rcx), %edx
    testl %edx, %edx
    jz    3f
    cmpl  $'/', %edx
    jne   21f
    leaq  1(%rcx), %rax
21:
    incq  %rcx
    jmp   2b
3:
    movq  %rax, 8(%rsp)        # basename

    xorq  %rbp, %rbp           # ignored = 0
    leaq  ign_rules(%rip), %r13
    movq  ign_rule_cnt(%rip), %r14
    xorq  %r15, %r15

.Lim_loop:
    cmpq  %r14, %r15
    jge   .Lim_done

    movq  8(%r13), %rbx        # flags
    # If dir_only (bit 1) and is_dir == 0 -> skip
    testq $2, %rbx
    jz    4f
    cmpq  $0, 0(%rsp)
    je    .Lim_next
4:
    # Compute relative path under this rule's base_len
    movq  16(%r13), %rax       # base_len
    movq  %r12, %rsi
    testq %rax, %rax
    jz    5f
    # Skip base_len + 1 ('/') if path is longer
    addq  %rax, %rsi
    cmpb  $'/', (%rsi)
    jne   .Lim_next
    incq  %rsi
5:
    # If anchored (bit 2): match against relative path (%rsi)
    testq $4, %rbx
    jnz   6f
    # Unanchored: match against basename first
    movq  0(%r13), %rdi
    movq  8(%rsp), %rsi
    call  asff_glob_match
    testl %eax, %eax
    jnz   .Lim_hit
    jmp   .Lim_next
6:
    movq  0(%r13), %rdi
    call  asff_glob_match
    testl %eax, %eax
    jz    .Lim_next

.Lim_hit:
    # Rule matched: ignored = !(flags & 1)
    testq $1, %rbx
    jnz   7f
    movq  $1, %rbp
    jmp   .Lim_next
7:
    xorq  %rbp, %rbp

.Lim_next:
    addq  $24, %r13
    incq  %r15
    jmp   .Lim_loop

.Lim_done:
    movq  %rbp, %rax
    jmp   .Lim_ret
.Lim_keep:
    xorq  %rax, %rax
.Lim_ret:
    addq  $24, %rsp
    popq  %r15
    popq  %r14
    popq  %r13
    popq  %r12
    popq  %rbx
    popq  %rbp
    ret

# ============================================================================
# Pure x86_64 Regex Matcher:
#   rdi = regex, rsi = text -> rax = 1 (match) / 0 (no match)
# Supports: ^, $, ., *, +, ?, [abc], [a-z], [^0-9], \x, and top-level |
# ============================================================================
.globl asff_regex_match
asff_regex_match:
    pushq %rbx
    pushq %r12
    pushq %r13
    pushq %r14
    pushq %r15
    movq  %rdi, %r12           # regex start
    movq  %rsi, %r13           # text

    # Split on top-level '|' (ignoring '|' inside [...])
.Lrx_alt:
    movq  %r12, %r14
    xorl  %ecx, %ecx           # in_bracket
1:
    movzbl (%r14), %eax
    testl %eax, %eax
    jz    2f
    cmpl  $'\\', %eax
    jne   11f
    cmpb  $0, 1(%r14)
    je    13f
    addq  $2, %r14
    jmp   1b
11:
    cmpl  $'[', %eax
    jne   12f
    movl  $1, %ecx
    jmp   13f
12:
    cmpl  $']', %eax
    jne   121f
    xorl  %ecx, %ecx
    jmp   13f
121:
    testl %ecx, %ecx
    jnz   13f
    cmpl  $'|', %eax
    je    2f
13:
    incq  %r14
    jmp   1b
2:
    # Branch is [%r12 .. %r14)
    movq  %r12, %rdi
    movq  %r14, %rsi
    movq  %r13, %rdx
    call  asff_rx_match_branch
    testl %eax, %eax
    jnz   .Lrx_ret

    cmpb  $'|', (%r14)
    jne   .Lrx_fail
    leaq  1(%r14), %r12
    jmp   .Lrx_alt

.Lrx_fail:
    xorl  %eax, %eax
.Lrx_ret:
    popq  %r15
    popq  %r14
    popq  %r13
    popq  %r12
    popq  %rbx
    ret

# Match one '|' branch [rdi..rsi) against text rdx (unanchored unless '^')
asff_rx_match_branch:
    pushq %rbx
    pushq %r12
    pushq %r13
    movq  %rdi, %r12           # pat start
    movq  %rsi, %r13           # pat end
    movq  %rdx, %rbx           # text cursor

    cmpq  %r13, %r12
    jge   .Lrxb_ok
    cmpb  $'^', (%r12)
    jne   1f
    leaq  1(%r12), %rdi
    movq  %r13, %rsi
    movq  %rbx, %rdx
    call  asff_rx_here
    jmp   .Lrxb_ret
1:
    movq  %r12, %rdi
    movq  %r13, %rsi
    movq  %rbx, %rdx
    call  asff_rx_here
    testl %eax, %eax
    jnz   .Lrxb_ret
    cmpb  $0, (%rbx)
    je    .Lrxb_fail
    incq  %rbx
    jmp   1b

.Lrxb_ok:
    movl  $1, %eax
    jmp   .Lrxb_ret
.Lrxb_fail:
    xorl  %eax, %eax
.Lrxb_ret:
    popq  %r13
    popq  %r12
    popq  %rbx
    ret

# Advance one regex atom starting at %rdi (bound %rsi) -> rax = atom end ptr
asff_rx_atom_end:
    movzbl (%rdi), %eax
    cmpl  $'\\', %eax
    jne   1f
    leaq  2(%rdi), %rax
    cmpq  %rsi, %rax
    jle   9f
    movq  %rsi, %rax
    ret
1:
    cmpl  $'[', %eax
    jne   3f
    leaq  1(%rdi), %rax
2:
    cmpq  %rsi, %rax
    jge   9f
    cmpb  $']', (%rax)
    je    21f
    incq  %rax
    jmp   2b
21:
    incq  %rax
    ret
3:
    leaq  1(%rdi), %rax
9:
    ret

# Match single regex atom [rdi..rsi) against char dl -> eax = 1/0
asff_rx_match_atom:
    testb %dl, %dl
    jz    .Lrma_no
    movzbl (%rdi), %eax
    cmpl  $'.', %eax
    je    .Lrma_yes
    cmpl  $'\\', %eax
    jne   1f
    leaq  1(%rdi), %rax
    cmpq  %rsi, %rax
    jge   .Lrma_no
    movzbl (%rax), %eax
    cmpb  %dl, %al
    je    .Lrma_yes
    jmp   .Lrma_no
1:
    cmpl  $'[', %eax
    jne   2f
    movzbl %dl, %esi
    call  asff_match_char_class
    testq %rax, %rax
    jnz   .Lrma_yes
    jmp   .Lrma_no
2:
    cmpb  %dl, %al
    je    .Lrma_yes
.Lrma_no:
    xorl  %eax, %eax
    ret
.Lrma_yes:
    movl  $1, %eax
    ret

# Anchored regex match at current position: rdi=pat, rsi=pat_end, rdx=txt
asff_rx_here:
    pushq %rbp
    pushq %rbx
    pushq %r12
    pushq %r13
    pushq %r14
    pushq %r15
    subq  $8, %rsp
    movq  %rdi, %r12           # pat
    movq  %rsi, %r13           # pat_end
    movq  %rdx, %r14           # txt

.Lrxh_loop:
    cmpq  %r13, %r12
    jge   .Lrxh_yes

    # '$' at end of branch
    cmpb  $'$', (%r12)
    jne   1f
    leaq  1(%r12), %rax
    cmpq  %r13, %rax
    jne   1f
    cmpb  $0, (%r14)
    je    .Lrxh_yes
    jmp   .Lrxh_no
1:
    # Find end of current atom -> %r15
    movq  %r12, %rdi
    movq  %r13, %rsi
    call  asff_rx_atom_end
    movq  %rax, %r15

    # Check quantifier at %r15: '*', '+', '?'
    cmpq  %r13, %r15
    jge   .Lrxh_plain
    movzbl (%r15), %eax
    cmpl  $'*', %eax
    je    .Lrxh_star
    cmpl  $'+', %eax
    je    .Lrxh_plus
    cmpl  $'?', %eax
    je    .Lrxh_quest

.Lrxh_plain:
    movq  %r12, %rdi
    movq  %r15, %rsi
    movzbl (%r14), %edx
    call  asff_rx_match_atom
    testl %eax, %eax
    jz    .Lrxh_no
    movq  %r15, %r12
    incq  %r14
    jmp   .Lrxh_loop

.Lrxh_quest:
    # Try consuming 1 char first, else 0
    movq  %r12, %rdi
    movq  %r15, %rsi
    movzbl (%r14), %edx
    call  asff_rx_match_atom
    testl %eax, %eax
    jz    2f
    leaq  1(%r15), %rdi
    movq  %r13, %rsi
    leaq  1(%r14), %rdx
    call  asff_rx_here
    testl %eax, %eax
    jnz   .Lrxh_yes
2:
    leaq  1(%r15), %r12
    jmp   .Lrxh_loop

.Lrxh_plus:
    # Must match at least once, then fall into '*'
    movq  %r12, %rdi
    movq  %r15, %rsi
    movzbl (%r14), %edx
    call  asff_rx_match_atom
    testl %eax, %eax
    jz    .Lrxh_no
    incq  %r14

.Lrxh_star:
    # Greedy match: advance %rbx as far as atom matches, then backtrack to %r14
    movq  %r14, %rbx
3:
    movq  %r12, %rdi
    movq  %r15, %rsi
    movzbl (%rbx), %edx
    call  asff_rx_match_atom
    testl %eax, %eax
    jz    4f
    incq  %rbx
    jmp   3b
4:
    leaq  1(%r15), %rdi
    movq  %r13, %rsi
    movq  %rbx, %rdx
    call  asff_rx_here
    testl %eax, %eax
    jnz   .Lrxh_yes
    cmpq  %r14, %rbx
    jle   .Lrxh_no
    decq  %rbx
    jmp   4b

.Lrxh_yes:
    movl  $1, %eax
    jmp   .Lrxh_ret
.Lrxh_no:
    xorl  %eax, %eax
.Lrxh_ret:
    addq  $8, %rsp
    popq  %r15
    popq  %r14
    popq  %r13
    popq  %r12
    popq  %rbx
    popq  %rbp
    ret
