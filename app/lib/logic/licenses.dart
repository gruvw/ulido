// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:flutter/foundation.dart";
import "package:flutter/services.dart";

/// Files of the licenses that Flutter does not find by itself, by name.
const _licenses = {
  "Ulido": ["assets/licenses/LICENSE", "assets/licenses/ADDITIONAL_TERMS.md"],
  "Inter": ["assets/fonts/inter/LICENSE.txt"],
};

Stream<LicenseEntry> loadLicenses() async* {
  for (final MapEntry(key: name, value: files) in _licenses.entries) {
    final texts = await Future.wait(files.map(rootBundle.loadString));

    yield LicenseEntryWithLineBreaks([name], texts.join("\n\n"));
  }
}
