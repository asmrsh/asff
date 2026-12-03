// expect: future cannot be sent
use std::sync::Mutex;
fn require_send<T: Send>(_: T) {}
async fn holds_guard(mutex: &Mutex<()>) {
    let guard = mutex.lock().unwrap();
    std::future::pending::<()>().await;
    drop(guard);
}
fn main() {
    require_send(holds_guard(&Mutex::new(())));
}
