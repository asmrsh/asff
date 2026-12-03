pub enum Color {
    Red,
    Blue,
}
#[unsafe(no_mangle)]
pub fn asff_unknown_enum_variant() -> Color {
    Color::Blue
}
