// expect: E0700
fn capture<'a>(value: &'a u8) -> impl Copy + use<> {
    value
}
