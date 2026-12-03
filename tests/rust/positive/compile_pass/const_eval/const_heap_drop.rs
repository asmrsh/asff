const EMPTY: &str = "";
#[unsafe(no_mangle)]
pub fn asff_const_heap_drop() -> &'static str {
    EMPTY
}
