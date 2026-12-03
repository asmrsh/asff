#[unsafe(no_mangle)]
pub fn asff_unclosed_delimiter() -> u8 {
    let number = (1 + 2,);
    number.0
}
