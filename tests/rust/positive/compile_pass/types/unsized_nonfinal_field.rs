pub struct Packet {
    tag: u8,
    payload: [u8],
}
#[unsafe(no_mangle)]
pub fn asff_unsized_nonfinal_field(packet: &Packet) -> (u8, usize) {
    (packet.tag, packet.payload.len())
}
