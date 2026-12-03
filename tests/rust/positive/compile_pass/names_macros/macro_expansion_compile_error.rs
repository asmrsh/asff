macro_rules! value {
    () => {
        7
    };
}
#[unsafe(no_mangle)]
pub fn asff_macro_expansion_compile_error() -> u8 {
    value!()
}
