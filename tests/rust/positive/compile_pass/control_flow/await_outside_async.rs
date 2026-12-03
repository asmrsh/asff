#[unsafe(no_mangle)]
pub fn asff_await_outside_async(value: u8) -> impl Future<Output = u8> {
    async move { std::future::ready(value).await }
}
