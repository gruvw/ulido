// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

/// Opens the web version in Chrome, used by launch_test/web.sh.
///
/// Usage: `dart app/scripts/launch_test/web.dart <folder of the web version>`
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
  if (arguments.length != 1) {
    stderr.writeln("Usage: dart app/scripts/launch_test/web.dart <folder of the web version>");
    exitCode = 64; // wrong usage of a command
    return;
  }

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
  final page = await Page.connect(control);

  final error = await test(page, server, address, profile);
  if (error == null) {
    stdout.writeln("The application starts, with and without a connection");
  } else {
    stderr.writeln(error);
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

/// Returns what does not work, or `null`.
Future<String?> test(Page page, HttpServer server, String address, Directory profile) async {
  // without any account in the database, the application goes to the page to create one
  final firstPage = "$address/authenticate";

  if (!await page.waitFor("location.href === '$firstPage'")) {
    return "The application did not load its database";
  }
  if (!hasTables(profile)) return "The application did not create its tables";

  if (!await page.waitFor("navigator.serviceWorker.ready.then(() => true)")) {
    return "The application did not save its files to work without a connection";
  }

  await server.close(force: true);
  // a new page: the address is already the one expected
  await page.open("about:blank");
  await page.open(address);

  return await page.waitFor("location.href === '$firstPage'")
      ? null
      : "The application does not start without a connection";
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

/// A page of Chrome, see https://chromedevtools.github.io/devtools-protocol
class Page {
  final WebSocket _socket;
  final Stream<Map<String, dynamic>> _messages;
  var _lastId = 0;

  Page._(this._socket)
    : _messages = _socket
          .map((message) => jsonDecode(message as String) as Map<String, dynamic>)
          .asBroadcastStream();

  static Future<Page> connect(Uri control) async {
    final client = HttpClient();
    final request = await client.getUrl(control.replace(scheme: "http", path: "/json"));
    final response = await (await request.close()).transform(utf8.decoder).join();
    client.close();

    final targets = (jsonDecode(response) as List).cast<Map<String, dynamic>>();
    final page = targets.firstWhere((target) => target["type"] == "page");

    return Page._(await WebSocket.connect(page["webSocketDebuggerUrl"] as String));
  }

  Future<void> open(String address) => _send("Page.navigate", {"url": address});

  /// Waits until [condition], in JavaScript, is true.
  Future<bool> waitFor(String condition) async {
    final end = DateTime.now().add(const Duration(seconds: maxStartSeconds));

    while (DateTime.now().isBefore(end)) {
      final answer = await _send("Runtime.evaluate", {
        "expression": condition,
        "awaitPromise": true,
      }).timeout(end.difference(DateTime.now()), onTimeout: () => const {});

      if (answer case {"result": {"result": {"value": true}}}) return true;
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }

    return false;
  }

  Future<Map<String, dynamic>> _send(String method, Map<String, Object> parameters) {
    final id = ++_lastId;
    final answer = _messages.firstWhere((message) => message["id"] == id);
    _socket.add(jsonEncode({"id": id, "method": method, "params": parameters}));

    return answer;
  }
}

/// Chrome keeps the database in a normal file of its profile, where SQLite writes the definition of
/// the tables as text.
bool hasTables(Directory profile) =>
    Directory("${profile.path}/Default/File System")
        .listSync(recursive: true)
        .whereType<File>()
        .map((file) => latin1.decode(file.readAsBytesSync()))
        .any(RegExp("CREATE TABLE.*list_properties").hasMatch);
