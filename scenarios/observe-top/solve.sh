#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl -n observe-top top pods
# --sort-by puts the largest consumer first
kubectl -n observe-top top pods --sort-by=memory --no-headers | head -n 1 | awk '{print $1}' > "$COURSE/memory.txt"
kubectl -n observe-top top pods --sort-by=cpu --no-headers | head -n 1 | awk '{print $1}' > "$COURSE/cpu.txt"
cat "$COURSE/memory.txt" "$COURSE/cpu.txt"
