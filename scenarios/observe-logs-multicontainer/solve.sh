#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

# List the containers, then use -c to pick one
kubectl -n observe-logs-multicontainer get pod gateway -o jsonpath='{.spec.containers[*].name}'; echo
kubectl -n observe-logs-multicontainer logs gateway -c auth > "$COURSE/auth.log"
# grep -c counts matching lines (case-sensitive by default)
kubectl -n observe-logs-multicontainer logs gateway -c proxy | grep -c WARN > "$COURSE/proxy-warn-count.txt"
cat "$COURSE/proxy-warn-count.txt"
