#!/usr/bin/env bash

# Copyright © 2023 Ulido contributors, https://ulido.org
# Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

source "$(dirname "$0")/common.sh"

flutter build windows --release --dart-define=ULIDO_NAME="$title"

# the runtime of Visual C++ is not installed on all computers, CMake has to add it
ls build/windows/x64/runner/Release/{msvcp140,vcruntime140,vcruntime140_1}.dll

iscc windows/installer.iss
mv dist/installer.exe "dist/$name-windows-x64.exe"

folder=$(mktemp -d)
trap 'rm -rf "$folder"' EXIT
cp -r build/windows/x64/runner/Release "$folder/$name"
output="$PWD/dist/$name-windows-x64.zip"
(cd "$folder" && 7z a -bso0 "$output" "$name")
