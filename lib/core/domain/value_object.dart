/// Base value object for pure Dart domain types.
///
/// Equality is based on the declared [props] and supports nested Dart
/// collections without introducing a third-party or framework dependency.
abstract class ValueObject {
  const ValueObject();

  List<Object?> get props;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ValueObject &&
          other.runtimeType == runtimeType &&
          _iterableEquals(props, other.props));

  @override
  int get hashCode => Object.hash(
    runtimeType,
    Object.hashAll(props.map(_deepHash)),
  );
}

bool _iterableEquals(Iterable<Object?> first, Iterable<Object?> second) {
  final firstIterator = first.iterator;
  final secondIterator = second.iterator;

  while (firstIterator.moveNext()) {
    if (!secondIterator.moveNext() ||
        !_deepEquals(firstIterator.current, secondIterator.current)) {
      return false;
    }
  }

  return !secondIterator.moveNext();
}

bool _deepEquals(Object? first, Object? second) {
  if (identical(first, second)) return true;
  if (first == null || second == null) return false;

  if (first is num && second is num) {
    return first == second;
  }

  if (first is ValueObject && second is ValueObject) {
    return first == second;
  }

  if (first is Map && second is Map) {
    if (first.length != second.length) return false;

    for (final entry in first.entries) {
      if (!second.containsKey(entry.key) ||
          !_deepEquals(entry.value, second[entry.key])) {
        return false;
      }
    }

    return true;
  }

  if (first is Set && second is Set) {
    return first.length == second.length &&
        first.containsAll(second) &&
        second.containsAll(first);
  }

  if (first is Iterable && second is Iterable) {
    return _iterableEquals(first.cast<Object?>(), second.cast<Object?>());
  }

  return first.runtimeType == second.runtimeType && first == second;
}

int _deepHash(Object? value) {
  if (value == null) return 0;

  if (value is ValueObject) return value.hashCode;

  if (value is Map) {
    return Object.hashAllUnordered(
      value.entries.map(
        (entry) => Object.hash(_deepHash(entry.key), _deepHash(entry.value)),
      ),
    );
  }

  if (value is Set) {
    return Object.hashAllUnordered(value.map(_deepHash));
  }

  if (value is Iterable) {
    return Object.hashAll(value.map(_deepHash));
  }

  return value.hashCode;
}
