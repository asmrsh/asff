// expect: invalid register
pub unsafe fn invalid() {
    unsafe {
        std::arch::asm!("", out("invalid_register") _);
    }
}
