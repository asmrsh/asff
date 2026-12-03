// expect: E0382
fn main() {
    let pair = (String::from("one"), 2);
    drop(pair.0);
    println!("{pair:?}");
}
