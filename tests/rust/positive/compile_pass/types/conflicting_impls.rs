trait Marker {
    fn value(self) -> u8;
}
impl Marker for u8 {
    fn value(self) -> u8 {
        self
    }
}
#[unsafe(no_mangle)]
pub fn asff_conflicting_impls(value: u8) -> u8 {
    value.value()
}
