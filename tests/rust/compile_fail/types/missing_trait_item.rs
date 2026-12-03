// expect: E0046
trait Service {
    fn run(&self);
}
struct Worker;
impl Service for Worker {}
