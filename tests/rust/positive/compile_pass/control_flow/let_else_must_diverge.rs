#[unsafe(no_mangle)]
pub fn asff_let_else_must_diverge(value: Option<u8>) -> u8 {
    let Some(number) = value else {
        return 0;
    };
    number
}
