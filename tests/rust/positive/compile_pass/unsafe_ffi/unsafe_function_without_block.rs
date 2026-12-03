unsafe fn requires_unsafe() -> u8 {
    7
}
#[unsafe(no_mangle)]
pub fn asff_unsafe_function_without_block() -> u8 {
    // SAFETY: The function has no caller requirements.
    unsafe { requires_unsafe() }
}
