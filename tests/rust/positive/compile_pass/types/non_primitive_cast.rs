#[unsafe(no_mangle)]
pub fn asff_non_primitive_cast(value: u8) -> String {
    value.to_string()
}
