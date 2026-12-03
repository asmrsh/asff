#[unsafe(no_mangle)]
pub fn asff_or_pattern_missing_binding(value: Option<u8>) -> bool {
    match value {
        Some(0) | None => false,
        Some(_) => true,
    }
}
