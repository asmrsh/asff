pub struct Resource(Option<String>);
impl Drop for Resource {
    fn drop(&mut self) {}
}
#[unsafe(no_mangle)]
pub fn asff_move_out_of_drop(mut value: Resource) -> Option<String> {
    value.0.take()
}
