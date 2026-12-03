#[unsafe(no_mangle)]
pub fn asff_mutate_shared_reference(value: &mut String) {
    value.push_str("suffix");
}
