// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

/// Installs the dependencies of the web app, which have to match the version of Flutter and the ones
/// of the packages: its database, and its fonts for the characters that Inter does not have, such as
/// emojis.
///
/// Usage: `dart app/scripts/web_dependencies.dart --install`
///
/// Needs Flutter, and its packages (`flutter pub get`).
library;

import "dart:convert";
import "dart:io";
import "dart:isolate";

import "package:crypto/crypto.dart";

const usage = """
Usage: dart app/scripts/web_dependencies.dart <option>

--install  get the ones that are missing or outdated in app/web/, and delete the fonts not used anymore""";

final web = Platform.script.resolve("../web/");
final fontsFolder = Directory.fromUri(web.resolve("fonts/"));

/// Only this program downloads from there, the web app uses the copy that it creates. The fonts
/// have no hash to check: we trust Google for them, as for Flutter, and their version is in their
/// address.
final fontsSource = Uri.parse("https://fonts.gstatic.com/s/");

const fontsList = "bin/cache/flutter_web_sdk/lib/_engine/engine/font_fallback_data.dart";

const maxParallelDownloads = 16;
const maxAttempts = 3;

final client = HttpClient()..maxConnectionsPerHost = maxParallelDownloads;

Future<void> main(List<String> arguments) async {
  if (arguments.length != 1 || arguments.single != "--install") {
    stderr.writeln(usage);
    exitCode = 64; // wrong usage of a command
    return;
  }

  try {
    await getDatabase();
    await getFonts();
  } finally {
    client.close(force: true);
  }
}

Future<void> getDatabase() async {
  final worker = await findPackageFile("drift", "drift_worker.js");
  save(web.resolve("drift_worker.js"), worker.readAsBytesSync());

  final hashes = await findPackageFile("sqlite3", "lib/src/hook/asset_hashes.dart");
  final version = hashes.find(RegExp("releaseTag = '(.+)'"));
  final hash = hashes.find(RegExp(r"'sqlite3\.wasm': '(\w+)'"));

  final sqlite = File.fromUri(web.resolve("sqlite3.wasm"));
  if (!sqlite.existsSync() || "${sha256.convert(sqlite.readAsBytesSync())}" != hash) {
    final source = Uri.parse(
      "https://github.com/simolus3/sqlite3.dart/releases/download/$version/sqlite3.wasm",
    );
    final content = await download(source);
    if ("${sha256.convert(content)}" != hash) {
      throw StateError("$source does not have the SHA-256 written in the sqlite3 package");
    }
    save(sqlite.uri, content);
  }

  stdout.writeln("Database: $version");
}

Future<void> getFonts() async {
  final expected = listExpectedFonts();
  final present = listPresentFonts();
  final missing = expected.difference(present);
  final unused = present.difference(expected);

  await Future.wait([
    for (final font in missing)
      download(
        fontsSource.resolve(font),
      ).then((content) => save(fontsFolder.uri.resolve(font), content)),
  ]);
  for (final font in unused) {
    File.fromUri(fontsFolder.uri.resolve(font)).deleteSync();
  }

  stdout.writeln(
    "Fonts: ${expected.length} (${missing.length} downloaded, ${unused.length} deleted)",
  );
}

Set<String> listExpectedFonts() {
  // the list is in the web files of Flutter, which are only downloaded when they are needed
  runFlutter(["precache", "--web"]);

  final version = jsonDecode(runFlutter(["--version", "--machine"])) as Map<String, dynamic>;
  final list = File("${version["flutterRoot"]}/$fontsList").readAsStringSync();
  final fonts = {
    for (final match in RegExp(r"'([\w-]+/v\d+/[\w.-]+)'").allMatches(list)) match[1]!,
  };
  if (fonts.isEmpty) throw StateError("$fontsList does not contain any font");

  return fonts;
}

Set<String> listPresentFonts() => {
  if (fontsFolder.existsSync())
    for (final file in fontsFolder.listSync(recursive: true).whereType<File>())
      file.absolute.uri.path.substring(fontsFolder.absolute.uri.path.length),
};

String runFlutter(List<String> arguments) {
  final result = Process.runSync(
    "flutter",
    arguments,
    runInShell: true, // flutter is a .bat file on Windows
    stdoutEncoding: utf8,
  );
  if (result.exitCode != 0) {
    throw ProcessException("flutter", arguments, "${result.stderr}", result.exitCode);
  }

  return result.stdout as String;
}

Future<File> findPackageFile(String package, String path) async {
  final library = await Isolate.resolvePackageUri(Uri.parse("package:$package/"));
  if (library == null) throw StateError("$package is not installed, run: flutter pub get");

  return File.fromUri(library.resolve("../$path"));
}

Future<List<int>> download(Uri source) async {
  for (var attempt = 1; ; attempt++) {
    try {
      final response = await (await client.getUrl(source)).close();
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException("Status ${response.statusCode}", uri: source);
      }

      return await response.expand((bytes) => bytes).toList();
    } on IOException {
      if (attempt == maxAttempts) rethrow;
    }
  }
}

/// Never leaves a part of a file, even if the program is stopped.
void save(Uri destination, List<int> content) {
  // not in app/web/, everything there goes in the build
  final temporary = File.fromUri(web.resolve("../.dart_tool/web_dependency_$pid.part"));
  temporary.writeAsBytesSync(content);

  File.fromUri(destination).parent.createSync(recursive: true);
  temporary.renameSync(destination.toFilePath());
}

extension on File {
  String find(RegExp value) {
    final match = value.firstMatch(readAsStringSync());
    if (match == null) throw StateError("$path does not contain: ${value.pattern}");

    return match[1]!;
  }
}
