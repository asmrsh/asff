// expect: E0200
struct Wrapper(*mut u8);
impl Send for Wrapper {}
