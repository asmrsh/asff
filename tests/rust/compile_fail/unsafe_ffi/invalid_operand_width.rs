// expect: invalid operand for instruction
// asff: A001
use std::arch::global_asm;

global_asm!(
    r#"
.text
.globl asff_invalid_operand_width
asff_invalid_operand_width:
    movq  %eax, %rcx
    ret
"#,
    options(att_syntax)
);
