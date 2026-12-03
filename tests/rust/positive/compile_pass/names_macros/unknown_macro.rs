macro_rules! value {
    () => {
        1
    };
}
#[unsafe(no_mangle)]
pub fn asff_unknown_macro() -> u8 {
    value!()
}
