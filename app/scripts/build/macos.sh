#!/usr/bin/env bash

# Copyright © 2023 Ulido contributors, https://ulido.org
# Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

source "$(dirname "$0")/common.sh"

flutter build macos --release --dart-define=ULIDO_NAME="$title"

image=$(mktemp -d)
trap 'rm -rf "$image"' EXIT
ditto build/macos/Build/Products/Release/ulido.app "$image/$name.app"
ln -s /Applications "$image/Applications"
hdiutil create -volname "$name" -srcfolder "$image" -format UDZO "dist/$name-macos.dmg"
