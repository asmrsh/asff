// expect: E0503
fn main() {
    let mut value = 1;
    let borrowed = &mut value;
    let other = value;
    *borrowed = other + 1;
}
