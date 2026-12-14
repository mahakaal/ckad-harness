#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl -n rollout-ns create deployment api --image=nginx:1.25 --replicas=4
wait_deploy rollout-ns api
