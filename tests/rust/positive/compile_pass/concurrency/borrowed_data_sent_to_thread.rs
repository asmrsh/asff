#[unsafe(no_mangle)]
pub fn asff_borrowed_data_sent_to_thread(text: &str) -> std::thread::JoinHandle<usize> {
    let owned = text.to_owned();
    std::thread::spawn(move || owned.len())
}
