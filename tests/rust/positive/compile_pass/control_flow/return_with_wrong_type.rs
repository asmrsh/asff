#[unsafe(no_mangle)]
pub fn asff_return_with_wrong_type(flag: bool) -> u32 {
    if flag {
        return 1;
    }
    3
}
