// expect: E0133
#![deny(unsafe_op_in_unsafe_fn)]
unsafe fn value(pointer: *const u8) -> u8 {
    *pointer
}
