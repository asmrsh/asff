#[unsafe(no_mangle)]
pub fn asff_ambiguous_collection(start: u32) -> Vec<u32> {
    (0..3)
        .map(|offset| start.wrapping_add(offset))
        .collect::<Vec<_>>()
}
