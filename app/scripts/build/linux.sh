#!/usr/bin/env bash

# Copyright © 2023 Ulido contributors, https://ulido.org
# Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

source "$(dirname "$0")/common.sh"

package=${name,,} # Debian does not accept capital letters

# the program that opens the AppImage: change its version and its two hashes together
runtime_version=20251108

# the processor of this computer, Flutter can not build for another one
machine=$(uname -m)
case "$machine" in
  x86_64)
    arch="x64" package_arch="amd64"
    runtime_sha256=2fca8b443c92510f1483a883f60061ad09b46b978b2631c807cd873a47ec260d
    ;;
  aarch64)
    arch="arm64" package_arch="arm64"
    runtime_sha256=00cbdfcf917cc6c0ff6d3347d59e0ca1f7f45a6df1a428a0d6d8a78664d87444
    ;;
  *) echo "Unknown processor: $machine" >&2 && exit 1 ;;
esac

# the machines of GitHub do not have these packages
if [ -n "${GITHUB_ACTIONS:-}" ]; then
  sudo apt-get update
  sudo apt-get install -y clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev squashfs-tools
fi

flutter build linux --release "${dart_defines[@]}"

bundle="build/linux/$arch/release/bundle"
output="dist/$name-linux-$arch"

folder=$(mktemp -d)
trap 'rm -rf "$folder"' EXIT

icon="assets/icons/launcher/default/ulido_rounded.png"
if [ "$ULIDO_CHANNEL" = "release" ]; then icon="assets/icons/launcher/release/ulido_rounded.png"; fi
desktop="$folder/$id.desktop"
cat > "$desktop" <<EOF
[Desktop Entry]
Type=Application
Name=$title
Comment=Simple lists that help you think
Exec=$package
Icon=$id
StartupWMClass=$id
Categories=Utility;
EOF

tar -czf "$output.tar.gz" --transform "s,^bundle,$name," -C "$(dirname "$bundle")" bundle

app="$folder/AppDir"
cp -r "$bundle" "$app"
cp "$icon" "$app/$id.png"
cp "$desktop" "$app"
ln -s "$id.png" "$app/.DirIcon"
ln -s ulido "$app/AppRun"

# an AppImage is the program that opens it (the runtime), followed by the compressed folder
# its version is fixed and verified, as it runs on the computers of the users
curl -fsSL --retry 3 -o "$output.AppImage" "https://github.com/AppImage/type2-runtime/releases/download/$runtime_version/runtime-$machine"
echo "$runtime_sha256  $output.AppImage" | sha256sum --check --quiet
mksquashfs "$app" "$folder/app.squashfs" -comp zstd -root-owned -quiet -no-progress
cat "$folder/app.squashfs" >> "$output.AppImage"
chmod +x "$output.AppImage"

full_version=$(sed -n "s/^version: //p" pubspec.yaml)
version=${full_version%+*}

# every beta has the same version: the date of the commit makes it newer than the one already installed
if [ "$ULIDO_CHANNEL" = "release" ]; then
  release=${full_version#*+}
else
  release=$(git log -1 --format=%ct)
fi

# read by linux/nfpm.yaml
export PACKAGE="$package" ARCH="$package_arch" VERSION="$version" RELEASE="$release" BUNDLE="$bundle" DESKTOP="$desktop" ICON="$icon"
for format in deb rpm; do
  go run github.com/goreleaser/nfpm/v2/cmd/nfpm@v2.49.2 package --config linux/nfpm.yaml --packager "$format" --target "$output.$format"
done
