#[unsafe(no_mangle)]
pub fn asff_short_lived_borrow(value: i32) -> i32 {
    let reference = &value;
    *std::hint::black_box(reference)
}
