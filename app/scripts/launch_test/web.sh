#!/usr/bin/env bash

# Copyright © 2023 Ulido contributors, https://ulido.org
# Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

source "$(dirname "$0")/../channel.sh"

folder=$(mktemp -d)
trap 'rm -rf "$folder"' EXIT
tar -xzf "dist/$name-web.tar.gz" -C "$folder"

# build/web.sh replaces the name of dev
grep -q "\"name\": \"$title\"" "$folder/$name-web/manifest.json" || { echo "The name is not \"$title\"" >&2; exit 1; }

dart scripts/launch_test/web.dart "$folder/$name-web"
