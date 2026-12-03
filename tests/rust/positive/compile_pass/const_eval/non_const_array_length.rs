#[unsafe(no_mangle)]
pub fn asff_non_const_array_length(size: usize) -> Vec<u8> {
    vec![0; size]
}
