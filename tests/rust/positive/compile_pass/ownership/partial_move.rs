#[unsafe(no_mangle)]
pub fn asff_partial_move(pair: (String, u8)) -> u8 {
    drop(pair.0);
    pair.1
}
