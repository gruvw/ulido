#!/usr/bin/env bash

# Copyright © 2023 Ulido contributors, https://ulido.org
# Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

source "$(dirname "$0")/common.sh"

# --no-web-resources-cdn: otherwise the application downloads its engine and a font from Google at startup
flutter build web --release --no-web-resources-cdn --dart-define=ULIDO_NAME="$title"

# .bak: macOS and Linux do not have the same sed, this is the only way that works on both
sed -i.bak "s/Ulido Dev/$title/" build/web/{index.html,manifest.json}
rm build/web/*.bak

# the icons are the ones of dev and beta by default
if [ "$ULIDO_CHANNEL" = "release" ]; then
  cp build/web/icons_release/* build/web/icons
fi
rm -r build/web/icons_release

folder=$(mktemp -d)
trap 'rm -rf "$folder"' EXIT
cp -r build/web "$folder/$name-web"
tar -czf "dist/$name-web.tar.gz" -C "$folder" "$name-web"
