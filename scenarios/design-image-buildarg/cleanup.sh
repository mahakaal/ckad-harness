#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/kit.sh"

docker rmi -f design-image-buildarg:3.1 design-image-buildarg:latest >/dev/null 2>&1 || true
