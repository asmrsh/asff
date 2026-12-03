// expect: E0509
struct Resource(String);
impl Drop for Resource {
    fn drop(&mut self) {}
}
fn take(value: Resource) -> String {
    value.0
}
