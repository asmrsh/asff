#[repr(C, packed)]
pub struct Packet {
    tag: u8,
    number: u32,
}
#[unsafe(no_mangle)]
pub fn asff_borrow_packed_field(packet: &Packet) -> u32 {
    packet.number
}
