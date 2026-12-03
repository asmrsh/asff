// expect: E0716
fn make() -> String {
    String::from("short-lived")
}
fn main() {
    let text = make().as_str();
    println!("{text}");
}
