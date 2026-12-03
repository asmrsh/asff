// expect: E0276
trait Service {
    fn run<T>(&self, value: T);
}
struct Worker;
impl Service for Worker {
    fn run<T: Copy>(&self, _: T) {}
}
