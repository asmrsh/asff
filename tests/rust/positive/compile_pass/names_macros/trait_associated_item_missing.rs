trait Source {
    type Item;
}
struct Values;
impl Source for Values {
    type Item = u8;
}
#[unsafe(no_mangle)]
pub fn asff_trait_associated_item_missing() -> u8 {
    let value: <Values as Source>::Item = 3;
    value
}
