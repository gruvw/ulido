// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:flutter/foundation.dart";
import "package:flutter/services.dart";

/// Files of the licenses that Flutter does not find by itself, by name.
const _licenses = {
  // has to stay first: the page shows the first one at the top, as the license of the application
  "Ulido": ["assets/licenses/LICENSE", "assets/licenses/ADDITIONAL_TERMS.md"],
  "Inter": ["assets/fonts/inter/LICENSE.txt"],
  // only in the web app, see scripts/web_dependencies.dart
  "Noto": ["assets/licenses/noto.txt"],
};

Stream<LicenseEntry> loadLicenses() async* {
  for (final MapEntry(key: name, value: files) in _licenses.entries) {
    final texts = await Future.wait(files.map(_loadText));

    yield LicenseEntryWithLineBreaks([name], texts.join("\n\n"));
  }
}

Future<String> _loadText(String file) async {
  final text = await rootBundle.loadString(file);

  return file.endsWith(".md") ? _plainText(text) : text;
}

/// Flutter does not know Markdown: it centers what starts with many spaces, and puts the lines that
/// follow each other in the same paragraph.
String _plainText(String markdown) => markdown
    .replaceAllMapped(RegExp(r"\[([^\]]+)\]\([^)]+\)"), (link) => link[1]!)
    .replaceAll(RegExp("^#+ ", multiLine: true), " " * 20)
    .replaceAll(RegExp("^- ", multiLine: true), "\n   • ")
    .replaceAll(RegExp("^> ", multiLine: true), "   ");
