#[unsafe(no_mangle)]
pub fn asff_bad_inline_asm_register(value: usize) -> usize {
    let output: usize;
    // SAFETY: The register operands are declared and MOV has no other effects.
    unsafe {
        std::arch::asm!("mov rax, {value}", value = in(reg) value, out("rax") output, options(nomem, nostack, preserves_flags));
    }
    output
}
