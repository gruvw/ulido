// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

/// Tests a local build of the web app in Chrome, used by launch_test/web.sh, or only starts a server
/// to try it by hand.
///
/// Usage: `dart app/scripts/launch_test/web.dart [--serve] <folder of the web app>`
library;

import "dart:async";
import "dart:convert";
import "dart:io";

/// The same as online: the browsers refuse some files without their type, such as the code.
const contentTypes = {
  "html": "text/html",
  "js": "text/javascript",
  "json": "application/json",
  "png": "image/png",
  "svg": "image/svg+xml",
  "wasm": "application/wasm",
  "woff2": "font/woff2",
};

const maxStartSeconds = 90;
const checkInterval = Duration(milliseconds: 500);

const usage = """
Usage: dart app/scripts/launch_test/web.dart [--serve] <folder of the web app>

--serve  only start a server, to open the application in any browser""";

/// Saved with the application, so only typed without a connection.
const emojis = (font: "notocoloremoji", text: "🍎");

/// Some of the fonts of web_dependencies.dart, with a text typed to save them, and another one typed
/// without a connection. The Chinese and the Korean ones are cut into many files.
const languages = {
  "notosanssc": ("日", "語"),
  "notosanskr": ("한", "글"),
  "notosansarabic": ("م", "ح"),
  "notosans": ("न", "म"),
  "notosansthai": ("ไ", "ท"),
};

Future<void> main(List<String> arguments) async {
  final bool isManual;
  switch (arguments) {
    case ["--serve", _]:
      isManual = true;
    case [final folder] when !folder.startsWith("--"):
      isManual = false;
    default:
      stderr.writeln(usage);
      exitCode = 64; // wrong usage of a command
      return;
  }

  final firstFontDisplayed = Completer<void>();
  if (isManual) firstFontDisplayed.complete();
  final server = await serve(arguments.last, serviceWorkerAllowed: firstFontDisplayed.future);
  final address = "http://${server.address.host}:${server.port}";
  if (isManual) {
    stdout.writeln("Open $address (Ctrl+C to stop the server)");
    return; // the server keeps the program running
  }

  final profile = Directory.systemTemp.createTempSync();

  final chrome = await Process.start(
    Platform.environment["CHROME_EXECUTABLE"] ?? "google-chrome",
    [
      "--headless=new",
      "--no-first-run",
      "--user-data-dir=${profile.path}",
      "--remote-debugging-port=0", // any free port, given in the output
      // no other site can be reached, as the application must not need any
      "--host-resolver-rules=MAP * ~NOTFOUND, EXCLUDE ${server.address.host}",
      address,
    ],
  );

  final control = await controlAddress(chrome);
  final page = await Page.connect(control);

  final errors = [
    ?await test(page, server, address, profile, firstFontDisplayed),
    for (final problem in page.consoleProblems) "In the console of the browser: $problem",
  ];
  if (errors.isEmpty) {
    stdout.writeln("The application starts, with and without a connection");
  } else {
    errors.forEach(stderr.writeln);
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
Future<String?> test(
  Page page,
  HttpServer server,
  String address,
  Directory profile,
  Completer<void> firstFontDisplayed,
) async {
  // without any account in the database, the application goes to the page to create one
  final firstPage = "$address/authenticate";

  if (!await page.waitFor("location.href === '$firstPage'")) {
    return "The application did not load its database";
  }
  if (!hasTables(profile)) return "The application did not create its tables";

  // on the first visit, a font can be displayed before the service worker is ready to save it
  final [firstText, ...otherTexts] = [for (final (text, _) in languages.values) text];
  if (!await typeName(page, firstText)) return "The name of the account can not be typed";
  if (!await page.waitFor(isLoaded("$address/fonts/${languages.keys.first}/"))) {
    return "The application did not display the font ${languages.keys.first}";
  }
  firstFontDisplayed.complete();

  if (!await page.waitFor("navigator.serviceWorker.ready.then(() => true)")) {
    return "The application did not save its files to work without a connection";
  }

  if (!await page.waitFor("navigator.serviceWorker.controller !== null")) {
    return "The saved files are not used";
  }
  await page.type(otherTexts.join());
  for (final font in languages.keys) {
    if (!await page.waitFor("""
      caches.open("fonts").then((cache) => cache.keys())
        .then((files) => files.some(({ url }) => url.startsWith("$address/fonts/$font/")))
    """)) {
      return "The application did not save the font $font";
    }
  }

  await server.close(force: true);
  // a new page: the address is already the one expected
  await page.open("about:blank");
  await page.open(address);

  if (!await page.waitFor("location.href === '$firstPage'")) {
    return "The application does not start without a connection";
  }

  if (!await typeName(
    page,
    "${emojis.text}${[for (final (_, text) in languages.values) text].join()}",
  )) {
    return "The name of the account can not be typed without a connection";
  }
  for (final font in [emojis.font, ...languages.keys]) {
    if (!await page.waitFor(isLoaded("$address/fonts/$font/"))) {
      return "The application does not find the font $font without a connection";
    }
  }

  return null;
}

/// JavaScript that is true once a file of this folder was loaded by the page.
String isLoaded(String folder) =>
    """
      performance.getEntriesByType("resource").some(({ name, responseStatus }) =>
        name.startsWith("$folder") && responseStatus === 200)
    """;

/// Types in the name of the account, on the first page. Returns whether it was possible.
Future<bool> typeName(Page page, String text) async {
  // Flutter draws everything itself: the page only has buttons and fields for the screen readers,
  // once this hidden element is clicked
  await page.waitFor(click("flt-semantics-placeholder"));

  // the welcome message
  const message = "flt-semantics[role=dialog]";
  await page.waitFor(click("$message flt-semantics[role=button]"));
  await page.waitFor("document.querySelector('$message') === null");

  // Flutter writes the default name once the field is selected, it would replace a text typed before
  const field = "flt-semantics input"; // not the hidden one that Flutter adds
  if (!await page.waitFor("${click(field)} && document.querySelector('$field').value !== ''")) {
    return false;
  }
  await page.type(text);

  return true;
}

/// JavaScript that is true once the element exists, and was clicked.
String click(String selector) =>
    "(() => { const element = document.querySelector('$selector'); "
    "element?.focus(); element?.click(); return element !== null; })()";

Future<HttpServer> serve(String folder, {required Future<void> serviceWorkerAllowed}) async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);

  // the ones of the real address, the browser chooses the storage of the database with them
  final headers = [
    for (final line in File("$folder/_headers").readAsLinesSync())
      if (line.startsWith("  ")) line.trim().split(": "),
  ];

  server.listen((request) async {
    var path = request.uri.pathSegments.join("/");
    // like Cloudflare, see cloudflare/wrangler.jsonc
    if (!File("$folder/$path").existsSync()) path = "index.html";
    if (path == "service_worker.js") await serviceWorkerAllowed;

    final response = request.response;
    for (final [name, value] in headers) {
      response.headers.set(name, value);
    }

    final type = contentTypes[path.split(".").last];
    if (type != null) response.headers.contentType = ContentType.parse(type);

    await response.addStream(File("$folder/$path").openRead());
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

  /// Warnings and errors of the page and of its workers.
  final consoleProblems = <String>{};

  Page._(this._socket)
    : _messages = _socket
          .map((message) => jsonDecode(message as String) as Map<String, dynamic>)
          .asBroadcastStream() {
    _messages.listen(_readConsole);
  }

  static Future<Page> connect(Uri control) async {
    final client = HttpClient();
    final request = await client.getUrl(control.replace(scheme: "http", path: "/json"));
    final response = await (await request.close()).transform(utf8.decoder).join();
    client.close();

    final targets = (jsonDecode(response) as List).cast<Map<String, dynamic>>();
    final page = targets.firstWhere((target) => target["type"] == "page");

    final result = Page._(await WebSocket.connect(page["webSocketDebuggerUrl"] as String));
    await result._enableConsole();
    await result._send("Target.setAutoAttach", {
      "autoAttach": true,
      "waitForDebuggerOnStart": false,
      "flatten": true, // gives the messages of the workers here, with their session
    });

    return result;
  }

  Future<void> _enableConsole([String? session]) async {
    await _send("Runtime.enable", {}, session); // what the code writes, and its exceptions
    await _send("Log.enable", {}, session); // what the browser writes
  }

  void _readConsole(Map<String, dynamic> message) {
    switch (message) {
      case {"method": "Target.attachedToTarget", "params": {"sessionId": final String worker}}:
        unawaited(_enableConsole(worker));
      case {
            "method": "Log.entryAdded",
            "params": {
              "entry": {
                "level": "warning" || "error",
                "source": final String source,
                "text": final String text,
              },
            },
          }
          when source != "rendering": // only about the graphics card, often missing where this runs
        consoleProblems.add(text);
      case {
        "method": "Runtime.consoleAPICalled",
        "params": {"type": "warning" || "error" || "assert", "args": final List<dynamic> values},
      }:
        consoleProblems.add(
          [
            for (final value in values.cast<Map<String, dynamic>>())
              value["value"] ?? value["description"],
          ].join(" "),
        );
      case {
        "method": "Runtime.exceptionThrown",
        "params": {"exceptionDetails": final Map<String, dynamic> details},
      }:
        final exception = details["exception"] as Map<String, dynamic>?;
        consoleProblems.add("${details["text"]} ${exception?["description"] ?? ""}");
    }
  }

  Future<void> open(String address) => _send("Page.navigate", {"url": address});

  Future<void> type(String text) => _send("Input.insertText", {"text": text});

  /// Waits until [condition], in JavaScript, is true.
  Future<bool> waitFor(String condition) async {
    final end = DateTime.now().add(const Duration(seconds: maxStartSeconds));

    while (DateTime.now().isBefore(end)) {
      final answer = await _send("Runtime.evaluate", {
        "expression": condition,
        "awaitPromise": true,
      }).timeout(end.difference(DateTime.now()), onTimeout: () => const {});

      if (answer case {"result": {"result": {"value": true}}}) return true;
      await Future<void>.delayed(checkInterval);
    }

    return false;
  }

  Future<Map<String, dynamic>> _send(
    String method,
    Map<String, Object> parameters, [
    String? session,
  ]) {
    final id = ++_lastId;
    final answer = _messages.firstWhere((message) => message["id"] == id);
    _socket.add(
      jsonEncode({"id": id, "method": method, "params": parameters, "sessionId": ?session}),
    );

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
