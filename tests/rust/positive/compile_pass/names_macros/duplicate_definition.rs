fn number() -> u8 {
    1
}
fn other_number() -> u8 {
    2
}
#[unsafe(no_mangle)]
pub fn asff_duplicate_definition() -> u8 {
    number() + other_number()
}
