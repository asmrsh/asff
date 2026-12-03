#[unsafe(no_mangle)]
pub fn asff_return_wrong_input_lifetime<'a, 'b>(_: &'a str, b: &'b str) -> &'b str {
    b
}
