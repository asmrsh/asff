struct Wrapper(u8);
// SAFETY: The wrapper owns a single byte and has no thread affinity.
unsafe impl Send for Wrapper {}
#[unsafe(no_mangle)]
pub fn asff_unsafe_impl_missing_keyword(value: u8) -> std::thread::JoinHandle<u8> {
    let wrapper = Wrapper(value);
    std::thread::spawn(move || {
        let Wrapper(byte) = wrapper;
        byte
    })
}
