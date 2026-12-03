// expect: E0277
fn requires_copy<T: Copy>(_: T) {}
fn main() {
    requires_copy(String::new());
}
