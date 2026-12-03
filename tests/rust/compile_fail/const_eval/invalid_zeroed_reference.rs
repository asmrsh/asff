// expect: E0080
pub const IMPOSSIBLE: &'static u8 = unsafe { std::mem::zeroed() };
