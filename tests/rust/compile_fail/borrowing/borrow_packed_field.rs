// expect: E0793
#[repr(C, packed)]
struct Packet {
    tag: u8,
    number: u32,
}
fn value(packet: &Packet) -> &u32 {
    &packet.number
}
