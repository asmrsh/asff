#[unsafe(no_mangle)]
pub fn asff_raw_pointer_without_unsafe(value: &u8) -> u8 {
    let pointer = std::ptr::from_ref(value);
    // SAFETY: The pointer derives from a live shared reference.
    unsafe { *pointer }
}
