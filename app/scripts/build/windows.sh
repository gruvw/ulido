#!/usr/bin/env bash
# Installer for Windows
source "$(dirname "$0")/common.sh"

flutter build windows --release

# the runtime of Visual C++ is not installed on all computers, CMake has to add it
ls build/windows/x64/runner/Release/{msvcp140,vcruntime140,vcruntime140_1}.dll

iscc windows/installer.iss
