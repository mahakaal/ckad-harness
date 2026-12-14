#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl -n rollout-ns patch deployment api -p '{"spec":{"minReadySeconds":3,"strategy":{"type":"RollingUpdate","rollingUpdate":{"maxSurge":1,"maxUnavailable":0}}}}'
kubectl -n rollout-ns set image deployment/api nginx=nginx:1.26
kubectl -n rollout-ns annotate deployment api kubernetes.io/change-cause="upgrade to 1.26" --overwrite
wait_deploy rollout-ns api 180s
