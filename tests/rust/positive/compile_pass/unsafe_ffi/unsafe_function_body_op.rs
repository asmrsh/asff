#![deny(unsafe_op_in_unsafe_fn)]
/// # Safety
/// `pointer` must point to a live, initialized byte.
#[unsafe(no_mangle)]
pub unsafe fn asff_unsafe_function_body_op(pointer: *const u8) -> u8 {
    // SAFETY: The caller guarantees a live, initialized byte.
    unsafe { *pointer }
}
