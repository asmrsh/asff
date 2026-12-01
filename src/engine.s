# src/engine.s — Pure x86_64 assembly linter & formatter engine for asff
# Rules: W001, W002, W003, W004, N001, I001

.include "asmr-std/syscall.inc"
.include "asmr-std/mem.inc"
.include "asmr-std/io.inc"
.include "asmr-std/proc.inc"
.include "clasm/args.inc"
.include "clasm/ansi.inc"
.include "asm-toml/toml.inc"

.section .rodata
fn_toml:         .asciz "asmr.toml"
sec_pkg:         .asciz "package"
key_pfx:         .asciz "symbol_prefix"
key_kind:        .asciz "kind"
val_bin:         .asciz "bin"
dir_src:         .asciz "src"
dir_inc:         .asciz "include"
str_slash:       .asciz "/"
str_colon:       .asciz ":"
str_nl:          .asciz "\n"
str_flag_chk:    .asciz "--check"
str_flag_noasm:  .asciz "--no-asm"
path_as:         .asciz "/usr/bin/as"
arg_fatal:       .asciz "--fatal-warnings"
arg_dash_I:      .asciz "-I"
arg_inc_dir:     .asciz ".asmr/include"
arg_dash_o:      .asciz "-o"
arg_devnull:     .asciz "/dev/null"
msg_a001:        .asciz ":1: \033[31mA001\033[0m assembler verification failed (`as --fatal-warnings`)\n"

str_globl:       .asciz ".globl"
str_global:      .asciz ".global"
str_ifndef:      .asciz ".ifndef"
str_start:       .asciz "_start"

msg_w001:        .asciz ": \033[33mW001\033[0m trailing whitespace\n"
msg_w002:        .asciz ": \033[33mW002\033[0m tab character in indentation (use 4 spaces)\n"
msg_w003:        .asciz ": \033[33mW003\033[0m Windows CRLF line ending\n"
msg_w004:        .asciz ": \033[33mW004\033[0m missing final newline at EOF\n"
msg_n001_a:      .asciz ": \033[31mN001\033[0m global symbol `"
msg_n001_b:      .asciz "` does not match symbol_prefix `"
msg_n001_c:      .asciz "`\n"
msg_i001:        .asciz ":1: \033[33mI001\033[0m .inc header missing .ifndef include guard\n"

msg_all_ok:      .asciz "All checks passed! ("
msg_files_end:   .asciz " file(s) checked)"
msg_found_a:     .asciz "Found "
msg_found_b:     .asciz " error(s) in "
msg_found_c:     .asciz " file(s)"

msg_fmt_clean:   .asciz "All files already formatted ("
msg_fmt_done:    .asciz "Formatted "
msg_fmt_need:    .asciz "Would reformat: "
msg_fmt_of:      .asciz " file(s) reformatted"

.section .bss
eng_toml_buf:    .space 65536
eng_file_buf:    .space 262144
eng_out_buf:     .space 262144
eng_prefix:      .space 64
eng_is_bin:      .space 8
eng_mode:        .space 8     # 0=check, 1=format, 2=format --check
eng_no_asm:      .space 8
eng_files:       .space 8
.globl asff_eng_errors
asff_eng_errors:
eng_errors:      .space 8
eng_reformatted: .space 8
eng_num_buf:     .space 32
eng_sym_buf:     .space 128
eng_msg_buf:     .space 512
eng_as_argv:     .space 80
eng_dent_buf:    .space 8192
eng_path_stack:  .space 8192  # up to 8 nested dirs * 1024

.text

# Load symbol_prefix & kind from asmr.toml if present
asff_load_config:
    movb  $0, eng_prefix(%rip)
    movq  $0, eng_is_bin(%rip)

    leaq  fn_toml(%rip), %rdi
    leaq  eng_toml_buf(%rip), %rsi
    movq  $65536, %rdx
    call  asmr_std_read_file
    cmpq  $0, %rax
    jl    1f

    leaq  eng_toml_buf(%rip), %rdi
    leaq  sec_pkg(%rip), %rsi
    leaq  key_pfx(%rip), %rdx
    leaq  eng_prefix(%rip), %rcx
    movq  $64, %r8
    call  asm_toml_get

    leaq  eng_toml_buf(%rip), %rdi
    leaq  sec_pkg(%rip), %rsi
    leaq  key_kind(%rip), %rdx
    leaq  eng_sym_buf(%rip), %rcx
    movq  $32, %r8
    call  asm_toml_get
    testl %eax, %eax
    jz    1f
    leaq  eng_sym_buf(%rip), %rdi
    leaq  val_bin(%rip), %rsi
    call  asmr_std_streq
    movq  %rax, eng_is_bin(%rip)
1:
    ret

# Check if filename (rdi) ends with .s, .inc, or .asm -> rax = 1/0 (2 if .inc)
asff_is_asm_file:
    pushq %rdi
    call  asmr_std_strlen
    popq  %rdi
    cmpq  $2, %rax
    jl    .Lno
    # .s
    cmpb  $'.', -2(%rdi,%rax,1)
    jne   1f
    cmpb  $'s', -1(%rdi,%rax,1)
    jne   1f
    movl  $1, %eax
    ret
1:
    cmpq  $4, %rax
    jl    .Lno
    # .inc
    cmpb  $'.', -4(%rdi,%rax,1)
    jne   2f
    cmpb  $'i', -3(%rdi,%rax,1)
    jne   2f
    cmpb  $'n', -2(%rdi,%rax,1)
    jne   2f
    cmpb  $'c', -1(%rdi,%rax,1)
    jne   2f
    movl  $2, %eax
    ret
2:
    # .asm
    cmpb  $'.', -4(%rdi,%rax,1)
    jne   .Lno
    cmpb  $'a', -3(%rdi,%rax,1)
    jne   .Lno
    cmpb  $'s', -2(%rdi,%rax,1)
    jne   .Lno
    cmpb  $'m', -1(%rdi,%rax,1)
    jne   .Lno
    movl  $1, %eax
    ret
.Lno:
    xorl  %eax, %eax
    ret

# Print "<path>:<line>" helper (rdi=path, rsi=line)
.globl asff_print_loc
asff_print_loc:
    pushq %rsi
    call  asmr_std_print
    leaq  str_colon(%rip), %rdi
    call  asmr_std_print
    popq  %rdi
    leaq  eng_num_buf(%rip), %rsi
    call  asmr_std_u64_to_dec
    leaq  eng_num_buf(%rip), %rdi
    jmp   asmr_std_print

# Lint one file: rdi = path, rsi = file_type (1=.s/.asm, 2=.inc)
asff_check_file:
    pushq %rbp
    pushq %rbx
    pushq %r12
    pushq %r13
    pushq %r14
    pushq %r15
    subq  $24, %rsp
    movq  %rdi, %r12          # path
    movq  %rsi, 0(%rsp)       # file_type
    movq  $0, 8(%rsp)         # saw_ifndef

    leaq  eng_file_buf(%rip), %rsi
    movq  $262144, %rdx
    call  asmr_std_read_file
    cmpq  $0, %rax
    jl    .Lchk_done
    incq  eng_files(%rip)
    movq  %rax, %r13          # file len
    testq %r13, %r13
    jz    .Lchk_done

    # W004: check final newline
    leaq  eng_file_buf(%rip), %rbx
    cmpb  $'\n', -1(%rbx,%r13,1)
    je    1f
    incq  eng_errors(%rip)
    movq  %r12, %rdi
    movq  $1, %rsi
    call  asff_print_loc
    leaq  msg_w004(%rip), %rdi
    call  asmr_std_print
1:
    # Line-by-line scan
    leaq  eng_file_buf(%rip), %r14   # line start
    leaq  (%r14,%r13,1), %r15        # file end
    movq  $1, %rbp                   # line number

.Lline_loop:
    cmpq  %r15, %r14
    jge   .Lchk_eof

    # Find end of line (%rbx)
    movq  %r14, %rbx
2:
    cmpq  %r15, %rbx
    jge   3f
    cmpb  $'\n', (%rbx)
    je    3f
    incq  %rbx
    jmp   2b
3:
    # Line is [r14 .. rbx). Check W003 (CRLF)
    movq  %rbx, %rcx
    cmpq  %r14, %rcx
    jle   4f
    cmpb  $'\r', -1(%rcx)
    jne   4f
    decq  %rcx
    incq  eng_errors(%rip)
    pushq %rcx
    movq  %r12, %rdi
    movq  %rbp, %rsi
    call  asff_print_loc
    leaq  msg_w003(%rip), %rdi
    call  asmr_std_print
    popq  %rcx
4:
    # W001: trailing space or tab before newline
    cmpq  %r14, %rcx
    jle   5f
    movzbl -1(%rcx), %eax
    cmpl  $' ', %eax
    je    41f
    cmpl  $'\t', %eax
    jne   5f
41:
    incq  eng_errors(%rip)
    pushq %rcx
    movq  %r12, %rdi
    movq  %rbp, %rsi
    call  asff_print_loc
    leaq  msg_w001(%rip), %rdi
    call  asmr_std_print
    popq  %rcx
5:
    # W002: leading tab
    movq  %r14, %rdi
51:
    cmpq  %rcx, %rdi
    jge   6f
    movzbl (%rdi), %eax
    cmpl  $' ', %eax
    je    52f
    cmpl  $'\t', %eax
    jne   6f
    incq  eng_errors(%rip)
    pushq %rcx
    movq  %r12, %rdi
    movq  %rbp, %rsi
    call  asff_print_loc
    leaq  msg_w002(%rip), %rdi
    call  asmr_std_print
    popq  %rcx
    jmp   6f
52:
    incq  %rdi
    jmp   51b
6:
    # Skip leading whitespace -> %rdi = first non-ws token
    movq  %r14, %rdi
61:
    cmpq  %rcx, %rdi
    jge   .Lnext_line
    movzbl (%rdi), %eax
    cmpl  $' ', %eax
    je    62f
    cmpl  $'\t', %eax
    jne   63f
62:
    incq  %rdi
    jmp   61b
63:
    # Check .ifndef (for I001)
    pushq %rdi
    pushq %rcx
    leaq  str_ifndef(%rip), %rsi
    call  asmr_std_starts_with
    popq  %rcx
    popq  %rdi
    testl %eax, %eax
    jz    7f
    movq  $1, 8(%rsp)
    jmp   .Lnext_line
7:
    # Check N001: .globl <sym> when eng_prefix[0] != 0
    cmpb  $0, eng_prefix(%rip)
    je    .Lnext_line

    pushq %rdi
    pushq %rcx
    leaq  str_globl(%rip), %rsi
    call  asmr_std_starts_with
    popq  %rcx
    popq  %rdi
    testl %eax, %eax
    jz    .Lnext_line
    addq  $6, %rdi
    # Must be followed by space/tab
    cmpq  %rcx, %rdi
    jge   .Lnext_line
    movzbl (%rdi), %eax
    cmpl  $' ', %eax
    je    71f
    cmpl  $'\t', %eax
    jne   .Lnext_line
71:
    cmpq  %rcx, %rdi
    jge   .Lnext_line
    movzbl (%rdi), %eax
    cmpl  $' ', %eax
    je    711f
    cmpl  $'\t', %eax
    jne   72f
711:
    incq  %rdi
    jmp   71b
72:
    # Copy symbol into eng_sym_buf
    xorq  %rdx, %rdx
    leaq  eng_sym_buf(%rip), %rsi
721:
    cmpq  %rcx, %rdi
    jge   722f
    movzbl (%rdi), %eax
    cmpl  $' ', %eax
    je    722f
    cmpl  $'\t', %eax
    je    722f
    cmpl  $'#', %eax
    je    722f
    cmpl  $126, %edx
    jge   722f
    movb  %al, (%rsi,%rdx,1)
    incq  %rdx
    incq  %rdi
    jmp   721b
722:
    movb  $0, (%rsi,%rdx,1)
    testq %rdx, %rdx
    jz    .Lnext_line

    # Allow _start when kind == "bin"
    cmpq  $0, eng_is_bin(%rip)
    je    73f
    leaq  eng_sym_buf(%rip), %rdi
    leaq  str_start(%rip), %rsi
    call  asmr_std_streq
    testl %eax, %eax
    jnz   .Lnext_line
73:
    leaq  eng_sym_buf(%rip), %rdi
    leaq  eng_prefix(%rip), %rsi
    call  asmr_std_starts_with
    testl %eax, %eax
    jnz   .Lnext_line

    # Report N001
    incq  eng_errors(%rip)
    movq  %r12, %rdi
    movq  %rbp, %rsi
    call  asff_print_loc
    leaq  msg_n001_a(%rip), %rdi
    call  asmr_std_print
    leaq  eng_sym_buf(%rip), %rdi
    call  asmr_std_print
    leaq  msg_n001_b(%rip), %rdi
    call  asmr_std_print
    leaq  eng_prefix(%rip), %rdi
    call  asmr_std_print
    leaq  msg_n001_c(%rip), %rdi
    call  asmr_std_print

.Lnext_line:
    movq  %rbx, %r14
    cmpq  %r15, %r14
    jge   .Lchk_eof
    incq  %r14             # skip '\n'
    incq  %rbp
    jmp   .Lline_loop

.Lchk_eof:
    # I001: .inc header missing .ifndef guard
    cmpq  $2, 0(%rsp)
    jne   .Lchk_safety
    cmpq  $0, 8(%rsp)
    jne   .Lchk_safety
    incq  eng_errors(%rip)
    movq  %r12, %rdi
    call  asmr_std_print
    leaq  msg_i001(%rip), %rdi
    call  asmr_std_print

.Lchk_safety:
    # Layer 2: Rust-grade static safety verifier (S001-S012)
    movq  %r12, %rdi
    leaq  eng_file_buf(%rip), %rsi
    movq  %r13, %rdx
    movq  0(%rsp), %rcx
    call  asff_safety_check_file

    # Layer 3: GNU `as --fatal-warnings` dry-run verification on .s files (A001)
    cmpq  $1, 0(%rsp)
    jne   .Lchk_done
    cmpq  $0, eng_no_asm(%rip)
    jne   .Lchk_done
    # Only run `as` on `.s` files (not `.asm` which may be NASM syntax)
    movq  %r12, %rdi
    call  asmr_std_strlen
    cmpq  $2, %rax
    jl    .Lchk_done
    cmpb  $'.', -2(%r12,%rax,1)
    jne   .Lchk_done
    cmpb  $'s', -1(%r12,%rax,1)
    jne   .Lchk_done

    leaq  eng_as_argv(%rip), %rax
    leaq  path_as(%rip), %rcx
    movq  %rcx, 0(%rax)
    leaq  arg_fatal(%rip), %rcx
    movq  %rcx, 8(%rax)
    leaq  arg_dash_I(%rip), %rcx
    movq  %rcx, 16(%rax)
    leaq  arg_inc_dir(%rip), %rcx
    movq  %rcx, 24(%rax)
    leaq  arg_dash_o(%rip), %rcx
    movq  %rcx, 32(%rax)
    leaq  arg_devnull(%rip), %rcx
    movq  %rcx, 40(%rax)
    movq  %r12, 48(%rax)
    movq  $0, 56(%rax)

    leaq  path_as(%rip), %rdi
    leaq  eng_as_argv(%rip), %rsi
    movq  asff_g_envp(%rip), %rdx
    call  asmr_std_spawn_wait
    testq %rax, %rax
    jz    .Lchk_done
    incq  eng_errors(%rip)
    movq  %r12, %rdi
    call  asmr_std_print
    leaq  msg_a001(%rip), %rdi
    call  asmr_std_print

.Lchk_done:
    addq  $24, %rsp
    popq  %r15
    popq  %r14
    popq  %r13
    popq  %r12
    popq  %rbx
    popq  %rbp
    ret

# Format one file: rdi = path
asff_format_file:
    pushq %rbx
    pushq %r12
    pushq %r13
    pushq %r14
    pushq %r15
    movq  %rdi, %r12

    leaq  eng_file_buf(%rip), %rsi
    movq  $262144, %rdx
    call  asmr_std_read_file
    cmpq  $0, %rax
    jl    .Lfmt_done
    incq  eng_files(%rip)
    movq  %rax, %r13           # orig_len

    leaq  eng_file_buf(%rip), %r14
    leaq  (%r14,%r13,1), %r15
    leaq  eng_out_buf(%rip), %rbx   # out cursor

.Lfmt_line:
    cmpq  %r15, %r14
    jge   .Lfmt_eof

    # Find end of line (%rcx)
    movq  %r14, %rcx
1:
    cmpq  %r15, %rcx
    jge   2f
    cmpb  $'\n', (%rcx)
    je    2f
    incq  %rcx
    jmp   1b
2:
    # Strip trailing \r, space, tab from [r14..rcx) -> %rdx = trimmed end
    movq  %rcx, %rdx
3:
    cmpq  %r14, %rdx
    jle   4f
    movzbl -1(%rdx), %eax
    cmpl  $'\r', %eax
    je    31f
    cmpl  $' ', %eax
    je    31f
    cmpl  $'\t', %eax
    jne   4f
31:
    decq  %rdx
    jmp   3b
4:
    # Expand leading tabs to 4 spaces, copy rest of line
    movq  %r14, %rdi
41:
    cmpq  %rdx, %rdi
    jge   43f
    movzbl (%rdi), %eax
    cmpl  $'\t', %eax
    jne   42f
    movb  $' ', 0(%rbx)
    movb  $' ', 1(%rbx)
    movb  $' ', 2(%rbx)
    movb  $' ', 3(%rbx)
    addq  $4, %rbx
    incq  %rdi
    jmp   41b
42:
    movb  %al, (%rbx)
    incq  %rbx
    incq  %rdi
    jmp   421f
421:
    cmpq  %rdx, %rdi
    jge   43f
    movb  (%rdi), %al
    movb  %al, (%rbx)
    incq  %rbx
    incq  %rdi
    jmp   421b
43:
    movb  $'\n', (%rbx)
    incq  %rbx

    movq  %rcx, %r14
    cmpq  %r15, %r14
    jge   .Lfmt_eof
    incq  %r14
    jmp   .Lfmt_line

.Lfmt_eof:
    leaq  eng_out_buf(%rip), %rax
    subq  %rax, %rbx           # new_len in %rbx

    # Compare orig vs formatted
    cmpq  %r13, %rbx
    jne   .Lfmt_changed
    xorq  %rcx, %rcx
    leaq  eng_file_buf(%rip), %rdi
    leaq  eng_out_buf(%rip), %rsi
5:
    cmpq  %r13, %rcx
    jge   .Lfmt_done
    movb  (%rdi,%rcx,1), %al
    cmpb  %al, (%rsi,%rcx,1)
    jne   .Lfmt_changed
    incq  %rcx
    jmp   5b

.Lfmt_changed:
    incq  eng_reformatted(%rip)
    cmpq  $2, eng_mode(%rip)   # format --check
    je    6f
    movq  %r12, %rdi
    leaq  eng_out_buf(%rip), %rsi
    movq  %rbx, %rdx
    call  asmr_std_write_file
    jmp   .Lfmt_done
6:
    leaq  msg_fmt_need(%rip), %rdi
    call  asmr_std_print
    movq  %r12, %rdi
    call  asmr_std_print
    leaq  str_nl(%rip), %rdi
    call  asmr_std_print

.Lfmt_done:
    popq  %r15
    popq  %r14
    popq  %r13
    popq  %r12
    popq  %rbx
    ret

# Process a path (file or directory): rdi = path, rsi = depth
asff_walk_path:
    pushq %rbx
    pushq %r12
    pushq %r13
    pushq %r14
    pushq %r15
    subq  $1032, %rsp         # [rsp..1023] = child path buffer
    movq  %rdi, %r12
    movq  %rsi, %r13

    # Try opening as directory first
    movq  $ASMR_STD_SYS_OPEN, %rax
    movq  %r12, %rdi
    movq  $(ASMR_STD_O_RDONLY | ASMR_STD_O_DIRECTORY), %rsi
    xorq  %rdx, %rdx
    syscall
    cmpq  $0, %rax
    jl    .Lwalk_file

    movq  %rax, %r14          # dir fd
    cmpq  $6, %r13
    jge   .Lwalk_close

    # Allocate local 4KB dents buffer on stack? Use mmap for recursion safety
    movq  $8192, %rdi
    call  asmr_std_alloc
    testq %rax, %rax
    jz    .Lwalk_close
    movq  %rax, %r15

.Lwdents:
    movq  $ASMR_STD_SYS_GETDENTS64, %rax
    movq  %r14, %rdi
    movq  %r15, %rsi
    movq  $8192, %rdx
    syscall
    cmpq  $0, %rax
    jle   .Lwalk_munmap
    movq  %rax, 1024(%rsp)
    xorq  %rbx, %rbx
.Lwentry:
    cmpq  1024(%rsp), %rbx
    jge   .Lwdents
    leaq  (%r15,%rbx,1), %rax
    movzwl 16(%rax), %ecx
    addq  %rcx, %rbx
    leaq  19(%rax), %rdi
    cmpb  $'.', (%rdi)        # skip hidden / . / ..
    je    .Lwentry
    pushq %rdi

    # child = path + "/" + d_name
    movq  %rsp, %rdi
    addq  $8, %rdi
    movq  %r12, %rsi
    call  asmr_std_strcpy
    movq  %rax, %rdi
    leaq  str_slash(%rip), %rsi
    call  asmr_std_strcpy
    movq  %rax, %rdi
    popq  %rsi
    call  asmr_std_strcpy

    movq  %rsp, %rdi
    leaq  1(%r13), %rsi
    call  asff_walk_path
    jmp   .Lwentry

.Lwalk_munmap:
    movq  $ASMR_STD_SYS_MUNMAP, %rax
    movq  %r15, %rdi
    movq  $8192, %rsi
    syscall
.Lwalk_close:
    movq  $ASMR_STD_SYS_CLOSE, %rax
    movq  %r14, %rdi
    syscall
    jmp   .Lwalk_done

.Lwalk_file:
    movq  %r12, %rdi
    call  asff_is_asm_file
    testl %eax, %eax
    jz    .Lwalk_done
    cmpq  $0, eng_mode(%rip)
    jne   1f
    movq  %r12, %rdi
    movq  %rax, %rsi
    call  asff_check_file
    jmp   .Lwalk_done
1:
    movq  %r12, %rdi
    call  asff_format_file

.Lwalk_done:
    addq  $1032, %rsp
    popq  %r15
    popq  %r14
    popq  %r13
    popq  %r12
    popq  %rbx
    ret

# Find first positional arg after argv[1] (skipping --flags) -> rax = ptr or 0
asff_find_target:
    movq  asff_g_argc(%rip), %rcx
    movq  asff_g_argv(%rip), %rdx
    movq  $2, %r8
1:
    cmpq  %rcx, %r8
    jge   2f
    movq  (%rdx,%r8,8), %rdi
    pushq %rcx
    pushq %rdx
    pushq %r8
    call  clasm_is_flag
    popq  %r8
    popq  %rdx
    popq  %rcx
    testl %eax, %eax
    jz    3f
    incq  %r8
    jmp   1b
2:
    xorq  %rax, %rax
    ret
3:
    movq  (%rdx,%r8,8), %rax
    ret

# ============================================================================
# asff check [path]
# ============================================================================
.globl asff_run_check
asff_run_check:
    movq  $0, eng_mode(%rip)
    movq  $0, eng_no_asm(%rip)
    movq  $0, eng_files(%rip)
    movq  $0, eng_errors(%rip)
    movq  asff_g_argc(%rip), %rdi
    movq  asff_g_argv(%rip), %rsi
    leaq  str_flag_noasm(%rip), %rdx
    call  clasm_has_flag
    movq  %rax, eng_no_asm(%rip)
    call  asff_load_config

    call  asff_find_target
    testq %rax, %rax
    jz    1f
    movq  %rax, %rdi
    xorq  %rsi, %rsi
    call  asff_walk_path
    jmp   2f
1:
    leaq  dir_src(%rip), %rdi
    xorq  %rsi, %rsi
    call  asff_walk_path
    leaq  dir_inc(%rip), %rdi
    xorq  %rsi, %rsi
    call  asff_walk_path
2:
    cmpq  $0, eng_errors(%rip)
    jne   3f
    leaq  eng_msg_buf(%rip), %rdi
    leaq  msg_all_ok(%rip), %rsi
    call  asmr_std_strcpy
    pushq %rax
    movq  eng_files(%rip), %rdi
    leaq  eng_num_buf(%rip), %rsi
    call  asmr_std_u64_to_dec
    popq  %rdi
    leaq  eng_num_buf(%rip), %rsi
    call  asmr_std_strcpy
    movq  %rax, %rdi
    leaq  msg_files_end(%rip), %rsi
    call  asmr_std_strcpy
    leaq  eng_msg_buf(%rip), %rdi
    call  clasm_print_ok
    xorq  %rax, %rax
    ret
3:
    leaq  eng_msg_buf(%rip), %rdi
    leaq  msg_found_a(%rip), %rsi
    call  asmr_std_strcpy
    pushq %rax
    movq  eng_errors(%rip), %rdi
    leaq  eng_num_buf(%rip), %rsi
    call  asmr_std_u64_to_dec
    popq  %rdi
    leaq  eng_num_buf(%rip), %rsi
    call  asmr_std_strcpy
    movq  %rax, %rdi
    leaq  msg_found_b(%rip), %rsi
    call  asmr_std_strcpy
    pushq %rax
    movq  eng_files(%rip), %rdi
    leaq  eng_num_buf(%rip), %rsi
    call  asmr_std_u64_to_dec
    popq  %rdi
    leaq  eng_num_buf(%rip), %rsi
    call  asmr_std_strcpy
    movq  %rax, %rdi
    leaq  msg_found_c(%rip), %rsi
    call  asmr_std_strcpy
    leaq  eng_msg_buf(%rip), %rdi
    call  clasm_print_err
    movq  $1, %rax
    ret

# ============================================================================
# asff format [--check] [path]
# ============================================================================
.globl asff_run_format
asff_run_format:
    movq  $1, eng_mode(%rip)
    movq  asff_g_argc(%rip), %rdi
    movq  asff_g_argv(%rip), %rsi
    leaq  str_flag_chk(%rip), %rdx
    call  clasm_has_flag
    testl %eax, %eax
    jz    0f
    movq  $2, eng_mode(%rip)
0:
    movq  $0, eng_files(%rip)
    movq  $0, eng_reformatted(%rip)

    call  asff_find_target
    testq %rax, %rax
    jz    1f
    movq  %rax, %rdi
    xorq  %rsi, %rsi
    call  asff_walk_path
    jmp   2f
1:
    leaq  dir_src(%rip), %rdi
    xorq  %rsi, %rsi
    call  asff_walk_path
    leaq  dir_inc(%rip), %rdi
    xorq  %rsi, %rsi
    call  asff_walk_path
2:
    cmpq  $0, eng_reformatted(%rip)
    jne   3f
    leaq  eng_msg_buf(%rip), %rdi
    leaq  msg_fmt_clean(%rip), %rsi
    call  asmr_std_strcpy
    pushq %rax
    movq  eng_files(%rip), %rdi
    leaq  eng_num_buf(%rip), %rsi
    call  asmr_std_u64_to_dec
    popq  %rdi
    leaq  eng_num_buf(%rip), %rsi
    call  asmr_std_strcpy
    movq  %rax, %rdi
    leaq  msg_files_end(%rip), %rsi
    call  asmr_std_strcpy
    leaq  eng_msg_buf(%rip), %rdi
    call  clasm_print_ok
    xorq  %rax, %rax
    ret
3:
    cmpq  $2, eng_mode(%rip)
    je    4f
    leaq  eng_msg_buf(%rip), %rdi
    leaq  msg_fmt_done(%rip), %rsi
    call  asmr_std_strcpy
    pushq %rax
    movq  eng_reformatted(%rip), %rdi
    leaq  eng_num_buf(%rip), %rsi
    call  asmr_std_u64_to_dec
    popq  %rdi
    leaq  eng_num_buf(%rip), %rsi
    call  asmr_std_strcpy
    movq  %rax, %rdi
    leaq  msg_fmt_of(%rip), %rsi
    call  asmr_std_strcpy
    leaq  eng_msg_buf(%rip), %rdi
    call  clasm_print_ok
    xorq  %rax, %rax
    ret
4:
    movq  $1, %rax
    ret
