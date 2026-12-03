fn sum(a: u8, b: u8) -> u8 {
    a.saturating_add(b)
}
#[unsafe(no_mangle)]
pub fn asff_wrong_argument_count(a: u8) -> u8 {
    sum(a, 3)
}
