// expect: E0603
mod hidden {
    fn secret() {}
}
fn main() {
    hidden::secret();
}
