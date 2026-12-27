#!/usr/bin/env bash
# Sets the channel of the application to build for iOS and macOS, see "Channels" in README.md
# usage: apple/set_channel.sh <dev|beta|release>
set -euo pipefail

case "$1" in
  dev) suffix=".dev" name="Dev Ulido" ;;
  beta) suffix=".beta" name="Beta Ulido" ;;
  release) suffix="" name="Ulido" ;;
  *) echo "Unknown channel: $1" >&2 && exit 1 ;;
esac

cat > "$(dirname "$0")/Channel.xcconfig" <<EOF
ULIDO_ID_SUFFIX = $suffix
ULIDO_NAME = $name
EOF
