trait Service {
    fn run<T: Copy>(&self, value: T) -> T;
}
struct Worker;
impl Service for Worker {
    fn run<T: Copy>(&self, value: T) -> T {
        value
    }
}
#[unsafe(no_mangle)]
pub fn asff_stricter_impl_bound(value: u8) -> u8 {
    Worker.run(value)
}
