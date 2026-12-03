const NUMBER: u32 = 12 / 3;
#[unsafe(no_mangle)]
pub fn asff_const_divide_by_zero() -> u32 {
    NUMBER
}
