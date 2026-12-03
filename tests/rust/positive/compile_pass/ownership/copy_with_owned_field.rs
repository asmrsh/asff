#[derive(Clone, Copy)]
pub struct Resource(&'static str);
#[unsafe(no_mangle)]
pub fn asff_copy_with_owned_field(value: Resource) -> (Resource, usize) {
    (value, value.0.len())
}
