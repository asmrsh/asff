#[unsafe(no_mangle)]
pub fn asff_unknown_method(value: u32) -> u32 {
    value.saturating_add(1)
}
