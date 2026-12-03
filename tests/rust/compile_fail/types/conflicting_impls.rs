// expect: E0119
trait Marker {}
impl<T> Marker for T {}
impl Marker for u8 {}
