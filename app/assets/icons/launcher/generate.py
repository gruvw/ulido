#!/usr/bin/env python3
"""Generates the images of the logo, used by flutter_launcher_icons, flutter_native_splash and the website.

usage: nix shell nixpkgs#resvg nixpkgs#python3 -c python3 assets/icons/launcher/generate.py
then:  dart run flutter_launcher_icons && dart run flutter_native_splash:create
"""

import pathlib
import subprocess

FOLDER = pathlib.Path(__file__).parent
APP = FOLDER.parents[2]
WEBSITE = APP.parent / "website" / "public"

# the same colors as the application (ui_colors.dart) and the website (style.css)
LIGHT = "#f5f5f5"
DARK = "#212121"

# center of the logo in its 512x512 drawing, used to align it exactly
CENTER = (261, 260)
STYLE = 'fill="none" stroke-linecap="round" stroke-linejoin="round"'


def logo(stroke: str) -> str:
    return (
        f'<g {STYLE} {stroke}>'
        '<path stroke-width="46" d="M118 122V262a138 138 0 0 0 276 0V244"/>'
        '<path stroke-width="62" d="M206 206L262 262L396 128"/>'
        "</g>"
    )


LIGHT_LOGO = logo(f'stroke="{LIGHT}"')
FAVICON_LOGO = logo('class="logo"')


def image(scale: float, background: str = "") -> str:
    """The light logo in a 512x512 square, at its natural size if scale is 1."""
    x, y = CENTER
    return (
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512">'
        f"{background}"
        f'<g transform="translate(256 256) scale({scale}) translate({-x} {-y})">'
        f"{LIGHT_LOGO}</g></svg>"
    )


def png(name: str, size: int, svg: str) -> None:
    subprocess.run(
        ["resvg", "-w", str(size), "-h", str(size), "-", str(FOLDER / name)],
        input=svg.encode(),
        check=True,
        stderr=subprocess.DEVNULL,
    )


BACKGROUND = f'<rect width="512" height="512" fill="{DARK}"/>'

# square icon, for iOS and Windows
png("ulido.png", 1024, image(1, BACKGROUND))
# with margins, as the system crops it into any shape: Android, web and splash screens
png("ulido_foreground.png", 1024, image(0.68))
png("ulido_maskable.png", 1024, image(0.68, BACKGROUND))
# with the rounded shape and the margins expected on macOS
png(
    "ulido_macos.png",
    1024,
    image(0.8, f'<rect x="50" y="50" width="412" height="412" rx="93" fill="{DARK}"/>'),
)

# browser tab, dark or light depending on the theme
(FOLDER / "ulido_favicon.svg").write_text(
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="85 84 352 352">\n'
    f"<style>.logo {{ stroke: {DARK}; }} @media (prefers-color-scheme: dark) {{ .logo {{ stroke: {LIGHT}; }} }}</style>\n"
    f"{FAVICON_LOGO}\n"
    "</svg>\n"
)

# website: logo of its header, and image shown when a link to it is shared
(WEBSITE / "logo.svg").write_text(
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="85 84 352 352">'
    f"{LIGHT_LOGO}</svg>\n"
)
subprocess.run(
    [
        "resvg",
        "--skip-system-fonts",
        "--use-font-file",
        str(APP / "assets/fonts/inter/Inter-SemiBold.ttf"),
        "-",
        str(WEBSITE / "social.png"),
    ],
    input=(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1200 630">'
        f'<rect width="1200" height="630" fill="{DARK}"/>'
        '<svg x="202" y="165" width="300" height="300" viewBox="85 84 352 352">'
        f"{LIGHT_LOGO}</svg>"
        f'<g fill="{LIGHT}" font-family="Inter" font-weight="600" font-size="118" letter-spacing="-3">'
        '<text x="572" y="300">You list.</text><text x="572" y="435">You do.</text></g></svg>'
    ).encode(),
    check=True,
)
