#[unsafe(no_mangle)]
pub fn asff_borrow_escapes_closure(text: &str) -> Vec<String> {
    let mut values = Vec::new();
    let mut push = |value: &str| values.push(value.to_owned());
    push(text);
    values
}
