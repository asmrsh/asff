// expect: E0435
fn create(size: usize) {
    let _buffer = [0u8; size];
}
