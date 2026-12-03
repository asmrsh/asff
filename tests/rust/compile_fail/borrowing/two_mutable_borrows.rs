// expect: E0499
fn main() {
    let mut value = 1;
    let first = &mut value;
    let second = &mut value;
    *first += *second;
}
