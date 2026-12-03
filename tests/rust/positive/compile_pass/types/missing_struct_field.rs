pub struct Bounds {
    start: u8,
    end: u8,
}
#[unsafe(no_mangle)]
pub fn asff_missing_struct_field(end: u8) -> (u8, u8) {
    let bounds = Bounds { start: 0, end };
    (bounds.start, bounds.end)
}
