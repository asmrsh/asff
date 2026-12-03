#[unsafe(no_mangle)]
pub fn asff_mutate_during_shared_borrow(mut values: Vec<usize>) -> Option<usize> {
    let first = values.first().copied();
    values.push(2);
    first
}
