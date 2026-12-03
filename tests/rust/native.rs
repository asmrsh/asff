//! Ordinary Rust examples compiled to assembly without embedded instructions.

// case: native_escape_local_pointer M001
#[cfg(native_escape_local_pointer)]
#[unsafe(no_mangle)]
pub extern "C" fn asff_native_escape_local_pointer() -> *const u64 {
    let local = 7;
    &raw const local
}

// case: native_checked_index clean
#[cfg(native_checked_index)]
#[unsafe(no_mangle)]
pub fn asff_native_checked_index(values: &[u64], index: usize) -> u64 {
    values[index]
}

// case: native_wrapping_arithmetic clean
#[cfg(native_wrapping_arithmetic)]
#[unsafe(no_mangle)]
pub extern "C" fn asff_native_wrapping_arithmetic(a: u64, b: u64) -> u64 {
    a.wrapping_add(b)
}

// case: native_non_escaping_local clean
#[cfg(native_non_escaping_local)]
#[unsafe(no_mangle)]
pub extern "C" fn asff_native_non_escaping_local(value: u64) -> u64 {
    *std::hint::black_box(&value)
}

// case: native_store_stack_pointer M010
#[cfg(native_store_stack_pointer)]
static mut ESCAPED_POINTER: *const u64 = std::ptr::null();

#[cfg(native_store_stack_pointer)]
#[unsafe(no_mangle)]
pub extern "C" fn asff_native_store_stack_pointer() -> u64 {
    let local = 0;
    // The write itself is valid. The stored pointer dangles after return.
    unsafe { std::ptr::write_volatile(&raw mut ESCAPED_POINTER, &raw const local) };
    1
}
