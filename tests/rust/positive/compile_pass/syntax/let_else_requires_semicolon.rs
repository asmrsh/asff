#[unsafe(no_mangle)]
pub fn asff_let_else_requires_semicolon(value: Option<u8>) -> u8 {
    let Some(number) = value else {
        return 0;
    };
    number
}
