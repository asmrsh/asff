#[unsafe(no_mangle)]
pub fn asff_read_during_exclusive_borrow(value: &mut i32) {
    let previous = *value;
    let borrowed = &mut *value;
    *borrowed = previous.saturating_add(1);
}
