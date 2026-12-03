//! Ordinary Rust counterparts of the native assembly regressions.

// pair: native_escape_local_pointer
#[cfg(native_escape_local_pointer)]
#[unsafe(no_mangle)]
pub extern "C" fn asff_native_escape_local_pointer() -> u64 {
    let local = 7;
    *std::hint::black_box(&local)
}

// pair: native_store_stack_pointer
#[cfg(native_store_stack_pointer)]
static STORED_VALUE: std::sync::atomic::AtomicU64 = std::sync::atomic::AtomicU64::new(0);

#[cfg(native_store_stack_pointer)]
#[unsafe(no_mangle)]
pub extern "C" fn asff_native_store_stack_pointer(value: u64) -> u64 {
    let local = value;
    STORED_VALUE.store(
        *std::hint::black_box(&local),
        std::sync::atomic::Ordering::Relaxed,
    );
    STORED_VALUE.load(std::sync::atomic::Ordering::Relaxed)
}
