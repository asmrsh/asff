// expect: E0063
struct Bounds {
    start: u8,
    end: u8,
}
fn bounds() -> Bounds {
    Bounds { start: 0 }
}
