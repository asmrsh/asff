// expect: lifetime may not live long enough
struct Holder;
impl Holder {
    fn choose(&self, value: &str) -> &str {
        value
    }
}
