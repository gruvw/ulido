#!/usr/bin/env bash

# Copyright © 2023 Ulido contributors, https://ulido.org
# Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

source "$(dirname "$0")/common.sh"
source "$(dirname "$0")/../channel.sh"

container="$HOME/Library/Containers/$id"
# macOS can ask for the permission to read it, as it belongs to another application
is_ready() { has_tables "$container/Data/Library/Application Support/$id/ulido.sqlite"; }

# the test uses the real folder of the data, don't run if someone already uses this channel
check_unused "$container"

folder=$(mktemp -d)
trap 'rm -rf "$folder"' EXIT

hdiutil attach "dist/$name-macos.dmg" -nobrowse -readonly -mountpoint "$folder/image"
ditto "$folder/image/$name.app" "$folder/$name.app"
hdiutil detach "$folder/image"

check_start "$folder/$name.app/Contents/MacOS/ulido"
