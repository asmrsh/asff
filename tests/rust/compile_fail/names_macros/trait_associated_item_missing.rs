// expect: E0576
trait Source {
    type Item;
}
type Value<T> = <T as Source>::Missing;
