#[unsafe(no_mangle)]
pub fn asff_opaque_recursive_type(depth: u8) -> impl Iterator<Item = u8> {
    0..depth
}
