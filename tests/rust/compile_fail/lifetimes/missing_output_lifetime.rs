// expect: E0106
fn choose(a: &str, b: &str) -> &str {
    if a.is_empty() { b } else { a }
}
