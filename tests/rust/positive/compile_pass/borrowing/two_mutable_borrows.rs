#[unsafe(no_mangle)]
pub fn asff_two_mutable_borrows(values: &mut [i32; 2]) {
    let [first, second] = values;
    *first = first.saturating_add(*second);
}
