// expect: E0053
trait Service {
    fn run(&self);
}
struct Worker;
impl Service for Worker {
    fn run(&mut self) {}
}
