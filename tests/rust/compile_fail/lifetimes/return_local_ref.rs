// expect: E0515
fn reference() -> &'static str {
    let text = String::new();
    &text
}
