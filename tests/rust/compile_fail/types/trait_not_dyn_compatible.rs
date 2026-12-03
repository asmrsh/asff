// expect: E0038
trait Service {
    fn run<T>(&self, value: T);
}
fn execute(_: &dyn Service) {}
