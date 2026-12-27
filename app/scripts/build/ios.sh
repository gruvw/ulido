#!/usr/bin/env bash
# Application for iOS, not signed: it has to be signed with an Apple developer account to be installed
source "$(dirname "$0")/common.sh"

apple/set_channel.sh "$ULIDO_CHANNEL"
flutter build ios --release --no-codesign

package=$(mktemp -d)
trap 'rm -rf "$package"' EXIT
mkdir "$package/Payload"
ditto build/ios/iphoneos/Runner.app "$package/Payload/Runner.app"
output="$PWD/dist/$name-ios-unsigned.ipa"
(cd "$package" && zip -qry "$output" Payload)
