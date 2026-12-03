#[unsafe(no_mangle)]
pub fn asff_rc_sent_to_thread() -> std::thread::JoinHandle<usize> {
    let shared = std::sync::Arc::new(1);
    std::thread::spawn(move || *shared)
}
