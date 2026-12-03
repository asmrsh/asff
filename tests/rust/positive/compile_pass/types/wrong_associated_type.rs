fn count_bytes(bytes: impl Iterator<Item = u8>) -> usize {
    bytes.count()
}
#[unsafe(no_mangle)]
pub fn asff_wrong_associated_type(bytes: [u8; 2]) -> usize {
    count_bytes(bytes.into_iter())
}
