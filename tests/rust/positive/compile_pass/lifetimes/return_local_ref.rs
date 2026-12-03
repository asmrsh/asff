#[unsafe(no_mangle)]
pub fn asff_return_local_ref() -> String {
    let text = String::from("owned");
    std::hint::black_box(text)
}
