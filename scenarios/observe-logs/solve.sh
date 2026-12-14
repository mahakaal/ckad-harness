#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

# RESTARTS column, then logs of the current or --previous container
kubectl -n logs-ns get pods
echo worker-b > "$COURSE/pod.txt"
kubectl -n logs-ns logs worker-b --previous 2>/dev/null | grep '^ERROR' | tail -n 1 > "$COURSE/error.txt" \
  || kubectl -n logs-ns logs worker-b | grep '^ERROR' | tail -n 1 > "$COURSE/error.txt"
[ -s "$COURSE/error.txt" ] || kubectl -n logs-ns logs worker-b | grep '^ERROR' | tail -n 1 > "$COURSE/error.txt"
