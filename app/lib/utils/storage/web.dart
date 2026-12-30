// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "dart:js_interop";

@JS("navigator.storage.persist")
external JSPromise<JSBoolean> _persist();

/// Asks the browser to never delete the data by itself, such as when the device is almost full. It can
/// refuse, and Firefox asks the user.
Future<void> protectStorage() async {
  try {
    await _persist().toDart;
  } on Object {
    // too old, or it blocks all the data
  }
}
