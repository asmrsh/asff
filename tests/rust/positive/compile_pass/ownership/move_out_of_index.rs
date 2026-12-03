#[unsafe(no_mangle)]
pub fn asff_move_out_of_index(values: Vec<String>) -> Option<String> {
    values.into_iter().next()
}
