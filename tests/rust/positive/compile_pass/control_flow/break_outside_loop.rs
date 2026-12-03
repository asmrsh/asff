#[unsafe(no_mangle)]
pub fn asff_break_outside_loop(values: &[u8]) -> usize {
    let mut count = 0;
    for &value in values {
        if value == 0 {
            break;
        }
        count += 1;
    }
    count
}
