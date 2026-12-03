// expect: E0506
fn main() {
    let mut value = String::new();
    let borrowed = &value;
    value = String::from("new");
    println!("{borrowed}");
}
