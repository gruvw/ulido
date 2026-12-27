#!/usr/bin/env bash
# AppImage and archive for Linux
source "$(dirname "$0")/common.sh"

# the machines of GitHub do not have these packages
if [ -n "${GITHUB_ACTIONS:-}" ]; then
  sudo apt-get update
  sudo apt-get install -y clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev desktop-file-utils
fi

flutter build linux --release
linux/build_appimage.sh "dist/$name-linux-x64.AppImage"
tar -czf "dist/$name-linux-x64.tar.gz" --transform "s,^bundle,$name," -C build/linux/x64/release bundle
