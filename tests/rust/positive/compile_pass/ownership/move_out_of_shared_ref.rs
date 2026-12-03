#[unsafe(no_mangle)]
pub fn asff_move_out_of_shared_ref(value: &String) -> &str {
    value.as_str()
}
