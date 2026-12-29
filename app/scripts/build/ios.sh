#!/usr/bin/env bash

# Copyright © 2023 Ulido contributors, https://ulido.org
# Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

# Not signed: it has to be signed with an Apple developer account to be installed

source "$(dirname "$0")/common.sh"

flutter build ios --release --no-codesign --dart-define=ULIDO_NAME="$title"

# there is no launch test on iOS: at least check that Xcode used the right channel
built_id=$(plutil -extract CFBundleIdentifier raw build/ios/iphoneos/Runner.app/Info.plist)
if [ "$built_id" != "$id" ]; then echo "The id is $built_id instead of $id" >&2; exit 1; fi

package=$(mktemp -d)
trap 'rm -rf "$package"' EXIT
mkdir "$package/Payload"
ditto build/ios/iphoneos/Runner.app "$package/Payload/Runner.app"
output="$PWD/dist/$name-ios-unsigned.ipa"
(cd "$package" && zip -qry "$output" Payload)
