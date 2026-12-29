// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

/// Converts a value only if it is not `null`: `value?.nmap(convert)`.
extension NullMap<T extends Object> on T {
  R nmap<R>(R Function(T v) convert) {
    return convert(this);
  }
}
