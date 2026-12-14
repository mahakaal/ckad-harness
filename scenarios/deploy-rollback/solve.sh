#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

# The history shows revision 3 is broken; undo goes back to revision 2 (nginx:1.26)
kubectl -n rollback-ns rollout history deployment/shop
kubectl -n rollback-ns rollout undo deployment/shop
wait_deploy rollback-ns shop 180s
# the old ReplicaSet's broken pods are removed right after the rollout
for i in $(seq 1 30); do
  kubectl -n rollback-ns get pods -o jsonpath='{.items[*].spec.containers[*].image}' | grep -q 1.99 || break
  sleep 2
done
# Revision 1 ran nginx:1.25 (rollout history --revision=1 shows the image)
kubectl -n rollback-ns rollout history deployment/shop --revision=1 | grep -q nginx:1.25
echo 1 > "$COURSE/revision.txt"
