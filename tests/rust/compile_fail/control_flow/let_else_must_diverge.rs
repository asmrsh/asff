// expect: E0308
fn match_it(value: Option<u8>) {
    let Some(_) = value else {};
}
