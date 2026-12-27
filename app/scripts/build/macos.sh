#!/usr/bin/env bash
# Disk image for macOS
source "$(dirname "$0")/common.sh"

apple/set_channel.sh "$ULIDO_CHANNEL"
flutter build macos --release

image=$(mktemp -d)
trap 'rm -rf "$image"' EXIT
ditto build/macos/Build/Products/Release/ulido.app "$image/$name.app"
ln -s /Applications "$image/Applications"
hdiutil create -volname "$name" -srcfolder "$image" -format UDZO "dist/$name-macos.dmg"
