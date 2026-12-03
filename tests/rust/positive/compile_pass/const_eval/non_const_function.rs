const fn number() -> u8 {
    0
}
const NUMBER: u8 = number();
#[unsafe(no_mangle)]
pub fn asff_non_const_function() -> u8 {
    NUMBER
}
