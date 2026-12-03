// expect: E0728
async fn pending() {}
fn main() {
    pending().await;
}
