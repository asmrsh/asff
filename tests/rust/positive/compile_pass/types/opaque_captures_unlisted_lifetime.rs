#[unsafe(no_mangle)]
pub fn asff_opaque_captures_unlisted_lifetime<'a>(value: &'a u8) -> impl Copy + use<'a> {
    value
}
