// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

/// Checks that the source files have the license at the top, or adds it.
///
/// Usage: `dart tools/license.dart <--check|--add>`
///
/// Needs git, to know which files belong to the project.

library;

import "dart:convert";
import "dart:io";

/// Generated files, and the ones of Flutter for each platform.
const excluded = [
  "*.drift.dart",
  "*/gen-l10n/*",
  "app/web/drift_worker.js",
  "app/android",
  "app/ios",
  "app/linux",
  "app/macos",
  "app/windows",
];

/// Starts of the lines, in lowercase, that have to stay at the top of their file. The license goes
/// below all the ones that follow each other.
const firstLines = [
  "#!",
  "# shellcheck",
  "<!doctype",
  "@charset",
];

const license = [
  "Copyright © 2023 Ulido contributors, https://ulido.org",
  "Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md",
];

/// Start, prefix of each line, and end of a comment, by file extension.
const comments = {
  "dart": ("", "// ", ""),
  "js": ("", "// ", ""),
  "mjs": ("", "// ", ""),
  "sh": ("", "# ", ""),
  "py": ("", "# ", ""),
  "css": ("/*\n", " * ", " */\n"),
  "html": ("<!--\n", "  ", "-->\n"),
};

final leadingEmptyLines = RegExp(r"^\s*\n");

const usage = """
Usage: dart tools/license.dart <option>

--check  list the files without the license, and fail if there are any
--add    add the license to the files that do not already have it""";

void main(List<String> arguments) {
  final bool isCheck;
  switch (arguments) {
    case ["--check"]:
      isCheck = true;
    case ["--add"]:
      isCheck = false;
    default:
      stderr.writeln(usage);
      exitCode = 64; // wrong usage of a command
      return;
  }

  final root = Directory.fromUri(Platform.script.resolve(".."));

  final files = [
    for (final path in listFiles(root))
      if (File.fromUri(root.uri.resolve(path)) case final file when file.existsSync()) (path, file),
  ];

  var missing = 0;
  for (final (path, file) in files) {
    // git can use the line ends of Windows there
    final content = file.readAsStringSync().replaceAll("\r\n", "\n");
    final expected = addLicense(content, path);
    if (content == expected) continue;

    missing++;
    print(path);
    if (!isCheck) file.writeAsStringSync(expected);
  }

  final correct = files.length - missing;
  if (isCheck) {
    print("Files with the license: $correct of ${files.length}");
  } else {
    print("License added: $missing, already there: $correct");
  }

  if (isCheck && missing > 0) {
    stderr.writeln("To add the license to the others, run: dart tools/license.dart --add");
    exitCode = 1;
  }
}

List<String> listFiles(Directory root) {
  final result = Process.runSync(
    "git",
    [
      "ls-files",
      "-z",
      "--cached",
      "--others",
      "--exclude-standard",
      "--",
      for (final extension in comments.keys) "*.$extension",
      for (final pattern in excluded) ":!$pattern",
    ],
    workingDirectory: root.path,
    stdoutEncoding: utf8,
  );

  if (result.exitCode != 0) {
    throw ProcessException("git", ["ls-files"], "${result.stderr}");
  }

  return (result.stdout as String).split("\x00")..removeLast();
}

bool isFirstLine(String line) => firstLines.any(line.toLowerCase().startsWith);

/// Also moves a license that is not at the right place. The result is the same content if there is
/// nothing to change.
String addLicense(String content, String path) {
  final (start, prefix, end) = comments[path.split(".").last]!;
  final comment = [start, for (final line in license) "$prefix$line\n", end].join();

  final lines = content.replaceFirst(comment, "").replaceFirst(leadingEmptyLines, "").split("\n");
  final first = lines.takeWhile(isFirstLine).toList();
  final rest = lines.skip(first.length).join("\n").replaceFirst(leadingEmptyLines, "");

  return [
    for (final line in first) "$line\n",
    if (first.isNotEmpty) "\n",
    comment,
    "\n",
    rest,
  ].join();
}
