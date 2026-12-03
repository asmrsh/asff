// expect: E0277
fn requires_sync<T: Sync>() {}
fn main() {
    requires_sync::<std::cell::Cell<i32>>();
}
