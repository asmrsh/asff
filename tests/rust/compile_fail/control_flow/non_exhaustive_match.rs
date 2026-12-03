// expect: E0004
fn variant(value: Option<u8>) -> u8 {
    match value {
        Some(value) => value,
    }
}
