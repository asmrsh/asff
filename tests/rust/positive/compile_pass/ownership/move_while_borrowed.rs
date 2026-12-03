#[unsafe(no_mangle)]
pub fn asff_move_while_borrowed(value: String) -> usize {
    let borrowed = &value;
    let length = borrowed.len();
    drop(value);
    length
}
