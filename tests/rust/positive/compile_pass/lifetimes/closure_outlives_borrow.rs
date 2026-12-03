#[unsafe(no_mangle)]
pub fn asff_closure_outlives_borrow(text: String) -> impl Fn() -> usize {
    move || text.len()
}
