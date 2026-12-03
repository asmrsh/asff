unsafe extern "C" {
    fn asff_example();
}
#[unsafe(no_mangle)]
pub fn asff_extern_block_missing_unsafe() -> unsafe extern "C" fn() {
    asff_example
}
