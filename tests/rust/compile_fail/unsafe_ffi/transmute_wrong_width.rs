// expect: E0512
fn invalid(value: u8) -> u16 {
    unsafe { std::mem::transmute(value) }
}
