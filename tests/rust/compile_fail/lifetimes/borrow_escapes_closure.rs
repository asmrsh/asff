// expect: E0521
fn main() {
    let mut values = Vec::new();
    let mut push = |value: &str| values.push(value);
    push("one");
}
