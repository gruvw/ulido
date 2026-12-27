# shellcheck shell=bash disable=SC2034
# Start of the build script of each platform, not to be run by itself
# usage, from anywhere: ULIDO_CHANNEL=<dev|beta|release> app/scripts/build/<platform>.sh (dev by default)
# the result is in app/dist, never signed with the private keys
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/../.."

export ULIDO_CHANNEL=${ULIDO_CHANNEL:-dev}

case "$ULIDO_CHANNEL" in
  dev | beta) name="Ulido-$ULIDO_CHANNEL" ;;
  release) name="Ulido" ;;
  *) echo "Unknown channel: $ULIDO_CHANNEL" >&2 && exit 1 ;;
esac

rm -rf dist
mkdir dist
