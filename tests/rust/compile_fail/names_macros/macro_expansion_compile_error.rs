// expect: fixture expansion failed
macro_rules! reject {
    () => {
        compile_error!("fixture expansion failed");
    };
}
reject!();
