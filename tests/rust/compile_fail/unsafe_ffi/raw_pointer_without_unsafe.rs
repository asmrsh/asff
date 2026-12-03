// expect: E0133
fn value(pointer: *const u8) -> u8 {
    *pointer
}
