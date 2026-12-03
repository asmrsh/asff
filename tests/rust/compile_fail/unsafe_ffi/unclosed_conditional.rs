// expect: unmatched .ifs or .elses
// asff: S012
use std::arch::global_asm;

global_asm!(
    r#"
.ifndef MY_GUARD
.text
.globl asff_unclosed_conditional
asff_unclosed_conditional:
    ret
"#,
    options(att_syntax)
);
