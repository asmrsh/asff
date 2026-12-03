// expect: E0382
fn main() {
    let value = String::new();
    let consume = move || drop(value);
    consume();
    consume();
}
