// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

/// Gives the list of the files to save to the service worker, used by build/web.sh.
///
/// Usage: `dart app/scripts/build/service_worker.dart <folder of the web version>`
library;

import "dart:convert";
import "dart:io";

import "package:crypto/crypto.dart";

const serviceWorker = "service_worker.js";

/// What the application never requests, or must always get from the server.
const excluded = ["_headers", ".last_build_id", serviceWorker];

void main(List<String> arguments) {
  if (arguments.length != 1) {
    stderr.writeln("Usage: dart app/scripts/build/service_worker.dart <folder of the web version>");
    exitCode = 64; // wrong usage of a command
    return;
  }

  final folder = Directory(arguments.single);
  final root = folder.absolute.uri;

  final paths = [
    for (final file in folder.listSync(recursive: true).whereType<File>())
      Uri.decodeComponent(file.absolute.uri.path.substring(root.path.length)),
  ]..removeWhere(excluded.contains);

  final files = {
    for (final path in paths..sort())
      // saved from "/", as Cloudflare redirects "/index.html" to it
      // browsers refuse to open a page from a redirection
      path == "index.html" ? "/" : "/${Uri.encodeFull(path)}": hash(
        File.fromUri(root.resolveUri(Uri(path: path))),
      ),
  };

  final script = File.fromUri(root.resolve(serviceWorker));
  final list = const JsonEncoder.withIndent("  ").convert(files);
  final version = sha256.convert([...script.readAsBytesSync(), ...utf8.encode(list)]);

  script.writeAsStringSync(
    script
        .readAsStringSync()
        .replaceSingle('const VERSION = "";', 'const VERSION = "$version";')
        .replaceSingle("const FILES = {};", "const FILES = $list;"),
  );
}

String hash(File file) => "sha256-${base64.encode(sha256.convert(file.readAsBytesSync()).bytes)}";

extension on String {
  String replaceSingle(String from, String to) {
    if (from.allMatches(this).length != 1) {
      throw StateError("$serviceWorker must contain exactly once: $from");
    }

    return replaceFirst(from, to);
  }
}
