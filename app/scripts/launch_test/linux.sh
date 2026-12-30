#!/usr/bin/env bash

# Copyright © 2023 Ulido contributors, https://ulido.org
# Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

# Tested in containers, where almost nothing is installed: the application does not start if the packages
# forget to list a library that it needs

source "$(dirname "$0")/../channel.sh"

engine=$(command -v docker || command -v podman) || { echo "Docker or Podman is required" >&2; exit 1; }

# test_package <system> <command to install the package and a virtual screen>
test_package() {
  echo "Testing on $1"

  # shellcheck disable=SC2016 # the variables are the ones of the container
  # without label=disable, SELinux does not let the container read the files (Fedora)
  "$engine" run --rm --security-opt label=disable --volume "$PWD:/app:ro" --env package="${name,,}" --env id="$id" "$1" bash -euo pipefail -c "$2"'
    source /app/scripts/launch_test/common.sh

    # the virtual screen writes its number once it can be used
    read -r -t "$max_start_seconds" screen < <(Xvfb -displayfd 1)
    export DISPLAY=":$screen"

    is_ready() { has_tables "$HOME/.local/share/$id/ulido.sqlite"; }
    check_start "$package"

    # containers can not open the AppImage as a disk, it has to be extracted
    rm -r "$HOME/.local/share/$id"
    check_start /app/dist/*.AppImage --appimage-extract-and-run
  '
}

# the oldest one supported
test_package docker.io/library/ubuntu:22.04 '
  export DEBIAN_FRONTEND=noninteractive
  apt-get update -qq
  apt-get install -y -qq --no-install-recommends /app/dist/*.deb xvfb > /dev/null
'

test_package docker.io/library/fedora:latest '
  dnf install -y -q --setopt=install_weak_deps=False /app/dist/*.rpm xorg-x11-server-Xvfb > /dev/null
'
