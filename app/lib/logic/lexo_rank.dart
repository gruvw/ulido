const _radix = 36;
const _width = 6;

/// Returns a rank placed after [last] in lexicographic order, or an initial rank if there is none.
///
/// Appended ranks have a fixed width so that an item can later be moved between
/// two others by only updating its own rank with a longer one ("000001" < "000001i" < "000002").
String lexoRankAfter(String? last) {
  final next = last == null
      ? 0
      : int.parse(last.substring(0, _width), radix: _radix) + 1;

  return next.toRadixString(_radix).padLeft(_width, "0");
}
