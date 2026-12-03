#[unsafe(no_mangle)]
pub fn asff_transmute_wrong_width(value: u8) -> u16 {
    u16::from(value)
}
