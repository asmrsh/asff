#[unsafe(no_mangle)]
pub fn asff_cell_shared_between_threads() -> std::sync::Arc<std::sync::atomic::AtomicI32> {
    std::sync::Arc::new(std::sync::atomic::AtomicI32::new(0))
}
