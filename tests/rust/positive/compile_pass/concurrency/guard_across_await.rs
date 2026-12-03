fn require_send<T: Send>(value: T) -> T {
    value
}
#[unsafe(no_mangle)]
pub fn asff_guard_across_await(
    lock: &std::sync::Mutex<()>,
) -> impl Future<Output = ()> + Send + '_ {
    require_send(async move {
        {
            let _guard = lock.lock().expect("test mutex is usable");
        }
        std::future::ready(()).await;
    })
}
