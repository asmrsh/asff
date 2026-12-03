// expect: E0005
fn variant(value: Option<u8>) -> u8 {
    let Some(value) = value;
    value
}
