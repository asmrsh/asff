static VALUE: u8 = 0;
static REFERENCE: &u8 = &VALUE;
#[unsafe(no_mangle)]
pub fn asff_invalid_zeroed_reference() -> &'static u8 {
    REFERENCE
}
