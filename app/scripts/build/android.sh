#!/usr/bin/env bash

# Copyright © 2023 Ulido contributors, https://ulido.org
# Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

source "$(dirname "$0")/common.sh"

flutter build apk --release "${dart_defines[@]}"

# dev is signed with the throwaway key of the Android tools, the other channels by the workflows
suffix="-unsigned"
if [ "$ULIDO_CHANNEL" = "dev" ]; then suffix=""; fi
cp build/app/outputs/flutter-apk/app-release.apk "dist/$name$suffix.apk"
