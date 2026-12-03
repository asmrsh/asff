const NUMBER: u8 = 254u8 + 1;
#[unsafe(no_mangle)]
pub fn asff_const_overflow() -> u8 {
    NUMBER
}
