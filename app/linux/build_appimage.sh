#!/usr/bin/env bash
# Packages the Linux application as an AppImage, a single file that runs on most distributions
# usage, from app: flutter build linux --release, then linux/build_appimage.sh <output>
# the channel is the one of ULIDO_CHANNEL, see "Channels" in README.md
set -euo pipefail

output=$1
channel=${ULIDO_CHANNEL:-dev}

case "$channel" in
  dev) id="org.ulido.dev" name="Dev Ulido" ;;
  beta) id="org.ulido.beta" name="Beta Ulido" ;;
  release) id="org.ulido" name="Ulido" ;;
  *) echo "Unknown channel: $channel" >&2 && exit 1 ;;
esac

folder=$(mktemp -d)
trap 'rm -rf "$folder"' EXIT

# download <url> <sha256>: exact versions, they end up in what the users run
download() {
  local file
  file="$folder/$(basename "$1")"
  curl -fsSL --retry 3 -o "$file" "$1"
  echo "$2  $file" | sha256sum --check --quiet
  chmod +x "$file"
}

download "https://github.com/AppImage/appimagetool/releases/download/1.9.1/appimagetool-x86_64.AppImage" \
  ed4ce84f0d9caff66f50bcca6ff6f35aae54ce8135408b3fa33abfc3cb384eb0
download "https://github.com/AppImage/type2-runtime/releases/download/20251108/runtime-x86_64" \
  2fca8b443c92510f1483a883f60061ad09b46b978b2631c807cd873a47ec260d

app="$folder/AppDir"
cp -r build/linux/x64/release/bundle "$app"
cp assets/icons/launcher/ulido_macos.png "$app/$id.png"
ln -s ulido "$app/AppRun"

cat > "$app/$id.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=$name
Comment=Manage your lists
Exec=ulido
Icon=$id
StartupWMClass=$id
Categories=Utility;
EOF

mkdir -p "$(dirname "$output")"
ARCH=x86_64 "$folder/appimagetool-x86_64.AppImage" --appimage-extract-and-run \
  --no-appstream --runtime-file "$folder/runtime-x86_64" "$app" "$output"
