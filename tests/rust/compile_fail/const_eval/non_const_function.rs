// expect: E0015
fn number() -> u8 {
    0
}
pub const IMPOSSIBLE: u8 = number();
