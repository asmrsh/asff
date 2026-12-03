// expect: E0609
struct Packet {
    length: usize,
}
fn read(packet: Packet) -> usize {
    packet.offset
}
