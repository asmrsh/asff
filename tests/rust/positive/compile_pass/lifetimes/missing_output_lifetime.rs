#[unsafe(no_mangle)]
pub fn asff_missing_output_lifetime<'a>(a: &'a str, b: &'a str) -> &'a str {
    if a.is_empty() { b } else { a }
}
