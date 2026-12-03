#[unsafe(no_mangle)]
pub fn asff_use_after_move(value: String) -> usize {
    let length = value.len();
    drop(value);
    length
}
