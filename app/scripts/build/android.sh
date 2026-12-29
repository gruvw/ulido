#!/usr/bin/env bash

# Copyright © 2023 Ulido contributors, https://ulido.org
# Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

# The beta and release channels are not signed here, but by the workflows

source "$(dirname "$0")/common.sh"

flutter build apk --release --dart-define=ULIDO_NAME="$title"
cp build/app/outputs/flutter-apk/app-release.apk "dist/$name.apk"
