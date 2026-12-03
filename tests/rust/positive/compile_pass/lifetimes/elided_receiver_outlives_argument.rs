struct Holder;
impl Holder {
    fn choose<'a>(&self, value: &'a str) -> &'a str {
        value
    }
}
#[unsafe(no_mangle)]
pub fn asff_elided_receiver_outlives_argument(value: &str) -> &str {
    Holder.choose(value)
}
