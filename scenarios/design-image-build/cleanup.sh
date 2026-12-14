#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/kit.sh"

docker rmi -f ckad-app:2.0 >/dev/null 2>&1 || true
