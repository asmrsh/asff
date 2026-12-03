// expect: argument never used
pub unsafe fn invalid(value: usize) {
    unsafe {
        std::arch::asm!("nop", in(reg) value);
    }
}
