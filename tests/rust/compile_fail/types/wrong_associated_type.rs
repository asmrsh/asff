// expect: E0271
fn require_bytes(_: impl Iterator<Item = u8>) {}
fn main() {
    require_bytes([false].into_iter());
}
