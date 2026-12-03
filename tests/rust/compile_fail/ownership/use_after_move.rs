// expect: E0382
fn main() {
    let value = String::from("hello");
    drop(value);
    println!("{value}");
}
