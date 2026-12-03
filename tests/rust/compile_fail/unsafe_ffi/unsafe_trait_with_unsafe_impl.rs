// expect: E0199
trait Marker {}
struct Value;
unsafe impl Marker for Value {}
