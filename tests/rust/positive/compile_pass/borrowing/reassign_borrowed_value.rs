#[unsafe(no_mangle)]
pub fn asff_reassign_borrowed_value(mut value: String) -> (usize, String) {
    let borrowed = &value;
    let length = borrowed.len();
    value.clear();
    value.push_str("new");
    (length, value)
}
