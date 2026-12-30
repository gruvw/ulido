# shellcheck shell=bash disable=SC2034 # unused variables: used by other scripts

# Copyright © 2023 Ulido contributors, https://ulido.org
# Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

# Start of the build script of each platform, not to be run by itself
# The result is in app/dist/, never signed with the private keys

source "$(dirname "${BASH_SOURCE[0]}")/../channel.sh"

rm -rf dist
mkdir dist

# read by all the platforms, dev by default
export ULIDO_ID="$id" ULIDO_NAME="$title"

# read by BuildOptions
# the commit is empty if the code was downloaded as an archive: it does not have the history of git
dart_defines=(
  --dart-define=ULIDO_NAME="$title"
  --dart-define=ULIDO_CHANNEL="$ULIDO_CHANNEL"
  --dart-define=ULIDO_COMMIT="$(git rev-parse --short HEAD 2> /dev/null || true)"
)

# for iOS and macOS, Flutter passes the variables that start with FLUTTER_XCODE_ to Xcode, without this prefix
export FLUTTER_XCODE_ULIDO_ID="$id" FLUTTER_XCODE_ULIDO_NAME="$title"
if [ "$ULIDO_CHANNEL" = "release" ]; then export FLUTTER_XCODE_ULIDO_ICON="AppIconRelease"; fi
