#[unsafe(no_mangle)]
pub fn asff_borrow_immutable_binding_as_mut() -> i32 {
    let mut value = 1;
    *(&mut value) = 2;
    value
}
