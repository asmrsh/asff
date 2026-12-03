trait Service {
    fn run(&self) -> u8;
}
struct Worker;
impl Service for Worker {
    fn run(&self) -> u8 {
        2
    }
}
#[unsafe(no_mangle)]
pub fn asff_wrong_trait_receiver() -> u8 {
    Worker.run()
}
