/// Null map operation extension.
extension NullMap<T extends Object> on T {
  R nmap<R>(R Function(T v) convert) {
    return convert(this);
  }
}
