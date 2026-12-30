#!/usr/bin/env bash

# Copyright © 2023 Ulido contributors, https://ulido.org
# Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

# Checks that the web app version online is exactly the one published on GitHub. If Cloudflare changes a
# file, the browsers refuse the new version, and people keep the old one without any error, see
# web/service_worker.js
# The Web Analytics have to stay disabled in the dashboard of Cloudflare, or it would add a script to
# the page
#
# Usage: ULIDO_CHANNEL=<beta|release> app/scripts/check_web_app_deployment.sh
#
# Needs curl and the GitHub CLI

source "$(dirname "$0")/channel.sh"

max_attempts=20
seconds_between_attempts=15
download_options=(-fsS --compressed --retry 3)

case "$ULIDO_CHANNEL" in
  beta)
    address="https://beta-web.ulido.org"
    tag="beta"
    ;;
  release)
    address="https://web.ulido.org"
    tag=$(gh release list --exclude-drafts --exclude-pre-releases --limit 1 --json tagName --jq ".[].tagName")
    if [ -z "$tag" ]; then echo "Nothing is online before the first release" && exit; fi
    ;;
  *) echo "Only the beta and release channels are online" >&2 && exit 1 ;;
esac

expected=$(mktemp -d)
online=$(mktemp -d)
trap 'rm -rf "$expected" "$online"' EXIT
gh release download "$tag" --pattern "$name-web.tar.gz" --output - | tar -xz --strip-components 1 -C "$expected"

# is_expected <path> <file>
is_expected() { curl "${download_options[@]}" "$address/$1" | cmp -s - "$expected/$2"; }

# writes each problem in the output
find_problems() {
  is_expected service_worker.js service_worker.js || { echo "Another version is online"; return; }
  is_expected "" index.html || echo "The page is not the one that was built"

  local file files
  files=$(cd "$expected" && find . -type f ! -name index.html ! -name _headers ! -name .last_build_id | cut -c 3-)
  # all at the same time, as there are hundreds of fonts
  rm -rf "${online:?}"/*
  while read -r file; do
    printf 'url = "%s"\noutput = "%s"\n' "$address/$file" "$online/$file"
  done <<< "$files" | curl "${download_options[@]}" --parallel --create-dirs --config - || true
  while read -r file; do
    cmp -s "$online/$file" "$expected/$file" || echo "$file is not the file that was built"
  done <<< "$files"

  # the browser chooses the storage of the database with them: the lists would seem lost
  local header headers
  headers=$(curl -fsS --head "$address" | tr -d "\r") || echo "The headers can not be read"
  while read -r header; do
    grep -qixF "$header" <<< "$headers" || echo "The page does not have the header $header"
  done < <(sed -n "s/^  //p" "$expected/_headers")
}

for attempt in $(seq "$max_attempts"); do
  problems=$(find_problems)

  if [ -z "$problems" ]; then
    echo "The web app version online is the one published on GitHub"
    exit
  fi

  # tries again, as Cloudflare needs some time to send a new version to all its servers
  echo "Attempt $attempt: $(head -n 1 <<< "$problems")"
  if [ "$attempt" -lt "$max_attempts" ]; then sleep "$seconds_between_attempts"; fi
done

while read -r problem; do echo "::error::$problem"; done <<< "$problems"
exit 1
