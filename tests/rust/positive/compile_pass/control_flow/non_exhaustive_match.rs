#[unsafe(no_mangle)]
pub fn asff_non_exhaustive_match(value: Option<u8>) -> u8 {
    match value {
        Some(number) => number,
        None => 0,
    }
}
