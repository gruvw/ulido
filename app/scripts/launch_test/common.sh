# shellcheck shell=bash

# Copyright © 2023 Ulido contributors, https://ulido.org
# Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

# Start of the launch test of each desktop platform, not to be run by itself
# checks that the application starts once installed: it has to open its database, in the folder of its channel

max_start_seconds=90
# it could still stop just after it started
min_running_seconds=5

# check_unused <folder of the data>: stops if the channel already has data
check_unused() {
  if [ -e "$1" ]; then
    echo "This channel is already used on this computer: $1" >&2
    exit 1
  fi
}

# has_tables <database>: SQLite writes the definition of the tables as text in its file
# LC_ALL=C: reads bytes instead of characters, as the rest of the file is not text
has_tables() { LC_ALL=C grep -aqs "CREATE TABLE.*list_properties" "$1"; }

# check_start <application>: each platform has its own is_ready, true once the database is open
check_start() {
  echo "Starting $1"
  "$@" &
  local process=$!

  for _ in $(seq "$max_start_seconds"); do
    if is_ready; then
      sleep "$min_running_seconds"
      kill "$process" || break
      wait "$process" || true
      echo "The application starts"
      return
    fi

    kill -0 "$process" || break
    sleep 1
  done

  echo "The application stopped, or did not open its database" >&2
  exit 1
}
