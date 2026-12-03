pub enum Number {
    Byte(u8),
    Word(u16),
}
#[unsafe(no_mangle)]
pub fn asff_or_pattern_wrong_binding_type(value: Number) -> u16 {
    match value {
        Number::Byte(number) => number.into(),
        Number::Word(number) => number,
    }
}
