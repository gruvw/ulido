// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

/// Generates the images of the logo: the icons of all the platforms, and the ones of the website.
///
/// The default icons are the ones of dev and beta. The release has its own, with the reversed
/// colors, in the files and folders with "release" in their name.
///
/// Usage: `dart tools/generate_icons.dart --write`
///
/// Needs resvg and oxipng. The splash screens are then made from these images, by running from app/:
/// `dart run flutter_native_splash:create`
library;

import "dart:convert";
import "dart:io";
import "dart:typed_data";

final app = Directory.fromUri(Platform.script.resolve("../app")).path;
final website = Directory.fromUri(Platform.script.resolve("../website/public")).path;
final launcher = "$app/assets/icons/launcher";

// the same colors as the application (ui_colors.dart) and the website (style.css)
const light = "#f5f5f5";
const dark = "#212121";

/// Leaves margins around the logo, for the systems that crop the icon into any shape.
const croppableScale = 0.68;

const largeIconSize = 1024;
const windowsIconSize = 256;
const webIconSizes = [192, 512];

const androidIconSize = 48;
const androidForegroundSize = 108;

/// The Android sizes above are the ones of mdpi, the other densities are compared to it.
const androidDensities = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4};

const usage = """
Usage: dart tools/generate_icons.dart <option>

--write  draw all the images again, and replace the current ones""";

void main(List<String> arguments) {
  if (arguments case ["--write"]) {
    writeImages();
  } else {
    stderr.writeln(usage);
    exitCode = 64; // wrong usage of a command
  }
}

void writeImages() {
  generateIcons(isRelease: false);
  generateIcons(isRelease: true);

  // for the splash screens, the same for all the channels
  writePng("$launcher/ulido_foreground.png", largeIconSize, drawIcon(light, croppableScale));

  writeWebsiteImages();
}

void generateIcons({required bool isRelease}) {
  final (color, background) = isRelease ? (light, dark) : (dark, light);

  final filled = '<rect width="512" height="512" fill="$background"/>';
  // with the shape and the margins expected on macOS
  final rounded = '<rect x="50" y="50" width="412" height="412" rx="93" fill="$background"/>';
  // does not follow the theme of the browser: the colors tell which one is the release
  final tab = '<rect width="512" height="512" rx="102" fill="$background"/>';

  final squareIcon = drawIcon(color, 1, filled);
  final roundedIcon = drawIcon(color, 0.8, rounded);
  final maskableIcon = drawIcon(color, croppableScale, filled);
  final foreground = drawIcon(color, croppableScale);

  final folder = "$launcher/${isRelease ? "release" : "default"}";
  writePng("$folder/ulido.png", largeIconSize, squareIcon);
  writePng("$folder/ulido_rounded.png", largeIconSize, roundedIcon);

  final android = "$app/android/app/src/${isRelease ? "icons_release" : "main"}/res";
  for (final MapEntry(key: density, value: scale) in androidDensities.entries) {
    final drawable = "$android/drawable-$density";
    final foregroundSize = (androidForegroundSize * scale).round();

    writePng(
      "$android/mipmap-$density/launcher_icon.png",
      (androidIconSize * scale).round(),
      squareIcon,
    );
    writePng("$drawable/ic_launcher_foreground.png", foregroundSize, foreground);
    // the release does not have its own, as it would be the same: Android only uses its shape
    if (!isRelease) {
      writePng("$drawable/ic_launcher_monochrome.png", foregroundSize, foreground);
    }
  }

  final iconSet = "Runner/Assets.xcassets/AppIcon${isRelease ? "Release" : ""}.appiconset";
  writeAppleIcons("$app/ios/$iconSet", squareIcon);
  writeAppleIcons("$app/macos/$iconSet", roundedIcon);

  final windowsIcon = "app_icon${isRelease ? "_release" : ""}.ico";
  writeIco("$app/windows/runner/resources/$windowsIcon", windowsIconSize, squareIcon);

  // build/web.sh uses the second folder for the release
  final web = "$app/web/icons${isRelease ? "_release" : ""}";
  for (final size in webIconSizes) {
    writePng("$web/Icon-$size.png", size, squareIcon);
    writePng("$web/Icon-maskable-$size.png", size, maskableIcon);
  }
  File("$web/favicon.svg").writeAsStringSync("${drawIcon(color, 1, tab)}\n");
}

void writeAppleIcons(String folder, String svg) {
  final contents = jsonDecode(File("$folder/Contents.json").readAsStringSync()) as Map;

  for (final icon in (contents["images"] as List).cast<Map<String, dynamic>>()) {
    final size = double.parse((icon["size"] as String).split("x").first);
    final scale = int.parse((icon["scale"] as String).split("x").first);

    writePng("$folder/${icon["filename"]}", (size * scale).round(), svg);
  }
}

void writeWebsiteImages() {
  const viewBox = 'viewBox="85 84 352 352"';
  final logo = drawLogo(light);

  File("$website/logo.svg").writeAsStringSync(
    '<svg xmlns="http://www.w3.org/2000/svg" $viewBox>$logo</svg>\n',
  );

  render(
    "$website/social.png",
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1200 630">'
        '<rect width="1200" height="630" fill="$dark"/>'
        '<svg x="202" y="165" width="300" height="300" $viewBox>$logo</svg>'
        '<g fill="$light" font-family="Inter" font-weight="600" font-size="118" letter-spacing="-3">'
        '<text x="572" y="300">You list.</text><text x="572" y="435">You do.</text></g></svg>',
    [
      "--skip-system-fonts",
      "--use-font-file",
      "$app/assets/fonts/inter/Inter-SemiBold.ttf",
    ],
  );
}

String drawLogo(String color) =>
    '<g fill="none" stroke-linecap="round" stroke-linejoin="round" stroke="$color">'
    '<path stroke-width="46" d="M118 122V262a138 138 0 0 0 276 0V244"/>'
    '<path stroke-width="62" d="M206 206L262 262L396 128"/>'
    "</g>";

/// The center of the logo is not the one of its drawing: it is moved to be exactly in the middle.
String drawIcon(String color, num scale, [String background = ""]) =>
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512">'
    "$background"
    '<g transform="translate(256 256) scale($scale) translate(-261 -260)">'
    "${drawLogo(color)}</g></svg>";

void writePng(String path, int size, String svg) {
  render(path, svg, ["--width", "$size", "--height", "$size"]);

  // also removes the transparency of the images that do not use it, not allowed on iOS
  run("oxipng", ["--quiet", "--ng", "--np", "--nb", path]);
}

void writeIco(String path, int size, String svg) {
  render(path, svg, ["--width", "$size", "--height", "$size"]);
  final image = File(path).readAsBytesSync();

  // see https://en.wikipedia.org/wiki/ICO_(file_format), the empty values are 0
  const headerSize = 22;
  final header = ByteData(headerSize)
    ..setUint16(2, 1, Endian.little) // icon
    ..setUint16(4, 1, Endian.little) // number of images
    ..setUint8(6, size % 256) // width, 0 means 256
    ..setUint8(7, size % 256) // height
    ..setUint16(10, 1, Endian.little) // color planes
    ..setUint16(12, 32, Endian.little) // bits per pixel
    ..setUint32(14, image.length, Endian.little)
    ..setUint32(18, headerSize, Endian.little); // where the image starts

  File(path).writeAsBytesSync([...header.buffer.asUint8List(), ...image]);
}

void render(String path, String svg, List<String> options) {
  final folder = Directory.systemTemp.createTempSync();
  final source = File("${folder.path}/image.svg")..writeAsStringSync(svg);

  File(path).parent.createSync(recursive: true);
  run("resvg", [...options, source.path, path]);

  folder.deleteSync(recursive: true);
}

void run(String command, List<String> arguments) {
  final result = Process.runSync(command, arguments);

  if (result.exitCode != 0) {
    throw ProcessException(command, arguments, "${result.stderr}", result.exitCode);
  }
}
