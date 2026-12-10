extension NullableExtensions<T> on T {
  R let<R>(R Function(T value) cb) => cb(this);
}
