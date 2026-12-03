// expect: E0515
fn reference() -> &'static [i32] {
    &vec![1, 2, 3]
}
