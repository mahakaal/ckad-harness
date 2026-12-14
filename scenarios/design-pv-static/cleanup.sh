#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/kit.sh"

kubectl -n design-pv-static delete pod audit-writer --ignore-not-found --wait=false >/dev/null 2>&1 || true
kubectl -n design-pv-static delete pvc audit-claim --ignore-not-found --wait=false >/dev/null 2>&1 || true
kubectl delete pv design-pv-static-data --ignore-not-found --wait=false >/dev/null 2>&1 || true
kubectl patch pv design-pv-static-data --type=merge -p '{"metadata":{"finalizers":null}}' >/dev/null 2>&1 || true
for node in "$NODE_CP" "$NODE_WORKER"; do
  node_exec "$node" rm -rf /mnt/design-pv-static >/dev/null 2>&1 || true
done
