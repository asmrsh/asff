fn make() -> String {
    String::from("short-lived")
}
#[unsafe(no_mangle)]
pub fn asff_temporary_dropped_while_borrowed() -> usize {
    let owned = make();
    let text = owned.as_str();
    std::hint::black_box(text).len()
}
