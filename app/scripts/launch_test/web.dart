// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

/// Opens the web version in Chrome, used by web.sh.
///
/// Usage: `dart web.dart <folder of the web version>`
library;

import "dart:convert";
import "dart:io";

/// Chrome refuses to run the code of the application without its type.
const contentTypes = {
  "html": "text/html",
  "js": "text/javascript",
  "wasm": "application/wasm",
};

const maxStartSeconds = 90;

Future<void> main(List<String> arguments) async {
  final server = await serve(arguments.single);
  final address = "http://${server.address.host}:${server.port}";
  final profile = Directory.systemTemp.createTempSync();

  final chrome = await Process.start(
    Platform.environment["CHROME_EXECUTABLE"] ?? "google-chrome",
    [
      "--headless=new",
      "--no-first-run",
      "--user-data-dir=${profile.path}",
      "--remote-debugging-port=0", // any free port, given in the output
      address,
    ],
  );

  final control = await controlAddress(chrome);

  // without any account in the database, the application goes to the page to create one
  final hasStarted = await waitForPage(control, "$address/authenticate");
  if (hasStarted && hasTables(profile)) {
    stdout.writeln("The application starts");
  } else {
    stderr.writeln(
      hasStarted
          ? "The application did not create its tables"
          : "The application did not load its database",
    );
    exitCode = 1;
  }

  // the process can be a script that started Chrome: stopping it would leave Chrome open
  final socket = await WebSocket.connect("$control");
  socket.add(jsonEncode({"id": 1, "method": "Browser.close"}));
  await socket.drain<void>();
  await chrome.exitCode;

  await server.close(force: true);
  profile.deleteSync(recursive: true);
}

Future<HttpServer> serve(String folder) async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);

  // the ones of the real address, the browser chooses the storage of the database with them
  final headers = [
    for (final line in File("$folder/_headers").readAsLinesSync())
      if (line.startsWith("  ")) line.trim().split(": "),
  ];

  server.listen((request) async {
    final path = request.uri.path == "/" ? "index.html" : request.uri.pathSegments.join("/");
    final file = File("$folder/$path");
    final response = request.response;
    for (final [name, value] in headers) {
      response.headers.set(name, value);
    }

    if (file.existsSync()) {
      final type = contentTypes[path.split(".").last];
      if (type != null) response.headers.contentType = ContentType.parse(type);
      await response.addStream(file.openRead());
    } else {
      response.statusCode = HttpStatus.notFound;
    }

    await response.close();
  });

  return server;
}

Future<Uri> controlAddress(Process chrome) async {
  final output = chrome.stderr.transform(utf8.decoder).transform(const LineSplitter());

  // still read after the first match, otherwise Chrome could block on a full output
  await for (final line in output.asBroadcastStream()) {
    final match = RegExp(r"DevTools listening on (ws://.+)").firstMatch(line);
    if (match != null) return Uri.parse(match[1]!);
  }

  throw StateError("Chrome did not start");
}

Future<bool> waitForPage(Uri control, String address) async {
  final client = HttpClient();
  final pagesAddress = control.replace(scheme: "http", path: "/json");

  for (var i = 0; i < maxStartSeconds; i++) {
    await Future<void>.delayed(const Duration(seconds: 1));

    final response = await (await client.getUrl(pagesAddress)).close();
    final pages = jsonDecode(await response.transform(utf8.decoder).join()) as List;
    if (pages.any((page) => (page as Map)["url"] == address)) return true;
  }

  return false;
}

/// Chrome keeps the database in a normal file of its profile, where SQLite writes the definition of
/// the tables as text.
bool hasTables(Directory profile) =>
    Directory("${profile.path}/Default/File System")
        .listSync(recursive: true)
        .whereType<File>()
        .map((file) => latin1.decode(file.readAsBytesSync()))
        .any(RegExp("CREATE TABLE.*list_properties").hasMatch);
