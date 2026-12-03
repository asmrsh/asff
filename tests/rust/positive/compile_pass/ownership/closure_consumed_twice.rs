#[unsafe(no_mangle)]
pub fn asff_closure_consumed_twice(value: String) -> (usize, usize) {
    let length = move || value.len();
    (length(), length())
}
