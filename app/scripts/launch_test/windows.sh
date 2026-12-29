#!/usr/bin/env bash

# Copyright © 2023 Ulido contributors, https://ulido.org
# Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

source "$(dirname "$0")/common.sh"
source "$(dirname "$0")/../channel.sh"

folder=$(mktemp -d)
trap 'rm -rf "$folder"' EXIT

data="$(cygpath "$APPDATA")/org.ulido/$title"
is_ready() { has_tables "$data/ulido.sqlite"; }

# the test deletes the data, don't run if someone already uses this channel
check_unused "$data"

7z x -bso0 -o"$(cygpath -w "$folder")" "dist/$name-windows-x64.zip"
check_start "$folder/$name/ulido.exe"
rm -r "$data"

# without it, Git Bash would convert the options to paths
MSYS_NO_PATHCONV=1 "dist/$name-windows-x64.exe" /VERYSILENT /SUPPRESSMSGBOXES /NORESTART
check_start "$(cygpath "$LOCALAPPDATA")/Programs/$title/ulido.exe"
