#[unsafe(no_mangle)]
pub fn asff_assign_immutable_binding() -> i32 {
    let mut number = 1;
    number += 2;
    number
}
