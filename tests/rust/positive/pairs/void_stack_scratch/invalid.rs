// expect-asff: M001
#[unsafe(no_mangle)]
pub extern "C" fn asff_void_stack_scratch(value: u64) -> *const u64 {
    std::hint::black_box(&raw const value)
}
