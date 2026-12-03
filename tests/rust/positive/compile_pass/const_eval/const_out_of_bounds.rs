const NUMBER: u32 = [0, 1][1];
#[unsafe(no_mangle)]
pub fn asff_const_out_of_bounds() -> u32 {
    NUMBER
}
