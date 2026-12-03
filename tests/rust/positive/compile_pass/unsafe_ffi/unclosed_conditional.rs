std::arch::global_asm!(".ifndef ASFF_FIXTURE_MARKER\n.set ASFF_FIXTURE_MARKER, 1\n.endif");
#[unsafe(no_mangle)]
pub fn asff_unclosed_conditional() -> u8 {
    1
}
