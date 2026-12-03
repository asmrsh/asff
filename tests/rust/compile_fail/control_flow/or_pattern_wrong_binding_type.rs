// expect: E0308
enum Number {
    Byte(u8),
    Word(u16),
}
fn match_it(value: Number) {
    match value {
        Number::Byte(value) | Number::Word(value) => {}
    }
}
