#[unsafe(no_mangle)]
pub fn asff_invalid_inline_asm_operand(value: usize) -> usize {
    let output: usize;
    // SAFETY: MOV transfers between declared registers and has no other effects.
    unsafe {
        std::arch::asm!("mov {output}, {value}", value = in(reg) value, output = lateout(reg) output, options(nomem, nostack, preserves_flags));
    }
    output
}
