// expect: E0408
fn match_it(value: Option<u8>) {
    match value {
        Some(number) | None => {}
    }
}
