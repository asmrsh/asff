mod hidden {
    pub(super) fn value() -> u8 {
        4
    }
}
#[unsafe(no_mangle)]
pub fn asff_private_item() -> u8 {
    hidden::value()
}
