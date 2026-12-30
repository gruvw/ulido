#!/usr/bin/env bash

# Copyright © 2023 Ulido contributors, https://ulido.org
# Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

source "$(dirname "$0")/common.sh"

dart scripts/web_dependencies.dart --install

# without --no-web-resources-cdn, the application would download its engine and a font from Google
flutter build web --release --no-web-resources-cdn "${dart_defines[@]}"

# Flutter has several engines, only this one is used, see web/flutter_bootstrap.js
mv build/web/canvaskit build/web/engines
mkdir build/web/canvaskit
mv build/web/engines/canvaskit.{js,wasm} build/web/canvaskit
rm -r build/web/engines
# never requested: flutter_bootstrap.js already contains flutter.js, and service_worker.js is ours
rm -f build/web/{flutter.js,flutter.js.map,flutter_service_worker.js}

# set the correct application title
# .bak: macOS and Linux do not have the same sed, this works on both
sed -i.bak "s/Ulido Dev/$title/" build/web/{index.html,manifest.json}
rm build/web/*.bak

# the icons are the ones of dev and beta by default
if [ "$ULIDO_CHANNEL" = "release" ]; then
  cp build/web/icons_release/* build/web/icons
fi
rm -r build/web/icons_release

# last, as it reads all the files
dart scripts/build/service_worker.dart build/web

folder=$(mktemp -d)
trap 'rm -rf "$folder"' EXIT
cp -r build/web "$folder/$name-web"
tar -czf "dist/$name-web.tar.gz" -C "$folder" "$name-web"
