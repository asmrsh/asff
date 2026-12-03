// expect: E0133
unsafe fn requires_unsafe() {}
fn main() {
    requires_unsafe();
}
