// expect: E0521
fn launch(text: &str) {
    std::thread::spawn(move || println!("{text}"));
}
