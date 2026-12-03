// expect: E0505
fn main() {
    let value = String::new();
    let borrowed = &value;
    drop(value);
    println!("{borrowed}");
}
