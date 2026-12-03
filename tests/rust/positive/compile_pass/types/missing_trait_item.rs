trait Service {
    fn run(&self) -> u8;
}
struct Worker;
impl Service for Worker {
    fn run(&self) -> u8 {
        7
    }
}
#[unsafe(no_mangle)]
pub fn asff_missing_trait_item() -> u8 {
    Worker.run()
}
