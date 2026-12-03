// expect: E0720
fn recursive() -> impl Iterator<Item = u8> {
    std::iter::once(0).chain(recursive())
}
