#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

# cluster-scoped leftovers from an earlier run
kubectl delete pv design-pv-static-data --ignore-not-found --wait=false >/dev/null 2>&1 || true
kubectl patch pv design-pv-static-data --type=merge -p '{"metadata":{"finalizers":null}}' >/dev/null 2>&1 || true
for node in "$NODE_CP" "$NODE_WORKER"; do
  node_exec "$node" rm -rf /mnt/design-pv-static >/dev/null 2>&1 || true
done
