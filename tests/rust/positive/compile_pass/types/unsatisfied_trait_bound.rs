fn copy<T: Copy>(value: T) -> (T, T) {
    (value, value)
}
#[unsafe(no_mangle)]
pub fn asff_unsatisfied_trait_bound(value: &str) -> (&str, &str) {
    copy(value)
}
