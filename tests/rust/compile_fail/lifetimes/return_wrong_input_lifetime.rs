// expect: lifetime may not live long enough
fn choose<'a, 'b>(_: &'a str, b: &'b str) -> &'a str {
    b
}
