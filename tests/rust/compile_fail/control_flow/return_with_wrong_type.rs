// expect: E0308
fn value(flag: bool) -> u32 {
    if flag {
        return "no";
    }
    3
}
