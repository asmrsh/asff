pub trait Service {
    fn run(&self, value: u8) -> u8;
}
#[unsafe(no_mangle)]
pub fn asff_trait_not_dyn_compatible(service: &dyn Service, value: u8) -> u8 {
    service.run(value)
}
