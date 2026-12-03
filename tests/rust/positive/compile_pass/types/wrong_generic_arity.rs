type Numbers = Vec<u8>;
#[unsafe(no_mangle)]
pub fn asff_wrong_generic_arity(value: u8) -> Numbers {
    vec![value]
}
