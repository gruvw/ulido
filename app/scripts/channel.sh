# shellcheck shell=bash disable=SC2034 # unused variables: used by other scripts

# Copyright © 2023 Ulido contributors, https://ulido.org
# Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

# Channel of the application, for the other scripts, not to be run by itself
# The only place with the names and the ids, the platforms only know the ones of dev, as default values
# Usage, from anywhere: ULIDO_CHANNEL=<dev|beta|release> app/scripts/<build|launch_test>/<platform>.sh (dev by default)

set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

export ULIDO_CHANNEL=${ULIDO_CHANNEL:-dev}

case "$ULIDO_CHANNEL" in
  dev) name="Ulido-dev" title="Ulido Dev" id="org.ulido.dev" ;;
  beta) name="Ulido-beta" title="Ulido Beta" id="org.ulido.beta" ;;
  release) name="Ulido" title="Ulido" id="org.ulido" ;;
  *) echo "Unknown channel: $ULIDO_CHANNEL" >&2 && exit 1 ;;
esac
