// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

const _radix = 36;
const _width = 6;

/// The width is fixed, so that moving an item between two others only changes its own rank, with a
/// longer one ("000001" < "000001i" < "000002").
String lexoRankAfter(String? last) {
  final next = last == null ? 0 : int.parse(last.substring(0, _width), radix: _radix) + 1;

  return next.toRadixString(_radix).padLeft(_width, "0");
}
