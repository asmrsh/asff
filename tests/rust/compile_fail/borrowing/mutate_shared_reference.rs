// expect: E0596
fn append(value: &String) {
    value.push_str("suffix");
}
