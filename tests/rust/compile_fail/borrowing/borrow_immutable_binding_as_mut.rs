// expect: E0596
fn main() {
    let value = 1;
    let borrowed = &mut value;
    *borrowed = 2;
}
