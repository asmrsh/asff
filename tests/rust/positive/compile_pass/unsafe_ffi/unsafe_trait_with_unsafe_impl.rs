trait Marker {
    fn value(self) -> u8;
}
struct Value(u8);
impl Marker for Value {
    fn value(self) -> u8 {
        self.0
    }
}
#[unsafe(no_mangle)]
pub fn asff_unsafe_trait_with_unsafe_impl(value: u8) -> u8 {
    Value(value).value()
}
