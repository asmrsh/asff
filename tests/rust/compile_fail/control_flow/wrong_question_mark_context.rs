// expect: E0277
fn read(input: Option<u32>) -> u32 {
    input?
}
