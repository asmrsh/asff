#[unsafe(no_mangle)]
pub fn asff_refutable_let_pattern(value: Option<u8>) -> u8 {
    if let Some(number) = value { number } else { 0 }
}
