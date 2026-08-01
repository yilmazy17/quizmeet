extension IterableFirstOrNull<T> on Iterable<T> {
  /// The first element, or null if empty — avoids pulling in
  /// `package:collection` for this one method.
  T? firstOrNull() {
    final iterator = this.iterator;
    return iterator.moveNext() ? iterator.current : null;
  }
}
