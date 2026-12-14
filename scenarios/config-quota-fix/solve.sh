#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

# kubectl describe rs -> "failed quota: budget: must specify limits.cpu ..."
kubectl -n budget-ns set resources deployment reporter --requests=cpu=100m,memory=64Mi --limits=cpu=200m,memory=128Mi
wait_deploy budget-ns reporter 120s
