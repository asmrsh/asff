#[unsafe(no_mangle)]
pub fn asff_invalid_operand_width(value: u32) -> u32 {
    let output: u32;
    // SAFETY: Both operands use the same register width.
    unsafe {
        std::arch::asm!("mov {output:e}, {value:e}", value = in(reg) value, output = lateout(reg) output, options(nomem, nostack, preserves_flags));
    }
    output
}
