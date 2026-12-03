// expect: E0373
fn callback() -> impl Fn() -> usize {
    let text = String::new();
    || text.len()
}
