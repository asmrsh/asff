pub struct Bytes(Vec<u8>);
impl std::fmt::Display for Bytes {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        write!(f, "{:?}", self.0)
    }
}
#[unsafe(no_mangle)]
pub fn asff_orphan_impl(bytes: Vec<u8>) -> String {
    Bytes(bytes).to_string()
}
