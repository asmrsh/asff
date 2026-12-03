pub struct Packet {
    length: usize,
}
#[unsafe(no_mangle)]
pub fn asff_unknown_field(packet: Packet) -> usize {
    packet.length
}
