#!/usr/bin/env bash
# Archive of the web version
source "$(dirname "$0")/common.sh"

flutter build web --release --no-web-resources-cdn
tar -czf "dist/$name-web.tar.gz" --transform "s,^web,$name-web," -C build web
