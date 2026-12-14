#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

# catalog: ImagePullBackOff because of the typo "ngnix"
kubectl -n debug-ns set image deployment/catalog catalog=nginx:1.27
# search: Pending, "Insufficient memory" in the pod events
kubectl -n debug-ns set resources deployment/search -c search --requests=cpu=50m,memory=128Mi --limits=memory=128Mi
wait_deploy debug-ns catalog 180s
wait_deploy debug-ns search 180s
