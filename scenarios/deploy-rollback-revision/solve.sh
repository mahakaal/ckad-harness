#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"
NS=deploy-rollback-revision

# Find the revision whose CHANGE-CAUSE matches (it is revision 2)
kubectl -n $NS rollout history deployment/catalog
REV=$(kubectl -n $NS rollout history deployment/catalog \
  | awk '/enable response cache \(CACHE_TTL=300\)/ {print $1}')
kubectl -n $NS rollout history deployment/catalog --revision="$REV"   # nginx:1.26, CACHE_TTL=300

# Roll back to that revision (it becomes the newest revision, 6)
kubectl -n $NS rollout undo deployment/catalog --to-revision="$REV"
wait_deploy $NS catalog 180s

echo "$REV" > "$COURSE/revision.txt"
