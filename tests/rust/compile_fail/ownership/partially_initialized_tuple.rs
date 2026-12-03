// expect: E0381
fn use_it(flag: bool) -> i32 {
    let value;
    if flag {
        value = 1;
    }
    value
}
