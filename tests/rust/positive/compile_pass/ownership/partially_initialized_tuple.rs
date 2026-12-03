#[unsafe(no_mangle)]
pub fn asff_partially_initialized_tuple(flag: bool) -> i32 {
    let value = if flag { 1 } else { 0 };
    value
}
