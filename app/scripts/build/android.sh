#!/usr/bin/env bash
# APK for Android, not signed for the beta and release channels
source "$(dirname "$0")/common.sh"

flutter build apk --release
cp build/app/outputs/flutter-apk/app-release.apk "dist/$name.apk"
