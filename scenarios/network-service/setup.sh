#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl -n svc-ns create deployment echo --image=nginx:1.27 --replicas=2 --port=80
wait_deploy svc-ns echo
