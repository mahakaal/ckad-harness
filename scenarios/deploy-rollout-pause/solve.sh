#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"
NS=deploy-rollout-pause

# 1. Pause: template edits are recorded but no new ReplicaSet is created yet
kubectl -n $NS rollout pause deployment/api

# 2. Several changes while paused
kubectl -n $NS set image deployment/api api=nginx:1.27
kubectl -n $NS set resources deployment/api -c api \
  --requests=cpu=50m,memory=64Mi --limits=cpu=100m,memory=128Mi
kubectl -n $NS set env deployment/api -c api APP_MODE=production

# 3. Resume: one rollout (revision 2) carries all three changes
kubectl -n $NS rollout resume deployment/api
wait_deploy $NS api 180s
kubectl -n $NS rollout history deployment/api
kubectl -n $NS get rs
